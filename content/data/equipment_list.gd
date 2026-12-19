# Every piece of equipment (rules v2). Each hero starts with a weapon and
# armour; the rest is found in floor chests. Add a row to add an item.
class_name EquipmentList
extends RefCounted

# [id, name, slot, hero (empty = anyone), description, {bonuses}]
const ROWS: Array[Array] = [
	# Starting kit.
	["lamp_pole", "Lamplighter's pole", "weapon", "tobin", "A hooked pole for reaching high wicks.", {"mag": 1}],
	["travel_coat", "Travelling coat", "armor", "", "Amber wool. Smells of lamp oil.", {"hp": 3}],
	["wall_axe", "Wall guard's axe", "weapon", "maren", "Notched from years on the old wall.", {"atk": 1}],
	["wall_mail", "Old wall mail", "armor", "", "Heavy rings, patched twice.", {"defense": 1}],
	["short_bow", "Short bow", "weapon", "sefa", "Light enough to shoot with cold hands.", {"speed": 1}],
	["frost_robe", "Frost-blue robe", "armor", "", "Keeps warm, oddly, in the coldest rooms.", {"sp": 2}],
	# Found in chests.
	["moss_charm", "Moss-knit charm", "charm", "", "Someone in the cellar knitted it from moss. It hums.", {"hp": 6}],
	["cap_hood", "Capcloth hood", "armor", "", "Woven from capling skins. Light and springy.", {"defense": 1, "speed": 1}],
	["ink_tome", "Tide-ink tome", "charm", "", "The ink still moves. It whispers spells.", {"mag": 2, "sp": 3}],
	["ember_blade", "Emberforged axe", "weapon", "maren", "Still warm from the cold forge's last fire.", {"atk": 3}],
	["bell_lantern", "Bell-bronze lantern", "weapon", "tobin", "Cast from a broken bell. It rings with light.", {"atk": 2, "mag": 3}],
	["tide_bow", "Tidewood bow", "weapon", "sefa", "Bent by the sea and never straightened.", {"atk": 2, "mag": 1, "speed": 1}],
	# Found in sealed areas (AreaList).
	["cistern_charm", "Cistern pearl", "charm", "", "Smooth and cold. Wounds close a little faster near it.", {"hp": 4, "sp": 4}],
	["gallery_quill", "Gallery quill", "charm", "", "Writes on its own when nobody is looking.", {"mag": 3}],
	["spore_mantle", "Spore mantle", "armor", "", "Grown, not sewn. It hardens when struck.", {"hp": 4, "defense": 2}],
	["foundry_hammer", "Foundry hammer", "weapon", "", "Heavy enough to forge with, or to fight.", {"atk": 4}],
]

## Equipped from the start, per hero: [weapon, armor].
const STARTING_KIT: Dictionary[String, Array] = {
	"tobin": ["lamp_pole", "travel_coat"],
	"maren": ["wall_axe", "wall_mail"],
	"sefa": ["short_bow", "frost_robe"],
}

## Found in a floor's chest: floor index -> item id. Climb floors first...
const CLIMB_CHESTS: Dictionary[int, String] = {0: "moss_charm", 1: "cap_hood", 2: "ink_tome", 3: "ember_blade"}
## ...then the expedition's (its floor indexes count from 0 too).
const EXPEDITION_CHESTS: Dictionary[int, String] = {0: "bell_lantern", 1: "tide_bow"}

static var _items: Dictionary[String, EquipmentDef] = {}


static func item(item_id: String) -> EquipmentDef:
	if _items.is_empty():
		_build()
	return _items.get(item_id)


static func all_ids() -> Array[String]:
	if _items.is_empty():
		_build()
	return _items.keys()


static func _build() -> void:
	for row: Array in ROWS:
		var def := EquipmentDef.new()
		def.id = row[0]
		def.display_name = row[1]
		def.slot = row[2]
		def.hero_id = row[3]
		def.description = row[4]
		var bonuses: Dictionary = row[5]
		for stat_name: String in bonuses:
			def.set(stat_name, int(bonuses[stat_name]))
		_items[def.id] = def
