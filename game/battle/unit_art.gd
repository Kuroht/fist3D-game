# Which picture a battle unit uses, how its sheet is cut into frames, and its
# first frame as a small portrait for the turn order bar.
class_name UnitArt
extends RefCounted

const HERO_PATH := "res://game/art/characters/%s.png"
const MONSTER_PATH := "res://game/art/foes/%s.png"
## Used for any monster that has no art of its own yet.
const FALLBACK_MONSTER := "gloop"


static func is_hero(unit: Unit) -> bool:
	return ResourceLoader.exists(HERO_PATH % unit.art)


static func texture(unit: Unit) -> Texture2D:
	if is_hero(unit):
		return load(HERO_PATH % unit.art) as Texture2D
	return monster_texture(unit.art)


## A monster's sheet (2 frames side by side), by foe or species id.
static func monster_texture(art_id: String) -> Texture2D:
	if ResourceLoader.exists(MONSTER_PATH % art_id):
		return load(MONSTER_PATH % art_id) as Texture2D
	return load(MONSTER_PATH % FALLBACK_MONSTER) as Texture2D


## A speaker's face for the dialogue box: a hero's front view or a monster's
## first frame.
static func speaker_portrait(speaker_id: String) -> AtlasTexture:
	var atlas := AtlasTexture.new()
	if ResourceLoader.exists(HERO_PATH % speaker_id):
		atlas.atlas = load(HERO_PATH % speaker_id) as Texture2D
		# The first frame of the 4 x 3 sheet: standing, facing the camera.
		atlas.region = Rect2(0, 0, atlas.atlas.get_width() / float(CharacterSprite3D.FRAMES_PER_ROW), atlas.atlas.get_height() / 3.0)
	else:
		atlas.atlas = monster_texture(speaker_id)
		atlas.region = Rect2(0, 0, atlas.atlas.get_width() / 2.0, atlas.atlas.get_height())
	return atlas


## Columns and rows of the sheet: heroes have walk cycles, monsters 2 idle frames.
static func frame_grid(unit: Unit) -> Vector2i:
	if is_hero(unit):
		return Vector2i(CharacterSprite3D.FRAMES_PER_ROW, 3)
	return Vector2i(2, 1)


## Height in world units (for placing things above the head): a 3D look's
## height, or one sprite frame's.
static func height(unit: Unit) -> float:
	if CharacterLooks.has_look(unit.art):
		return float(CharacterLooks.LOOKS[unit.art]["height"])
	var sheet := texture(unit)
	return sheet.get_height() / float(frame_grid(unit).y) * PixelArt.PIXEL_SIZE


## The first frame of the sheet, for portraits. Heroes show their side view.
static func portrait(unit: Unit) -> AtlasTexture:
	var sheet := texture(unit)
	var grid := frame_grid(unit)
	var frame_size := Vector2(sheet.get_width() / float(grid.x), sheet.get_height() / float(grid.y))
	var atlas := AtlasTexture.new()
	atlas.atlas = sheet
	atlas.region = Rect2(Vector2.ZERO, frame_size)
	return atlas
