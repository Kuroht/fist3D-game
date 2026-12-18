# The balance bot: plays 400 whole runs with a careful bot and 400 with a
# sloppy one, and prints win rates per fight. Port of reference/balance.js.
# Its output uses the same format, so the two can be compared line by line:
#   npm run balance
extends SceneTree

const RUNS := 400
const MAX_TURNS := 400
const MAX_RETRIES := 12
const MANAGE_DAYS: Array[int] = [1, 4, 7, 10]


class FightResult:
	var win: bool = false
	var rounds: int = 0
	## Average share of HP left over the whole party.
	var hp: float = 0.0


## Running totals for one row of the table.
class Row:
	var count: int = 0
	var wins: int = 0
	var rounds: float = 0.0
	var hp: float = 0.0
	var level: float = 0.0


func _initialize() -> void:
	for smart: bool in [true, false]:
		var rows: Dictionary[String, Row] = {}
		for run: int in RUNS:
			_play_run(run, smart, rows)
		print("--- careful" if smart else "--- sloppy")
		for row_name: String in rows:
			_print_row(row_name, rows[row_name])
	quit(0)


# One full run: the climb (retrying lost fights), then the expedition after
# 1, 4, 7 and 10 days of running the tower.
func _play_run(run: int, smart: bool, rows: Dictionary[String, Row]) -> void:
	var rng := Rng.new(run * 7 + 1)
	var state := GameState.new_game()
	# The climb goes through sim/climb.gd, the same rules the game uses.
	Climb.arrive(state)
	while true:
		while not Climb.floor_cleared(state):
			var label := "F%d.%d" % [state.floor_index + 1, state.fight_index + 1]
			var tries := 0
			while true:
				var result := _fight(state, Climb.next_foes(state), rng, smart, false)
				if tries == 0:
					_add(rows, label, result, state.level)
				if result.win:
					Climb.win_fight(state)
					break
				Climb.lose_fight(state)
				tries += 1
				if tries >= MAX_RETRIES:
					# The bot gives up on a fight it can't win and moves on (a player can't).
					state.fight_index += 1
					break
		Climb.open_chest(state)
		if Climb.is_last_floor(state):
			break
		Climb.go_up(state)
	Climb.finish(state)

	for days: int in MANAGE_DAYS:
		var copy := SaveCodec.copy(state)
		var log_lines := _manage(copy, days)
		if run == 0 and days == 10 and smart:
			print("\n".join(log_lines))
		var still_winning := true
		var last: FightResult = null
		for floor_def: FloorDef in Content.data().expedition.floors:
			if not still_winning:
				continue
			PartyRules.rest(copy)
			for fight: FightDef in floor_def.fights:
				last = _fight(copy, fight.foe_ids, rng, smart, true)
				still_winning = still_winning and last.win
				for item_name: String in floor_def.chest:
					copy.add_item(item_name, floor_def.chest[item_name])
		var summary := FightResult.new()
		summary.win = still_winning
		summary.rounds = last.rounds
		summary.hp = last.hp
		_add(rows, "expedition after %dd" % days, summary, copy.level)


func _fight(state: GameState, foe_ids: Array[String], rng: Rng, smart: bool, toll: bool) -> FightResult:
	var battle := Battle.new(state, foe_ids, rng, toll)
	var turns := 0
	while not battle.is_over() and turns < MAX_TURNS:
		battle.advance()
		var actor := battle.actor
		if actor == null:
			break
		turns += 1
		if actor.is_foe():
			battle.foe_act()
		else:
			var choice := BotPolicy.choose(battle, smart, rng)
			battle.act(choice.skill_id, choice.target_index, choice.flames)
	var result := FightResult.new()
	result.win = battle.result == Battle.RESULT_WIN
	result.rounds = battle.round_number
	var party_size := 0
	for unit: Unit in battle.units:
		if unit.side == Unit.SIDE_PARTY:
			result.hp += unit.health_ratio()
			party_size += 1
	result.hp /= party_size
	return result


# The bot's way of running the tower: a fixed layout, summon everything it
# can, put an imp in the party, post the rest to floors they like.
func _manage(state: GameState, days: int) -> Array[String]:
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
func _try_place(state: GameState, resident: Resident) -> void:
	var likes := Content.data().species_def(resident.species).likes
	var order: Array = [0, 1, 2, 3]
	JsMath.stable_sort(order, func(a: int, b: int) -> float:
		return float(int(likes == state.floor_uses[b])) - float(int(likes == state.floor_uses[a])))
	for floor_index: int in order:
		if Tower.place_on_floor(state, resident.id, floor_index):
			return


func _owns_species(state: GameState, species_id: String) -> bool:
	for resident: Resident in state.residents:
		if resident.species == species_id:
			return true
	return false


func _add(rows: Dictionary[String, Row], row_name: String, result: FightResult, level: int) -> void:
	if not rows.has(row_name):
		rows[row_name] = Row.new()
	var row := rows[row_name]
	row.count += 1
	row.wins += 1 if result.win else 0
	row.rounds += result.rounds
	row.hp += result.hp
	row.level += level


# Same layout as console.log in balance.js.
func _print_row(row_name: String, row: Row) -> void:
	var win_rate := JsMath.to_fixed(100.0 * row.wins / row.count, 0)
	print("%s win %s%% rounds %s hp left %s%% lv %s" % [
		row_name.rpad(22), win_rate.lpad(3), JsMath.to_fixed(row.rounds / row.count, 1),
		JsMath.to_fixed(100.0 * row.hp / row.count, 0), JsMath.to_fixed(row.level / row.count, 1)])
