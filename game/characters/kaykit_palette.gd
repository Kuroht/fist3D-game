# Recolours a KayKit model. Its colours all come from one texture: a grid of
# 8 x 4 colour swatches (each a small top-to-bottom gradient). A look names
# swatches by grid cell (column, row) and the colour it wants there; the
# gradient's light and dark steps are kept, only the colour changes.
class_name KayKitPalette
extends RefCounted

const COLUMNS := 8
const ROWS := 4

## Recoloured textures by look id, so each look is made once.
static var _made: Dictionary = {}


## A copy of `texture` with each named swatch changed to its new colour.
static func recolour(look_id: String, texture: Texture2D, swatches: Dictionary) -> Texture2D:
	if texture == null or swatches.is_empty():
		return texture
	var key := look_id + ":" + texture.resource_path
	if not _made.has(key):
		var image := texture.get_image()
		if image.is_compressed():
			image.decompress()
		image.convert(Image.FORMAT_RGBA8)
		for cell: Vector2i in swatches:
			_paint_swatch(image, cell, swatches[cell])
		image.generate_mipmaps()
		_made[key] = ImageTexture.create_from_image(image)
	return _made[key]


# Each pixel keeps how much lighter or darker it is than the swatch's middle.
static func _paint_swatch(image: Image, cell: Vector2i, colour: Color) -> void:
	var width := image.get_width() / COLUMNS
	var height := image.get_height() / ROWS
	var area := Rect2i(cell.x * width, cell.y * height, width, height)
	var middle := image.get_pixel(area.get_center().x, area.get_center().y).get_luminance()
	for y: int in range(area.position.y, area.end.y):
		var shade := image.get_pixel(area.position.x + width / 2, y).get_luminance() / maxf(middle, 0.05)
		var painted := Color(colour.r * shade, colour.g * shade, colour.b * shade).clamp()
		for x: int in range(area.position.x, area.end.x):
			image.set_pixel(x, y, painted)
