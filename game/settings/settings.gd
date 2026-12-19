# The player's settings: music and sound volume, fullscreen and how fast
# dialogue types. Kept apart from the save game, in user://settings.cfg
# (Godot's ConfigFile, an .ini-style text file). Session loads them at start.
class_name Settings
extends RefCounted

const PATH := "user://settings.cfg"
const SECTION := "settings"
## Letters per second for each text speed choice.
const TEXT_SPEEDS: Dictionary[String, float] = {"Slow": 30.0, "Normal": 60.0, "Fast": 120.0}

## 0 to 1.
static var music_volume: float = 0.8
## 0 to 1.
static var sound_volume: float = 0.9
static var fullscreen: bool = false
## Letters per second while dialogue types out.
static var text_speed: float = 60.0


static func load_settings() -> void:
	var file := ConfigFile.new()
	if file.load(PATH) == OK:
		music_volume = float(file.get_value(SECTION, "music_volume", music_volume))
		sound_volume = float(file.get_value(SECTION, "sound_volume", sound_volume))
		fullscreen = bool(file.get_value(SECTION, "fullscreen", fullscreen))
		text_speed = float(file.get_value(SECTION, "text_speed", text_speed))
	apply()


static func save_settings() -> void:
	var file := ConfigFile.new()
	file.set_value(SECTION, "music_volume", music_volume)
	file.set_value(SECTION, "sound_volume", sound_volume)
	file.set_value(SECTION, "fullscreen", fullscreen)
	file.set_value(SECTION, "text_speed", text_speed)
	file.save(PATH)


## Puts the settings into effect: bus volumes and the window mode.
static func apply() -> void:
	_set_bus_volume("Music", music_volume)
	_set_bus_volume("Sound", sound_volume)
	# Headless runs (tests) have no window to change.
	if DisplayServer.get_name() != "headless":
		var mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
		if DisplayServer.window_get_mode() != mode:
			DisplayServer.window_set_mode(mode)


static func _set_bus_volume(bus_name: String, volume: float) -> void:
	var bus := AudioServer.get_bus_index(bus_name)
	if bus < 0:
		return
	AudioServer.set_bus_mute(bus, volume <= 0.0)
	AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(volume, 0.0001)))
