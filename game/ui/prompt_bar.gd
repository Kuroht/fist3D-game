# A strip of control hints, e.g. "WASD Move   Esc Pause". Each hint is a
# key (or button) and what it does; the key names follow the device the
# player is using right now (InputDevice), and redraw when it changes.
class_name PromptBar
extends PanelContainer

const KEY_COLOR := Color(0.95, 0.81, 0.48)  # gold

## Each hint: [action name, or a Callable that returns the key text; what it does].
var _hints: Array = []
var _row := HBoxContainer.new()


func _ready() -> void:
	hide()  # until it has hints
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.add_theme_constant_override("separation", 18)
	add_child(_row)
	InputDevice.changed.connect(_redraw)
	_redraw()


## Sets the hints. Each one is [action name or Callable, what it does];
## an action name shows the key bound to it.
func show_hints(hints: Array) -> void:
	_hints = hints
	_redraw()
	visible = not hints.is_empty()


func _redraw() -> void:
	for child: Node in _row.get_children():
		_row.remove_child(child)
		child.queue_free()
	for hint: Array in _hints:
		var key_text := _key_text(hint[0])
		var key := BattleIcons.make_label(key_text, 15)
		key.modulate = KEY_COLOR
		_row.add_child(key)
		_row.add_child(BattleIcons.make_label(String(hint[1]), 15))


static func _key_text(key: Variant) -> String:
	if key is Callable:
		return String((key as Callable).call())
	return InputPrompts.name_of(String(key))
