class_name TresenAblage
extends Clickable
## Stellplatz für den Kunden-PC auf dem Tresen (Annahme · Abholung). Nur aktiv, solange
## der PC getragen wird; dann zeigt ein blauer Geisterkasten den Platz wie auf den Werkbänken.
## Lokal: Ursprung auf der Tresenplatte, Gerätefuß bei y = 0, Front des PCs zeigt zum Kunden.

var _ghost: MeshInstance3D


func _init() -> void:
	display_name = "Tresen"
	_ghost = MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(OfficePC.W, OfficePC.H, OfficePC.D)
	_ghost.mesh = bm
	_ghost.position.y = OfficePC.H / 2
	_ghost.material_override = Build.glow(Color(0.2, 0.6, 1.0, 0.25), false)
	add_child(_ghost)
	Build.collider(self, Vector3(0.9, 0.06, 0.5), Vector3(0, 0.03, 0))
	prompt_cb = func(_p): return "Tresen – [E] PC hier abstellen"
	on_interact = func(_p): Game.fall.place_pc_tresen(self)
	set_place_mode(false)


func set_place_mode(on: bool) -> void:
	collision_layer = 1 if on else 0
	_ghost.visible = on


## Ablage für das Netzkabel-Ende neben dem PC.
func schuko_rest() -> Transform3D:
	return global_transform * Transform3D(Basis(Vector3.UP, 0.3), Vector3(-0.3, 0, 0.1))
