# Turns Kenney's white "Fantasy UI Borders" (CC0, game/art/ui/frames/kenney/)
# into the game's window frames: the frame in gold, a thin dark line inside
# it, and the plum fill. The theme stretches them as 9-slice boxes.
# Swap a design by copying other numbers from the pack into kenney/.
class_name UiFrames
extends RefCounted

const SOURCE := "res://game/art/ui/frames/kenney/"
const FRAME_GOLD := Color(0.95, 0.81, 0.48)
const DARK_LINE := Color(0.06, 0.03, 0.08, 0.95)
const FILL := Color(0.118, 0.071, 0.157, 0.93)


## A window frame from a Kenney design number (its "Border" and "Panel" files).
static func frame(design: String, frame_color: Color = FRAME_GOLD) -> Image:
	var border := _load(SOURCE + "panel-border-%s.png" % design)
	var panel := _load(SOURCE + "panel-%s.png" % design)
	var size := border.get_size()
	var inside := _inside(panel, border)
	var out := Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	for y: int in size.y:
		for x: int in size.x:
			if border.get_pixel(x, y).a > 0.5:
				out.set_pixel(x, y, frame_color)
			elif panel.get_pixel(x, y).a > 0.5:
				out.set_pixel(x, y, FILL)
			elif inside[y * size.x + x]:
				out.set_pixel(x, y, DARK_LINE)
	return out


static func _load(path: String) -> Image:
	var image := Image.load_from_file(ProjectSettings.globalize_path(path))
	image.convert(Image.FORMAT_RGBA8)
	return image


# Pixels that can't reach the edge of the image without crossing the frame or
# the fill: the gap between them, which becomes the dark line.
static func _inside(panel: Image, border: Image) -> PackedByteArray:
	var size := panel.get_size()
	var outside := PackedByteArray()
	outside.resize(size.x * size.y)
	var queue: Array[Vector2i] = []
	for x: int in size.x:
		queue.append(Vector2i(x, 0))
		queue.append(Vector2i(x, size.y - 1))
	for y: int in size.y:
		queue.append(Vector2i(0, y))
		queue.append(Vector2i(size.x - 1, y))
	while not queue.is_empty():
		var spot: Vector2i = queue.pop_back()
		if spot.x < 0 or spot.y < 0 or spot.x >= size.x or spot.y >= size.y:
			continue
		var index := spot.y * size.x + spot.x
		if outside[index] == 1 or border.get_pixelv(spot).a > 0.5 or panel.get_pixelv(spot).a > 0.5:
			continue
		outside[index] = 1
		for step: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			queue.append(spot + step)
	var inside := PackedByteArray()
	inside.resize(size.x * size.y)
	for index: int in inside.size():
		inside[index] = 1 - outside[index]
	return inside
