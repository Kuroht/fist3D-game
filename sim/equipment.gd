# Equipment rules (rules v2): what the party owns, who wears what, and the
# bonuses it gives. With `state.cheats` off, equipment gives nothing (the JS
# rules have no equipment), so the parity tests are unaffected.
class_name Equipment
extends RefCounted


## Gives a new save each hero's starting weapon and armour, worn.
static func give_starting_kit(state: GameState) -> void:
	for hero_id: String in EquipmentList.STARTING_KIT:
		for item_id: String in EquipmentList.STARTING_KIT[hero_id]:
			if not state.equipment.has(item_id):
				state.equipment.append(item_id)
			equip(state, hero_id, item_id)


## The item a hero wears in a slot, or "" for none.
static func worn(state: GameState, hero_id: String, slot: String) -> String:
	var hero_slots: Dictionary = state.equipped.get(hero_id, {})
	return str(hero_slots.get(slot, ""))


## Who wears this item, or "" if nobody does.
static func wearer(state: GameState, item_id: String) -> String:
	for hero_id: String in state.equipped:
		if state.equipped[hero_id].values().has(item_id):
			return hero_id
	return ""


## Can this hero use the item at all? (Weapons belong to one hero.)
static func fits(item_id: String, hero_id: String) -> bool:
	var def := EquipmentList.item(item_id)
	return def != null and (def.hero_id == "" or def.hero_id == hero_id)


## Owned items this hero could wear in a slot (including ones others wear).
static func choices(state: GameState, hero_id: String, slot: String) -> Array[String]:
	var found: Array[String] = []
	for item_id: String in state.equipment:
		var def := EquipmentList.item(item_id)
		if def != null and def.slot == slot and fits(item_id, hero_id):
			found.append(item_id)
	return found


## Puts an owned item on a hero, taking it off whoever wore it before.
## Returns false if the hero can't use it.
static func equip(state: GameState, hero_id: String, item_id: String) -> bool:
	if not state.equipment.has(item_id) or not fits(item_id, hero_id):
		return false
	var previous_wearer := wearer(state, item_id)
	var def := EquipmentList.item(item_id)
	if previous_wearer != "":
		state.equipped[previous_wearer].erase(def.slot)
	if not state.equipped.has(hero_id):
		state.equipped[hero_id] = {}
	state.equipped[hero_id][def.slot] = item_id
	return true


static func take_off(state: GameState, hero_id: String, slot: String) -> void:
	if state.equipped.has(hero_id):
		state.equipped[hero_id].erase(slot)


## Adds a found item to the party's bag. A hero with an empty slot it fits
## puts it on straight away.
static func add_item(state: GameState, item_id: String) -> void:
	if state.equipment.has(item_id) or EquipmentList.item(item_id) == null:
		return
	state.equipment.append(item_id)
	var slot := EquipmentList.item(item_id).slot
	for hero_id: String in state.party:
		if fits(item_id, hero_id) and worn(state, hero_id, slot) == "":
			equip(state, hero_id, item_id)
			return


## Everything a hero wears, added up: stat name -> bonus. Empty with cheats off.
static func bonuses(state: GameState, hero_id: String) -> Dictionary[String, int]:
	var total: Dictionary[String, int] = {"hp": 0, "sp": 0, "atk": 0, "mag": 0, "defense": 0, "speed": 0}
	if not state.cheats:
		return total
	for slot: String in EquipmentDef.SLOTS:
		var def := EquipmentList.item(worn(state, hero_id, slot))
		if def == null:
			continue
		for stat_name: String in total:
			total[stat_name] += int(def.get(stat_name))
	return total
