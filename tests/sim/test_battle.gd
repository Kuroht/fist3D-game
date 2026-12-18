# Battle rules, one at a time. Each test builds a small battle and sets the
# actor by hand so it can check one rule in isolation.
extends TestCase


func _battle(foe_ids: Array[String], toll: bool = false) -> Battle:
	return Battle.new(GameState.new_game(), foe_ids, Rng.new(1), toll)


func _unit(battle: Battle, key: String) -> Unit:
	for unit: Unit in battle.units:
		if unit.key == key:
			return unit
	return null


func _count(events: Array[BattleEvent], kind: String) -> int:
	var total := 0
	for battle_event: BattleEvent in events:
		if battle_event.kind == kind:
			total += 1
	return total


func test_spending_no_flames_earns_one() -> void:
	var battle := _battle(["gloop"])
	var gloop := _unit(battle, "gloop")
	gloop.hp = 9999
	battle.actor = _unit(battle, "tobin")
	battle.act("lamp", gloop.index, 0)
	check_equal(battle.flames, 2, "flames after a plain attack")


func test_flames_add_hits_to_basic_attacks() -> void:
	var battle := _battle(["gloop"])
	var gloop := _unit(battle, "gloop")
	gloop.hp = 9999
	battle.flames = 3
	battle.actor = _unit(battle, "tobin")
	var events := battle.act("lamp", gloop.index, 2)
	check_equal(_count(events, BattleEvent.HIT), 3, "1 hit + 2 flames")
	check_equal(battle.flames, 1, "2 flames spent, none earned")


func test_flames_capped_at_three_per_action() -> void:
	var battle := _battle(["gloop"])
	var gloop := _unit(battle, "gloop")
	gloop.hp = 9999
	battle.flames = 6
	battle.actor = _unit(battle, "tobin")
	var events := battle.act("lamp", gloop.index, 5)
	check_equal(_count(events, BattleEvent.HIT), 4, "at most 3 extra hits")


func test_defend_earns_two_flames_and_halves_damage() -> void:
	var battle := _battle(["gloop"])
	var maren := _unit(battle, "maren")
	battle.actor = maren
	battle.act("defend", maren.index)
	check_equal(battle.flames, 3, "1 + 2 from defending")
	check(maren.guarding, "maren is defending")


func test_weak_hits_break_guard_then_shatter() -> void:
	var battle := _battle(["gloop"])
	var gloop := _unit(battle, "gloop")
	gloop.hp = 9999
	var maren := _unit(battle, "maren")
	battle.actor = maren
	battle.act("hew", gloop.index)  # blade: gloop is weak to it
	check_equal(gloop.guard, 1, "one pip left")
	check(battle.state.known_weaknesses["gloop"].has("blade"), "weakness learned")
	var flames_before := battle.flames
	var events := battle.act("hew", gloop.index)
	check_equal(_count(events, BattleEvent.SHATTER), 1, "shattered")
	check_equal(gloop.shatter_turns, Battle.SHATTER_ROUNDS, "shatter lasts 2 rounds")
	check_equal(battle.flames, flames_before + 2, "+1 for the shatter, +1 for spending none")
	check(not battle.turns_this_round().has(gloop.index), "loses its turn this round")
	check(not battle.turns_next_round().has(gloop.index), "and next round")


func test_bosses_act_twice_a_round() -> void:
	var battle := _battle(["warden"])
	var warden := _unit(battle, "warden")
	check_equal(battle.next_queue.count(warden.index), 2, "two turns in the order")


func test_shatter_cancels_a_wind_up() -> void:
	var battle := _battle(["warden"])
	var warden := _unit(battle, "warden")
	warden.charge_move = "f_lock"
	warden.guard = 1
	var maren := _unit(battle, "maren")
	battle.actor = maren
	battle.act("cast", warden.index)  # pierce: the warden is weak to it
	check_equal(warden.charge_move, "", "wind-up cancelled")


func test_wind_up_goes_off_next_turn() -> void:
	var battle := _battle(["warden"])
	var warden := _unit(battle, "warden")
	warden.cycle_step = 2  # next in the cycle: "f_lift"
	battle.actor = warden
	var events := battle.foe_act()
	check_equal(_count(events, BattleEvent.CHARGE), 1, "wind-up shown")
	check_equal(warden.charge_move, "f_lock", "big attack queued")
	battle.actor = warden
	events = battle.foe_act()
	check_equal(events[0].skill, "f_lock", "big attack used")


func test_bell_hurts_everyone_not_defending() -> void:
	var battle := _battle(["drownling"], true)
	var tobin := _unit(battle, "tobin")
	var maren := _unit(battle, "maren")
	maren.guarding = true
	tobin.hp = 1
	battle.round_number = 2
	battle.queue.clear()
	var events := battle.advance()  # starts round 3: the bell rings
	check_equal(_count(events, BattleEvent.TOLL), 1, "bell rang")
	check_equal(tobin.hp, 1, "the bell never knocks anyone out")
	check_equal(maren.hp, maren.hp_max, "defending blocks the bell")


func test_tonic_revives() -> void:
	var battle := _battle(["gloop"])
	var tobin := _unit(battle, "tobin")
	tobin.hp = 0
	battle.actor = _unit(battle, "maren")
	var tonics_before := battle.state.tonics
	battle.act("tonic", tobin.index)
	check_equal(tobin.hp, JsMath.round_half_up(tobin.hp_max * 0.5), "half health back")
	check_equal(battle.state.tonics, tonics_before - 1, "tonic used up")


func test_mend_does_not_revive() -> void:
	var battle := _battle(["gloop"])
	var sefa_state := battle.state
	sefa_state.party.append("sefa")
	battle = Battle.new(sefa_state, ["gloop"] as Array[String], Rng.new(1))
	var tobin := _unit(battle, "tobin")
	tobin.hp = 0
	battle.actor = _unit(battle, "sefa")
	var events := battle.act("mend", tobin.index)
	check_equal(tobin.hp, 0, "still knocked out")
	check_equal(_count(events, BattleEvent.HEAL), 0, "no heal event")


func test_winning_pays_out_and_ends() -> void:
	var battle := _battle(["gloop"])
	var gloop := _unit(battle, "gloop")
	gloop.hp = 1
	battle.actor = _unit(battle, "maren")
	var coins_before := battle.state.coins
	var events := battle.act("hew", gloop.index)
	check(battle.is_over(), "battle over")
	check_equal(battle.result, Battle.RESULT_WIN, "won")
	check_equal(events[-1].kind, BattleEvent.END, "last event is the end")
	check_equal(battle.state.coins, coins_before + 5, "gloop drops 5 coins")


func test_repeated_foes_get_letters() -> void:
	var battle := _battle(["gloop", "gloop"])
	check_equal(battle.units[2].display_name, "Gloop A", "first")
	check_equal(battle.units[3].display_name, "Gloop B", "second")
