# What makes each hero's silhouette their own, drawn over the shared hero
# shape (16x24 per frame): Tobin's lantern, Maren's plume and shield, Sefa's
# ice staff. One overlay per facing (front, back, side), rows from the top of
# the frame; "." is see-through. The colours are the letters in PALETTE.
class_name HeroGear
extends RefCounted

const PALETTE: Dictionary[String, Color] = {
	"o": Color("211a1f"),  # outline
	"y": Color("ffbe55"),  # lantern glass
	"w": Color("fff2c4"),  # lantern flame
	"n": Color("6a4a30"),  # wood, iron
	"r": Color("d8403a"),  # plume
	"g": Color("d8a83c"),  # shield gold
	"G": Color("8a5e22"),  # shield rim
	"i": Color("bff2ff"),  # ice
	"I": Color("6ac8e8"),  # ice shade
}

## Tobin carries the lantern low at his side.
const TOBIN: Dictionary = {
	"front": [
		"", "", "", "", "", "", "", "", "", "",
		".n..............",
		"oyo.............",
		"owo.............",
		"oyo.............",
		".o..............",
	],
	"back": [
		"", "", "", "", "", "", "", "", "", "",
		"..............n.",
		".............oyo",
		".............owo",
		".............oyo",
		"..............o.",
	],
	"side": [
		"", "", "", "", "", "", "", "", "", "",
		"..........n.....",
		".........oyo....",
		".........owo....",
		".........oyo....",
		"..........o.....",
	],
}

## Maren: a red plume on her helmet and a gold shield on her arm.
const MAREN: Dictionary = {
	"front": [
		".......rr.......",
		"", "", "", "", "", "", "", "", "",
		"............ooo.",
		"...........ogggo",
		"...........ogGgo",
		"...........ogggo",
		"............ogo.",
		".............o..",
	],
	"back": [
		".......rr.......",
		"", "", "", "", "", "", "", "", "",
		".ooo............",
		"oGGGo...........",
		"oGnGo...........",
		"oGGGo...........",
		".oGo............",
		"..o.............",
	],
	"side": [
		"......rrr.......",
		"", "", "", "", "", "", "", "", "",
		".........ooo....",
		"........ogggo...",
		"........ogGgo...",
		"........ogggo...",
		".........ogo....",
		"..........o.....",
	],
}

## Sefa holds a staff taller than she is, an ice crystal at its tip.
const SEFA: Dictionary = {
	"front": [
		".............o..",
		"............oio.",
		"............oIo.",
		".............n..",
		".............n..",
		".............n..",
		".............n..",
		".............n..",
		".............n..",
		".............n..",
		".............n..",
		".............n..",
		".............n..",
		".............n..",
		".............n..",
		".............n..",
		".............n..",
		".............n..",
		".............n..",
		".............n..",
		".............n..",
		".............n..",
	],
	"back": [
		"..o.............",
		".oio............",
		".oIo............",
		"..n.............",
		"..n.............",
		"..n.............",
		"..n.............",
		"..n.............",
		"..n.............",
		"..n.............",
		"..n.............",
		"..n.............",
		"..n.............",
		"..n.............",
		"..n.............",
		"..n.............",
		"..n.............",
		"..n.............",
		"..n.............",
		"..n.............",
		"..n.............",
		"..n.............",
	],
	"side": [
		"...........o....",
		"..........oio...",
		"..........oIo...",
		"...........n....",
		"...........n....",
		"...........n....",
		"...........n....",
		"...........n....",
		"...........n....",
		"...........n....",
		"...........n....",
		"...........n....",
		"...........n....",
		"...........n....",
		"...........n....",
		"...........n....",
		"...........n....",
		"...........n....",
		"...........n....",
		"...........n....",
		"...........n....",
		"...........n....",
	],
}


## Draws a gear overlay onto one 16x24 frame (an empty row "" draws nothing).
static func draw(image: Image, rows: Array, left: int, top: int) -> void:
	for y: int in rows.size():
		var row: String = rows[y]
		for x: int in row.length():
			var letter := row[x]
			if letter != "." and top + y < image.get_height():
				image.set_pixel(left + x, top + y, PALETTE[letter])
