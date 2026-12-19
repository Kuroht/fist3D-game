# Growing the tower (rules v2, sim/tower/growth.gd).
extends TestCase


func test_floors_are_the_same_every_time_and_get_harder() -> void:
	var first := Growth.floor_def(3)
	check_equal(first.display_name, Growth.floor_def(3).display_name, "same name for the same depth")
	check(first.fights.size() >= 2 and not first.chest.is_empty(), "fights and a chest")
	check(Growth.power(2) > Growth.power(1) and Growth.power(1) > 1.0, "deeper is stronger")
	check_equal(Growth.power(0), 1.0, "home floors are as written")
	check_equal(Growth.floor_def(5).fights.size(), 3, "deep floors have a third fight")


func test_dive_needs_the_expedition_won() -> void:
	var state := GameState.skip_to_tower()
	check(not Growth.can_dive(state), "not before the expedition")
	state.won = true
	check(Growth.can_dive(state), "after it")
	state.cheats = false
	check(not Growth.can_dive(state), "never with the JS rules")


func test_winning_a_dive_adds_a_floor_with_plots() -> void:
	var state := GameState.skip_to_tower()
	state.won = true
	var floors_before := Growth.floor_count(state)
	Growth.dive(state)
	check_equal(state.floor_index, floors_before, "diving for the floor above the top")
	check(Climb.is_last_floor(state), "the new floor is the dive's last")
	check_equal(Climb.foe_depth(state), 1, "depth 1")
	state.fight_index = Climb.floor_def(state).fights.size()
	Climb.finish(state)
	check_equal(state.phase, Climb.PHASE_MANAGE, "home again")
	check_equal(Growth.floor_count(state), floors_before + 1, "the tower grew")
	check_equal(state.floor_uses.size(), floors_before + 1, "the floor can be given a use")
	check_equal(Buildings.plot_count(state, floors_before), Buildings.BASE_PLOTS + 1, "grown floors have more plots")
	check(not Buildings.choices(floors_before).is_empty(), "something can be built there")


func test_losing_a_dive_sends_the_party_home() -> void:
	var state := GameState.skip_to_tower()
	state.won = true
	Growth.dive(state)
	check(not Climb.lose_fight(state), "the dive ends")
	check_equal(state.phase, Climb.PHASE_MANAGE, "back to the tower")
	check_equal(state.grown_floors, 0, "no floor gained")


func test_deep_foes_are_stronger_and_pay_more() -> void:
	var state := GameState.skip_to_tower()
	var plain := Battle.new(state, ["imp"], Rng.new(1))
	var deep := Battle.new(state, ["imp"], Rng.new(1), false, 2)
	var plain_imp: Unit = plain.units[plain.units.size() - 1]
	var deep_imp: Unit = deep.units[deep.units.size() - 1]
	check(deep_imp.hp_max > plain_imp.hp_max and deep_imp.atk > plain_imp.atk, "stronger")


func test_grown_floors_are_saved() -> void:
	var state := GameState.skip_to_tower()
	Growth.claim_floor(state)
	var loaded := SaveCodec.from_json(SaveCodec.to_json(state))
	check_equal(loaded.grown_floors, 1, "kept")
	check_equal(loaded.floor_uses.size(), state.floor_uses.size(), "with its use")
	check_equal(SaveCodec.from_json('{"version": 6}').grown_floors, 0, "old saves have none")
