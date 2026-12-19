# Building on floors (rules v2, sim/tower/buildings.gd).
extends TestCase


func test_plots_only_with_cheats_and_not_in_the_core() -> void:
	var state := GameState.skip_to_tower()
	check_equal(Buildings.plot_count(state, 0), Buildings.BASE_PLOTS, "the cellar has plots")
	check_equal(Buildings.plot_count(state, Tower.CORE_FLOOR), 0, "the core has none")
	state.cheats = false
	check_equal(Buildings.plot_count(state, 0), 0, "none with the JS rules")


func test_building_costs_and_fills_a_plot() -> void:
	var state := GameState.skip_to_tower()
	state.coins = 100
	check(Buildings.build(state, 0, 0, "herb_beds"), "herb beds fit the cellar")
	check_equal(state.coins, 20, "paid 80 coins")
	check_equal(Buildings.on_plot(state, 0, 0), "herb_beds", "on plot 1")
	check(not Buildings.build(state, 0, 0, "pantry"), "the plot is taken")
	check(not Buildings.build(state, 2, 0, "anvil"), "an anvil doesn't fit the library")
	check(not Buildings.build(state, 0, Buildings.BASE_PLOTS, "pantry"), "no plot past the last")
	state.coins = 10
	check(not Buildings.build(state, 2, 0, "pantry"), "can't afford it")
	Buildings.tear_down(state, 0, 0)
	check_equal(Buildings.on_plot(state, 0, 0), "", "torn down")


func test_buildings_add_to_the_day() -> void:
	var state := GameState.skip_to_tower()
	state.coins = 500
	var before := Tower.forecast(state)
	Buildings.build(state, 2, 0, "reading_nook")
	Buildings.build(state, 1, 0, "spore_pit")
	var after := Tower.forecast(state)
	check_equal(after.floors[2].xp, before.floors[2].xp + 5, "+5 experience on the library")
	check_equal(after.danger, before.danger + 1, "the spore pit adds danger")


func test_a_resident_who_likes_the_work_adds_half_again() -> void:
	var state := GameState.skip_to_tower()
	state.coins = 500
	state.essence = 500
	Buildings.build(state, 2, 0, "reading_nook")
	check_equal(Buildings.output(state, 2, "reading_nook")["xp"], 5, "no worker")
	Tower.set_use(state, 2, "school")
	var pagewing := Tower.summon(state, "pagewing")  # pagewings like school work
	check(Tower.place_on_floor(state, pagewing.id, 2), "posted to the library")
	check_equal(Buildings.output(state, 2, "reading_nook")["xp"], 8, "5 x 1.5, rounded up")


func test_buildings_are_saved() -> void:
	var state := GameState.skip_to_tower()
	state.coins = 100
	Buildings.build(state, 2, 0, "pantry")
	var loaded := SaveCodec.from_json(SaveCodec.to_json(state))
	check_equal(Buildings.on_plot(loaded, 2, 0), "pantry", "kept")
	check(SaveCodec.from_json('{"version": 5}').buildings.is_empty(), "old saves start empty")


func test_rank_opens_areas_with_a_plot_and_a_find() -> void:
	var state := GameState.skip_to_tower()
	check_equal(Areas.open_count(state, 0), 0, "rank 1: all sealed")
	var tonics := state.tonics
	state.coins = 1000
	state.level = 6
	check(Tower.rank_up(state), "rank 2")
	check_equal(Areas.open_count(state, 0), 1, "the root cellar opens")
	check_equal(Buildings.plot_count(state, 0), Buildings.BASE_PLOTS + 1, "and adds a plot")
	check_equal(state.tonics, tonics + 3, "the root cellar's tonics are found")
	check(Buildings.build(state, 0, 1, "pantry"), "the new plot takes a building")


func test_rules_v2_adds_ranks_above_the_js_ones() -> void:
	var state := GameState.skip_to_tower()
	state.coins = 5000
	state.level = 12
	while Tower.rank_up(state):
		pass
	check_equal(state.rank, Content.data().ranks.size() + AreaList.EXTRA_RANKS.size(), "every rank")
	check(state.equipment.has("foundry_hammer"), "rank 5's areas hold equipment")
	check_equal(Tower.slots(state), 5, "five residents a floor")
	var js_state := GameState.skip_to_tower()
	js_state.cheats = false
	js_state.coins = 5000
	js_state.level = 12
	while Tower.rank_up(js_state):
		pass
	check_equal(js_state.rank, Content.data().ranks.size(), "the JS ranks only")
	check_equal(Areas.open_count(js_state, 0), 0, "no areas with the JS rules")
