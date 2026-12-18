# Placeholder art for the Drowned Carillon, the expedition's tower under the
# sea: its monsters (Drownling, Chimer, the Tidebell), hanging bell ropes and
# the rippling light that falls through the water.
class_name DrownedArt
extends RefCounted

const OUTLINE := Color("0e1418")


## Drownling: a hunched, finned thing of the deep, all teeth and one lamp.
static func drownling() -> Image:
	var canvas := PixelCanvas.new(22, 22)
	canvas.ellipse(Vector2(11, 13), Vector2(9, 7), Color("5a4a78"))  # body
	canvas.ellipse(Vector2(11, 15), Vector2(6, 4), Color("9a88b0"))  # belly
	canvas.rect(3, 5, 2, 6, Color("3a2e52"))  # back fins
	canvas.rect(8, 3, 2, 6, Color("3a2e52"))
	canvas.rect(14, 4, 2, 5, Color("3a2e52"))
	canvas.rect(17, 2, 1, 6, Color("8a7a5a"))  # lure stalk
	canvas.ellipse(Vector2(18, 2), Vector2(1.6, 1.6), Color("d8fff0"))  # its lamp
	canvas.rect(13, 11, 3, 2, Color("ffe37a"))  # eye
	canvas.rect(14, 16, 6, 1, Color("e8e4d8"))  # teeth
	canvas.rect(5, 19, 3, 3, Color("3a2e52"))  # flippers
	canvas.rect(13, 19, 3, 3, Color("3a2e52"))
	canvas.outline(OUTLINE)
	return PixelCanvas.two_frame_sheet(canvas.image, 1)


## Chimer: a small bronze bell that flies on its own, clapper for a tongue.
static func chimer() -> Image:
	var canvas := PixelCanvas.new(18, 20)
	canvas.rect(8, 1, 2, 3, Color("6a4a20"))  # hanger
	canvas.ellipse(Vector2(9, 9), Vector2(6, 6), Color("b8843a"), -INF, 9)  # dome
	canvas.rect(3, 9, 12, 4, Color("b8843a"))  # waist
	canvas.rect(1, 13, 16, 2, Color("d8a450"))  # lip
	canvas.rect(6, 6, 2, 4, Color("f0d080"))  # shine
	canvas.rect(5, 10, 2, 2, Color("1a1410"))  # eyes
	canvas.rect(11, 10, 2, 2, Color("1a1410"))
	canvas.rect(8, 15, 2, 3, Color("6a4a20"))  # clapper
	canvas.ellipse(Vector2(9, 18), Vector2(2, 1.5), Color("4a3418"))
	canvas.rect(0, 7, 2, 1, Color("8fd0e0"))  # little wing-fins
	canvas.rect(16, 7, 2, 1, Color("8fd0e0"))
	canvas.outline(OUTLINE)
	return PixelCanvas.two_frame_sheet(canvas.image, -1)


## The Tidebell: a huge sunken bell, green with age and barnacles, with an
## eye glowing in the dark under its rim. The expedition's boss.
static func tidebell() -> Image:
	var canvas := PixelCanvas.new(48, 52)
	var bronze := Color("8a7a3e")
	var bronze_dark := Color("5a4e26")
	canvas.rect(21, 0, 6, 5, Color("2a3a30"))  # crown
	canvas.ellipse(Vector2(24, 18), Vector2(15, 14), bronze, -INF, 18)  # shoulder
	canvas.rect(9, 18, 30, 16, bronze)  # waist
	canvas.rect(6, 34, 36, 6, bronze)  # flare
	canvas.rect(3, 40, 42, 4, Color("6fb08a"))  # lip, gone green
	canvas.rect(14, 9, 3, 26, Color("c8b468"))  # shine
	canvas.rect(9, 26, 30, 2, bronze_dark)  # bands
	canvas.rect(8, 33, 32, 1, bronze_dark)
	for barnacle: Vector2 in [Vector2(30, 14), Vector2(34, 22), Vector2(12, 37), Vector2(27, 31), Vector2(37, 37)]:
		canvas.ellipse(barnacle, Vector2(1.8, 1.5), Color("d8d0b8"))
	canvas.rect(8, 44, 32, 8, Color("0c1416"))  # the dark mouth
	canvas.ellipse(Vector2(24, 47), Vector2(5, 3), Color("ffe37a"))  # the eye
	canvas.ellipse(Vector2(24, 47), Vector2(1.5, 2.5), Color("1a1408"))
	for strand: int in 4:  # seaweed hanging off the rim
		canvas.rect(6 + strand * 11, 44, 2, 4 + strand % 3 * 2, Color("2f7a3a"))
	canvas.outline(OUTLINE)
	return PixelCanvas.two_frame_sheet(canvas.image, 1)


## Bell ropes hanging from the loft above, frayed at the ends.
static func bell_ropes() -> Image:
	var canvas := PixelCanvas.new(20, 64)
	for rope: Vector2i in [Vector2i(3, 58), Vector2i(9, 50), Vector2i(15, 62)]:
		for y: int in rope.y:
			var color := Color("b89a62") if (y / 3) % 2 == 0 else Color("8a7044")
			canvas.rect(rope.x, y, 2, 1, color)
		canvas.rect(rope.x - 1, rope.y, 4, 3, Color("d8c08a"))
	canvas.outline(OUTLINE)
	return canvas.image


## Rippling light through deep water, used as a light projector
## (white lets light through). Tiles in both directions.
static func caustics(seed_value: int) -> Image:
	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.noise_type = FastNoiseLite.TYPE_CELLULAR
	noise.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB
	noise.frequency = 0.09
	var values: Array[float] = []
	for y: int in 64:
		for x: int in 64:
			values.append(noise.get_noise_2d(x, y))
	var lowest: float = values.min()
	var highest: float = values.max()
	var image := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	for y: int in 64:
		for x: int in 64:
			# Near a cell's edge the value is lowest: that is where the light gathers.
			var edge := (values[y * 64 + x] - lowest) / maxf(highest - lowest, 0.001)
			var light := clampf(1.0 - edge * 2.5, 0.0, 1.0)
			light = 0.15 + 0.85 * light
			image.set_pixel(x, y, Color(light, light, light))
	return image
