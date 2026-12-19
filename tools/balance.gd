# The balance bot: plays 400 whole runs with a careful bot and 400 with a
# sloppy one, and prints win rates per fight. Port of reference/balance.js.
# Its output uses the same format, so the two can be compared line by line:
#   npm run balance
# With `-- --cheats` it plays by rules v2 (Tobin's cheats, see sim/cheats.gd)
# instead; npm run balance prints that table too, against the v2 targets.
extends SceneTree

const RUNS := 400
const MAX_TURNS := 400
const MAX_RETRIES := 12
const MANAGE_DAYS: Array[int] = [1, 4, 7, 10]

## Rules v2 on? Off by default so the output matches reference/balance.js.
var _cheats: bool = OS.get_cmdline_user_args().has("--cheats")
## Rules v2: after the expedition, how deep one dive gets after this many
## days of running the tower, and the deepest floor tried.
const DIVE_DAYS: Array[int] = [15, 30]
const DIVE_DEPTHS := 6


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
	state.cheats = _cheats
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
		var log_lines := TowerBot.manage(copy, days)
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
	if _cheats:
		_dive_rows(state, rng, smart, rows)


# Rules v2: the tower grown by diving (Growth). The bot runs the tower, wins
# the expedition, then dives floor after floor in one go until it loses.
func _dive_rows(state: GameState, rng: Rng, smart: bool, rows: Dictionary[String, Row]) -> void:
	for days: int in DIVE_DAYS:
		var copy := SaveCodec.copy(state)
		TowerBot.manage(copy, days)
		copy.won = true
		var still_winning := true
		for depth: int in range(1, DIVE_DEPTHS + 1):
			var summary := FightResult.new()
			if still_winning:
				PartyRules.rest(copy)
				for fight: FightDef in Growth.floor_def(depth).fights:
					var result := _fight(copy, fight.foe_ids, rng, smart, false, depth)
					still_winning = still_winning and result.win
					summary = result
			summary.win = still_winning
			_add(rows, "dive %d after %dd" % [depth, days], summary, copy.level)


func _fight(state: GameState, foe_ids: Array[String], rng: Rng, smart: bool, toll: bool, depth: int = 0) -> FightResult:
	var battle := Battle.new(state, foe_ids, rng, toll, depth)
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
