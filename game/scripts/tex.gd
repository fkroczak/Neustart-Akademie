class_name Tex
extends RefCounted
## Prozedurale Texturen (keine externen Assets nötig): Lochwand, Fliesen, Deckenplatten, Holz,
## für den Außenbereich Pflaster, Backstein und Sandstein.
## Materialien nutzen Triplanar-Mapping, damit Texturen auf beliebig großen Boxen gleich groß bleiben.

static var _cache := {}


static func _image(kind: String) -> ImageTexture:
	if _cache.has("img_" + kind):
		return _cache["img_" + kind]
	var img: Image
	match kind:
		"pegboard":
			img = Image.create(32, 32, false, Image.FORMAT_RGB8)
			img.fill(Color(0.27, 0.29, 0.31))
			img.fill_rect(Rect2i(11, 11, 10, 10), Color(0.05, 0.05, 0.06))
		"tiles":
			img = Image.create(64, 64, false, Image.FORMAT_RGB8)
			img.fill(Color(0.62, 0.64, 0.66))
			img.fill_rect(Rect2i(0, 0, 64, 1), Color(0.45, 0.46, 0.48))
			img.fill_rect(Rect2i(0, 0, 1, 64), Color(0.45, 0.46, 0.48))
			for i in 40:
				img.set_pixel((i * 37) % 64, (i * 23) % 64, Color(0.58, 0.6, 0.62))
		"ceiling":
			img = Image.create(64, 64, false, Image.FORMAT_RGB8)
			img.fill(Color(0.92, 0.92, 0.9))
			img.fill_rect(Rect2i(0, 0, 64, 2), Color(0.75, 0.75, 0.74))
			img.fill_rect(Rect2i(0, 0, 2, 64), Color(0.75, 0.75, 0.74))
		"wood":
			img = Image.create(64, 64, false, Image.FORMAT_RGB8)
			for y in 64:
				for x in 64:
					var v := 0.5 + 0.08 * sin(y * 0.45 + sin(x * 0.08) * 2.0) + 0.03 * sin(x * 1.7 + y)
					img.set_pixel(x, y, Color(0.72, 0.52, 0.32) * v * 1.6)
		"vent":
			img = Image.create(16, 16, false, Image.FORMAT_RGB8)
			img.fill(Color(0.12, 0.12, 0.13))
			img.fill_rect(Rect2i(4, 4, 8, 8), Color(0.02, 0.02, 0.02))
		"pflaster", "pflaster_grau":
			# Rechteckpflaster im Läuferverband, jeder Stein leicht anders getönt
			var grau := kind == "pflaster_grau"
			var rng := RandomNumberGenerator.new()
			rng.seed = 7 if grau else 3
			img = Image.create(64, 64, false, Image.FORMAT_RGB8)
			img.fill(Color(0.42, 0.4, 0.38) if grau else Color(0.36, 0.3, 0.28))
			for row in 4:
				for col in 3:
					var x0 := col * 22 + (11 if row % 2 == 1 else 0)
					var base := Color(0.58, 0.57, 0.55) if grau else Color(0.55, 0.36, 0.3)
					var c := base * rng.randf_range(0.82, 1.1)
					for dx in 21:
						img.fill_rect(Rect2i((x0 + dx) % 64, row * 16 + 1, 1, 15), c)
		"backstein":
			# Ziegel im Läuferverband mit hellen Fugen
			var rng := RandomNumberGenerator.new()
			rng.seed = 11
			img = Image.create(64, 64, false, Image.FORMAT_RGB8)
			img.fill(Color(0.72, 0.68, 0.62))
			for row in 8:
				for col in 3:
					var x0 := col * 24 + (12 if row % 2 == 1 else 0)
					var c := Color(0.55, 0.27, 0.2) * rng.randf_range(0.8, 1.15)
					for dx in 22:
						img.fill_rect(Rect2i((x0 + dx) % 64, row * 8 + 1, 1, 7), c)
		"sandstein":
			var rng := RandomNumberGenerator.new()
			rng.seed = 5
			img = Image.create(64, 64, false, Image.FORMAT_RGB8)
			img.fill(Color(0.68, 0.62, 0.5))
			for row in 2:
				for col in 3:
					var c := Color(0.86, 0.8, 0.66) * rng.randf_range(0.92, 1.05)
					var x0 := col * 32 - (16 if row == 1 else 0)
					img.fill_rect(Rect2i(x0 + 1, row * 32 + 1, 31, 31), c)
	img.generate_mipmaps()   # gegen Flimmern und Moiré bei flachem Blickwinkel
	var t := ImageTexture.create_from_image(img)
	_cache["img_" + kind] = t
	return t


## Material mit Kachel-Textur; tile = Kantenlänge einer Kachel in Metern.
static func mat(kind: String, tile: float) -> StandardMaterial3D:
	var key := "%s_%s" % [kind, tile]
	if _cache.has(key):
		return _cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_texture = _image(kind)
	m.uv1_triplanar = true
	m.uv1_scale = Vector3.ONE / tile
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	m.roughness = 0.8
	_cache[key] = m
	return m
