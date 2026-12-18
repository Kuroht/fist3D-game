# The rules of climbing the first tower, floor by floor. sim.js has no climb
# function; these follow the loop in reference/balance.js, which is how the
# numbers were balanced:
#   - arriving on a floor rests the party fully (Sefa joins on floor 2),
#   - each fight on a floor is fought in order,
#   - losing rests the party fully and the same fight is tried again,
#   - the chest pays out once the floor's fights are won,
#   - beating the last floor claims the tower.
class_name Climb
extends RefCounted

## Sefa joins the party when it reaches this floor (the Fungus hall).
const JOIN_FLOOR := 1
const JOINING_HERO := "sefa"


static func floor_def(state: GameState) -> FloorDef:
	return Content.data().floors[state.floor_index]


static func is_last_floor(state: GameState) -> bool:
	return state.floor_index == Content.data().floors.size() - 1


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


## A full rest, so the same fight can be tried again.
static func lose_fight(state: GameState) -> void:
	PartyRules.rest(state)


static func chest_opened(state: GameState) -> bool:
	return state.opened_chests.has(state.floor_index)


## Can the chest be opened now? Only after the floor's fights, and only once.
static func can_open_chest(state: GameState) -> bool:
	return floor_cleared(state) and not chest_opened(state) and not floor_def(state).chest.is_empty()


## Opens this floor's chest and returns what was in it (empty if it can't open).
static func open_chest(state: GameState) -> Dictionary[String, int]:
	var found: Dictionary[String, int] = {}
	if not can_open_chest(state):
		return found
	found = floor_def(state).chest.duplicate()
	for item_name: String in found:
		state.add_item(item_name, found[item_name])
	state.opened_chests.append(state.floor_index)
	return found


## Climbs the stairs to the next floor.
static func go_up(state: GameState) -> void:
	state.floor_index += 1
	state.fight_index = 0
	arrive(state)


## The last floor is won: the tower and its floors belong to the party.
static func finish(state: GameState) -> void:
	Tower.claim(state)


## Marks a conversation as seen. Returns true the first time only.
static func see_talk(state: GameState, talk_id: String) -> bool:
	if state.seen_talks.has(talk_id):
		return false
	state.seen_talks[talk_id] = true
	return true
