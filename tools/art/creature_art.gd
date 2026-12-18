# Placeholder monster art, drawn from simple shapes.
class_name CreatureArt
extends RefCounted

const GLOOP_BODY := Color("4fae8a")
const GLOOP_DARK := Color("2f7360")
const GLOOP_SHINE := Color("b8f0d4")
const OUTLINE := Color("172b26")


## Gloop: a slime, 2 frames of 24 x 18 pixels (resting, then squashed).
static func gloop_sheet() -> Image:
	var image := Image.create_empty(48, 18, false, Image.FORMAT_RGBA8)
	_draw_slime(image, 0, 9.0, 11.0)
	_draw_slime(image, 24, 10.5, 9.5)
	return image


# A dome of slime: radius_x wide, radius_y tall, sitting on the bottom row.
static func _draw_slime(image: Image, left: int, radius_x: float, radius_y: float) -> void:
	var center_x := left + 12.0
	var bottom := 17.0
	var inside := func(x: int, y: int) -> bool:
		var dx := (x + 0.5 - center_x) / radius_x
		var dy := (y + 0.5 - bottom) / radius_y
		return y <= int(bottom) and dx * dx + dy * dy <= 1.0
	for y: int in 18:
		for x: int in range(left, left + 24):
			if not inside.call(x, y):
				continue
			var is_edge: bool = not inside.call(x - 1, y) or not inside.call(x + 1, y) or not inside.call(x, y - 1) or y == 17
			var color := GLOOP_BODY
			if is_edge:
				color = OUTLINE
			elif y > bottom - radius_y * 0.35:
				color = GLOOP_DARK
			image.set_pixel(x, y, color)
	# A shine on the top left and two eyes.
	var top := int(bottom - radius_y)
	image.set_pixel(int(center_x) - 4, top + 3, GLOOP_SHINE)
	image.set_pixel(int(center_x) - 3, top + 3, GLOOP_SHINE)
	image.set_pixel(int(center_x) - 4, top + 4, GLOOP_SHINE)
	for eye_x: int in [int(center_x) - 3, int(center_x) + 2]:
		image.set_pixel(eye_x, top + 6, OUTLINE)
		image.set_pixel(eye_x, top + 7, OUTLINE)
