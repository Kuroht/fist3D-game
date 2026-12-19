# Names the key or gamepad button bound to an input action, read from the
# Input Map (so remapping in project settings updates every prompt). Gamepad
# buttons use the common face/shoulder names (A, B, LB, ...).
class_name InputPrompts
extends RefCounted

const BUTTON_NAMES: Dictionary[JoyButton, String] = {
	JOY_BUTTON_A: "A",
	JOY_BUTTON_B: "B",
	JOY_BUTTON_X: "X",
	JOY_BUTTON_Y: "Y",
	JOY_BUTTON_BACK: "Back",
	JOY_BUTTON_START: "Start",
	JOY_BUTTON_LEFT_STICK: "LS",
	JOY_BUTTON_RIGHT_STICK: "RS",
	JOY_BUTTON_LEFT_SHOULDER: "LB",
	JOY_BUTTON_RIGHT_SHOULDER: "RB",
	JOY_BUTTON_DPAD_UP: "D-pad up",
	JOY_BUTTON_DPAD_DOWN: "D-pad down",
	JOY_BUTTON_DPAD_LEFT: "D-pad left",
	JOY_BUTTON_DPAD_RIGHT: "D-pad right",
}


## The name of the first key (or gamepad button) bound to an action.
static func name_of(action: String, gamepad: bool = InputDevice.using_gamepad) -> String:
	for event: InputEvent in InputMap.action_get_events(action):
		if gamepad and event is InputEventJoypadButton:
			return BUTTON_NAMES.get((event as InputEventJoypadButton).button_index, "Button")
		if not gamepad and event is InputEventKey:
			return _key_name(event as InputEventKey)
	return "?"


## Movement, which has its own words: "WASD" or "Left stick".
static func move_name(gamepad: bool = InputDevice.using_gamepad) -> String:
	if gamepad:
		return "Left stick"
	return name_of("move_up", false) + name_of("move_left", false) + name_of("move_down", false) + name_of("move_right", false)


## "Q / E", "LB / RB": a pair of actions that work as one control.
static func pair_name(first_action: String, second_action: String, gamepad: bool = InputDevice.using_gamepad) -> String:
	return "%s / %s" % [name_of(first_action, gamepad), name_of(second_action, gamepad)]


# Keys are bound by position (physical keycode), so the name follows the
# player's keyboard layout (Z on a QWERTY is W on an AZERTY).
static func _key_name(key_event: InputEventKey) -> String:
	var keycode := key_event.keycode
	if keycode == KEY_NONE:
		keycode = key_event.physical_keycode
		if DisplayServer.get_name() != "headless":
			keycode = DisplayServer.keyboard_get_keycode_from_physical(keycode)
	return OS.get_keycode_string(keycode)
