# The first screen: New game, Continue (if there is a save) and Quit.
# Debug: "--floor=N" (1-5) or "--start-battle" skip straight into a floor.
extends Control

@onready var _continue_button: Button = %ContinueButton
@onready var _new_game_button: Button = %NewGameButton


func _ready() -> void:
	if _skip_to_debug_floor():
		return
	_continue_button.disabled = not Session.has_save()
	_new_game_button.pressed.connect(_on_new_game)
	_continue_button.pressed.connect(_on_continue)
	(%QuitButton as Button).pressed.connect(get_tree().quit)
	if _continue_button.disabled:
		_new_game_button.grab_focus()
	else:
		_continue_button.grab_focus()


func _on_new_game() -> void:
	Session.new_game()
	Session.go_to_current_floor()


func _on_continue() -> void:
	if not Session.load_save():
		_continue_button.text = "Save could not be read"
		_continue_button.disabled = true
		return
	if Session.state.phase != "climb":
		# The climb is over; running the tower comes in milestone 5.
		_continue_button.text = "The tower is yours (more soon)"
		_continue_button.disabled = true
		return
	Session.go_to_current_floor()


func _skip_to_debug_floor() -> bool:
	var floor_text := DebugArgs.value("floor")
	if floor_text == "" and not DebugArgs.has("start-battle"):
		return false
	var floor_number := int(floor_text) if floor_text != "" else 1
	Session.autosave = false  # debug runs never overwrite the real save
	Session.state = ClimbSkip.state_at_floor(floor_number - 1, Session.rng)
	Session.go_to_current_floor()
	return true
