# The card at the end of a battle: what was won, or the offer to try again.
class_name ResultPanel
extends PanelContainer

signal closed

## Cheats are announced in a bright, almost magical blue.
const CHEAT_COLOR := Color(0.55, 0.85, 1.0)

var _lines := VBoxContainer.new()
var _button := Button.new()


func _ready() -> void:
	# The double frame of pop-ups (the theme's CardPanel).
	theme_type_variation = &"CardPanel"
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	_lines.alignment = BoxContainer.ALIGNMENT_CENTER
	layout.add_child(_lines)
	_button.custom_minimum_size.x = 180
	_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_button.pressed.connect(close)
	layout.add_child(_button)
	add_child(layout)
	hide()


## Closes the card (the button does this; autoplay calls it on a timer).
func close() -> void:
	if visible:
		hide()
		closed.emit()


func show_victory(end_event: BattleEvent, state: GameState) -> void:
	_set_lines(["Victory!"], 48)
	_add_line("+%d experience    +%d coins" % [end_event.xp, end_event.coins])
	if end_event.level_ups > 0:
		_add_line("Level up! The party is now level %d." % state.level, Color(1.0, 0.85, 0.4))
		for cheat_name: String in Cheats.learned_between(state, state.level - end_event.level_ups, state.level):
			_add_line(Cheats.learned_line(cheat_name), CHEAT_COLOR)
	_open("Continue")


## On the expedition a loss sends the party home instead of retrying.
func show_defeat(retreat: bool) -> void:
	_set_lines(["The party has fallen."], 40)
	if retreat:
		_add_line("They retreat to Lanternspire to grow stronger.")
		_open("Go home")
		return
	_add_line("They fall back, rest, and can try again.")
	_open("Try again")


func _open(button_text: String) -> void:
	_button.text = button_text
	show()
	_button.grab_focus()


func _set_lines(texts: Array[String], font_size: int) -> void:
	for child: Node in _lines.get_children():
		child.queue_free()
	for text: String in texts:
		var title := BattleIcons.make_title(text, font_size)
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_lines.add_child(title)


func _add_line(text: String, color: Color = Color.WHITE) -> void:
	var label := BattleIcons.make_label(text)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.modulate = color
	_lines.add_child(label)
