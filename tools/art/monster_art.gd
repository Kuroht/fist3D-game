# Placeholder monsters for floors 2-5, drawn from simple shapes.
# Each returns a 2-frame idle sheet (see PixelCanvas.two_frame_sheet).
class_name MonsterArt
extends RefCounted

const OUTLINE := Color("1a1420")


## Capling: a walking purple mushroom with pale spots.
static func capling() -> Image:
	var canvas := PixelCanvas.new(20, 20)
	canvas.rect(6, 9, 8, 8, Color("e8dcc6"))  # stem body
	canvas.rect(6, 15, 8, 2, Color("b8a890"))
	canvas.ellipse(Vector2(10, 10), Vector2(9.5, 8), Color("7a3f8c"), 0, 9)  # cap
	canvas.ellipse(Vector2(10, 10), Vector2(9.5, 8), Color("5a2a6a"), 8, 9)
	for spot: Vector2i in [Vector2i(5, 5), Vector2i(12, 3), Vector2i(15, 7), Vector2i(8, 7)]:
		canvas.rect(spot.x, spot.y, 2, 2, Color("e8d8f0"))
	canvas.rect(7, 11, 2, 2, OUTLINE)  # eyes
	canvas.rect(11, 11, 2, 2, OUTLINE)
	canvas.rect(6, 17, 3, 2, Color("6b5a48"))  # feet
	canvas.rect(11, 17, 3, 2, Color("6b5a48"))
	canvas.outline(OUTLINE)
	return PixelCanvas.two_frame_sheet(canvas.image, 1)


## Pagewing: an open book that flies on moth wings.
static func pagewing() -> Image:
	var canvas := PixelCanvas.new(24, 18)
	canvas.ellipse(Vector2(5, 7), Vector2(5, 6), Color("8fa7c4"))  # wings
	canvas.ellipse(Vector2(19, 7), Vector2(5, 6), Color("8fa7c4"))
	canvas.ellipse(Vector2(5, 7), Vector2(2.5, 3), Color("c4d6ea"))
	canvas.ellipse(Vector2(19, 7), Vector2(2.5, 3), Color("c4d6ea"))
	canvas.rect(6, 8, 6, 7, Color("f0e6cc"))  # pages
	canvas.rect(12, 8, 6, 7, Color("e6dabc"))
	canvas.rect(11, 8, 2, 8, Color("6b3a2a"))  # spine
	for line: int in [10, 12]:
		canvas.rect(7, line, 4, 1, Color("8a7a60"))
		canvas.rect(13, line, 4, 1, Color("8a7a60"))
	canvas.rect(9, 5, 2, 2, Color("ffd76a"))  # glowing eyes above the pages
	canvas.rect(13, 5, 2, 2, Color("ffd76a"))
	canvas.outline(OUTLINE)
	return PixelCanvas.two_frame_sheet(canvas.image, -1)


## Cinder imp: a round ember with horns, a flame on top and hot eyes.
static func imp() -> Image:
	var canvas := PixelCanvas.new(18, 22)
	canvas.ellipse(Vector2(9, 5), Vector2(3, 4), Color("ffb347"))  # flame tuft
	canvas.ellipse(Vector2(9, 6), Vector2(1.5, 2.5), Color("fff0a0"))
	canvas.ellipse(Vector2(9, 13), Vector2(7, 6.5), Color("a8321e"))  # body
	canvas.ellipse(Vector2(9, 15), Vector2(5, 3.5), Color("d9572a"))  # belly glow
	canvas.rect(2, 6, 2, 3, Color("3a2a2a"))  # horns
	canvas.rect(14, 6, 2, 3, Color("3a2a2a"))
	canvas.rect(5, 11, 2, 2, Color("fff0a0"))  # eyes
	canvas.rect(11, 11, 2, 2, Color("fff0a0"))
	canvas.rect(5, 19, 3, 3, Color("4a1a14"))  # feet
	canvas.rect(10, 19, 3, 3, Color("4a1a14"))
	canvas.outline(OUTLINE)
	return PixelCanvas.two_frame_sheet(canvas.image, 1)


## Hollow Warden: a tall, empty suit of armour with cold eye slits, holding
## a great key. The boss, so it stands taller than everyone else.
static func warden() -> Image:
	var canvas := PixelCanvas.new(36, 48)
	var steel := Color("6f7b8a")
	var steel_dark := Color("434b58")
	var steel_light := Color("a9b4c2")
	canvas.rect(12, 2, 12, 11, steel)  # helmet
	canvas.rect(12, 2, 12, 2, steel_light)
	canvas.rect(13, 7, 10, 3, Color("0c0e14"))  # visor
	canvas.rect(14, 8, 3, 1, Color("8fe8ff"))  # eyes
	canvas.rect(19, 8, 3, 1, Color("8fe8ff"))
	canvas.ellipse(Vector2(9, 16), Vector2(5, 4), steel_light)  # shoulders
	canvas.ellipse(Vector2(27, 16), Vector2(5, 4), steel_light)
	canvas.rect(10, 14, 16, 14, steel)  # chest
	canvas.rect(17, 14, 2, 14, steel_dark)
	canvas.rect(10, 26, 16, 2, Color("8a6a2a"))  # belt
	canvas.rect(10, 28, 16, 8, steel_dark)  # skirt
	canvas.rect(11, 36, 5, 10, steel)  # legs
	canvas.rect(20, 36, 5, 10, steel)
	canvas.rect(10, 45, 7, 3, steel_dark)
	canvas.rect(19, 45, 7, 3, steel_dark)
	canvas.rect(5, 18, 4, 12, steel)  # arms
	canvas.rect(27, 18, 4, 12, steel)
	canvas.rect(29, 4, 3, 32, Color("b8923a"))  # the great key
	canvas.ellipse(Vector2(30.5, 5), Vector2(4, 4), Color("b8923a"))
	canvas.ellipse(Vector2(30.5, 5), Vector2(1.5, 1.5), Color(0, 0, 0, 0))
	canvas.rect(32, 30, 3, 2, Color("b8923a"))
	canvas.rect(32, 33, 3, 2, Color("b8923a"))
	canvas.outline(OUTLINE)
	return PixelCanvas.two_frame_sheet(canvas.image, 1)


## The floor's chest: closed, then open with a gleam inside.
static func chest() -> Image:
	var frames: Array[Image] = []
	for open: bool in [false, true]:
		var canvas := PixelCanvas.new(16, 14)
		canvas.rect(1, 6, 14, 8, Color("8a5a32"))  # box
		canvas.rect(1, 9, 14, 1, Color("5a381e"))
		if open:
			canvas.rect(2, 2, 12, 4, Color("2a1a10"))  # inside
			canvas.rect(5, 4, 6, 2, Color("ffd76a"))  # gleam
			canvas.rect(1, 0, 14, 2, Color("a06a3a"))  # lid up
		else:
			canvas.ellipse(Vector2(8, 6), Vector2(7, 4), Color("a06a3a"), 2, 6)  # lid
		canvas.rect(7, 7, 2, 3, Color("d8c070"))  # lock
		canvas.outline(OUTLINE)
		frames.append(canvas.image)
	var sheet := Image.create_empty(32, 14, false, Image.FORMAT_RGBA8)
	sheet.blit_rect(frames[0], Rect2i(0, 0, 16, 14), Vector2i.ZERO)
	sheet.blit_rect(frames[1], Rect2i(0, 0, 16, 14), Vector2i(16, 0))
	return sheet
