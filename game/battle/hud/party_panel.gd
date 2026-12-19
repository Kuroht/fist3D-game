# The party's health and skill points, one row per fighter, bottom right.
# Rows can be clicked to pick an ally as a target.
class_name PartyPanel
extends PanelContainer

signal row_clicked(unit_index: int)

const ACTIVE_COLOR := Color(1.0, 0.56, 0.48)  # rose, the theme's accent

var _list := VBoxContainer.new()
## Per unit index: its name label, HP bar, HP text and SP text.
var _names: Dictionary[int, Label] = {}
var _hp_bars: Dictionary[int, ProgressBar] = {}
var _hp_texts: Dictionary[int, Label] = {}
var _sp_texts: Dictionary[int, Label] = {}


func _ready() -> void:
	add_child(_list)


func setup(battle: Battle) -> void:
	for unit: Unit in battle.units:
		if not unit.is_foe():
			_list.add_child(_make_row(unit))
	sync(battle)


func sync(battle: Battle) -> void:
	for unit_index: int in _hp_bars:
		var unit := battle.units[unit_index]
		_show_hp(unit_index, unit.hp, unit.hp_max)
		_sp_texts[unit_index].text = "SP %d" % unit.sp


func change_hp(unit_index: int, delta: int) -> void:
	if not _hp_bars.has(unit_index):
		return
	var bar := _hp_bars[unit_index]
	_show_hp(unit_index, clampi(int(bar.value) + delta, 0, int(bar.max_value)), int(bar.max_value))


func set_active(unit_index: int) -> void:
	for index: int in _names:
		_names[index].modulate = ACTIVE_COLOR if index == unit_index else Color.WHITE


func _show_hp(unit_index: int, hp: int, hp_max: int) -> void:
	var bar := _hp_bars[unit_index]
	bar.max_value = hp_max
	create_tween().tween_property(bar, "value", float(hp), 0.25)
	_hp_texts[unit_index].text = "%d/%d" % [hp, hp_max]
	_names[unit_index].self_modulate = Color(1, 0.45, 0.45) if hp == 0 else Color.WHITE


func _make_row(unit: Unit) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	# A small face first, so each row matches a figure on the stage.
	var face := TextureRect.new()
	face.texture = UnitArt.portrait(unit)
	face.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	face.custom_minimum_size = Vector2(32, 48)
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var name_label := BattleIcons.make_label(unit.display_name)
	name_label.custom_minimum_size.x = 80
	var hp_box := VBoxContainer.new()
	hp_box.add_theme_constant_override("separation", 0)
	var hp_text := BattleIcons.make_label("", 14)
	var hp_bar := BattleIcons.make_bar(Color(0.45, 0.85, 0.45), 140, 8)
	hp_box.add_child(hp_text)
	hp_box.add_child(hp_bar)
	var sp_text := BattleIcons.make_label("", 14)
	sp_text.custom_minimum_size.x = 56
	for part: Control in [face, name_label, hp_box, sp_text]:
		row.add_child(part)
	_names[unit.index] = name_label
	_hp_bars[unit.index] = hp_bar
	_hp_texts[unit.index] = hp_text
	_sp_texts[unit.index] = sp_text
	# Mouse clicks on the row pick this ally while choosing a target.
	row.mouse_filter = Control.MOUSE_FILTER_STOP
	row.gui_input.connect(func(event: InputEvent) -> void:
		var click := event as InputEventMouseButton
		if click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
			row_clicked.emit(unit.index))
	return row
