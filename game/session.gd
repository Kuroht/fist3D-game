# The game in progress: the save state and the random numbers for battles.
# An autoload (Godot creates it at startup and keeps it between scenes), so
# the party's progress survives moving from room to room. It holds data and
# moves between scenes; all the rules live in sim/.
extends Node

const SAVE_PATH := "user://save.json"
const ROOM_PATH := "res://game/world/rooms/%s/%s_room.tscn"
const TITLE_PATH := "res://game/title/title_screen.tscn"
const TOWER_PATH := "res://game/tower/tower_screen.tscn"

var state: GameState
var rng: Rng
## Tests turn this off so they never touch the player's save.
var autosave: bool = true


func _ready() -> void:
	new_game()


func new_game() -> void:
	state = GameState.new_game()
	Climb.arrive(state)
	# "--seed=N" makes battles repeat exactly (for screenshots).
	var seed_text := DebugArgs.value("seed")
	var seed := int(seed_text) if seed_text != "" else int(Time.get_unix_time_from_system())
	rng = Rng.new(seed)


func save() -> void:
	if autosave:
		SaveCodec.save_to_file(state, SAVE_PATH)


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


## Loads the save. Returns false (and keeps the current game) if it can't be read.
func load_save() -> bool:
	var loaded := SaveCodec.load_from_file(SAVE_PATH)
	if loaded == null:
		return false
	state = loaded
	return true


## The room scene for a floor, named after the floor's theme in the content.
func room_path(floor_index: int) -> String:
	var theme := Content.data().floors[floor_index].theme
	return ROOM_PATH % [theme, theme]


## The climb's current floor, or the tower screen once the tower is claimed.
func go_to_current_floor() -> void:
	var path := TOWER_PATH if state.phase == "manage" else room_path(state.floor_index)
	get_tree().change_scene_to_file.call_deferred(path)


func go_to_title() -> void:
	get_tree().change_scene_to_file.call_deferred(TITLE_PATH)
