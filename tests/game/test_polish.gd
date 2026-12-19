# Polish parts: control prompts that follow the device, the pause menu, the
# placeholder sounds, and the audio buses the settings change.
extends TestCase


func test_prompts_name_keys_or_gamepad_buttons() -> void:
	check_equal(InputPrompts.name_of("flame_more", false), "E", "keyboard: E adds a flame")
	check_equal(InputPrompts.name_of("flame_more", true), "RB", "gamepad: RB adds a flame")
	check_equal(InputPrompts.name_of("pause", true), "Start", "gamepad: Start pauses")
	check_equal(InputPrompts.move_name(false), "WASD", "keyboard moves with WASD")
	check_equal(InputPrompts.move_name(true), "Left stick", "gamepad moves with the stick")


func test_every_action_has_a_key_and_a_gamepad_button() -> void:
	for action: String in ["pause", "flame_more", "flame_less", "floor_up", "floor_down", "move_left", "move_right", "move_up", "move_down"]:
		check(InputPrompts.name_of(action, false) != "?", action + " has a key")
		check(InputPrompts.name_of(action, true) != "?", action + " has a gamepad button")


func test_pause_menu_pauses_and_resumes() -> void:
	var menu := PauseMenu.new()
	_tree().root.add_child(menu)
	menu.open()
	check(_tree().paused, "opening the menu pauses the game")
	menu.close()
	check(not _tree().paused, "Resume unpauses it")
	menu.free()


func test_every_sound_the_game_plays_exists() -> void:
	for sound_name: String in SoundEffects.all():
		check(ResourceLoader.exists(Audio.SOUND_PATH % sound_name), sound_name + ".wav exists")
	for track: String in MusicTracks.recipes():
		check(ResourceLoader.exists(Audio.MUSIC_PATH % track), track + ".wav exists")


func test_music_and_sound_have_their_own_buses() -> void:
	check(AudioServer.get_bus_index("Music") > 0, "Music bus")
	check(AudioServer.get_bus_index("Sound") > 0, "Sound bus")


func _tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree
