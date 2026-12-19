# The party's stats page (from the pause menu): a tab per hero; for the
# chosen one their face, level, stats and skills, and their equipment
# (EquipmentColumn). Stats come from UnitFactory, so they are exactly what
# the hero brings into a fight.
class_name StatsPage
extends PanelContainer

signal closed

const STAT_ROWS: Array[Array] = [["Attack", "atk"], ["Magic", "mag"], ["Defence", "defense"], ["Speed", "speed"]]
const GOLD := Color(1.0, 0.85, 0.4)
const DIM_COLOR := Color(0.78, 0.72, 0.7)
const BONUS_COLOR := Color(0.6, 0.9, 0.6)

var _state: GameState
var _hero_id: String = ""
var _tabs := HBoxContainer.new()
var _sheet := VBoxContainer.new()
var _portrait := TextureRect.new()
var _equipment := EquipmentColumn.new()
var _close_button := Button.new()


func _ready() -> void:
	theme_type_variation = &"CardPanel"
	process_mode = Node.PROCESS_MODE_ALWAYS  # opened while the game is paused
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	_tabs.add_theme_constant_override("separation", 8)
	layout.add_child(_tabs)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 28)
	_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_portrait.custom_minimum_size = Vector2(120, 180)
	_portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	columns.add_child(_portrait)
	_sheet.custom_minimum_size.x = 300
	_sheet.add_theme_constant_override("separation", 2)
	columns.add_child(_sheet)
	_equipment.custom_minimum_size.x = 330
	_equipment.add_theme_constant_override("separation", 4)
	_equipment.changed.connect(_on_equipment_changed)
	columns.add_child(_equipment)
	layout.add_child(columns)
	_close_button.text = "Back"
	_close_button.pressed.connect(close)
	layout.add_child(_close_button)
	add_child(layout)
	hide()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


## Opens on the first hero of the party.
func open(state: GameState) -> void:
	_state = state
	_hero_id = state.party[0]
	_refresh()
	show()
	set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BOTH
	_first_tab().grab_focus()


func close() -> void:
	if visible:
		Audio.play_sound("ui_back")
		hide()
		closed.emit()


# Redraws everything for the chosen hero (after a tab or an equipment change).
func _refresh() -> void:
	_build_tabs()
	var unit := UnitFactory.make_hero(_state, _hero_id)
	_portrait.texture = UnitArt.portrait(unit)
	_fill_sheet(unit)
	_equipment.visible = _state.cheats
	_equipment.show_hero(_state, _hero_id)


func _on_equipment_changed() -> void:
	_refresh()
	_equipment.first_button().grab_focus.call_deferred()


func _build_tabs() -> void:
	for child: Node in _tabs.get_children():
		child.queue_free()
	for hero_id: String in _state.party:
		var tab := Button.new()
		tab.text = Content.data().hero(hero_id).display_name
		tab.custom_minimum_size.x = 120
		tab.toggle_mode = true
		tab.button_pressed = hero_id == _hero_id
		tab.pressed.connect(_choose_hero.bind(hero_id))
		_tabs.add_child(tab)


func _choose_hero(hero_id: String) -> void:
	_hero_id = hero_id
	_refresh()
	_first_tab().grab_focus.call_deferred()


func _first_tab() -> Button:
	for child: Node in _tabs.get_children():
		if child is Button and not child.is_queued_for_deletion():
			return child
	return _close_button


# Name, role, level, the stats (with what equipment adds) and the skills.
func _fill_sheet(unit: Unit) -> void:
	for child: Node in _sheet.get_children():
		child.queue_free()
	var def := Content.data().hero(_hero_id)
	_sheet.add_child(BattleIcons.make_title(def.display_name, 34))
	_add_line(def.role, 16, DIM_COLOR)
	_add_line("Level %d    %d / %d XP" % [_state.level, _state.xp, PartyRules.xp_need(_state.level)], 18, GOLD)
	var bonus := Equipment.bonuses(_state, _hero_id)
	_add_line("HP  %d / %d%s" % [unit.hp, unit.hp_max, _bonus_text(bonus["hp"])], 18)
	_add_line("SP  %d / %d%s" % [unit.sp, unit.sp_max, _bonus_text(bonus["sp"])], 18)
	for row: Array in STAT_ROWS:
		var value := roundi(float(unit.get(str(row[1]))))
		_add_line("%s  %d%s" % [row[0], value, _bonus_text(bonus[str(row[1])])], 18)
	_add_line("Gear %d from the forge" % _state.gear, 15, DIM_COLOR)
	_sheet.add_child(BattleIcons.make_title("Skills", 24))
	for index: int in def.skill_ids.size():
		var skill := Content.data().skills[def.skill_ids[index]]
		var unlocked := def.skill_levels[index] <= _state.level
		var cost := "  %d SP" % skill.sp_cost if skill.sp_cost > 0 else ""
		var text := skill.display_name + cost if unlocked else "%s  (level %d)" % [skill.display_name, def.skill_levels[index]]
		_add_line(text, 16, Color.WHITE if unlocked else DIM_COLOR)


func _bonus_text(amount: int) -> String:
	return "   (%+d equipment)" % amount if amount != 0 else ""


func _add_line(text: String, font_size: int, color: Color = Color.WHITE) -> void:
	var label := BattleIcons.make_label(text, font_size)
	if color != Color.WHITE:
		label.add_theme_color_override("font_color", color)
	_sheet.add_child(label)
