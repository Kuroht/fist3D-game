# Placeholder props that show what a floor is used for in the tower:
# a market stall (town), a planter (garden), a lectern (school), a monster
# nest (den) and a weapon rack (forge).
class_name UseArt
extends RefCounted


## A market stall with a striped awning and goods on the counter.
static func stall() -> Image:
	var canvas := PixelCanvas.new(32, 32)
	# Posts.
	canvas.rect(2, 8, 2, 24, Color("5a3820"))
	canvas.rect(28, 8, 2, 24, Color("5a3820"))
	# Striped awning.
	for stripe: int in 8:
		var color := Color("c9433a") if stripe % 2 == 0 else Color("efe2c4")
		canvas.rect(stripe * 4, 2, 4, 7, color)
	canvas.rect(0, 9, 32, 1, Color("8a2a24"))
	# Counter and goods.
	canvas.rect(1, 20, 30, 12, Color("7a5232"))
	canvas.rect(1, 20, 30, 2, Color("9a6a42"))
	canvas.ellipse(Vector2(8, 18), Vector2(3, 2.5), Color("e0a030"))
	canvas.ellipse(Vector2(15, 18), Vector2(3, 2.5), Color("7ab04a"))
	canvas.rect(20, 15, 3, 5, Color("4a7ac0"))
	canvas.rect(25, 16, 3, 4, Color("c05a8a"))
	canvas.outline(Color("1e1410"))
	return canvas.image


## A wooden planter full of herbs.
static func planter() -> Image:
	var canvas := PixelCanvas.new(28, 18)
	for sprout: int in 6:
		var x := 3 + sprout * 4
		var height := 5 + (sprout * 3) % 4
		canvas.rect(x, 9 - height, 2, height + 1, Color("4f9a3a"))
		canvas.ellipse(Vector2(x + 1, 9 - height), Vector2(2.2, 1.6), Color("7ed05a"))
	canvas.rect(0, 9, 28, 9, Color("6a4428"))
	canvas.rect(0, 9, 28, 2, Color("8a5a36"))
	canvas.rect(0, 13, 28, 1, Color("4e3020"))
	canvas.outline(Color("1a120c"))
	return canvas.image


## A lectern with an open book, for the school.
static func lectern() -> Image:
	var canvas := PixelCanvas.new(20, 28)
	canvas.rect(8, 10, 4, 16, Color("6a4428"))
	canvas.rect(4, 25, 12, 3, Color("5a3820"))
	canvas.rect(2, 7, 16, 4, Color("7a5232"))
	canvas.rect(2, 3, 7, 5, Color("efe6d0"))
	canvas.rect(11, 3, 7, 5, Color("efe6d0"))
	canvas.rect(9, 3, 2, 5, Color("b0a080"))
	for line: int in 2:
		canvas.rect(3, 4 + line * 2, 5, 1, Color("8a7a60"))
		canvas.rect(12, 4 + line * 2, 5, 1, Color("8a7a60"))
	canvas.outline(Color("1a120c"))
	return canvas.image


## A nest of straw and bones where the den's monsters sleep.
static func nest() -> Image:
	var canvas := PixelCanvas.new(30, 14)
	canvas.ellipse(Vector2(15, 9), Vector2(14, 5), Color("8a7038"))
	canvas.ellipse(Vector2(15, 8), Vector2(10, 3), Color("5a4424"))
	# Bones on the rim.
	canvas.rect(3, 6, 7, 2, Color("e6dcc6"))
	canvas.rect(2, 5, 2, 2, Color("e6dcc6"))
	canvas.rect(20, 4, 2, 6, Color("e6dcc6"))
	canvas.rect(19, 3, 4, 2, Color("e6dcc6"))
	canvas.ellipse(Vector2(25, 9), Vector2(2.5, 2.5), Color("d8ccb4"))
	canvas.outline(Color("1e160c"))
	return canvas.image


## A rack of freshly forged weapons, for a floor used as a forge.
static func weapon_rack() -> Image:
	var canvas := PixelCanvas.new(28, 28)
	canvas.rect(1, 6, 26, 2, Color("6a4428"))
	canvas.rect(1, 18, 26, 2, Color("6a4428"))
	canvas.rect(2, 6, 2, 22, Color("5a3820"))
	canvas.rect(24, 6, 2, 22, Color("5a3820"))
	# A sword, a spear and an axe leaning in the rack.
	canvas.rect(8, 2, 2, 20, Color("c8ccd4"))
	canvas.rect(6, 20, 6, 2, Color("8a6a2a"))
	canvas.rect(8, 22, 2, 5, Color("5a3820"))
	canvas.rect(14, 4, 2, 23, Color("7a5232"))
	canvas.rect(13, 1, 4, 4, Color("c8ccd4"))
	canvas.rect(20, 8, 2, 19, Color("7a5232"))
	canvas.rect(17, 6, 5, 6, Color("a8acb4"))
	canvas.outline(Color("15161a"))
	return canvas.image
