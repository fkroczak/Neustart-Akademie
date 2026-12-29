class_name Grafik
extends Node
## Detailstufen der Darstellung (Niedrig, Mittel, Hoch) für den Compatibility-Renderer (OpenGL ES 3 / WebGL 2).
## Wird als Kind von main.gd angelegt und veredelt die fertig gebaute Szene nachträglich: Licht und Schatten,
## Umgebung (Tonemapping, Glow, Reflexionsprobe) und Materialien (Normal-Maps aus den prozeduralen Texturen,
## feine Oberflächenstruktur, Glas). Niedrig entspricht der ursprünglichen, schlichten Darstellung.
## Keine eigene Geometrie; Raumkoordinaten wie in main.gd (Raum x = -5 … 5, z = -5 … 4, Decke y = 3).
##
## Was der Renderer kann (Godot 4.4, Compatibility): Schatten, Glow, Nebel, Tonemapping, Reflexionsproben
## (max. 2 je Objekt), MSAA. Nicht verfügbar: SSAO, SSR, SDFGI/VoxelGI, Volumennebel, FXAA/TAA.
## Quelle: docs.godotengine.org/en/4.4/tutorials/rendering/renderers.html

enum Stufe { NIEDRIG, MITTEL, HOCH }
const NAMEN := ["Niedrig", "Mittel", "Hoch"]
const BESCHREIBUNG := [
	"Ohne Schatten und Effekte, für schwache Grafik und ältere Notebooks.",
	"Gerichtetes Werkstattlicht mit Schatten an den Werkbänken, Spiegelungen, Metall, Relief auf Boden und Lochwand, 2× Kantenglättung. Für integrierte Grafik und Browser.",
	"Zusätzlich Schatten im ganzen Raum, Oberflächenstruktur und 4× Kantenglättung. Für eigene Grafikkarte.",
]

## Farben, die metallische Teile tragen (Steckerkragen, Kontakte, Griffe, Aluprofile, Rack-Schienen).
## Ab Mittel werden sie metallisch und glatter und spiegeln über die Raumprobe die Werkstatt.
const METALLFARBEN := [
	Steckerform.METALL, Steckerform.METALL_DUNKEL, Steckerform.GOLD, Plug.SILVER,
	Color(0.7, 0.71, 0.72), Color(0.7, 0.72, 0.74), Color(0.75, 0.76, 0.78), Color(0.75, 0.75, 0.76),
	Color(0.75, 0.75, 0.77), Color(0.55, 0.56, 0.58), Color(0.55, 0.57, 0.6), Color(0.6, 0.6, 0.62),
]
static var _metall_keys := {}


## Gehört die Farbe zu einem metallischen Teil? (Vergleich über den HTML-Code, Build.mat speichert genauso)
static func ist_metall(c: Color) -> bool:
	if _metall_keys.is_empty():
		for m in METALLFARBEN:
			_metall_keys[(m as Color).to_html()] = true
	return _metall_keys.has(c.to_html())

## Die Instanz der laufenden Szene (für Einstellungen, die sofort wirken sollen)
static var aktiv: Grafik = null
## Ein Licht mit Schatten wird im Compatibility-Renderer in einem eigenen additiven Pass gezeichnet und wirkt
## dabei deutlich heller als dasselbe Licht ohne Schatten (gemessen an der Werkbank etwa das Doppelte).
## Schattenlichter bekommen deshalb weniger Energie, damit Mittel und Hoch so hell bleiben wie ohne Schatten.
const SCHATTEN_AUSGLEICH := 0.38

var stufe := Stufe.MITTEL
var probe: ReflectionProbe = null
var raumlichter: Array[SpotLight3D] = []
var _env: Environment = null
var _env_orig := {}
var _licht_orig := {}
var _mikro: ImageTexture = null
var _normal_cache := {}


func _ready() -> void:
	aktiv = self
	get_tree().node_added.connect(_node_neu)
	anwenden.call_deferred()


func _exit_tree() -> void:
	if aktiv == self:
		aktiv = null
	if get_tree().node_added.is_connected(_node_neu):
		get_tree().node_added.disconnect(_node_neu)


## Liest die Stufe aus den Einstellungen und wendet sie auf die ganze Szene an.
func anwenden() -> void:
	if not is_inside_tree():
		return
	stufe = clampi(Einstellungen.detailstufe, Stufe.NIEDRIG, Stufe.HOCH) as Stufe
	var vp := get_viewport()
	vp.msaa_3d = [Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X][stufe]
	vp.positional_shadow_atlas_size = [1024, 2048, 4096][stufe]
	vp.positional_shadow_atlas_16_bits = true
	RenderingServer.directional_soft_shadow_filter_set_quality(
		[RenderingServer.SHADOW_QUALITY_HARD, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM][stufe])
	RenderingServer.positional_soft_shadow_filter_set_quality(
		[RenderingServer.SHADOW_QUALITY_HARD, RenderingServer.SHADOW_QUALITY_SOFT_LOW, RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM][stufe])
	RenderingServer.directional_shadow_atlas_set_size([1024, 2048, 4096][stufe], true)
	_umgebung()
	_reflexion()
	_raumlicht()
	for n in _alle(get_parent()):
		if n is Light3D:
			_licht(n)
		elif n is MeshInstance3D:
			_materialien(n)


## Neue Knoten (Kabel, Stecker, getauschte Teile) bekommen dieselbe Stufe.
func _node_neu(n: Node) -> void:
	if n is MeshInstance3D or n is Light3D:
		_nachziehen.call_deferred(n.get_instance_id())


func _nachziehen(id: int) -> void:
	var n = instance_from_id(id)
	if n == null or not is_instance_valid(n) or not n.is_inside_tree():
		return
	if n is Light3D:
		_licht(n)
	else:
		_materialien(n)


func _alle(n: Node) -> Array:
	var out := []
	for c in n.get_children():
		out.append(c)
		out.append_array(_alle(c))
	return out


# ---------------------------------------------------------------- Umgebung

func _umgebung() -> void:
	if _env == null:
		for c in get_parent().get_children():
			if c is WorldEnvironment and c.environment:
				_env = c.environment
		if _env == null:
			return
		for k in ["ambient_light_energy", "glow_enabled", "adjustment_enabled", "adjustment_contrast", "adjustment_saturation"]:
			_env_orig[k] = _env.get(k)
	for k in _env_orig:
		_env.set(k, _env_orig[k])
	if stufe == Stufe.NIEDRIG:
		return
	# Weniger Grundhelligkeit, dafür gerichtetes Licht mit Schatten: wirkt plastischer.
	# Filmisches Tonemapping bleibt wie in main.gd.
	_env.ambient_light_energy = _env_orig["ambient_light_energy"] * 0.6
	# Leuchtflächen (LED-Panels, Status-LEDs) strahlen leicht über
	_env.glow_enabled = true
	_env.glow_intensity = 0.5
	_env.glow_strength = 1.0
	_env.glow_bloom = 0.0
	_env.glow_hdr_threshold = 1.0
	_env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	_env.adjustment_enabled = true
	_env.adjustment_contrast = 1.06
	_env.adjustment_saturation = 1.04


func _reflexion() -> void:
	if stufe == Stufe.NIEDRIG:
		if probe:
			probe.queue_free()
			probe = null
		return
	if probe == null:
		# Eine Raumprobe: Boden, Glas und Metall spiegeln die Werkstatt (einmal berechnet, kostet danach kaum etwas)
		probe = ReflectionProbe.new()
		probe.name = "Raumprobe"
		probe.position = Vector3(0, 1.5, -0.5)
		probe.size = Vector3(10.2, 3.1, 9.2)
		probe.origin_offset = Vector3(0, 0.1, 0.5)
		probe.box_projection = true
		probe.interior = true
		probe.ambient_mode = ReflectionProbe.AMBIENT_DISABLED
		probe.update_mode = ReflectionProbe.UPDATE_ONCE
		probe.max_distance = 14.0
		probe.cull_mask = 0xFFFFF
		get_parent().add_child.call_deferred(probe)
	probe.intensity = 0.8 if stufe == Stufe.MITTEL else 1.0
	probe.mesh_lod_threshold = 4.0


# ---------------------------------------------------------------- Licht

## Licht wie in einer echten Werkstatt: gerichtete Lichtleisten unter den Fachböden der Werkbänke und
## ein Licht über dem Tresen (ab Mittel), dazu Werkstatt-Mitte und Serverschrank (Hoch). Die Punktlichter
## der Decke hellen nur noch auf. Schatten nur auf Hoch und nur von Spotlichtern: je Leuchte ein
## Schattenpass (ein Punktlicht bräuchte sechs). Gemessen in der Werkstatt-Ansicht kostet Hoch trotzdem
## etwa das 4,5-Fache an Draw-Calls, weil der Compatibility-Renderer jedes beschattete Objekt einmal je
## Schattenlicht zusätzlich zeichnet; die Szene besteht aus Tausenden Einzelobjekten.
## Position, ab Stufe, Reichweite, Öffnungswinkel. Die Reichweite ist knapp gewählt: jedes Objekt in
## Reichweite eines Schattenlichts wird im Compatibility-Renderer ein weiteres Mal gezeichnet.
const RAUMLICHTER := [
	[Vector3(0.0, 2.93, -2.75), 1, 3.2, 45.0],   # über dem Tresen
	[Vector3(0.0, 2.93, 1.9), 2, 4.5, 60.0],     # Werkstatt-Mitte
	[Vector3(-3.4, 2.93, 0.6), 2, 4.0, 50.0],    # Serverschrank
]


func _raumlicht() -> void:
	if raumlichter.is_empty():
		for r in RAUMLICHTER:
			var sp := SpotLight3D.new()
			sp.name = "Raumlicht"
			sp.position = r[0]
			sp.rotation_degrees = Vector3(-90, 0, 0)
			sp.spot_range = r[2]
			sp.spot_angle = r[3]
			sp.spot_angle_attenuation = 0.6
			sp.spot_attenuation = 0.5
			sp.light_color = Color(1.0, 0.98, 0.95)
			sp.shadow_bias = 0.08
			sp.shadow_normal_bias = 1.5
			sp.set_meta("ab_stufe", r[1])
			get_parent().add_child(sp)
			raumlichter.append(sp)
	for sp: SpotLight3D in raumlichter:
		if int(sp.get_meta("ab_stufe")) < 0:
			continue
		sp.visible = stufe >= int(sp.get_meta("ab_stufe"))
		sp.shadow_enabled = stufe == Stufe.HOCH
		sp.light_energy = 0.5 * (SCHATTEN_AUSGLEICH if sp.shadow_enabled else 1.0)
		sp.shadow_blur = 2.0


func _licht(l: Light3D) -> void:
	if l is SpotLight3D and raumlichter.has(l):
		return
	var id := l.get_instance_id()
	if not _licht_orig.has(id):
		_licht_orig[id] = l.light_energy
	l.light_energy = _licht_orig[id]
	if l.has_meta("grafik_spot"):
		# Lichtleiste unter dem Fachboden der Werkbank: ab Mittel als nach unten gerichtetes Spotlicht
		# mit Schatten (ein Pass), sonst als Punktlicht ohne Schatten
		var sp: SpotLight3D = l.get_meta("grafik_spot")
		l.visible = stufe == Stufe.NIEDRIG
		sp.visible = stufe != Stufe.NIEDRIG
		# Seit der Verdichtung (Verdichter) kostet ein Schattenlicht nur noch wenige Dutzend Draw-Calls:
		# die drei Werkbank-Leuchten werfen schon ab Mittel Schatten
		sp.shadow_enabled = stufe >= Stufe.MITTEL
		sp.shadow_blur = 1.5 if stufe == Stufe.MITTEL else 2.0
		sp.light_energy = float(sp.get_meta("energie")) * (SCHATTEN_AUSGLEICH if sp.shadow_enabled else 1.0)
		return
	if stufe == Stufe.NIEDRIG:
		return
	if l is OmniLight3D and l.get_parent() is Workbench:
		var sp := SpotLight3D.new()
		sp.name = "Lichtleiste"
		sp.position = l.position + Vector3(0, 0.0, 0.05)
		sp.rotation_degrees = Vector3(-90, 0, 0)
		sp.spot_range = 1.5
		sp.spot_angle = 72.0
		sp.spot_angle_attenuation = 0.8
		sp.light_energy = _licht_orig[id] * 0.9
		sp.set_meta("energie", sp.light_energy)
		sp.light_color = l.light_color
		sp.shadow_enabled = true
		sp.shadow_bias = 0.05
		l.get_parent().add_child(sp)
		raumlichter.append(sp)
		sp.set_meta("ab_stufe", -1)
		l.set_meta("grafik_spot", sp)
		_licht(l)
		return
	# Deckenleuchten zurücknehmen: das Licht an den Arbeitsplätzen tragen jetzt die Spotlichter mit Schatten
	if l is OmniLight3D and l.global_position.y > 2.5 and (l as OmniLight3D).omni_range > 4.0:
		l.light_energy = _licht_orig[id] * 0.3


# ---------------------------------------------------------------- Materialien

func _materialien(mi: MeshInstance3D) -> void:
	if mi.material_override is BaseMaterial3D:
		_material(mi.material_override)
	if mi.mesh == null:
		return
	for i in mi.mesh.get_surface_count():
		var m := mi.get_surface_override_material(i)
		if m is BaseMaterial3D:
			_material(m)
		var sm := mi.mesh.surface_get_material(i)
		if sm is BaseMaterial3D:
			_material(sm)


func _material(m: BaseMaterial3D) -> void:
	if m.get_meta("grafik_stufe", -1) == stufe:
		return
	if m.shading_mode != BaseMaterial3D.SHADING_MODE_PER_PIXEL or m.no_depth_test:
		return
	if not m.has_meta("grafik_orig"):
		m.set_meta("grafik_orig", {"roughness": m.roughness, "metallic": m.metallic, "metallic_specular": m.metallic_specular,
			"normal_enabled": m.normal_enabled, "normal_texture": m.normal_texture, "normal_scale": m.normal_scale,
			"uv1_triplanar": m.uv1_triplanar, "uv1_scale": m.uv1_scale})
	var o: Dictionary = m.get_meta("grafik_orig")
	for k in o:
		m.set(k, o[k])
	m.set_meta("grafik_stufe", stufe)
	if stufe == Stufe.NIEDRIG:
		return
	if m.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
		# Glas: glatt und spiegelnd
		if m.albedo_color.a < 0.5 and m.albedo_texture == null:
			m.roughness = 0.04
			m.metallic_specular = 0.9
		return
	if m.albedo_texture is ImageTexture and m.uv1_triplanar:
		# Prozedurale Kacheltextur: Fugen und Löcher als Relief, Boden poliert
		m.normal_enabled = true
		m.normal_texture = _normal_aus(m.albedo_texture)
		m.normal_scale = 0.15 if m.albedo_texture == Tex._cache.get("img_wood") else 0.7
		var hell: float = m.albedo_texture.get_image().get_pixel(5, 5).get_luminance()
		if hell > 0.55 and hell < 0.8:
			m.roughness = 0.4   # Bodenfliesen (Kunststein, gewischt)
		return
	if m.albedo_texture == null and m.metallic == 0.0 and (m.get_meta("metall", false) or ist_metall(m.albedo_color)):
		# Blank- und Aluteile: metallisch, leicht gebürstet
		m.metallic = 0.55
		m.roughness = 0.3
		m.metallic_specular = 0.65
	if m.albedo_texture != null or stufe != Stufe.HOCH:
		return
	# Hoch: feine Oberflächenstruktur auf einfarbigen Flächen (Pulverlack, Kunststoff, Putz)
	m.normal_enabled = true
	m.normal_texture = _mikrostruktur()
	m.normal_scale = 0.25
	m.uv1_triplanar = true
	m.uv1_scale = Vector3.ONE * 6.0
	m.roughness = clampf(m.roughness - 0.05, 0.3, 1.0)


## Normal-Map aus der Helligkeit einer Kacheltextur (dunkle Fugen/Löcher liegen tiefer).
func _normal_aus(t: Texture2D) -> ImageTexture:
	var id := t.get_instance_id()
	if _normal_cache.has(id):
		return _normal_cache[id]
	var img := t.get_image().duplicate() as Image
	img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	img.bump_map_to_normal_map(6.0)
	img.generate_mipmaps()
	var nt := ImageTexture.create_from_image(img)
	_normal_cache[id] = nt
	return nt


## Kachelbares Rauschen als Normal-Map (128 px, einmal erzeugt).
func _mikrostruktur() -> ImageTexture:
	if _mikro:
		return _mikro
	var noise := FastNoiseLite.new()
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	noise.frequency = 0.09
	noise.fractal_octaves = 3
	var img := noise.get_seamless_image(128, 128, false, false, 0.2)
	img.convert(Image.FORMAT_RGBA8)
	img.bump_map_to_normal_map(2.0)
	img.generate_mipmaps()
	_mikro = ImageTexture.create_from_image(img)
	return _mikro
