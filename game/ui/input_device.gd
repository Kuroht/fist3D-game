# Remembers whether the player last used the keyboard/mouse or a gamepad,
# so on-screen prompts can name the right keys or buttons. An autoload (it
# has to see every input event); it holds nothing else.
extends Node

signal changed

## Sticks must move this far to count as using the gamepad (drift is ignored).
const STICK_THRESHOLD := 0.5

var using_gamepad: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # also while paused
	# Start on the gamepad if one is plugged in and nothing has been pressed.
	# Debug: "--gamepad" shows gamepad prompts (for screenshots).
	using_gamepad = not Input.get_connected_joypads().is_empty() or DebugArgs.has("gamepad")


func _input(event: InputEvent) -> void:
	var gamepad := event is InputEventJoypadButton or (event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > STICK_THRESHOLD)
	var keyboard := event is InputEventKey or event is InputEventMouseButton
	if gamepad and not using_gamepad:
		using_gamepad = true
		changed.emit()
	elif keyboard and using_gamepad:
		using_gamepad = false
		changed.emit()
