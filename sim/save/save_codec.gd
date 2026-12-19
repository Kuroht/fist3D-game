# Turns a GameState into versioned JSON and back.
# Old saves must keep loading: when the format changes, bump CURRENT_VERSION
# and add a step to _migrate() that upgrades the previous version.
class_name SaveCodec
extends RefCounted

const CURRENT_VERSION := 7


## Writes the save to a file, usually under user:// (the player's data folder).
static func save_to_file(state: GameState, path: String) -> Error:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		return FileAccess.get_open_error()
	file.store_string(to_json(state))
	file.close()
	return OK


## Reads a save file. Returns null if it is missing or unreadable.
static func load_from_file(path: String) -> GameState:
	if not FileAccess.file_exists(path):
		return null
	return from_json(FileAccess.get_file_as_string(path))


static func to_json(state: GameState) -> String:
	# full_precision keeps every digit of the HP ratios.
	return JSON.stringify(to_dict(state), "\t", false, true)


static func from_json(text: String) -> GameState:
	var parsed: Variant = JSON.parse_string(text)
	if not parsed is Dictionary:
		return null
	return from_dict(parsed)


## An independent copy (changing one does not change the other).
static func copy(state: GameState) -> GameState:
	return from_dict(to_dict(state))


static func to_dict(state: GameState) -> Dictionary:
	var residents: Array = []
	for resident: Resident in state.residents:
		residents.append({
			"id": resident.id,
			"species": resident.species,
			"tier": resident.tier,
			"growth": resident.growth,
			"floor": resident.floor_index,
		})
	var known: Dictionary = {}
	for foe_id: String in state.known_weaknesses:
		known[foe_id] = state.known_weaknesses[foe_id].duplicate()
	return {
		"version": CURRENT_VERSION,
		"phase": state.phase,
		"floor": state.floor_index,
		"fight": state.fight_index,
		"opened_chests": state.opened_chests.duplicate(),
		"expedition_chests": state.expedition_chests.duplicate(),
		"seen_talks": state.seen_talks.duplicate(),
		"party": state.party.duplicate(),
		"level": state.level,
		"xp": state.xp,
		"gear": state.gear,
		"forge_progress": state.forge_progress,
		"hp_ratio": state.hp_ratio.duplicate(),
		"sp_ratio": state.sp_ratio.duplicate(),
		"tonics": state.tonics,
		"coins": state.coins,
		"essence": state.essence,
		"day": state.day,
		"rank": state.rank,
		"comfort": state.comfort,
		"event_day": state.event_day,
		"floor_uses": state.floor_uses.duplicate(),
		"residents": residents,
		"next_resident_id": state.next_resident_id,
		"ally_id": state.ally_id,
		"won": state.won,
		"known_weaknesses": known,
		"explore_spot": state.explore_spot.duplicate(),
		"cheats": state.cheats,
		"equipment": state.equipment.duplicate(),
		"equipped": state.equipped.duplicate(true),
		"buildings": state.buildings.duplicate(),
		"grown_floors": state.grown_floors,
	}


## Builds a GameState from saved data. Missing fields keep new-game values,
## so a save from before a field existed still loads.
## Returns null for a save made by a newer version of the game.
static func from_dict(saved: Dictionary) -> GameState:
	var data := _migrate(saved.duplicate(true))
	if data.is_empty():
		return null
	var state := GameState.new_game()
	# JSON turns every number into a float, hence the int() calls.
	state.phase = str(data.get("phase", state.phase))
	state.floor_index = int(data.get("floor", state.floor_index))
	state.fight_index = int(data.get("fight", state.fight_index))
	state.opened_chests = _int_list(data.get("opened_chests", []))
	state.expedition_chests = _int_list(data.get("expedition_chests", []))
	state.party = _text_list(data.get("party", state.party))
	state.level = int(data.get("level", state.level))
	state.xp = int(data.get("xp", state.xp))
	state.gear = int(data.get("gear", state.gear))
	state.forge_progress = int(data.get("forge_progress", state.forge_progress))
	state.tonics = int(data.get("tonics", state.tonics))
	state.coins = int(data.get("coins", state.coins))
	state.essence = int(data.get("essence", state.essence))
	state.day = int(data.get("day", state.day))
	state.rank = int(data.get("rank", state.rank))
	state.comfort = int(data.get("comfort", state.comfort))
	state.event_day = int(data.get("event_day", state.event_day))
	state.next_resident_id = int(data.get("next_resident_id", state.next_resident_id))
	state.ally_id = int(data.get("ally_id", state.ally_id))
	state.won = bool(data.get("won", state.won))
	if data.has("floor_uses"):
		state.floor_uses = _text_list(data["floor_uses"])
	var seen: Dictionary = data.get("seen_talks", {})
	for talk_id: String in seen:
		state.seen_talks[talk_id] = bool(seen[talk_id])
	var hp: Dictionary = data.get("hp_ratio", {})
	for unit_key: String in hp:
		state.hp_ratio[unit_key] = float(hp[unit_key])
	var sp: Dictionary = data.get("sp_ratio", {})
	for unit_key: String in sp:
		state.sp_ratio[unit_key] = float(sp[unit_key])
	var known: Dictionary = data.get("known_weaknesses", {})
	for foe_id: String in known:
		state.known_weaknesses[foe_id] = _text_list(known[foe_id])
	state.cheats = bool(data.get("cheats", true))
	_read_equipment(state, data)
	state.grown_floors = int(data.get("grown_floors", 0))
	var saved_buildings: Dictionary = data.get("buildings", {})
	for plot_key: String in saved_buildings:
		if BuildingList.building(str(saved_buildings[plot_key])) != null:
			state.buildings[plot_key] = str(saved_buildings[plot_key])
	var spot: Dictionary = data.get("explore_spot", {})
	if spot.has("x"):
		state.explore_spot = {"phase": str(spot.get("phase", "")), "floor": int(spot.get("floor", -1)), "x": float(spot["x"]), "z": float(spot["z"])}
	for saved_resident: Dictionary in data.get("residents", []):
		var resident := Resident.new(int(saved_resident["id"]), str(saved_resident["species"]), int(saved_resident["tier"]))
		resident.growth = int(saved_resident.get("growth", 0))
		resident.floor_index = int(saved_resident.get("floor", Resident.NOWHERE))
		state.residents.append(resident)
	return state


# Upgrades older saves step by step to CURRENT_VERSION.
# Returns {} if the save is from a newer game version.
static func _migrate(data: Dictionary) -> Dictionary:
	var version := int(data.get("version", 1))
	if version > CURRENT_VERSION:
		push_warning("Save version %d is newer than this game (%d)." % [version, CURRENT_VERSION])
		return {}
	# Version 2 added the expedition (its phase and opened chests).
	if version == 1:
		data["expedition_chests"] = []
		version = 2
	# Version 3 added the explorer's spot; older saves start at the entrance.
	if version == 2:
		data["explore_spot"] = {}
		version = 3
	# Version 4 added Tobin's cheats (rules v2); older saves get them too.
	if version == 3:
		data["cheats"] = true
		version = 4
	# Version 5 added equipment. Older saves get the starting kit and the
	# items of chests they already opened (see _read_equipment).
	if version == 4:
		data["equipment"] = null
		version = 5
	# Version 6 added buildings; older saves start with empty plots.
	if version == 5:
		data["buildings"] = {}
		version = 6
	# Version 7 added floors grown on top of the tower; older saves have none.
	if version == 6:
		data["grown_floors"] = 0
		version = 7
	data["version"] = version
	return data


# Equipment, or for a save from before it existed: the starting kit plus
# whatever the chests it already opened would have given.
static func _read_equipment(state: GameState, data: Dictionary) -> void:
	if data.get("equipment") == null:
		Equipment.give_starting_kit(state)
		for floor_index: int in state.opened_chests:
			Equipment.add_item(state, EquipmentList.CLIMB_CHESTS.get(floor_index, ""))
		for floor_index: int in state.expedition_chests:
			Equipment.add_item(state, EquipmentList.EXPEDITION_CHESTS.get(floor_index, ""))
		return
	state.equipment = _text_list(data["equipment"])
	var saved_equipped: Dictionary = data.get("equipped", {})
	for hero_id: String in saved_equipped:
		var hero_slots: Dictionary = saved_equipped[hero_id]
		state.equipped[hero_id] = {}
		for slot: String in hero_slots:
			if state.equipment.has(str(hero_slots[slot])):
				state.equipped[hero_id][slot] = str(hero_slots[slot])


static func _text_list(values: Variant) -> Array[String]:
	var result: Array[String] = []
	if values is Array:
		for value: Variant in values:
			result.append(str(value))
	return result


static func _int_list(values: Variant) -> Array[int]:
	var result: Array[int] = []
	if values is Array:
		for value: Variant in values:
			result.append(int(value))
	return result
