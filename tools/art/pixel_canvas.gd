# A tiny drawing surface for placeholder sprites: filled ellipses and
# rectangles, single pixels, and an automatic dark outline around the shape.
class_name PixelCanvas
extends RefCounted

var image: Image


func _init(width: int, height: int) -> void:
	image = Image.create_empty(width, height, false, Image.FORMAT_RGBA8)


func dot(x: int, y: int, color: Color) -> void:
	if x >= 0 and y >= 0 and x < image.get_width() and y < image.get_height():
		image.set_pixel(x, y, color)


func rect(left: int, top: int, width: int, height: int, color: Color) -> void:
	for y: int in range(top, top + height):
		for x: int in range(left, left + width):
			dot(x, y, color)


## Fills an ellipse. Only rows from top_limit down are drawn (for domes).
func ellipse(center: Vector2, radius: Vector2, color: Color, top_limit: float = -INF, bottom_limit: float = INF) -> void:
	for y: int in image.get_height():
		for x: int in image.get_width():
			var dx := (x + 0.5 - center.x) / radius.x
			var dy := (y + 0.5 - center.y) / radius.y
			if dx * dx + dy * dy <= 1.0 and y >= top_limit and y <= bottom_limit:
				image.set_pixel(x, y, color)


## Draws a dark line around everything drawn so far.
func outline(color: Color) -> void:
	var source := image.duplicate() as Image
	for y: int in image.get_height():
		for x: int in image.get_width():
			if source.get_pixel(x, y).a > 0.0:
				continue
			for offset: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var neighbour := Vector2i(x, y) + offset
				if neighbour.x >= 0 and neighbour.y >= 0 and neighbour.x < image.get_width() and neighbour.y < image.get_height() and source.get_pixelv(neighbour).a > 0.0:
					image.set_pixel(x, y, color)
					break


## Two frames side by side: the drawing, then the same drawing bobbed by
## `bob` pixels (down for walkers, up for flyers). Monster sheets use this.
static func two_frame_sheet(frame: Image, bob: int) -> Image:
	var width := frame.get_width()
	var height := frame.get_height()
	var sheet := Image.create_empty(width * 2, height, false, Image.FORMAT_RGBA8)
	sheet.blit_rect(frame, Rect2i(0, 0, width, height), Vector2i.ZERO)
	if bob > 0:
		# Squash down: the body drops, the feet (last rows) stay put.
		sheet.blit_rect(frame, Rect2i(0, 0, width, height - 2), Vector2i(width, bob))
		sheet.blit_rect(frame, Rect2i(0, height - 2, width, 2), Vector2i(width, height - 2))
	else:
		sheet.blit_rect(frame, Rect2i(0, -bob, width, height + bob), Vector2i(width, 0))
	return sheet
