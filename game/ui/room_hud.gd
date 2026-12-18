# What is drawn over a room while exploring: the floor's name on arrival,
# short messages ("Found 2 tonics"), conversations and the end-of-climb card.
class_name RoomHud
extends CanvasLayer

signal end_card_closed

var dialogue := DialogueBox.new()

var _floor_title := BattleIcons.make_label("", 34)
var _floor_subtitle := BattleIcons.make_label("", 18)
var _message := PanelContainer.new()
var _message_label := BattleIcons.make_label("", 20)
var _message_tween: Tween
var _end_card := PanelContainer.new()


func _ready() -> void:
	var title_box := VBoxContainer.new()
	title_box.alignment = BoxContainer.ALIGNMENT_CENTER
	for label: Label in [_floor_subtitle, _floor_title]:
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title_box.add_child(label)
	title_box.modulate.a = 0.0
	add_child(title_box)
	title_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_KEEP_SIZE, 60)
	title_box.grow_horizontal = Control.GROW_DIRECTION_BOTH

	_message.add_child(_message_label)
	_message.modulate.a = 0.0
	add_child(_message)
	_message.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 170)
	_message.grow_horizontal = Control.GROW_DIRECTION_BOTH

	add_child(dialogue)
	dialogue.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 24)
	dialogue.grow_horizontal = Control.GROW_DIRECTION_BOTH
	dialogue.grow_vertical = Control.GROW_DIRECTION_BEGIN

	_end_card.hide()
	add_child(_end_card)


## "Floor 2" over "Fungus hall", fading in and out.
func show_floor_title(floor_number: int, floor_name: String) -> void:
	_floor_subtitle.text = "Floor %d" % floor_number
	_floor_title.text = floor_name
	var title_box := _floor_title.get_parent() as Control
	var tween := create_tween()
	tween.tween_property(title_box, "modulate:a", 1.0, 0.6)
	tween.tween_interval(1.8)
	tween.tween_property(title_box, "modulate:a", 0.0, 0.8)


## A short message near the top of the screen for a few seconds.
func show_message(text: String) -> void:
	_message_label.text = text
	_message.reset_size()
	_message.position.x = (_message.get_parent_area_size().x - _message.size.x) / 2.0
	if _message_tween != null:
		_message_tween.kill()
	_message_tween = create_tween()
	_message_tween.tween_property(_message, "modulate:a", 1.0, 0.2)
	_message_tween.tween_interval(2.2)
	_message_tween.tween_property(_message, "modulate:a", 0.0, 0.5)


## The card after the Warden: the climb is over and the tower is yours.
func show_end_card() -> void:
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	for line: String in ["The tower is yours.", "Every floor you climbed is now a floor you run.", "Running the tower comes in the next milestone."]:
		var label := BattleIcons.make_label(line, 36 if layout.get_child_count() == 0 else 18)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		layout.add_child(label)
	var button := Button.new()
	button.text = "Back to the title"
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.pressed.connect(func() -> void: end_card_closed.emit())
	layout.add_child(button)
	_end_card.add_child(layout)
	_end_card.show()
	_end_card.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	_end_card.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_end_card.grow_vertical = Control.GROW_DIRECTION_BOTH
	button.grab_focus()
