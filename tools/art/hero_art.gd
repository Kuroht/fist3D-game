# The heroes and adventurers, drawn bigger than the first placeholders
# (24x36 per frame, 1.5 x 2.25 world units) with three-tone shading, faces
# and gear, to sit next to the monsters' level of detail.
# A look is a Dictionary of colours plus "head" (hair, helmet or hood), "robe"
# and "gear" (lantern, knight, staff or none). Sheets keep the layout
# CharacterSprite3D expects: 4 frames across (stand, step, stand, step) and
# 3 rows (facing the camera, facing away, facing right).
class_name HeroArt
extends RefCounted

const FRAME := Vector2i(24, 36)
const OUTLINE := Color("1d1422")
const EYES := Color("2a1e2e")
const LIGHT_FROM_LEFT := 0.18
const SHADE := 0.24

enum Facing { FRONT, BACK, SIDE }

## Tobin, the lantern-bearer: auburn hair, amber coat, red scarf.
const TOBIN: Dictionary = {
	"head": "hair", "hair": Color("a34e2a"), "skin": Color("f2c29c"),
	"coat": Color("b8642c"), "belt": Color("5a3a24"), "scarf": Color("d8403a"),
	"pants": Color("4a3f52"), "boots": Color("4a2c1c"), "robe": false, "gear": "lantern",
}
## Maren, the knight: helmet and plume, steel armour, red tabard, shield.
const MAREN: Dictionary = {
	"head": "helmet", "hair": Color("9aa3ae"), "skin": Color("dca27c"),
	"coat": Color("7d8794"), "belt": Color("3a2a1c"), "scarf": Color("a3302c"),
	"pants": Color("4a4d58"), "boots": Color("33282a"), "robe": false, "gear": "knight",
}
## Sefa, the frost healer: a pale hood and cloak over a long blue robe.
const SEFA: Dictionary = {
	"head": "hood", "hair": Color("dfe8f2"), "skin": Color("ecbc98"),
	"coat": Color("2e4f8c"), "belt": Color("8ab0d8"), "scarf": Color("dfe8f2"),
	"pants": Color("2e4f8c"), "boots": Color("2a2430"), "robe": true, "gear": "staff",
}
## Visitors to the tower: plain travellers in three outfits.
const ADVENTURERS: Array[Dictionary] = [
	{"head": "hair", "hair": Color("2a2026"), "skin": Color("c98e64"), "coat": Color("4f7a4a"), "belt": Color("4a3020"),
		"scarf": Color("e0c060"), "pants": Color("5a4a3a"), "boots": Color("3a2a20"), "robe": false, "gear": ""},
	{"head": "hair", "hair": Color("e8d080"), "skin": Color("f4cfae"), "coat": Color("6a4a8c"), "belt": Color("3a2a40"),
		"scarf": Color("d8d0e8"), "pants": Color("3a3448"), "boots": Color("2a2030"), "robe": false, "gear": ""},
	{"head": "hair", "hair": Color("5a3420"), "skin": Color("a8704a"), "coat": Color("a83a3a"), "belt": Color("4a3020"),
		"scarf": Color("3a7a8a"), "pants": Color("4a4040"), "boots": Color("2e2420"), "robe": false, "gear": ""},
]


static func sheet(look: Dictionary) -> Image:
	var image := Image.create_empty(FRAME.x * 4, FRAME.y * 3, false, Image.FORMAT_RGBA8)
	for row: int in 3:
		for column: int in 4:
			# Stand, step on the left foot, stand, step on the right foot.
			var step := 0 if column % 2 == 0 else (1 if column == 1 else -1)
			var frame := draw_frame(look, row, step)
			image.blit_rect(frame, Rect2i(Vector2i.ZERO, FRAME), Vector2i(column * FRAME.x, row * FRAME.y))
	return image


static func draw_frame(look: Dictionary, facing: int, step: int) -> Image:
	var canvas := PixelCanvas.new(FRAME.x, FRAME.y)
	# Step frames sink one pixel, which sells the walk.
	var bob := 1 if step != 0 else 0
	if facing == Facing.BACK:
		_gear(canvas, look, facing, bob, true)
	_legs(canvas, look, facing, step)
	_body(canvas, look, facing, step, bob)
	_head(canvas, look, facing, bob)
	_gear(canvas, look, facing, bob, false)
	canvas.outline(OUTLINE)
	return canvas.image


# A block lit from the left: a light first column, two shaded last columns
# and a shaded bottom row.
static func _shaded(canvas: PixelCanvas, x: int, y: int, width: int, height: int, color: Color) -> void:
	canvas.rect(x, y, width, height, color)
	canvas.rect(x, y, 1, height, color.lightened(LIGHT_FROM_LEFT))
	canvas.rect(x + width - 2, y, 2, height, color.darkened(SHADE))
	canvas.rect(x, y + height - 1, width, 1, color.darkened(SHADE * 0.6))


static func _legs(canvas: PixelCanvas, look: Dictionary, facing: int, step: int) -> void:
	var pants: Color = look["pants"]
	var boots: Color = look["boots"]
	if look["robe"]:
		# Only the boot tips show under a robe; the stepping one rises.
		var left_lift := 1 if step == 1 else 0
		var right_lift := 1 if step == -1 else 0
		canvas.rect(8, 33 - left_lift, 3, 2, boots)
		canvas.rect(13, 33 - right_lift, 3, 2, boots)
		return
	if facing == Facing.SIDE:
		if step == 0:
			_shaded(canvas, 10, 26, 4, 6, pants)
			canvas.rect(10, 31, 5, 4, boots)
		else:
			_shaded(canvas, 8, 26, 3, 5, pants.darkened(0.2))  # back leg
			canvas.rect(7, 31, 4, 4, boots.darkened(0.2))
			_shaded(canvas, 13, 26, 3, 5, pants)  # front leg
			canvas.rect(13, 31, 5, 4, boots)
		return
	# Facing the camera or away: the stepping leg lifts two pixels.
	var left_lift := 2 if step == 1 else 0
	var right_lift := 2 if step == -1 else 0
	_shaded(canvas, 8, 26, 3, 6 - left_lift, pants)
	canvas.rect(7, 31 - left_lift, 4, 4, boots)
	_shaded(canvas, 13, 26, 3, 6 - right_lift, pants)
	canvas.rect(13, 31 - right_lift, 4, 4, boots)


static func _body(canvas: PixelCanvas, look: Dictionary, facing: int, step: int, bob: int) -> void:
	var coat: Color = look["coat"]
	var skin: Color = look["skin"]
	var scarf: Color = look["scarf"]
	var top := 17 + bob
	var side := facing == Facing.SIDE
	var left := 8 if side else 7
	var width := 8 if side else 10
	if look["robe"]:
		# A long robe that flares out towards the hem.
		for y: int in range(top, 34):
			var flare := maxi(0, (y - top - 5) / 3)
			_shaded(canvas, left - flare, y, width + flare * 2, 1, coat)
	else:
		_shaded(canvas, left, top, width, 10, coat)
	canvas.rect(left, top + 6, width, 1, look["belt"])
	# Scarf or collar, its tail flying back when seen from the side.
	if side:
		canvas.rect(left + 1, top, width - 2, 2, scarf)
		canvas.rect(left - 1, top + 1, 2, 4, scarf.darkened(0.15))
	else:
		canvas.rect(left + 1, top, width - 2, 2, scarf)
		if facing == Facing.FRONT:
			canvas.rect(left + 7, top + 2, 2, 3, scarf.darkened(0.15))
	# Arms and hands.
	var sleeve := coat.darkened(0.1)
	if side:
		var swing := 1 if step != 0 else 0
		_shaded(canvas, 11 + swing, top + 1, 3, 7, sleeve)
		canvas.rect(11 + swing, top + 8, 3, 2, skin)
	else:
		_shaded(canvas, 5, top + 1, 2, 7, sleeve)
		_shaded(canvas, 17, top + 1, 2, 7, sleeve)
		canvas.rect(5, top + 8, 2, 2, skin)
		canvas.rect(17, top + 8, 2, 2, skin)


static func _head(canvas: PixelCanvas, look: Dictionary, facing: int, bob: int) -> void:
	var skin: Color = look["skin"]
	var hair: Color = look["hair"]
	var middle_y := 10.5 + bob
	match String(look["head"]):
		"hood":
			# The hood frames the face; seen from behind it is all hood.
			var hood_x := 11.0 if facing == Facing.SIDE else 12.0
			canvas.ellipse(Vector2(hood_x, middle_y), Vector2(7, 7.5), hair)
			canvas.ellipse(Vector2(hood_x - 2, middle_y - 3), Vector2(3, 2), hair.lightened(0.25))
			canvas.rect(int(hood_x) - 2, 1 + bob, 3, 2, hair)  # the hood's point
			if facing == Facing.FRONT:
				canvas.ellipse(Vector2(12, middle_y + 1.5), Vector2(4, 4.2), skin)
				canvas.rect(8, int(middle_y) - 2, 8, 1, hair.darkened(0.1))  # fringe of the hood
			elif facing == Facing.SIDE:
				canvas.ellipse(Vector2(14.5, middle_y + 1.5), Vector2(3, 4), skin)
		"helmet":
			canvas.ellipse(Vector2(12, middle_y + 0.5), Vector2(5, 5.5), skin)
			canvas.ellipse(Vector2(12, middle_y - 1.5), Vector2(6.2, 5), hair, -INF, middle_y - 1)
			canvas.rect(6, int(middle_y) - 2, 12, 2, hair.darkened(0.2))  # brow band
			canvas.rect(8, 6 + bob, 3, 1, hair.lightened(0.35))  # shine
			if facing == Facing.BACK:
				canvas.ellipse(Vector2(12, middle_y), Vector2(6, 6), hair)
			elif facing == Facing.FRONT:
				canvas.rect(6, int(middle_y), 2, 5, hair)  # cheek guards
				canvas.rect(16, int(middle_y), 2, 5, hair.darkened(0.2))
			else:
				canvas.rect(7, int(middle_y), 4, 5, hair.darkened(0.1))
		_:
			canvas.ellipse(Vector2(12, middle_y + 0.5), Vector2(5, 5.5), skin)
			canvas.ellipse(Vector2(12, middle_y - 2), Vector2(6, 4.5), hair, -INF, middle_y - 1)
			canvas.rect(9, 5 + bob, 3, 1, hair.lightened(0.3))  # shine
			if facing == Facing.BACK:
				canvas.ellipse(Vector2(12, middle_y + 0.5), Vector2(6, 6), hair)
			elif facing == Facing.FRONT:
				# Fringe with three points, and locks over the ears.
				canvas.rect(7, int(middle_y) - 2, 10, 1, hair)
				for spike_x: int in [8, 11, 14]:
					canvas.dot(spike_x, int(middle_y) - 1, hair)
				canvas.rect(6, int(middle_y) - 2, 2, 5, hair)
				canvas.rect(16, int(middle_y) - 2, 2, 5, hair.darkened(0.15))
			else:
				canvas.rect(6, int(middle_y) - 2, 6, 6, hair)  # the back of the head
				canvas.dot(16, int(middle_y) - 1, hair)
	_face(canvas, look, facing, bob)


static func _face(canvas: PixelCanvas, look: Dictionary, facing: int, bob: int) -> void:
	var skin: Color = look["skin"]
	var eye_y := 11 + bob
	if String(look["head"]) == "hood":
		eye_y += 1
	if facing == Facing.FRONT:
		canvas.rect(9, eye_y, 1, 2, EYES)
		canvas.rect(14, eye_y, 1, 2, EYES)
		canvas.dot(8, eye_y + 2, skin.lerp(Color("e07a6a"), 0.35))  # cheeks
		canvas.dot(15, eye_y + 2, skin.lerp(Color("e07a6a"), 0.35))
		canvas.dot(12, eye_y + 3, skin.darkened(0.3))  # mouth
	elif facing == Facing.SIDE:
		canvas.rect(15, eye_y, 1, 2, EYES)
		canvas.dot(17, eye_y + 1, skin)  # nose
		canvas.dot(15, eye_y + 3, skin.darkened(0.3))


# What sets each hero apart. Called twice: `behind` draws what the body
# covers when seen from the back.
static func _gear(canvas: PixelCanvas, look: Dictionary, facing: int, bob: int, behind: bool) -> void:
	var top := 17 + bob
	match String(look["gear"]):
		"lantern":
			if behind:
				return
			var lantern_x := 4 if facing == Facing.FRONT else (17 if facing == Facing.BACK else 12)
			canvas.dot(lantern_x + 1, top + 10, Color("5a3a24"))  # handle
			canvas.rect(lantern_x, top + 11, 3, 4, Color("5a3a24"))
			canvas.rect(lantern_x, top + 12, 3, 2, Color("ffbe55"))
			canvas.dot(lantern_x + 1, top + 12, Color("fff2c4"))
			if facing == Facing.FRONT:
				# A satchel strap across the chest.
				for offset: int in 6:
					canvas.dot(8 + offset, top + offset, Color("5a3a24"))
		"knight":
			var steel: Color = look["hair"]
			var plume := Color("d8403a")
			if facing == Facing.BACK:
				if behind:
					return
				_shaded(canvas, 9, top + 1, 6, 7, Color("d8a83c"))  # shield on the back
				canvas.rect(11, top + 3, 2, 2, plume)
				canvas.rect(11, 2 + bob, 2, 3, plume)
				return
			if behind:
				return
			canvas.rect(11, 2 + bob, 3, 2, plume)  # plume, sweeping back
			canvas.rect(9 if facing == Facing.SIDE else 12, 3 + bob, 3, 2, plume.darkened(0.15))
			if facing == Facing.FRONT:
				canvas.ellipse(Vector2(6.5, top + 1.5), Vector2(2.5, 2), steel)  # pauldrons
				canvas.ellipse(Vector2(17.5, top + 1.5), Vector2(2.5, 2), steel.darkened(0.15))
				canvas.rect(10, top + 2, 4, 8, look["scarf"])  # tabard
				canvas.rect(10, top + 2, 1, 8, Color("d8a83c"))
				canvas.rect(13, top + 2, 1, 8, Color("d8a83c"))
				_shaded(canvas, 17, top + 2, 5, 7, Color("d8a83c"))  # shield
				canvas.rect(19, top + 4, 1, 3, plume)
				canvas.rect(6, top + 5, 1, 5, Color("c8d0d8"))  # sword hilt at her hip
			else:
				_shaded(canvas, 14, top + 2, 5, 7, Color("d8a83c"))
				canvas.rect(16, top + 4, 1, 3, plume)
		"staff":
			if behind:
				return
			var staff_x := 19 if facing == Facing.FRONT else (4 if facing == Facing.BACK else 16)
			canvas.rect(staff_x, 5 + bob, 1, 30 - bob, Color("7a5434"))
			canvas.rect(staff_x - 1, 2 + bob, 3, 3, Color("bff2ff"))  # ice crystal
			canvas.dot(staff_x, 1 + bob, Color("bff2ff"))
			canvas.dot(staff_x + 1, 3 + bob, Color("6ac8e8"))
			canvas.dot(staff_x, 5 + bob, Color("6ac8e8"))
