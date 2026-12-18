# Levels, experience and resting. Port of the "levels" part of reference/sim.js.
class_name PartyRules
extends RefCounted


## Experience needed to go from this level to the next. [xpNeed]
static func xp_need(level: int) -> int:
	return 18 + level * 16


## Adds experience and levels up as many times as it allows.
## Returns how many levels were gained. [gainXp]
static func gain_xp(state: GameState, amount: float) -> int:
	var from_level := state.level
	state.xp += JsMath.round_half_up(amount)
	while state.xp >= xp_need(state.level):
		state.xp -= xp_need(state.level)
		state.level += 1
	return state.level - from_level


## Restores HP and SP. part is the share of max to restore (1 = full).
## "ally" is always included, even with no monster in the party, as in sim.js.
static func rest(state: GameState, part: float = 1.0) -> void:
	var ids: Array[String] = []
	ids.append_array(state.party)
	ids.append("ally")
	for unit_id: String in ids:
		state.hp_ratio[unit_id] = clampf(float(state.hp_ratio.get(unit_id, 1.0)) + part, 0.0, 1.0)
		state.sp_ratio[unit_id] = clampf(float(state.sp_ratio.get(unit_id, 1.0)) + part, 0.0, 1.0)
