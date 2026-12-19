# Every building that can go on a plot (rules v2, not in reference/data.js).
# Each one fits certain floors, costs coins and/or essence, and makes
# something every day. `kind` matches a species' `likes`: a resident on the
# same floor who likes that kind of work makes it produce 50% more.
# Add a row to add a building; `look` says how BuildingLook draws it.
class_name BuildingList
extends RefCounted

## Every floor you can build on (the core chamber has no plots).
const ALL_FLOORS: Array[int] = [0, 1, 2, 3]

# [id, name, kind, floors, coins, essence, description, {daily output}]
# Output keys: coins, essence, xp, tonics, forge, comfort, danger.
const ROWS: Array[Array] = [
	["herb_beds", "Herb beds", "garden", [0], 80, 0, "Moss and bitterleaf for tonics.", {"tonics": 1, "comfort": 1}],
	["pantry", "Pantry", "town", [0, 2], 40, 0, "Sells bread and cellar cider to visitors.", {"coins": 5}],
	["spore_pit", "Spore pit", "den", [1], 45, 0, "A damp pit monsters love. Draws braver adventurers.", {"essence": 5, "danger": 1}],
	["sparring_ring", "Sparring ring", "den", [1, 3], 70, 0, "Adventurers pay to fight the residents. The party watches and learns.", {"xp": 3, "coins": 3, "danger": 1}],
	["reading_nook", "Reading nook", "school", [2], 70, 0, "Dry books, a good lamp and a long table.", {"xp": 5}],
	["scribe_desk", "Scribe's desk", "school", [2], 45, 0, "Copies old maps to sell.", {"coins": 4, "xp": 2}],
	["anvil", "Anvil", "forge", [3], 90, 0, "Hammer and anvil for the party's gear.", {"forge": 2}],
	["bellows", "Great bellows", "forge", [3], 0, 40, "Pumped by a patient monster. Hotter fires, better steel.", {"forge": 1, "coins": 2}],
	["inn", "Wayside inn", "town", ALL_FLOORS, 90, 0, "Beds and stew. Adventurers stay longer and feel safe.", {"coins": 4, "comfort": 2}],
]

static var _buildings: Dictionary[String, BuildingDef] = {}


static func building(building_id: String) -> BuildingDef:
	if _buildings.is_empty():
		_build()
	return _buildings.get(building_id)


## Every building id, in the order above.
static func all_ids() -> Array[String]:
	if _buildings.is_empty():
		_build()
	return _buildings.keys()


static func _build() -> void:
	for row: Array in ROWS:
		var def := BuildingDef.new()
		def.id = row[0]
		def.display_name = row[1]
		def.kind = row[2]
		def.floors.assign(row[3])
		def.coins = row[4]
		def.essence = row[5]
		def.description = row[6]
		var output: Dictionary = row[7]
		for key: String in output:
			def.output[key] = int(output[key])
		_buildings[def.id] = def
