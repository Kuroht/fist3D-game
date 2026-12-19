# The settings card: two volume sliders, fullscreen and text speed. Changes
# apply at once (so you hear the volume) and are saved when it closes.
# Used by the title screen and the pause menu.
class_name SettingsPanel
extends PanelContainer

signal closed

const WIDTH := 460.0

var _music_slider := HSlider.new()
var _sound_slider := HSlider.new()
var _fullscreen_box := CheckButton.new()
var _speed_picker := OptionButton.new()
var _back_button := Button.new()


func _ready() -> void:
	# The double frame of pop-ups (the theme's CardPanel).
	theme_type_variation = &"CardPanel"
	process_mode = Node.PROCESS_MODE_ALWAYS  # works while the game is paused
	custom_minimum_size.x = WIDTH
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	var title := BattleIcons.make_title("Settings", 38)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(title)
	_add_row(layout, "Music", _setup_slider(_music_slider, _on_music_changed))
	_add_row(layout, "Sound", _setup_slider(_sound_slider, _on_sound_changed))
	_fullscreen_box.toggled.connect(_on_fullscreen_toggled)
	_add_row(layout, "Fullscreen", _fullscreen_box)
	for speed_name: String in Settings.TEXT_SPEEDS:
		_speed_picker.add_item(speed_name)
	_speed_picker.item_selected.connect(_on_speed_selected)
	_add_row(layout, "Text speed", _speed_picker)
	_back_button.text = "Back"
	_back_button.pressed.connect(close)
	layout.add_child(_back_button)
	add_child(layout)
	hide()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


## Shows the current settings, centred, with the music slider focused.
func open() -> void:
	_music_slider.set_value_no_signal(Settings.music_volume)
	_sound_slider.set_value_no_signal(Settings.sound_volume)
	_fullscreen_box.set_pressed_no_signal(Settings.fullscreen)
	_speed_picker.select(_speed_index())
	show()
	set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BOTH
	_music_slider.grab_focus()


func close() -> void:
	if visible:
		Settings.save_settings()
		Audio.play_sound("ui_back")
		hide()
		closed.emit()


func _add_row(layout: VBoxContainer, label_text: String, control: Control) -> void:
	var row := HBoxContainer.new()
	var label := BattleIcons.make_label(label_text, 18)
	label.custom_minimum_size.x = 150
	# Sliders and the picker fill the row; the switch keeps its own size.
	control.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN if control is CheckButton else Control.SIZE_EXPAND_FILL
	row.add_child(label)
	row.add_child(control)
	layout.add_child(row)


func _setup_slider(slider: HSlider, on_change: Callable) -> HSlider:
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.custom_minimum_size.y = 28
	slider.value_changed.connect(on_change)
	return slider


func _on_music_changed(value: float) -> void:
	Settings.music_volume = value
	Settings.apply()


func _on_sound_changed(value: float) -> void:
	Settings.sound_volume = value
	Settings.apply()
	Audio.play_sound("ui_accept")  # hear the new volume


func _on_fullscreen_toggled(on: bool) -> void:
	Settings.fullscreen = on
	Settings.apply()


func _on_speed_selected(index: int) -> void:
	Settings.text_speed = Settings.TEXT_SPEEDS[_speed_picker.get_item_text(index)]


# The choice closest to the saved speed.
func _speed_index() -> int:
	var best := 0
	for index: int in _speed_picker.item_count:
		var speed := Settings.TEXT_SPEEDS[_speed_picker.get_item_text(index)]
		var best_speed := Settings.TEXT_SPEEDS[_speed_picker.get_item_text(best)]
		if absf(speed - Settings.text_speed) < absf(best_speed - Settings.text_speed):
			best = index
	return best
