# Every sealed area (rules v2), and the ranks rules v2 adds above the JS
# ones so there is always more tower to open. Add a row to add an area.
class_name AreaList
extends RefCounted

# [id, name, floor, rank, description, {find}, equipment id]
const ROWS: Array[Array] = [
	["root_cellar", "Root cellar", 0, 2, "Shelves of jars nobody has opened in years.", {"tonics": 3}, ""],
	["spore_grotto", "Spore grotto", 1, 2, "A warm hollow where the caps grow as tall as doors.", {"essence": 40}, ""],
	["sunken_stacks", "Sunken stacks", 2, 3, "Shelves half under water. Some books are still dry.", {"coins": 60}, ""],
	["slag_vault", "Slag vault", 3, 3, "Where the old smiths kept their best work.", {"gear": 1}, ""],
	["old_cistern", "Old cistern", 0, 4, "Clear water, and something shining at the bottom.", {}, "cistern_charm"],
	["reading_gallery", "Reading gallery", 2, 4, "A balcony of desks, lamps still trimmed.", {}, "gallery_quill"],
	["deep_mycelium", "Deep mycelium", 1, 5, "The roots of the fungus hall. They pulse slowly.", {}, "spore_mantle"],
	["old_foundry", "Old foundry", 3, 5, "The first forge of the tower, cold for a century.", {}, "foundry_hammer"],
]

# Ranks above the JS ones: [party level needed, coins, residents a floor].
const EXTRA_RANKS: Array[Array] = [
	[10, 450, 4],
	[12, 700, 5],
]

static var _areas: Array[AreaDef] = []
static var _extra_ranks: Array[RankDef] = []


## Every area, in list order.
static func all() -> Array[AreaDef]:
	if _areas.is_empty():
		for row: Array in ROWS:
			var area := AreaDef.new()
			area.id = row[0]
			area.display_name = row[1]
			area.floor_index = row[2]
			area.rank = row[3]
			area.description = row[4]
			area.find.assign(row[5])
			area.item = row[6]
			_areas.append(area)
	return _areas


static func extra_ranks() -> Array[RankDef]:
	if _extra_ranks.is_empty():
		for row: Array in EXTRA_RANKS:
			var rank := RankDef.new()
			rank.need_level = row[0]
			rank.cost = row[1]
			rank.slots = row[2]
			_extra_ranks.append(rank)
	return _extra_ranks
