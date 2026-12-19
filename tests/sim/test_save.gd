# Saving and loading, including old and future save files.
extends TestCase

const TEST_PATH := "user://test_save.json"


func _busy_state() -> GameState:
	var state := GameState.skip_to_tower()
	state.essence = 200
	Tower.set_use(state, 1, "den")
	Tower.place_on_floor(state, Tower.summon(state, "capling").id, 1)
	Tower.place_in_party(state, Tower.summon(state, "imp").id)
	state.hp_ratio["tobin"] = 0.123456789012345
	state.known_weaknesses["gloop"] = ["blade", "fire"]
	return state


func test_round_trip_keeps_everything() -> void:
	var state := _busy_state()
	var loaded := SaveCodec.from_json(SaveCodec.to_json(state))
	check_equal(SaveCodec.to_dict(loaded), SaveCodec.to_dict(state), "same after loading")
	check_equal(loaded.hp_ratio["tobin"], 0.123456789012345, "full float precision")


func test_file_round_trip() -> void:
	var state := _busy_state()
	check_equal(SaveCodec.save_to_file(state, TEST_PATH), OK, "saved")
	var loaded := SaveCodec.load_from_file(TEST_PATH)
	check(loaded != null, "loaded")
	check_equal(SaveCodec.to_dict(loaded), SaveCodec.to_dict(state), "same after file")
	DirAccess.remove_absolute(TEST_PATH)


func test_copy_is_independent() -> void:
	var state := _busy_state()
	var copied := SaveCodec.copy(state)
	copied.coins += 100
	copied.residents[0].tier = 1
	check(state.coins != copied.coins, "coins separate")
	check_equal(state.residents[0].tier, 2, "residents separate")


func test_old_save_missing_fields_still_loads() -> void:
	# A minimal save, as if written before most fields existed.
	var loaded := SaveCodec.from_json('{"version": 1, "level": 4, "coins": 12}')
	check(loaded != null, "loaded")
	check_equal(loaded.level, 4, "kept level")
	check_equal(loaded.tonics, 2, "missing field gets the new-game value")
	check_equal(loaded.floor_uses.size(), 5, "floors filled in")


func test_version_1_save_gets_expedition_fields() -> void:
	var loaded := SaveCodec.from_json('{"version": 1, "phase": "manage", "opened_chests": [0, 1]}')
	check(loaded != null, "loaded")
	check(loaded.expedition_chests.is_empty(), "no expedition chests yet")
	check_equal(SaveCodec.to_dict(loaded)["version"], SaveCodec.CURRENT_VERSION, "saved as the new version")


func test_expedition_progress_round_trips() -> void:
	var state := GameState.skip_to_tower()
	Climb.set_out(state)
	state.expedition_chests.append(0)
	state.fight_index = 1
	var loaded := SaveCodec.from_json(SaveCodec.to_json(state))
	check_equal(loaded.phase, Climb.PHASE_EXPEDITION, "still on the expedition")
	check_equal(loaded.expedition_chests, [0], "chests kept")
	check_equal(loaded.fight_index, 1, "fight kept")


func test_explorer_spot_round_trips() -> void:
	var state := GameState.new_game()
	state.explore_spot = {"phase": "climb", "floor": 1, "x": 2.5, "z": -1.25}
	var loaded := SaveCodec.from_json(SaveCodec.to_json(state))
	check_equal(loaded.explore_spot, state.explore_spot, "spot kept")


func test_version_2_save_starts_at_the_entrance() -> void:
	var loaded := SaveCodec.from_json('{"version": 2, "phase": "climb", "floor": 1}')
	check(loaded != null, "loaded")
	check(loaded.explore_spot.is_empty(), "no spot: the entrance")


func test_newer_save_is_refused() -> void:
	var loaded := SaveCodec.from_json('{"version": 999}')
	check(loaded == null, "refused, not half-loaded")


func test_missing_file_gives_null() -> void:
	check(SaveCodec.load_from_file("user://does_not_exist.json") == null, "null")
