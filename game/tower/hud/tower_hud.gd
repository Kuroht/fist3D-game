# Everything drawn over the tower while running it: resources on top, the
# floor on the left, tomorrow's forecast on the right, and along the bottom
# the floor switcher, End day and Set out (the expedition). Pop-ups (uses,
# residents, the day's report, events, setting out) open in the middle.
# The TowerScreen does the work; this shows it.
class_name TowerHud
extends CanvasLayer

signal floor_step(step: int)
## Look one chamber along the floor map (+1 right, -1 left).
signal view_step(step: int)
signal end_day_pressed
signal set_out_pressed

var resource_bar := ResourceBar.new()
var floor_panel := FloorPanel.new()
var forecast_panel := ForecastPanel.new()
var use_picker := UsePicker.new()
var build_panel := BuildPanel.new()
var rank_up_card := RankUpCard.new()
var resident_panel := ResidentPanel.new()
var day_pop_ups := DayPopUps.new()
var expedition_card := ExpeditionCard.new()
var end_day_button := Button.new()
var set_out_button := Button.new()
var _floor_label := BattleIcons.make_label("", 20)
var _down_button := Button.new()
var _up_button := Button.new()


func _ready() -> void:
	add_child(resource_bar)
	resource_bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE, Control.PRESET_MODE_MINSIZE, 8)
	add_child(floor_panel)
	floor_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT, Control.PRESET_MODE_MINSIZE, 12)
	floor_panel.position.y = 64
	add_child(forecast_panel)
	forecast_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 12)
	forecast_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	forecast_panel.position.y = 64
	_build_bottom_bar()
	for card: TowerCard in [use_picker, build_panel, rank_up_card, resident_panel, day_pop_ups, expedition_card]:
		add_child(card)
		card.closed.connect(focus_main)


func _unhandled_input(event: InputEvent) -> void:
	if _pop_up_open():
		return
	if event.is_action_pressed("floor_up"):
		floor_step.emit(1)
	elif event.is_action_pressed("floor_down"):
		floor_step.emit(-1)
	elif event.is_action_pressed("move_right"):
		view_step.emit(1)
	elif event.is_action_pressed("move_left"):
		view_step.emit(-1)


## Redraws everything for the floor on screen.
func show_tower(state: GameState, floor_index: int) -> void:
	var forecast := Tower.forecast(state)
	resource_bar.show_state(state)
	floor_panel.show_floor(state, floor_index, forecast)
	forecast_panel.show_forecast(state, forecast)
	_floor_label.text = "Floor %d: %s" % [floor_index + 1, Growth.floor_at(floor_index).display_name]
	# After the expedition (rules v2) the same button dives for a new floor.
	set_out_button.disabled = not (Climb.can_set_out(state) or Growth.can_dive(state))
	set_out_button.text = "Set out"
	if state.won:
		set_out_button.text = "Dive deeper" if Growth.can_dive(state) else "Carillon conquered"
	_down_button.disabled = floor_index == 0
	_up_button.disabled = floor_index == Growth.floor_count(state) - 1


## Gives the focus back to End day (after a pop-up closes).
func focus_main() -> void:
	end_day_button.grab_focus()


# The floor buttons name their keys: "Up (E)", or "Up (RB)" on a gamepad.
func _name_floor_keys() -> void:
	_down_button.text = "< Down (%s)" % InputPrompts.name_of("floor_down")
	_up_button.text = "Up (%s) >" % InputPrompts.name_of("floor_up")


func _build_bottom_bar() -> void:
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 14)
	InputDevice.changed.connect(_name_floor_keys)
	_name_floor_keys()
	_down_button.pressed.connect(func() -> void: floor_step.emit(-1))
	_up_button.pressed.connect(func() -> void: floor_step.emit(1))
	_floor_label.custom_minimum_size.x = 260
	_floor_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_day_button.text = "End day"
	end_day_button.custom_minimum_size.x = 150
	end_day_button.pressed.connect(func() -> void: end_day_pressed.emit())
	set_out_button.custom_minimum_size.x = 150
	set_out_button.tooltip_text = "Lead an expedition to the " + Content.data().expedition.display_name
	set_out_button.pressed.connect(func() -> void: set_out_pressed.emit())
	for part: Control in [_down_button, _floor_label, _up_button, end_day_button, set_out_button]:
		bar.add_child(part)
	var panel := PanelContainer.new()
	panel.add_child(bar)
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 14)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN


func _pop_up_open() -> bool:
	return use_picker.visible or build_panel.visible or rank_up_card.visible or resident_panel.visible or day_pop_ups.visible or expedition_card.visible
