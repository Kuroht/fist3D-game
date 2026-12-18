# Placeholder textures and props for floors 2-5. Each floor has its own
# palette (see CLAUDE.md: every floor gets its own palette and signature light).
# Textures are 16 pixels per world unit, like everything else.
class_name FloorArt
extends RefCounted


## Square stones with dark grout and an optional accent colour in some.
static func flagstones(seed_value: int, base: Color, grout: Color, accent: Color, accent_chance: float) -> Image:
	var rng := _rng(seed_value)
	var image := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	var stone_colors := _shades(rng, 16, base, 0.07)
	for y: int in 64:
		for x: int in 64:
			var local_x := x % 16
			var local_y := y % 16
			var color: Color = stone_colors[(y / 16) * 4 + (x / 16)]
			if local_x == 15 or local_y == 15:
				color = grout
			elif local_x == 0 or local_y == 0:
				color = color.lightened(0.1)
			else:
				color = color.darkened(rng.randf() * 0.12)
				if rng.randf() < accent_chance:
					color = accent.darkened(rng.randf() * 0.3)
			image.set_pixel(x, y, color)
	return image


## Bricks, 16 x 8 pixels, every other row shifted by half a brick.
static func bricks(seed_value: int, base: Color, mortar: Color) -> Image:
	var rng := _rng(seed_value)
	var image := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	var brick_colors := _shades(rng, 32, base, 0.08)
	for y: int in 64:
		var row := y / 8
		var offset := 8 if row % 2 == 1 else 0
		for x: int in 64:
			var shifted := (x + offset) % 64
			var color: Color = brick_colors[(row * 4 + shifted / 16) % brick_colors.size()]
			if y % 8 == 7 or shifted % 16 == 15:
				color = mortar
			elif y % 8 == 0:
				color = color.lightened(0.12)
			else:
				color = color.darkened(rng.randf() * 0.12)
			image.set_pixel(x, y, color)
	return image


## Rough cave rock: soft blotches of light and dark.
static func rock(seed_value: int, base: Color, accent: Color) -> Image:
	var rng := _rng(seed_value)
	var noise := FastNoiseLite.new()
	noise.seed = seed_value
	noise.frequency = 0.09
	var image := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	for y: int in 64:
		for x: int in 64:
			# Tileable: blend the noise with its wrapped copies.
			var value := _tileable_noise(noise, x, y, 64)
			var color := base.lightened(maxf(0.0, value) * 0.35).darkened(maxf(0.0, -value) * 0.5)
			color = color.darkened(rng.randf() * 0.08)
			if value > 0.45 and rng.randf() < 0.3:
				color = accent
			image.set_pixel(x, y, color)
	return image


## Wooden floorboards running left to right, 4 pixels wide.
static func planks(seed_value: int, base: Color) -> Image:
	var rng := _rng(seed_value)
	var image := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	var board_colors := _shades(rng, 16, base, 0.1)
	for y: int in 64:
		var board := y / 4
		var seam := (board * 23) % 64  # where this board's pieces meet
		for x: int in 64:
			var color: Color = board_colors[board]
			if y % 4 == 3 or x == seam:
				color = base.darkened(0.55)
			elif rng.randf() < 0.15:
				color = color.darkened(0.12)  # grain
			image.set_pixel(x, y, color)
	return image


## Shelves full of book spines: the flooded library's walls.
static func bookshelves(seed_value: int) -> Image:
	var rng := _rng(seed_value)
	var image := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	var spine_colors: Array[Color] = [Color("7a2e2a"), Color("2e4a6a"), Color("3e5a32"), Color("8a6a2a"), Color("5a3a5a"), Color("6a5a4a")]
	image.fill(Color("2a1c14"))
	for shelf: int in 4:
		var top := shelf * 16
		image.fill_rect(Rect2i(0, top + 14, 64, 2), Color("4a3020"))  # the shelf board
		var x := 0
		while x < 64:
			var width := rng.randi_range(2, 4)
			var height := rng.randi_range(9, 13)
			var color: Color = spine_colors[rng.randi() % spine_colors.size()].darkened(rng.randf() * 0.2)
			image.fill_rect(Rect2i(x, top + 14 - height, mini(width, 64 - x), height), color)
			image.fill_rect(Rect2i(x, top + 14 - height + 2, mini(width, 64 - x), 1), color.lightened(0.3))
			x += width + (1 if rng.randf() < 0.2 else 0)
	return image


## Riveted iron plates for the forge floor.
static func iron_plates(seed_value: int, base: Color) -> Image:
	var rng := _rng(seed_value)
	var image := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	var plate_colors := _shades(rng, 4, base, 0.06)
	for y: int in 64:
		for x: int in 64:
			var local_x := x % 32
			var local_y := y % 32
			var color: Color = plate_colors[(y / 32) * 2 + (x / 32)].darkened(rng.randf() * 0.1)
			if local_x == 31 or local_y == 31:
				color = base.darkened(0.6)
			elif local_x == 0 or local_y == 0:
				color = color.lightened(0.15)
			elif (local_x == 3 or local_x == 28) and (local_y == 3 or local_y == 28):
				color = base.lightened(0.4)  # rivets
			elif rng.randf() < 0.03:
				color = Color("6a3a22")  # rust
			image.set_pixel(x, y, color)
	return image


## Big dressed blocks for pillars and trims, in any colour.
static func blocks(seed_value: int, base: Color, seam: Color, vein: Color) -> Image:
	var rng := _rng(seed_value)
	var image := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
	var block_colors := _shades(rng, 4, base, 0.05)
	for y: int in 32:
		for x: int in 32:
			var color: Color = block_colors[(y / 16) * 2 + (x / 16)]
			if x % 16 == 15 or y % 16 == 15:
				color = seam
			elif x % 16 == 0 or y % 16 == 0:
				color = color.lightened(0.15)
			elif (x + y * 3) % 23 == 0:
				color = vein
			else:
				color = color.darkened(rng.randf() * 0.08)
			image.set_pixel(x, y, color)
	return image


## A giant glowing frostcap: the fungus hall's signature light.
static func giant_cap() -> Image:
	var canvas := PixelCanvas.new(40, 44)
	canvas.rect(16, 18, 8, 26, Color("cfe0e8"))  # stem
	canvas.rect(16, 18, 2, 26, Color("eef8ff"))
	canvas.ellipse(Vector2(20, 20), Vector2(19.5, 17), Color("4fb8e0"), 0, 19)  # cap
	canvas.ellipse(Vector2(20, 20), Vector2(19.5, 17), Color("2a7aa8"), 16, 19)
	for spot: Vector2i in [Vector2i(10, 8), Vector2i(20, 5), Vector2i(28, 10), Vector2i(15, 13), Vector2i(25, 15)]:
		canvas.rect(spot.x, spot.y, 3, 2, Color("d8f6ff"))
	canvas.outline(Color("10243a"))
	return canvas.image


## A cluster of three candles.
static func candles() -> Image:
	var canvas := PixelCanvas.new(12, 12)
	for candle: Vector3i in [Vector3i(1, 5, 7), Vector3i(5, 3, 9), Vector3i(9, 6, 6)]:
		canvas.rect(candle.x, 12 - candle.z, 2, candle.z, Color("e8dcc0"))
		canvas.rect(candle.x, 12 - candle.z - 2, 2, 2, Color("ffd76a"))
	return canvas.image


## An anvil for the cold forge.
static func anvil() -> Image:
	var canvas := PixelCanvas.new(24, 14)
	canvas.rect(1, 1, 22, 4, Color("5a5e66"))
	canvas.rect(0, 1, 3, 2, Color("5a5e66"))
	canvas.rect(1, 1, 22, 1, Color("9aa0aa"))
	canvas.rect(8, 5, 8, 5, Color("44474e"))
	canvas.rect(5, 10, 14, 4, Color("3a3d44"))
	canvas.outline(Color("15161a"))
	return canvas.image


## The core crystal: the core chamber's signature light.
static func core_crystal() -> Image:
	var canvas := PixelCanvas.new(24, 48)
	canvas.ellipse(Vector2(12, 24), Vector2(10, 23), Color("e8c860"))
	canvas.ellipse(Vector2(12, 24), Vector2(6, 19), Color("fff2b0"))
	canvas.ellipse(Vector2(10, 18), Vector2(2, 8), Color("ffffff"))
	canvas.outline(Color("4a3a10"))
	return canvas.image


## A tall arched window, used as a light projector (white lets light through).
static func window_projector() -> Image:
	var image := Image.create_empty(32, 32, false, Image.FORMAT_RGBA8)
	image.fill(Color.BLACK)
	for y: int in 32:
		for x: int in 32:
			var in_arch := Vector2(x + 0.5, y + 0.5).distance_to(Vector2(16, 12)) < 12.0 or (y >= 12 and x >= 4 and x < 28)
			var mullion := absi(x - 16) < 1 or (y % 10 == 0 and y > 4)
			if in_arch and not mullion and y < 30:
				image.set_pixel(x, y, Color.WHITE)
	return image


## Glowing coals for the forge's hearth.
static func embers(seed_value: int) -> Image:
	var rng := _rng(seed_value)
	var image := Image.create_empty(16, 16, false, Image.FORMAT_RGBA8)
	for y: int in 16:
		for x: int in 16:
			var heat := rng.randf()
			var color := Color("2a1410")
			if heat > 0.75:
				color = Color("ffb347")
			elif heat > 0.4:
				color = Color("c8401e")
			image.set_pixel(x, y, color)
	return image


static func _tileable_noise(noise: FastNoiseLite, x: int, y: int, size: int) -> float:
	var u := float(x) / size
	var v := float(y) / size
	return (noise.get_noise_2d(x, y) * (1.0 - u) * (1.0 - v)
		+ noise.get_noise_2d(x - size, y) * u * (1.0 - v)
		+ noise.get_noise_2d(x, y - size) * (1.0 - u) * v
		+ noise.get_noise_2d(x - size, y - size) * u * v)


static func _shades(rng: RandomNumberGenerator, count: int, base: Color, spread: float) -> Array[Color]:
	var colors: Array[Color] = []
	for index: int in count:
		colors.append(base.lightened(rng.randf() * spread).darkened(rng.randf() * spread))
	return colors


static func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng
