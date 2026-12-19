# Draws the placeholder pixel art into game/art/. Run with: npm run art
# Every texture uses 16 pixels per world unit, so swapping in real art means
# replacing a PNG with one of the same size. Existing files are kept unless
# you pass --force (so your own art is never overwritten by accident).
extends SceneTree

const ART_DIR := "res://game/art"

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
	_save(HeroArt.sheet(HeroArt.TOBIN), "characters/tobin.png")
	_save(HeroArt.sheet(HeroArt.MAREN), "characters/maren.png")
	_save(HeroArt.sheet(HeroArt.SEFA), "characters/sefa.png")
	for number: int in HeroArt.ADVENTURERS.size():
		_save(HeroArt.sheet(HeroArt.ADVENTURERS[number]), "characters/adventurer_%d.png" % (number + 1))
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
	# Grain that gives Kenney's smooth models a pixel texture (KenneyProp).
	_save(_pixel_grain(), "models/pixel_grain.png")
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
	# Window frames made from Kenney's Fantasy UI Borders (CC0).
	_save(UiFrames.frame("006"), "ui/frames/window.png")
	_save(UiFrames.frame("014"), "ui/frames/card.png")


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


# 16 x 16 grey pixels, brighter and darker around middle grey, in little
# 2-pixel clumps so it reads as worn stone or wood grain, not noise.
func _pixel_grain() -> Image:
	var rng := _rng(77)
	var image := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	for y: int in range(0, 16, 2):
		for x: int in range(0, 16, 2):
			var shade := 0.5 + rng.randf_range(-0.22, 0.22)
			for offset: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
				var pixel_shade := shade + rng.randf_range(-0.06, 0.06)
				image.set_pixel(x + offset.x, y + offset.y, Color(pixel_shade, pixel_shade, pixel_shade))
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
