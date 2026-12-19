# After picking a skill: choose who it hits and how many flames to spend.
# Keys: left/right change target, flame_more/flame_less change flames,
# accept confirms, cancel goes back to the menu. The mouse can use the
# buttons or click an enemy's tag / an ally's row.
class_name TargetPrompt
extends PanelContainer

## The finished choice, or null if the player went back.
signal done(choice: BotChoice)
## The highlighted targets or the flames changed (for the highlights).
signal changed(target_indices: Array[int], flames: int)

var _battle: Battle
var _skill: SkillDef
var _skill_id: String = ""
var _candidates: Array[Unit] = []
var _chosen: int = 0
var _flames: int = 0
var _max_flames: int = 0

var _title := BattleIcons.make_label("")
var _flame_text := BattleIcons.make_label("", 16)
var _flame_box := HBoxContainer.new()
## Each button with its action, so its text can name the key: "Go (Enter)".
var _key_buttons: Dictionary[Button, Array] = {}


func _ready() -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.add_child(_title)
	_flame_box.add_child(_make_button("-", "flame_less", func() -> void: _change_flames(-1)))
	_flame_box.add_child(_flame_text)
	_flame_box.add_child(_make_button("+", "flame_more", func() -> void: _change_flames(1)))
	row.add_child(_flame_box)
	row.add_child(_make_button("Go", "ui_accept", _confirm))
	row.add_child(_make_button("Back", "ui_cancel", _cancel))
	add_child(row)
	InputDevice.changed.connect(_name_keys)
	_name_keys()
	hide()


func open(battle: Battle, skill_id: String) -> void:
	_battle = battle
	_skill_id = skill_id
	_skill = Content.data().skill(skill_id)
	_candidates = TargetRules.candidates(battle, _skill)
	_chosen = TargetRules.default_choice(_skill, _candidates)
	_flames = 0
	_max_flames = 0 if _skill.no_flame else mini(Battle.MAX_FLAMES_PER_ACTION, battle.flames)
	_flame_box.visible = _max_flames > 0
	show()
	_refresh()


## A click on a unit: pick it if it's a valid target, and confirm.
func pick_unit(unit_index: int) -> void:
	if not visible:
		return
	for position_in_list: int in _candidates.size():
		if _candidates[position_in_list].index == unit_index:
			_chosen = position_in_list
			_confirm()
			return


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_left") or event.is_action_pressed("ui_up"):
		_move_choice(-1)
	elif event.is_action_pressed("ui_right") or event.is_action_pressed("ui_down"):
		_move_choice(1)
	elif event.is_action_pressed("flame_more"):
		_change_flames(1)
	elif event.is_action_pressed("flame_less"):
		_change_flames(-1)
	elif event.is_action_pressed("ui_accept"):
		_confirm()
	elif event.is_action_pressed("ui_cancel"):
		_cancel()
	else:
		return
	get_viewport().set_input_as_handled()


func _move_choice(step: int) -> void:
	if TargetRules.hits_all(_skill):
		return
	_chosen = wrapi(_chosen + step, 0, _candidates.size())
	_refresh()


func _change_flames(step: int) -> void:
	_flames = clampi(_flames + step, 0, _max_flames)
	_refresh()


func _confirm() -> void:
	hide()
	done.emit(BotChoice.new(_skill_id, _candidates[_chosen].index, _flames))


func _cancel() -> void:
	hide()
	done.emit(null)


func _refresh() -> void:
	var targets: Array[int] = []
	if TargetRules.hits_all(_skill):
		for unit: Unit in _candidates:
			targets.append(unit.index)
		_title.text = "%s: all" % _skill.display_name
	else:
		targets.append(_candidates[_chosen].index)
		_title.text = "%s: %s" % [_skill.display_name, _candidates[_chosen].display_name]
	_flame_text.text = "Flames %d" % _flames
	changed.emit(targets, _flames)


# Names each button's key or gamepad button, e.g. "+ (E)" or "+ (RB)".
func _name_keys() -> void:
	for button: Button in _key_buttons:
		var text_and_action: Array = _key_buttons[button]
		button.text = "%s (%s)" % [text_and_action[0], InputPrompts.name_of(String(text_and_action[1]))]


func _make_button(text: String, action: String, on_press: Callable) -> Button:
	var button := Button.new()
	_key_buttons[button] = [text, action]
	# Keyboard and gamepad use the keys above; buttons are for the mouse.
	button.focus_mode = Control.FOCUS_NONE
	button.pressed.connect(on_press)
	return button
