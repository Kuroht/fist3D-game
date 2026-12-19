# Tobin's cheats: the gifts he woke up with in this world (rules v2).
# They are not in reference/*.js. A GameState with `cheats = false` plays by
# the JS rules exactly, which is how the parity tests and the balance bot's
# comparison with Node keep working.
#
# Each cheat unlocks at a party level. Where it takes effect:
#   BOUNDLESS_GROWTH  UnitFactory: Tobin's stats grow faster per level
#   APPRAISAL         Battle: every foe's weaknesses are known from the start
#   LAMPS_FAVOUR      Battle: the party starts each fight with more flames
#   BOTTOMLESS_SATCHEL Climb: chests give twice as much
class_name Cheats
extends RefCounted

const BOUNDLESS_GROWTH := "boundless_growth"
const APPRAISAL := "appraisal"
const LAMPS_FAVOUR := "lamps_favour"
const BOTTOMLESS_SATCHEL := "bottomless_satchel"

## Tobin's growth per level, times the others'.
const GROWTH_MULTIPLIER := 1.5
## Flames at the start of a fight with Lamp's Favour (normally 1).
const FAVOUR_FLAMES := 3
## Chest contents are multiplied by this with the Bottomless Satchel.
const SATCHEL_MULTIPLIER := 2

## In unlock order: [id, party level, name, what it does].
const LIST: Array[Array] = [
	[BOUNDLESS_GROWTH, 1, "Boundless Growth", "Tobin grows half again as fast as anyone else, with no limit."],
	[APPRAISAL, 3, "Appraisal", "Every foe's weaknesses are known from the first turn."],
	[LAMPS_FAVOUR, 5, "Lamp's Favour", "Each fight starts with 3 flames instead of 1."],
	[BOTTOMLESS_SATCHEL, 7, "Bottomless Satchel", "Chests give twice as much."],
]


## Is this cheat working for this save right now?
static func has(state: GameState, cheat_id: String) -> bool:
	if not state.cheats:
		return false
	for entry: Array in LIST:
		if entry[0] == cheat_id:
			return state.level >= int(entry[1])
	return false


## Names of the cheats that unlocked between two party levels (for news).
static func learned_between(state: GameState, from_level: int, to_level: int) -> Array[String]:
	var names: Array[String] = []
	if not state.cheats:
		return names
	for entry: Array in LIST:
		var unlock_level := int(entry[1])
		if unlock_level > from_level and unlock_level <= to_level:
			names.append(str(entry[2]))
	return names


## The line that announces a newly learned cheat.
static func learned_line(cheat_name: String) -> String:
	return "Tobin awakened a cheat: %s!" % cheat_name


## The cheats this save has, as [name, what it does] pairs (for the HUD).
static func known(state: GameState) -> Array[Array]:
	var pairs: Array[Array] = []
	for entry: Array in LIST:
		if has(state, str(entry[0])):
			pairs.append([entry[2], entry[3]])
	return pairs
