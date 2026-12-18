# The list of actions for the hero whose turn it is: their skills, then
# Defend and Tonic. Shows what the highlighted action does underneath.
class_name CommandMenu
extends PanelContainer

signal skill_chosen(skill_id: String)

## Every hero can always do these, after their own skills.
const COMMON_ACTIONS: Array[String] = ["defend", "tonic"]

var _list := VBoxContainer.new()
var _info := BattleIcons.make_label("", 14)


func _ready() -> void:
	var layout := VBoxContainer.new()
	layout.add_child(_list)
	_info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_info.custom_minimum_size = Vector2(230, 40)
	_info.modulate = Color(0.85, 0.82, 0.75)
	layout.add_child(_info)
	add_child(layout)
	hide()


func open(battle: Battle) -> void:
	for child: Node in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	var actions: Array[String] = battle.actor.skills.duplicate()
	actions.append_array(COMMON_ACTIONS)
	var first_usable: Button = null
	for skill_id: String in actions:
		var button := _make_button(battle, skill_id)
		_list.add_child(button)
		if first_usable == null and not button.disabled:
			first_usable = button
	show()
	if first_usable != null:
		first_usable.grab_focus()


func _make_button(battle: Battle, skill_id: String) -> Button:
	var skill := Content.data().skill(skill_id)
	var button := Button.new()
	button.text = skill.display_name + _cost_text(battle, skill)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.disabled = not battle.can_use(skill_id)
	if skill.damage_type != "":
		button.icon = BattleIcons.damage_type(skill.damage_type)
		button.expand_icon = true
		button.add_theme_constant_override("icon_max_width", 16)
	button.pressed.connect(func() -> void: skill_chosen.emit(skill_id))
	var info := skill.info
	button.focus_entered.connect(func() -> void: _info.text = info)
	button.mouse_entered.connect(func() -> void: _info.text = info)
	return button


static func _cost_text(battle: Battle, skill: SkillDef) -> String:
	if skill.item != "":
		return "   x%d" % battle.state.get_item(skill.item)
	if skill.sp_cost > 0:
		return "   %d SP" % skill.sp_cost
	return ""
