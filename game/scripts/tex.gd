class_name Tex
extends RefCounted
## Prozedurale Texturen (keine externen Assets nötig): Lochwand, Fliesen, Deckenplatten, Holz.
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
