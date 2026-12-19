# Replays the scenarios of tools/parity/make_golden.js in Godot and checks
# that every battle event and every tower number matches the JavaScript.
# If this fails after a rule change in reference/, run: npm run golden
extends TestCase

const GOLDEN_DIR := "res://tests/golden/"


func test_rng_matches_javascript() -> void:
	# The golden values are stored times 2^32, as whole numbers, so they
	# survive JSON without losing a digit.
	for sample: Dictionary in _golden("rng.json"):
		var rng := Rng.new(int(sample["seed"]))
		for expected: Variant in sample["values"]:
			check_equal(int(rng.next_float() * 4294967296.0), int(expected), "seed %d" % int(sample["seed"]))


func test_climb_matches_javascript() -> void:
	for run: Dictionary in _golden("climb.json"):
		var seed_value := int(run["seed"])
		var rng := Rng.new(seed_value)
		var state := GameState.new_game()
		state.cheats = false  # the JS rules
		var fights: Array = []
		var floors := Content.data().floors
		for floor_index: int in floors.size():
			if floor_index == 1:
				state.party.append("sefa")
			PartyRules.rest(state)
			for fight: FightDef in floors[floor_index].fights:
				var events := _random_fight(state, fight.foe_ids, rng, false)
				fights.append({"foes": Array(fight.foe_ids), "events": events, "after": JsShapes.party_snapshot(state)})
				PartyRules.rest(state, 0.5)
			for item_name: String in floors[floor_index].chest:
				state.add_item(item_name, floors[floor_index].chest[item_name])
		_compare(fights, run["fights"], "climb seed %d" % seed_value)


func test_expedition_matches_javascript() -> void:
	for run: Dictionary in _golden("expedition.json"):
		var seed_value := int(run["seed"])
		var rng := Rng.new(seed_value)
		var state := GameState.skip_to_tower()
		state.cheats = false  # the JS rules
		var imp := Tower.summon(state, "imp")
		Tower.place_in_party(state, imp.id)
		if seed_value % 2 == 0:
			imp.tier = 2
		var fights: Array = []
		for floor_def: FloorDef in Content.data().expedition.floors:
			PartyRules.rest(state)
			for fight: FightDef in floor_def.fights:
				var events := _random_fight(state, fight.foe_ids, rng, true)
				fights.append({"foes": Array(fight.foe_ids), "events": events, "after": JsShapes.party_snapshot(state)})
		_compare(fights, run["fights"], "expedition seed %d" % seed_value)


# Mirrors tower() in make_golden.js step by step.
func test_tower_matches_javascript() -> void:
	var state := GameState.skip_to_tower()
	state.cheats = false  # the JS rules
	state.essence += 100
	var steps: Array = []
	var log_step := func(op: String, extra: Dictionary) -> void:
		var step := extra.duplicate()
		step["op"] = op
		step["state"] = JsShapes.tower_snapshot(state)
		steps.append(step)

	log_step.call("start", {"forecast": JsShapes.forecast(Tower.forecast(state))})
	log_step.call("uses", {"ok": [
		Tower.set_use(state, 0, "town"), Tower.set_use(state, 1, "den"), Tower.set_use(state, 2, "school"),
		Tower.set_use(state, 3, "forge"), Tower.set_use(state, 4, "den")]})
	var imp := Tower.summon(state, "imp")
	var capling := Tower.summon(state, "capling")
	log_step.call("summon", {"ok": [imp != null, capling != null], "costNext": Tower.summon_cost(state, "gloop")})
	log_step.call("place", {"ok": [
		Tower.place_on_floor(state, imp.id, 3), Tower.place_on_floor(state, capling.id, 1), Tower.place_on_floor(state, 1, 1)]})
	for day: int in range(1, 15):
		if day % 3 == 0:
			var summoned := Tower.summon(state, "pagewing" if day % 2 == 1 else "gloop")
			if summoned != null:
				Tower.place_on_floor(state, summoned.id, day % 4)
		if day == 5:
			log_step.call("swap", {"ok": Tower.set_use(state, 0, "garden")})
		if day == 7:
			log_step.call("party", {"ok": [Tower.place_in_party(state, 1), Tower.place_in_party(state, imp.id)]})
		var next_rank: Variant = JsShapes.rank(state)
		log_step.call("rank", {"next": next_rank, "ok": Tower.rank_up(state)})
		var report := JsShapes.day_report(Tower.pass_day(state))
		log_step.call("day", {"forecast": JsShapes.forecast(Tower.forecast(state)), "report": report})
		if state.event_day != 0:
			var pick := "a" if day % 2 == 1 else "b"
			var result := Tower.answer_event(state, pick)
			if result == null:
				result = Tower.answer_event(state, "b")
			log_step.call("answer", {"pick": pick, "result": JsShapes.answer(result)})
	_compare(steps, _golden("tower.json"), "tower")


# Plays one battle with the same random player as make_golden.js.
func _random_fight(state: GameState, foe_ids: Array[String], rng: Rng, toll: bool) -> Array:
	var battle := Battle.new(state, foe_ids, rng, toll)
	var events: Array[BattleEvent] = []
	var turns := 0
	while not battle.is_over() and turns < 400:
		events.append_array(battle.advance())
		var actor := battle.actor
		if actor == null:
			break
		turns += 1
		if actor.is_foe():
			events.append_array(battle.foe_act())
			continue
		var options: Array[String] = []
		for skill_id: String in actor.skills + (["defend", "tonic"] as Array[String]):
			if battle.can_use(skill_id):
				options.append(skill_id)
		var skill_id := options[rng.next_index(options.size())]
		var target_index := rng.next_index(battle.units.size())
		var flames := rng.next_index(4)
		events.append_array(battle.act(skill_id, target_index, flames))
	var shapes: Array = []
	for battle_event: BattleEvent in events:
		shapes.append(JsShapes.event(battle_event))
	return shapes


func _compare(actual: Variant, expected: Variant, label: String) -> void:
	# Round-trip through JSON so both sides hold the same kinds of values.
	var normalised: Variant = JSON.parse_string(JSON.stringify(actual, "", false, true))
	var found := JsShapes.difference(normalised, expected)
	check(found == "", label + " differs at " + found)


func _golden(file_name: String) -> Array:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(GOLDEN_DIR + file_name))
	return parsed if parsed is Array else []
