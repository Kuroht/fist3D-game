# Placeholder art for the title screen and the game's icon: Lanternspire at
# night on its hill, windows lit, the great lamp on top dark ("The lamp on
# top of the tower has gone out."). The backdrop is 320x180, drawn at 4x on
# a 1280x720 screen, so it stays crisp pixel art.
class_name TitleArt
extends RefCounted

const WIDTH := 320
const HEIGHT := 180
const SKY_TOP := Color("080a16")
const SKY_LOW := Color("2b2246")
const FAR_HILLS := Color("1a1830")
const NEAR_HILLS := Color("120f20")
const STONE := Color("3a3550")
const STONE_DARK := Color("27233a")
const STONE_LIGHT := Color("4e4868")
const WINDOW := Color("ffc860")
const WINDOW_GLOW := Color("6a4a3a")
## The tower's middle and the top of its lamp housing.
const TOWER_X := 228
const TOWER_TOP := 34


static func backdrop() -> Image:
	var canvas := PixelCanvas.new(WIDTH, HEIGHT)
	var random := RandomNumberGenerator.new()
	random.seed = 21
	_sky(canvas)
	_stars(canvas, random)
	_moon(canvas, 58, 30)
	_hills(canvas, random, 112, 14, FAR_HILLS, 0.05)
	_tower(canvas, TOWER_X, TOWER_TOP, 152)
	_hills(canvas, random, 150, 8, NEAR_HILLS, 0.09)
	_path(canvas)
	return canvas.image


## A 32x32 tower with its lamp lit, scaled up 8x for the window and taskbar.
static func icon() -> Image:
	var canvas := PixelCanvas.new(32, 32)
	canvas.ellipse(Vector2(16, 16), Vector2(15.5, 15.5), Color("1a1830"))
	canvas.ellipse(Vector2(16, 6), Vector2(7, 5), Color("6a4a2a"))  # lamp glow
	canvas.rect(11, 11, 10, 18, STONE)  # body
	canvas.rect(11, 11, 2, 18, STONE_LIGHT)
	canvas.rect(18, 11, 3, 18, STONE_DARK)
	for left: int in [10, 14, 18]:
		canvas.rect(left, 9, 3, 2, STONE)  # battlements
	canvas.rect(14, 15, 3, 3, WINDOW)
	canvas.rect(14, 22, 3, 4, WINDOW)
	canvas.rect(14, 3, 4, 5, Color("ffe08a"))  # the lamp, lit
	canvas.rect(15, 4, 2, 3, Color("fff6d0"))
	canvas.rect(13, 2, 6, 1, Color("8a6a40"))  # lamp cap
	canvas.rect(13, 8, 6, 1, Color("8a6a40"))
	canvas.outline(Color("0a0812"))
	var big := canvas.image.duplicate() as Image
	big.resize(256, 256, Image.INTERPOLATE_NEAREST)
	return big


# Night sky from dark blue to violet, with dithered steps so it stays pixel art.
static func _sky(canvas: PixelCanvas) -> void:
	const BANDS := 8
	const DITHER: Array[float] = [0.125, 0.625, 0.875, 0.375]
	for y: int in HEIGHT:
		var depth := float(y) / 130.0
		for x: int in WIDTH:
			# A 2x2 ordered dither picks the band above or below.
			var threshold: float = DITHER[(x % 2) + (y % 2) * 2]
			var band := floorf(depth * BANDS + threshold) / BANDS
			canvas.dot(x, y, SKY_TOP.lerp(SKY_LOW, clampf(band, 0.0, 1.0)))


static func _stars(canvas: PixelCanvas, random: RandomNumberGenerator) -> void:
	for star: int in 90:
		var x := random.randi_range(0, WIDTH - 1)
		var y := random.randi_range(0, 100)
		var brightness := random.randf_range(0.35, 1.0)
		canvas.dot(x, y, Color(0.8, 0.82, 1.0).darkened(1.0 - brightness))
		if brightness > 0.93:  # a few bright ones get a little cross
			for offset: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				canvas.dot(x + offset.x, y + offset.y, Color(0.5, 0.52, 0.7))


static func _moon(canvas: PixelCanvas, x: int, y: int) -> void:
	canvas.ellipse(Vector2(x, y), Vector2(9, 9), Color("d8d4c0"))
	canvas.ellipse(Vector2(x + 4, y - 2), Vector2(8, 8), SKY_TOP.lerp(SKY_LOW, 0.2))  # crescent


# A rolling line of hills: a sum of two sine waves plus a little noise.
static func _hills(canvas: PixelCanvas, random: RandomNumberGenerator, base: int, height: int, color: Color, frequency: float) -> void:
	var phase := random.randf() * TAU
	for x: int in WIDTH:
		var top := base - int(height * (0.6 * sin(x * frequency + phase) + 0.4 * sin(x * frequency * 2.3 + phase * 2.0)))
		canvas.rect(x, top, 1, HEIGHT - top, color)


static func _tower(canvas: PixelCanvas, middle: int, top: int, ground: int) -> void:
	var half := 14
	var body_top := top + 18
	# Body, lit from the moon on the left.
	canvas.rect(middle - half, body_top, half * 2, ground - body_top, STONE)
	canvas.rect(middle - half, body_top, 4, ground - body_top, STONE_LIGHT)
	canvas.rect(middle + half - 7, body_top, 7, ground - body_top, STONE_DARK)
	# Courses of stone every 6 pixels, offset like bricks.
	for row: int in range(body_top + 6, ground, 6):
		canvas.rect(middle - half, row, half * 2, 1, STONE_DARK)
	# Ring ledges between floors, wider than the body.
	for ledge: int in [body_top, body_top + 34, body_top + 68]:
		canvas.rect(middle - half - 2, ledge, half * 2 + 4, 3, STONE_LIGHT)
		canvas.rect(middle - half - 2, ledge + 3, half * 2 + 4, 1, STONE_DARK)
	# Battlements.
	for left: int in range(middle - half - 2, middle + half + 2, 6):
		canvas.rect(left, body_top - 4, 4, 4, STONE)
	# Lit windows, a soft glow around each.
	for window: Vector2i in [Vector2i(-6, 12), Vector2i(4, 20), Vector2i(-3, 46), Vector2i(5, 58), Vector2i(-6, 80)]:
		canvas.rect(middle + window.x - 1, body_top + window.y - 1, 5, 7, WINDOW_GLOW)
		canvas.rect(middle + window.x, body_top + window.y, 3, 5, WINDOW)
		canvas.rect(middle + window.x, body_top + window.y, 3, 1, WINDOW.darkened(0.3))
	# The door, warm and open.
	canvas.ellipse(Vector2(middle, ground - 10), Vector2(5, 5), Color("ffb050"), -INF, ground - 10)
	canvas.rect(middle - 5, ground - 10, 10, 10, Color("ffb050"))
	canvas.rect(middle - 3, ground - 8, 6, 8, Color("ffd890"))
	_lamp(canvas, middle, top)


# The great lamp: an iron cage with dark glass, one cold glint.
static func _lamp(canvas: PixelCanvas, middle: int, top: int) -> void:
	canvas.rect(middle - 8, top + 14, 16, 4, STONE_DARK)  # plinth
	canvas.rect(middle - 6, top + 4, 12, 10, Color("1c2230"))  # dark glass
	for bar: int in [middle - 6, middle - 1, middle + 5]:
		canvas.rect(bar, top + 4, 1, 10, Color("4a4038"))  # cage bars
	canvas.rect(middle - 7, top + 3, 14, 1, Color("5a4e40"))
	canvas.rect(middle - 5, top + 1, 10, 2, Color("4a4038"))  # cap
	canvas.rect(middle - 1, top - 2, 2, 3, Color("4a4038"))  # finial
	canvas.dot(middle - 4, top + 6, Color("8090b0"))  # moonlight on the glass
	canvas.dot(middle - 4, top + 7, Color("5a6680"))


# A pale path winding down from the door.
static func _path(canvas: PixelCanvas) -> void:
	for y: int in range(152, HEIGHT):
		var progress := float(y - 152) / float(HEIGHT - 152)
		var middle := int(lerpf(TOWER_X, TOWER_X - 40, progress) + sin(progress * 5.0) * 6.0)
		var width := int(lerpf(5, 22, progress))
		canvas.rect(middle - width / 2, y, width, 1, Color("2e2840"))
