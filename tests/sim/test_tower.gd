# Running the tower.
extends TestCase


func test_claim_gives_tower_and_guardian() -> void:
	var state := GameState.skip_to_tower()
	check_equal(state.phase, "manage", "phase")
	check_equal(state.coins, 150, "90 + 60")
	check_equal(state.essence, 45, "essence")
	check_equal(state.residents[0].species, "warden", "guardian stays on")


func test_first_use_is_free_then_swapping_costs() -> void:
	var state := GameState.skip_to_tower()
	check(Tower.set_use(state, 0, "town"), "first use")
	check_equal(state.coins, 150, "free")
	check(Tower.set_use(state, 0, "garden"), "swap")
	check_equal(state.coins, 150 - Tower.SWAP_COST, "swap cost")
	check(not Tower.set_use(state, Tower.CORE_FLOOR, "den"), "the core can't be used")


func test_forecast_for_one_town() -> void:
	var state := GameState.skip_to_tower()
	Tower.set_use(state, 0, "town")
	var forecast := Tower.forecast(state)
	# comfort 2 + town 3 = 5, no danger: 3 + rank 1 * 2 = 5 visitors, bored.
	check_equal(forecast.comfort, 5, "comfort")
	check_equal(forecast.visitors, 5, "visitors")
	check_equal(forecast.mood, Forecast.MOOD_BORED, "mood")
	# Town: 5 * 1.6 = 8 coins, plus a gate fee of 1 per visitor.
	check_equal(forecast.floors[0].coins, 8, "town coins")
	check_equal(forecast.coins, 13, "total coins")


func test_danger_above_comfort_scares_visitors() -> void:
	var state := GameState.skip_to_tower()
	Tower.set_use(state, 1, "den")
	state.essence = 999
	for species_id: String in ["imp", "imp"]:
		Tower.place_on_floor(state, Tower.summon(state, species_id).id, 1)
	state.comfort = -3
	var forecast := Tower.forecast(state)
	check(forecast.danger > forecast.comfort, "more danger than comfort")
	check_equal(forecast.mood, Forecast.MOOD_SCARED, "mood")


func test_summon_cost_rises_with_residents() -> void:
	var state := GameState.skip_to_tower()
	state.essence = 999
	check_equal(Tower.summon_cost(state, "gloop"), 20, "guardian doesn't count")
	Tower.summon(state, "gloop")
	check_equal(Tower.summon_cost(state, "gloop"), 26, "+6 per resident")


func test_placing_needs_a_use_and_a_slot() -> void:
	var state := GameState.skip_to_tower()
	state.essence = 999
	var first := Tower.summon(state, "gloop")
	check(not Tower.place_on_floor(state, first.id, 0), "no use yet")
	Tower.set_use(state, 0, "garden")
	check(Tower.place_on_floor(state, first.id, 0), "placed")
	check(Tower.place_on_floor(state, Tower.summon(state, "gloop").id, 0), "second slot")
	check(not Tower.place_on_floor(state, Tower.summon(state, "gloop").id, 0), "rank 1 has 2 slots")


func test_guardian_never_joins_the_party() -> void:
	var state := GameState.skip_to_tower()
	check(not Tower.place_in_party(state, state.residents[0].id), "refused")


func test_residents_evolve_faster_on_floors_they_like() -> void:
	var state := GameState.skip_to_tower()
	state.essence = 999
	Tower.set_use(state, 0, "garden")
	var gloop := Tower.summon(state, "gloop")  # gloops like gardens
	Tower.place_on_floor(state, gloop.id, 0)
	Tower.pass_day(state)
	Tower.pass_day(state)
	check_equal(gloop.tier, 1, "not yet")
	var report := Tower.pass_day(state)
	check_equal(gloop.tier, 2, "evolved after 3 days (2 points a day)")
	check_equal(report.news[0].kind, TowerNews.EVOLVE, "news")


func test_rank_needs_party_level() -> void:
	var state := GameState.skip_to_tower()
	state.coins = 999
	check(not Tower.rank_up(state), "level 5 is too low for rank 2")
	state.level = 6
	check(Tower.rank_up(state), "level 6 is enough")
	check_equal(Tower.slots(state), 3, "rank 2 has 3 slots")


func test_events_arrive_and_can_be_answered() -> void:
	var state := GameState.skip_to_tower()
	Tower.pass_day(state)  # day 2 has an event
	check_equal(state.event_day, 2, "event waiting")
	var answer := Tower.answer_event(state, "a")
	check(answer != null, "answered")
	check_equal(state.comfort, 2, "walking her out raises comfort")
	check_equal(state.event_day, 0, "event cleared")


func test_event_answer_needs_coins() -> void:
	var state := GameState.skip_to_tower()
	state.event_day = 4
	state.coins = 10
	check(Tower.answer_event(state, "a") == null, "can't pay 30 coins")
	check_equal(state.event_day, 4, "still waiting")
