# The little card under each enemy: name, health bar, guard pips and
# weaknesses (a "?" for each one not found yet). It follows the enemy on
# screen. Click it to pick that enemy as a target.
class_name FoeTag
extends VBoxContainer

signal clicked(unit_index: int)

const GAP_BELOW_FEET := 6.0

var unit_index: int = -1

var _view: BattleUnitView
var _camera: Camera3D
var _name_label: Label
var _hp_bar: ProgressBar
var _pips := HBoxContainer.new()
var _weaknesses := HBoxContainer.new()
## Names the big attack a boss is winding up, until it lands or is shattered.
var _warning := BattleIcons.make_label("", 14)
## Guard pips shown right now (moves ahead of the sim during animation).
var _shown_guard: int = 0


func setup(view: BattleUnitView, camera: Camera3D) -> void:
	_view = view
	_camera = camera
	unit_index = view.unit.index
	add_theme_constant_override("separation", 2)
	_name_label = BattleIcons.make_label(view.unit.display_name, 15)
	_hp_bar = BattleIcons.make_bar(Color(0.9, 0.35, 0.3), 96, 6)
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_pips.alignment = BoxContainer.ALIGNMENT_CENTER
	_weaknesses.alignment = BoxContainer.ALIGNMENT_CENTER
	_pips.add_theme_constant_override("separation", 1)
	_weaknesses.add_theme_constant_override("separation", 3)
	_warning.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_warning.modulate = Color(1.0, 0.45, 0.35)
	for part: Control in [_name_label, _hp_bar, _pips, _weaknesses, _warning]:
		add_child(part)
	gui_input.connect(_on_gui_input)
	sync(view.unit)


func _process(_delta: float) -> void:
	if _view == null:
		return
	# Centre the card under the enemy's feet, wherever the camera is.
	var feet := _camera.unproject_position(_view.global_position)
	position = feet + Vector2(-size.x / 2.0, GAP_BELOW_FEET)
	visible = _view.visible


func sync(unit: Unit) -> void:
	_hp_bar.max_value = unit.hp_max
	_hp_bar.value = unit.hp
	_show_guard(unit.guard, unit.guard_max)
	_warning.visible = unit.charge_move != ""
	if _warning.visible:
		_warning.text = "! " + Content.data().skill(unit.charge_move).display_name
	for child: Node in _weaknesses.get_children():
		child.queue_free()
	for weakness: String in unit.weaknesses:
		var known := unit.known.has(weakness)
		var icon_texture := BattleIcons.damage_type(weakness if known else "unknown")
		_weaknesses.add_child(BattleIcons.make_rect(icon_texture, 2))


func change_hp(delta: int) -> void:
	create_tween().tween_property(_hp_bar, "value", clampf(_hp_bar.value + delta, 0, _hp_bar.max_value), 0.25)


## A weak hit knocks off one pip before the sim's numbers are shown.
func mark_weak_hit() -> void:
	if _shown_guard > 0:
		_show_guard(_shown_guard - 1, _pips.get_child_count())


func show_shattered() -> void:
	_show_guard(0, _pips.get_child_count())


func set_targeted(targeted: bool) -> void:
	_name_label.modulate = Color(1.0, 0.56, 0.48) if targeted else Color.WHITE


func _show_guard(guard: int, guard_max: int) -> void:
	_shown_guard = guard
	for child: Node in _pips.get_children():
		_pips.remove_child(child)
		child.queue_free()
	for pip: int in guard_max:
		var icon_name := "pip_full" if pip < guard else "pip_empty"
		_pips.add_child(BattleIcons.make_rect(BattleIcons.named(icon_name), 2))


func _on_gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
		clicked.emit(unit_index)
