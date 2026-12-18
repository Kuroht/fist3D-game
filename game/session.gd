# The game in progress: the save state and the random numbers for battles.
# An autoload (Godot creates it at startup and keeps it between scenes), so
# the party's progress survives moving from room to room. It holds data only;
# all the rules live in sim/.
extends Node

var state: GameState
var rng: Rng


func _ready() -> void:
	new_game()


func new_game() -> void:
	state = GameState.new_game()
	# "--seed=N" makes battles repeat exactly (for screenshots).
	var seed_text := DebugArgs.value("seed")
	var seed := int(seed_text) if seed_text != "" else int(Time.get_unix_time_from_system())
	rng = Rng.new(seed)
