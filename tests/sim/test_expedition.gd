# The expedition's rules (sim/climb.gd in the "expedition" phase): setting
# out, the bell, going home after a loss, its own chests, and winning.
extends TestCase


func test_setting_out_starts_on_the_expedition_floors() -> void:
	var state := GameState.skip_to_tower()
	state.hp_ratio["tobin"] = 0.3
	check(Climb.can_set_out(state), "can set out from the tower")
	Climb.set_out(state)
	check(Climb.on_expedition(state), "on the expedition")
	check_equal(Climb.floor_def(state), Content.data().expedition.floors[0], "first floor of the expedition")
	check_near(state.hp_ratio["tobin"], 1.0, "rested on arrival")
	check(Climb.bell_tolls(state), "the bell rule is on")


func test_the_bell_only_tolls_on_the_expedition() -> void:
	check(not Climb.bell_tolls(GameState.new_game()), "not while climbing")
	check(not Climb.bell_tolls(GameState.skip_to_tower()), "not while running the tower")


func test_losing_on_the_expedition_goes_home() -> void:
	var state := GameState.skip_to_tower()
	Climb.set_out(state)
	Climb.win_fight(state)
	Climb.go_up(state)
	state.hp_ratio["maren"] = 0.1
	check(not Climb.lose_fight(state), "no retry")
	check_equal(state.phase, Climb.PHASE_MANAGE, "back to running the tower")
	check_equal(state.floor_index, 0, "starts from the bottom next time")
	check_near(state.hp_ratio["maren"], 1.0, "rested")
	check(Climb.can_set_out(state), "can set out again")


func test_losing_while_climbing_still_retries() -> void:
	var state := GameState.new_game()
	check(Climb.lose_fight(state), "same fight again")
	check_equal(state.phase, Climb.PHASE_CLIMB, "still climbing")


func test_expedition_chests_are_kept_apart() -> void:
	var state := GameState.skip_to_tower()
	var tonics := state.tonics
	Climb.set_out(state)
	check(not Climb.chest_opened(state), "the home cellar's chest doesn't count here")
	Climb.win_fight(state)
	check_equal(Climb.open_chest(state), {"tonics": 2, "bell_lantern": 1}, "Tidal steps chest (with rules v2 equipment)")
	check_equal(state.tonics, tonics + 2, "tonics added")
	check_equal(state.expedition_chests, [0], "remembered")
	Climb.lose_fight(state)
	Climb.set_out(state)
	Climb.win_fight(state)
	check(Climb.open_chest(state).is_empty(), "only once, even on a second try")


func test_beating_the_last_floor_wins_the_game() -> void:
	var state := GameState.skip_to_tower()
	Climb.set_out(state)
	while not Climb.is_last_floor(state):
		Climb.win_fight(state)
		Climb.go_up(state)
	check(Climb.is_final_fight(state), "the Tidebell is the final fight")
	Climb.win_fight(state)
	Climb.finish(state)
	check(state.won, "won")
	check_equal(state.phase, Climb.PHASE_MANAGE, "home again")
	check(not Climb.can_set_out(state), "nothing left to conquer")
