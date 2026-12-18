# The balance bot's way of running the tower: a fixed layout, summon
# everything it can, put an imp in the party, post the rest to floors they
# like. Port of the management loop in reference/balance.js. Used by
# tools/balance.gd and by "--tower --days=N" (to get a busy tower to look at).
class_name TowerBot
extends RefCounted


## Runs the tower for some days. Returns one log line per day (balance.js format).
static func manage(state: GameState, days: int) -> Array[String]:
	var log_lines: Array[String] = []
	Tower.set_use(state, 1, "den")
	Tower.set_use(state, 2, "school")
	Tower.set_use(state, 3, "forge")
	Tower.set_use(state, 0, "town")
	for day: int in days:
		for species_id: String in ["imp", "capling", "pagewing", "gloop"]:
			if not _owns_species(state, species_id) or day > 3:
				Tower.summon(state, species_id)
		if state.ally_id == 0:
			for resident: Resident in state.residents:
				if resident.species == "imp":
					Tower.place_in_party(state, resident.id)
					break
		for resident: Resident in state.residents:
			if resident.floor_index < 0 and state.ally_id != resident.id:
				_try_place(state, resident)
		Tower.rank_up(state)
		var forecast := Tower.pass_day(state).forecast
		log_lines.append("d%d vis%d %d/%d +%dc +%de xp%d fg%d | lv%d g%d c%d e%d t%d r%d" % [
			state.day, forecast.visitors, forecast.danger, forecast.comfort, forecast.coins,
			forecast.essence, forecast.xp, forecast.forge, state.level, state.gear, state.coins,
			state.essence, state.tonics, state.rank])
		if state.event_day != 0:
			if Tower.answer_event(state, "a") == null:
				Tower.answer_event(state, "b")
	return log_lines


# Tries the floors the resident likes first.
static func _try_place(state: GameState, resident: Resident) -> void:
	var likes := Content.data().species_def(resident.species).likes
	var order: Array = [0, 1, 2, 3]
	JsMath.stable_sort(order, func(a: int, b: int) -> float:
		return float(int(likes == state.floor_uses[b])) - float(int(likes == state.floor_uses[a])))
	for floor_index: int in order:
		if Tower.place_on_floor(state, resident.id, floor_index):
			return


static func _owns_species(state: GameState, species_id: String) -> bool:
	for resident: Resident in state.residents:
		if resident.species == species_id:
			return true
	return false
