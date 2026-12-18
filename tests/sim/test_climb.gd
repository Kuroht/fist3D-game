# The climb's floor-by-floor rules (sim/climb.gd).
extends TestCase


func test_sefa_joins_on_the_second_floor() -> void:
	var state := GameState.new_game()
	Climb.arrive(state)
	check(not state.party.has("sefa"), "not on floor 1")
	_clear_floor(state)
	Climb.go_up(state)
	check(state.party.has("sefa"), "joins on floor 2")
	check_equal(state.party.size(), 3, "party of three")


func test_arriving_rests_the_party_fully() -> void:
	var state := GameState.new_game()
	state.hp_ratio["tobin"] = 0.2
	_clear_floor(state)
	Climb.go_up(state)
	check_near(state.hp_ratio["tobin"], 1.0, "full health on a new floor")


func test_fights_come_in_order_then_the_floor_is_clear() -> void:
	var state := GameState.new_game()
	state.floor_index = 1
	var fights := Climb.floor_def(state).fights
	check_equal(Climb.next_foes(state), fights[0].foe_ids, "first fight first")
	Climb.win_fight(state)
	check_equal(Climb.next_foes(state), fights[1].foe_ids, "then the second")
	Climb.win_fight(state)
	check(Climb.floor_cleared(state), "floor cleared")
	check(Climb.next_foes(state).is_empty(), "no fights left")


func test_losing_rests_and_keeps_the_same_fight() -> void:
	var state := GameState.new_game()
	state.hp_ratio["maren"] = 0.15
	Climb.lose_fight(state)
	check_near(state.hp_ratio["maren"], 1.0, "full rest after a loss")
	check_equal(state.fight_index, 0, "same fight again")


func test_chest_opens_once_and_only_after_the_fights() -> void:
	var state := GameState.new_game()
	var tonics_before := state.tonics
	check(Climb.open_chest(state).is_empty(), "locked while monsters remain")
	_clear_floor(state)
	var found := Climb.open_chest(state)
	check_equal(found.get("tonics", 0), 2, "cellar chest holds 2 tonics")
	check_equal(state.tonics, tonics_before + 2, "tonics added")
	check(Climb.open_chest(state).is_empty(), "second open gives nothing")


func test_floor_without_a_chest_has_nothing_to_open() -> void:
	var state := GameState.new_game()
	state.floor_index = Content.data().floors.size() - 1
	_clear_floor(state)
	check(not Climb.can_open_chest(state), "the core chamber has no chest")


func test_finishing_claims_the_tower() -> void:
	var state := GameState.new_game()
	state.floor_index = Content.data().floors.size() - 1
	check(Climb.is_last_floor(state), "core chamber is last")
	Climb.finish(state)
	check_equal(state.phase, "manage", "tower claimed")


func test_talks_play_once() -> void:
	var state := GameState.new_game()
	check(Climb.see_talk(state, "intro"), "first time")
	check(not Climb.see_talk(state, "intro"), "not again")


func _clear_floor(state: GameState) -> void:
	while not Climb.floor_cleared(state):
		Climb.win_fight(state)
