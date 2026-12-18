# Levels, experience and resting.
extends TestCase


func test_xp_need() -> void:
	check_equal(PartyRules.xp_need(1), 34, "level 1")
	check_equal(PartyRules.xp_need(5), 98, "level 5")


func test_gain_xp_can_give_several_levels() -> void:
	var state := GameState.new_game()
	var gained := PartyRules.gain_xp(state, 34 + 50 + 10)  # level 1 -> 3, 10 left over
	check_equal(gained, 2, "levels gained")
	check_equal(state.level, 3, "level")
	check_equal(state.xp, 10, "xp left over")


func test_rest_clamps_and_includes_ally() -> void:
	var state := GameState.new_game()
	state.hp_ratio["tobin"] = 0.2
	PartyRules.rest(state, 0.35)
	check_near(state.hp_ratio["tobin"], 0.55, "tobin healed 35%")
	check_equal(state.hp_ratio["maren"], 1.0, "maren stays full")
	check(state.hp_ratio.has("ally"), "ally key is always written")
