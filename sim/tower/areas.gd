# Sealed areas (rules v2): ranking the tower up opens new areas on its
# floors (content/data/area_list.gd). Each holds a one-time find, paid out
# on the rank-up, and adds a plot (Buildings). Which areas are open follows
# from the rank alone, so the save needs nothing new. With cheats off there
# are no areas and no extra ranks: the JS rules are untouched.
class_name Areas
extends RefCounted


## A floor's areas, sealed or open, in the order they open.
static func on_floor(state: GameState, floor_index: int) -> Array[AreaDef]:
	var found: Array[AreaDef] = []
	if not state.cheats:
		return found
	for area: AreaDef in AreaList.all():
		if area.floor_index == floor_index:
			found.append(area)
	found.sort_custom(func(a: AreaDef, b: AreaDef) -> bool: return a.rank < b.rank)
	return found


static func is_open(state: GameState, area: AreaDef) -> bool:
	return state.cheats and state.rank >= area.rank


## How many of a floor's areas are open.
static func open_count(state: GameState, floor_index: int) -> int:
	var count := 0
	for area: AreaDef in on_floor(state, floor_index):
		if is_open(state, area):
			count += 1
	return count


## The areas a rank opens.
static func opened_by(state: GameState, rank: int) -> Array[AreaDef]:
	var found: Array[AreaDef] = []
	if not state.cheats:
		return found
	for area: AreaDef in AreaList.all():
		if area.rank == rank:
			found.append(area)
	return found


## Every rank, the JS ones first; rules v2 adds more on top.
static func ranks(state: GameState) -> Array[RankDef]:
	var all_ranks: Array[RankDef] = Content.data().ranks.duplicate()
	if state.cheats:
		all_ranks.append_array(AreaList.extra_ranks())
	return all_ranks


## Pays out the finds of the areas the current rank just opened.
static func claim_finds(state: GameState) -> void:
	for area: AreaDef in opened_by(state, state.rank):
		for item_name: String in area.find:
			state.add_item(item_name, area.find[item_name])
		if area.item != "" and not state.equipment.has(area.item):
			Equipment.add_item(state, area.item)


## What an area held, as a chest's contents (equipment by its id).
static func find_list(area: AreaDef) -> Dictionary[String, int]:
	var found: Dictionary[String, int] = area.find.duplicate()
	if area.item != "":
		found[area.item] = 1
	return found
