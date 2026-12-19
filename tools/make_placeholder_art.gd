# Draws the placeholder pixel art into game/art/. Run with: npm run art
# Every texture uses 16 pixels per world unit, so swapping in real art means
# replacing a PNG with one of the same size. Existing files are kept unless
# you pass --force (so your own art is never overwritten by accident).
extends SceneTree

const ART_DIR := "res://game/art"

## Tobin's palette (amber coat, red scarf). Each letter in the drawings below is one of these colours.
const HERO_PALETTE: Dictionary[String, Color] = {
	"o": Color("211a1f"),  # outline
	"h": Color("8c4526"),  # hair
	"s": Color("f4c7a0"),  # skin
	"e": Color("262033"),  # eyes
	"r": Color("c9433a"),  # scarf
	"c": Color("a85a2a"),  # coat (warm, unlike Sefa's blue)
	"d": Color("74391a"),  # coat shade
	"b": Color("5a3820"),  # belt
	"p": Color("4c4550"),  # trousers
	"k": Color("3f291a"),  # boots
}

## Maren: the same shape as Tobin with a steel helmet, grey mail and a red tabard.
const MAREN_PALETTE: Dictionary[String, Color] = {
	"o": Color("1c1a1f"),
	"h": Color("8d939c"),  # helmet
	"s": Color("d9a27c"),
	"e": Color("1c1a24"),
	"r": Color("9c2f2a"),  # tabard
	"c": Color("6b6f78"),  # mail
	"d": Color("4a4d55"),
	"b": Color("3a2a1c"),
	"p": Color("3d3a44"),
	"k": Color("2e2218"),
}

## Sefa, the frost healer: a pale hood, a deep blue coat and a white scarf.
const SEFA_PALETTE: Dictionary[String, Color] = {
	"o": Color("1a1c24"),
	"h": Color("c9d8e6"),  # hood
	"s": Color("e8b896"),
	"e": Color("1c2030"),
	"r": Color("f0f4f8"),  # scarf
	"c": Color("2e4f8c"),  # coat
	"d": Color("1f3766"),
	"b": Color("6a8ab0"),
	"p": Color("3a3f55"),
	"k": Color("2a2430"),
}

## Adventurers who visit the tower: the hero shape in three outfits.
const ADVENTURER_PALETTES: Array[Dictionary] = [
	{
		"o": Color("1c1a1a"), "h": Color("4a3020"), "s": Color("e0b088"), "e": Color("1c1a24"),
		"r": Color("d8b040"), "c": Color("3f7a3a"), "d": Color("2c5628"), "b": Color("5a3820"),
		"p": Color("5a4a38"), "k": Color("3a2818"),
	},
	{
		"o": Color("1c1a22"), "h": Color("e8d070"), "s": Color("f0c8a8"), "e": Color("1c1a24"),
		"r": Color("e0e0f0"), "c": Color("6a3a8a"), "d": Color("4a2866"), "b": Color("c0a040"),
		"p": Color("3a3048"), "k": Color("2a2030"),
	},
	{
		"o": Color("1e1614"), "h": Color("2a2020"), "s": Color("b07a58"), "e": Color("1c1a24"),
		"r": Color("3a8a8a"), "c": Color("a8682a"), "d": Color("7a4a1c"), "b": Color("3a2a1c"),
		"p": Color("4c4038"), "k": Color("2e2218"),
	},
]

# Heroes, 16 x 24 pixels per frame. Rows 0-17 are the body, 18-23 the legs.
const HERO_FRONT_BODY: Array[String] = [
	"................",
	"......oooo......",
	".....ohhhho.....",
	"....ohhhhhho....",
	"....ohhhhhho....",
	"....ohssssho....",
	"....osesseso....",
	"....osssssso....",
	".....orrrro.....",
	"....orrrrrro....",
	"...occcccccco...",
	"..odccccccccdo..",
	"..odccccccccdo..",
	"..osbbbbbbbbso..",
	"...occcccccco...",
	"...odccccccdo...",
	"....oddddddo....",
	"....oppppppo....",
]
const HERO_BACK_HEAD: Array[String] = [
	"....ohhhhhho....",
	"....ohhhhhho....",
	"....ohhhhhho....",
]
const HERO_SIDE_BODY: Array[String] = [
	"................",
	"......oooo......",
	".....ohhhho.....",
	"....ohhhhhho....",
	"....ohhhhhho....",
	"....ohhhssso....",
	"....ohhhsseo....",
	"....ohhsssso....",
	".....orrrro.....",
	"....orrrrrro....",
	"....occcccco....",
	"....occdccco....",
	"....occdccco....",
	"....obbsbbbo....",
	"....occcccco....",
	"....odccccdo....",
	"....oddddddo....",
	"....oppppppo....",
]
const HERO_FRONT_LEGS_STAND: Array[String] = [
	"....oppooppo....",
	"....oppooppo....",
	"....oppooppo....",
	"....okkookko....",
	"...okkkookkko...",
	"...oooo..oooo...",
]
const HERO_FRONT_LEGS_STEP: Array[String] = [
	"....oppooppo....",
	"....oppooppo....",
	"....okkooppo....",
	"...okkkooppo....",
	"...oooo.okkko...",
	"........oooo....",
]
const HERO_SIDE_LEGS_STAND: Array[String] = [
	".....oppppo.....",
	".....oppppo.....",
	".....oppppo.....",
	".....okkkko.....",
	".....okkkkko....",
	".....oooooo.....",
]
const HERO_SIDE_LEGS_STEP: Array[String] = [
	".....oppppo.....",
	"....oppo.oppo...",
	"....oppo..oppo..",
	"...okkko..okkko.",
	"...oooo....oooo.",
	"................",
]

const LANTERN_PALETTE: Dictionary[String, Color] = {
	"o": Color("2a2226"),
	"y": Color("ffbe55"),
	"w": Color("fff2c4"),
}
const LANTERN: Array[String] = [
	"..oooo..",
	"...oo...",
	".oooooo.",
	".oyyyyo.",
	".oywwyo.",
	".oywwyo.",
	".oyyyyo.",
	".oyyyyo.",
	".oooooo.",
	"..oooo..",
	"........",
	"........",
]

const MUSHROOM_PALETTE: Dictionary[String, Color] = {
	"g": Color("6fe08a"),
	"G": Color("c8ffb8"),
	"s": Color("d8e0c8"),
	"o": Color("27352b"),
}
const MUSHROOMS: Array[String] = [
	"............",
	"..gGg.......",
	".gGGGg..gg..",
	"..oso..gGGg.",
	"...s....os..",
	"...s.....s..",
	"..sss...sss.",
	"............",
]

var _force := false


func _initialize() -> void:
	_force = OS.get_cmdline_user_args().has("--force")
	_save(_hero_sheet(HERO_PALETTE, HeroGear.TOBIN), "characters/tobin.png")
	_save(_hero_sheet(MAREN_PALETTE, HeroGear.MAREN), "characters/maren.png")
	_save(_hero_sheet(SEFA_PALETTE, HeroGear.SEFA), "characters/sefa.png")
	for number: int in ADVENTURER_PALETTES.size():
		var palette: Dictionary[String, Color] = {}
		palette.assign(ADVENTURER_PALETTES[number])
		_save(_hero_sheet(palette), "characters/adventurer_%d.png" % (number + 1))
	_save(CreatureArt.gloop_sheet(), "foes/gloop.png")
	_save(MonsterArt.capling(), "foes/capling.png")
	_save(MonsterArt.pagewing(), "foes/pagewing.png")
	_save(MonsterArt.imp(), "foes/imp.png")
	_save(MonsterArt.warden(), "foes/warden.png")
	_save(MonsterArt.chest(), "props/chest.png")
	_draw_floor_art()
	for icon_name: String in UiIconArt.ICONS:
		var rows: Array[String] = []
		rows.assign(UiIconArt.ICONS[icon_name])
		_save(_from_rows(rows, UiIconArt.PALETTE), "ui/%s.png" % icon_name)
	_save(_flagstones(), "environment/cellar_floor.png")
	_save(_bricks(), "environment/cellar_wall.png")
	_save(_stone_blocks(), "environment/stone_block.png")
	_save(_crate(), "props/crate.png")
	_save(_barrel(), "props/barrel.png")
	_save(_from_rows(LANTERN, LANTERN_PALETTE), "props/lantern.png")
	_save(_from_rows(MUSHROOMS, MUSHROOM_PALETTE), "props/glow_mushrooms.png")
	_save(_moss(), "decals/moss.png")
	_save(_blob_shadow(), "decals/blob_shadow.png")
	_save(_grate(), "lights/grate_projector.png")
	quit(0)


# Floors 2-5: each its own palette.
func _draw_floor_art() -> void:
	_save(FloorArt.flagstones(21, Color("3a3348"), Color("15121c"), Color("3f7a96"), 0.015), "environment/fungus_floor.png")
	_save(FloorArt.rock(22, Color("352e42"), Color("5a4a7a")), "environment/fungus_wall.png")
	_save(FloorArt.planks(31, Color("5e4230")), "environment/library_floor.png")
	_save(FloorArt.bookshelves(32), "environment/library_wall.png")
	_save(FloorArt.blocks(33, Color("4a3424"), Color("1e140c"), Color("5a4030")), "environment/library_trim.png")
	_save(FloorArt.iron_plates(41, Color("4a4c54")), "environment/forge_floor.png")
	_save(FloorArt.bricks(42, Color("3c3a40"), Color("141216")), "environment/forge_wall.png")
	_save(FloorArt.blocks(43, Color("55575e"), Color("1a1b1f"), Color("6a3a22")), "environment/forge_trim.png")
	_save(FloorArt.flagstones(51, Color("2c2840"), Color("5a4820"), Color("4a4070"), 0.03), "environment/core_floor.png")
	_save(FloorArt.bricks(52, Color("352f4a"), Color("6a5420")), "environment/core_wall.png")
	_save(FloorArt.blocks(53, Color("3e3858"), Color("6a5420"), Color("8a7440")), "environment/core_trim.png")
	_save(FloorArt.giant_cap(), "props/giant_cap.png")
	_save(FloorArt.candles(), "props/candles.png")
	_save(FloorArt.anvil(), "props/anvil.png")
	_save(FloorArt.core_crystal(), "props/core_crystal.png")
	_save(FloorArt.embers(44), "environment/embers.png")
	_save(FloorArt.window_projector(), "lights/window_projector.png")
	_save(DrownedArt.drownling(), "foes/drownling.png")
	_save(DrownedArt.chimer(), "foes/chimer.png")
	_save(DrownedArt.tidebell(), "foes/tidebell.png")
	_save(DrownedArt.bell_ropes(), "props/bell_ropes.png")
	_save(DrownedArt.caustics(61), "lights/caustics_projector.png")
	_save(FloorArt.flagstones(62, Color("2e4448"), Color("10191c"), Color("3a7a6a"), 0.05), "environment/drowned_floor.png")
	_save(FloorArt.rock(63, Color("2a3c44"), Color("3f6a5a")), "environment/drowned_wall.png")
	_save(FloorArt.blocks(64, Color("3a4a4c"), Color("121a1c"), Color("4f7a5e")), "environment/drowned_trim.png")
	_save(UseArt.stall(), "props/use_town.png")
	_save(UseArt.planter(), "props/use_garden.png")
	_save(UseArt.lectern(), "props/use_school.png")
	_save(UseArt.nest(), "props/use_den.png")
	_save(UseArt.weapon_rack(), "props/use_forge.png")
	_save(TitleArt.backdrop(), "ui/title_backdrop.png")
	_save(TitleArt.icon(), "ui/icon.png")


func _save(image: Image, relative_path: String) -> void:
	var path := ART_DIR + "/" + relative_path
	if FileAccess.file_exists(path) and not _force:
		print("kept     ", path)
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	image.save_png(ProjectSettings.globalize_path(path))
	print("drew     ", path)


# Turns rows of letters into an image, one letter per pixel ("." = see-through).
func _from_rows(rows: Array[String], palette: Dictionary[String, Color]) -> Image:
	var image := Image.create_empty(rows[0].length(), rows.size(), false, Image.FORMAT_RGBA8)
	_draw_rows(image, rows, palette, 0, 0)
	return image


func _draw_rows(image: Image, rows: Array[String], palette: Dictionary[String, Color], left: int, top: int) -> void:
	for y: int in rows.size():
		assert(rows[y].length() == rows[0].length(), "Row %d has the wrong length" % y)
		for x: int in rows[y].length():
			var letter := rows[y][x]
			if letter != ".":
				image.set_pixel(left + x, top + y, palette[letter])


# 4 frames (stand, step, stand, step mirrored) x 3 rows (front, back, side).
# The game flips the side row for walking left.
# `gear` (HeroGear) is drawn on top: what makes each hero's silhouette theirs.
func _hero_sheet(palette: Dictionary[String, Color], gear: Dictionary = {}) -> Image:
	var image := Image.create_empty(64, 72, false, Image.FORMAT_RGBA8)
	var back_body := HERO_FRONT_BODY.duplicate()
	for row: int in HERO_BACK_HEAD.size():
		back_body[5 + row] = HERO_BACK_HEAD[row]
	var bodies: Array = [HERO_FRONT_BODY, back_body, HERO_SIDE_BODY]
	var front_legs: Array = [HERO_FRONT_LEGS_STAND, HERO_FRONT_LEGS_STEP, HERO_FRONT_LEGS_STAND, _mirror(HERO_FRONT_LEGS_STEP)]
	var side_legs: Array = [HERO_SIDE_LEGS_STAND, HERO_SIDE_LEGS_STEP, HERO_SIDE_LEGS_STAND, HERO_SIDE_LEGS_STEP]
	for direction: int in 3:
		for frame: int in 4:
			var legs: Array[String] = []
			legs.assign(side_legs[frame] if direction == 2 else front_legs[frame])
			var body: Array[String] = []
			body.assign(bodies[direction])
			# Step frames bob down one pixel, which sells the walk.
			var bob := 1 if frame % 2 == 1 else 0
			_draw_rows(image, body, palette, frame * 16, direction * 24 + bob)
			_draw_rows(image, legs.slice(bob), palette, frame * 16, direction * 24 + 18 + bob)
			if not gear.is_empty():
				HeroGear.draw(image, gear[["front", "back", "side"][direction]], frame * 16, direction * 24 + bob)
	return image


func _mirror(rows: Array[String]) -> Array[String]:
	var mirrored: Array[String] = []
	for row: String in rows:
		mirrored.append(row.reverse())
	return mirrored


# Mossy flagstones: 16 x 16 pixel stones (one per world unit).
func _flagstones() -> Image:
	var rng := _rng(11)
	var image := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	var stone_colors := _stone_colors(rng, 16, Color("575f57"), 0.06)
	for y: int in 64:
		for x: int in 64:
			var stone := (y / 16) * 4 + (x / 16)
			var local_x := x % 16
			var local_y := y % 16
			var color: Color = stone_colors[stone]
			if local_x == 15 or local_y == 15:
				color = Color("232622")
			elif local_x == 0 or local_y == 0:
				color = color.lightened(0.12)
			elif local_x == 14 or local_y == 14:
				color = color.darkened(0.2)
			else:
				color = color.darkened(rng.randf() * 0.12)
				if rng.randf() < 0.09 and stone % 3 == 0:
					color = Color("4f7a45").darkened(rng.randf() * 0.3)
			image.set_pixel(x, y, color)
	return image


# Cellar bricks: 16 x 8 pixels, every other row shifted by half a brick.
func _bricks() -> Image:
	var rng := _rng(12)
	var image := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	var brick_colors := _stone_colors(rng, 40, Color("5a4f4c"), 0.08)
	for y: int in 64:
		var row := y / 8
		var offset := 8 if row % 2 == 1 else 0
		for x: int in 64:
			var shifted := (x + offset) % 64
			var brick := row * 4 + shifted / 16
			var local_x := shifted % 16
			var local_y := y % 8
			var color: Color = brick_colors[brick % brick_colors.size()]
			if local_y == 7 or local_x == 15:
				color = Color("1e1a1c")
			elif local_y == 0:
				color = color.lightened(0.15)
			elif local_y == 6:
				color = color.darkened(0.25)
			else:
				color = color.darkened(rng.randf() * 0.1)
			image.set_pixel(x, y, color)
	return image


# Big dressed stones for pillars and trims.
func _stone_blocks() -> Image:
	var rng := _rng(13)
	var image := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
	var block_colors := _stone_colors(rng, 4, Color("7a756a"), 0.05)
	for y: int in 32:
		for x: int in 32:
			var color: Color = block_colors[(y / 16) * 2 + (x / 16)]
			var local_x := x % 16
			var local_y := y % 16
			if local_x == 15 or local_y == 15:
				color = Color("2a2724")
			elif local_x == 0 or local_y == 0:
				color = color.lightened(0.18)
			else:
				color = color.darkened(rng.randf() * 0.08)
			image.set_pixel(x, y, color)
	return image


# One crate face per world unit: a dark frame around horizontal planks.
func _crate() -> Image:
	var rng := _rng(14)
	var image := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	for y: int in 16:
		for x: int in 16:
			var color := Color("8a5a32").darkened(rng.randf() * 0.1)
			if x <= 1 or x >= 14 or y <= 1 or y >= 14:
				color = Color("5a381e")
			elif y % 4 == 1:
				color = Color("4a2e18")
			if (x == 1 or x == 14) and (y == 1 or y == 14):
				color = Color("b8b0a0")  # nails
			image.set_pixel(x, y, color)
	return image


# Barrel staves with two iron hoops.
func _barrel() -> Image:
	var rng := _rng(15)
	var image := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	for y: int in 16:
		for x: int in 16:
			var color := Color("7a4a2a").darkened(rng.randf() * 0.12)
			if x % 4 == 3:
				color = Color("3e2414")
			if y == 3 or y == 4 or y == 11 or y == 12:
				color = Color("3a3a40") if y % 2 == 1 else Color("55555e")
			image.set_pixel(x, y, color)
	return image


# A ragged patch of moss for floor decals.
func _moss() -> Image:
	var rng := _rng(16)
	var image := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
	var center := Vector2(15.5, 15.5)
	for y: int in 32:
		for x: int in 32:
			var distance := Vector2(x, y).distance_to(center) / 16.0
			if distance + rng.randf() * 0.35 < 0.85:
				var color := Color("3f6b37") if rng.randf() < 0.7 else Color("5d8a45")
				image.set_pixel(x, y, color.darkened(rng.randf() * 0.25))
	return image


# A soft dark oval that sits under characters so they feel grounded.
func _blob_shadow() -> Image:
	var image := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	for y: int in 16:
		for x: int in 16:
			var distance := Vector2(x + 0.5, y + 0.5).distance_to(Vector2(8, 8)) / 8.0
			var alpha := clampf(1.0 - distance, 0.0, 1.0)
			image.set_pixel(x, y, Color(0, 0, 0, snappedf(alpha, 0.25)))
	return image


# The cellar's signature light: daylight through a barred grate.
# White lets light through, black blocks it (used as a light projector).
func _grate() -> Image:
	var image := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
	for y: int in 32:
		for x: int in 32:
			var bar := x % 8 < 2 or y % 16 < 2 or x < 2 or x > 29 or y > 29
			image.set_pixel(x, y, Color.BLACK if bar else Color.WHITE)
	return image


func _stone_colors(rng: RandomNumberGenerator, count: int, base: Color, spread: float) -> Array[Color]:
	var colors: Array[Color] = []
	for index: int in count:
		colors.append(base.lightened(rng.randf() * spread).darkened(rng.randf() * spread))
	return colors


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng
