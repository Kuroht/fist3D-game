# The rules of climbing a tower, floor by floor: the home tower (phase "climb")
# or the expedition's tower (phase "expedition"). sim.js has no climb function;
# these follow the loops in reference/balance.js, which is how the numbers were
# balanced:
#   - arriving on a floor rests the party fully (Sefa joins on floor 2),
#   - each fight on a floor is fought in order,
#   - home tower: losing rests the party and the same fight is tried again;
#     expedition: losing ends the attempt (balance.js stops the run there),
#     so the party goes home to run the tower and can set out again later,
#   - the chest pays out once the floor's fights are won (once per chest),
#   - beating the home tower claims it; beating the expedition wins the game.
# On an expedition, floor_index and fight_index count the expedition's floors.
class_name Climb
extends RefCounted

## Sefa joins the party when it reaches this floor (the Fungus hall).
const JOIN_FLOOR := 1
const JOINING_HERO := "sefa"
const PHASE_CLIMB := "climb"
const PHASE_MANAGE := "manage"
const PHASE_EXPEDITION := "expedition"


## The floors of the tower being climbed.
static func floors(state: GameState) -> Array[FloorDef]:
	if on_expedition(state):
		return Content.data().expedition.floors
	if Growth.diving(state):
		# The grown tower, with the new floor being dived for on top.
		var with_new := Growth.tower_floors(state)
		with_new.append(Growth.floor_at(with_new.size()))
		return with_new
	return Content.data().floors


static func on_expedition(state: GameState) -> bool:
	return state.phase == PHASE_EXPEDITION


static func floor_def(state: GameState) -> FloorDef:
	return floors(state)[state.floor_index]


static func is_last_floor(state: GameState) -> bool:
	return state.floor_index == floors(state).size() - 1


## The fight that ends the tower: the last fight of the last floor.
static func is_final_fight(state: GameState) -> bool:
	return is_last_floor(state) and state.fight_index == floor_def(state).fights.size() - 1


## How much stronger the foes are: only the floors grown by diving (Growth).
static func foe_depth(state: GameState) -> int:
	return Growth.depth_of(state.floor_index) if Growth.diving(state) else 0


## The expedition's rule: a bell tolls every third round.
static func bell_tolls(state: GameState) -> bool:
	return on_expedition(state)


static func floor_cleared(state: GameState) -> bool:
	return state.fight_index >= floor_def(state).fights.size()


## The enemies of the next fight on this floor. Empty once the floor is cleared.
static func next_foes(state: GameState) -> Array[String]:
	if floor_cleared(state):
		return []
	return floor_def(state).fights[state.fight_index].foe_ids


## Arriving on the current floor: a full rest, and Sefa joins on floor 2.
static func arrive(state: GameState) -> void:
	if state.floor_index >= JOIN_FLOOR and not state.party.has(JOINING_HERO):
		state.party.append(JOINING_HERO)
	PartyRules.rest(state)


## The battle already paid out; move on to the floor's next fight.
static func win_fight(state: GameState) -> void:
	state.fight_index += 1


## A full rest. Returns true if the same fight is tried again (home tower),
## false if the expedition is over and the party is back home.
static func lose_fight(state: GameState) -> bool:
	PartyRules.rest(state)
	if on_expedition(state) or Growth.diving(state):
		_go_home(state)
		return false
	return true


## Leaves the home tower for the expedition's first floor (from the tower).
static func set_out(state: GameState) -> void:
	state.phase = PHASE_EXPEDITION
	state.floor_index = 0
	state.fight_index = 0
	arrive(state)


static func can_set_out(state: GameState) -> bool:
	return state.phase == PHASE_MANAGE and not state.won


static func chest_opened(state: GameState) -> bool:
	return _opened_chests(state).has(state.floor_index)


## Does this floor have a chest? (Rules v2 add chests that hold equipment.)
static func has_chest(state: GameState) -> bool:
	return not floor_def(state).chest.is_empty() or chest_equipment(state) != ""


## The equipment in this floor's chest (rules v2), or "" for none.
static func chest_equipment(state: GameState) -> String:
	if not state.cheats:
		return ""
	var table := EquipmentList.EXPEDITION_CHESTS if on_expedition(state) else EquipmentList.CLIMB_CHESTS
	return table.get(state.floor_index, "")


## Can the chest be opened now? Only after the floor's fights, and only once.
static func can_open_chest(state: GameState) -> bool:
	return floor_cleared(state) and not chest_opened(state) and has_chest(state)


## Opens this floor's chest and returns what was in it (empty if it can't open).
static func open_chest(state: GameState) -> Dictionary[String, int]:
	var found: Dictionary[String, int] = {}
	if not can_open_chest(state):
		return found
	found = floor_def(state).chest.duplicate()
	if Cheats.has(state, Cheats.BOTTOMLESS_SATCHEL):
		for item_name: String in found:
			found[item_name] *= Cheats.SATCHEL_MULTIPLIER
	for item_name: String in found:
		state.add_item(item_name, found[item_name])
	# Equipment is listed by its id (ChestText names it).
	var equipment_id := chest_equipment(state)
	if equipment_id != "" and not state.equipment.has(equipment_id):
		Equipment.add_item(state, equipment_id)
		found[equipment_id] = 1
	_opened_chests(state).append(state.floor_index)
	return found


## Climbs the stairs to the next floor.
static func go_up(state: GameState) -> void:
	state.floor_index += 1
	state.fight_index = 0
	arrive(state)


## The last floor is won. The home tower becomes the party's; beating the
## expedition wins the game, and the party goes home.
static func finish(state: GameState) -> void:
	if on_expedition(state):
		state.won = true
		_go_home(state)
		return
	if Growth.diving(state):
		Growth.claim_floor(state)
		_go_home(state)
		return
	Tower.claim(state)


## Marks a conversation as seen. Returns true the first time only.
static func see_talk(state: GameState, talk_id: String) -> bool:
	if state.seen_talks.has(talk_id):
		return false
	state.seen_talks[talk_id] = true
	return true


static func _go_home(state: GameState) -> void:
	state.phase = PHASE_MANAGE
	state.floor_index = 0
	state.fight_index = 0


# The home tower and the expedition keep their opened chests apart.
static func _opened_chests(state: GameState) -> Array[int]:
	return state.expedition_chests if on_expedition(state) else state.opened_chests
