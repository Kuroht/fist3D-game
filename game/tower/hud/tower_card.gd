# A card in the middle of the screen with a title, some lines and buttons.
# The tower's pop-ups (use picker, residents, day report, events) build on it.
# Cancel (Esc, gamepad B) closes it when `can_cancel` is on.
class_name TowerCard
extends PanelContainer

signal closed

const WIDTH := 560.0

var can_cancel: bool = true
var _layout := VBoxContainer.new()
## Where add_line and friends put things: the card, or a scrolling list.
var _target: VBoxContainer = _layout
var _title := BattleIcons.make_title("", 36)


func _ready() -> void:
	# The double frame of pop-ups (the theme's CardPanel).
	theme_type_variation = &"CardPanel"
	custom_minimum_size.x = WIDTH
	_layout.add_theme_constant_override("separation", 8)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_layout.add_child(_title)
	add_child(_layout)
	hide()


func _unhandled_input(event: InputEvent) -> void:
	if visible and can_cancel and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


## Empties the card and gives it a new title.
func start(title: String) -> void:
	for child: Node in _layout.get_children():
		_layout.remove_child(child)
		if child != _title:
			child.queue_free()
	_target = _layout
	_title.text = title
	_title.visible = title != ""
	_layout.add_child(_title)


func add_line(text: String, font_size: int = 18, color: Color = Color.WHITE) -> Label:
	var label := BattleIcons.make_label(text, font_size)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = WIDTH - 40.0
	label.modulate = color
	_target.add_child(label)
	return label


## A full-width button. Disabled buttons still show why in their text.
func add_button(text: String, enabled: bool = true) -> Button:
	var button := Button.new()
	button.text = text
	button.disabled = not enabled
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_target.add_child(button)
	return button


## Any control, such as a row of buttons.
func add_part(part: Control) -> void:
	_target.add_child(part)


## Until end_scroll(), lines go into a list that scrolls when it is taller
## than `height` (the list follows the focused button, for gamepads).
func begin_scroll(height: float) -> void:
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(WIDTH - 20.0, height)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	_target = VBoxContainer.new()
	_target.add_theme_constant_override("separation", 6)
	scroll.add_child(_target)
	_layout.add_child(scroll)


func end_scroll() -> void:
	_target = _layout


## Shows the card centred and focuses its first usable button.
func open() -> void:
	show()
	reset_size()
	set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BOTH
	focus_first_button()


func focus_first_button() -> void:
	for button: Button in find_children("*", "Button", true, false):
		if not button.disabled and button.is_visible_in_tree():
			button.grab_focus()
			return


func close() -> void:
	if visible:
		hide()
		closed.emit()
