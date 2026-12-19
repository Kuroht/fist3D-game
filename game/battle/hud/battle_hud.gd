# Everything drawn over the battle: turn order (top), enemy tags (under each
# enemy), the action menu (bottom left), party and flames (bottom right),
# messages, damage numbers and the result card. Built in code so each part
# stays a small script of its own.
class_name BattleHud
extends CanvasLayer

const SCREEN_MARGIN := 16
const POPUP_RISE := 44.0

var _battle: Battle
var _views: Dictionary[int, BattleUnitView] = {}
var _camera: Camera3D
var _foe_tags: Dictionary[int, FoeTag] = {}
var _hero_tags: Array[HeroTag] = []

var _turn_order := TurnOrderBar.new()
var _round_label := BattleIcons.make_label("", 16)
## The expedition's bell: how long until it tolls (hidden elsewhere).
var _bell_label := BattleIcons.make_label("", 18)
var _banner := PanelContainer.new()
var _banner_label := BattleIcons.make_label("", 22)
var _command_menu := CommandMenu.new()
var _target_prompt := TargetPrompt.new()
var _party_panel := PartyPanel.new()
var _flame_meter := FlameMeter.new()
var _result_panel := ResultPanel.new()
## Holds the enemy tags and floating numbers, under the menus.
var _world_layer := Control.new()


func _ready() -> void:
	_world_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_add(_world_layer, Control.PRESET_FULL_RECT)
	_add(_turn_order, Control.PRESET_CENTER_TOP)
	var corner := VBoxContainer.new()
	corner.add_child(_round_label)
	corner.add_child(_bell_label)
	_bell_label.hide()
	_add(corner, Control.PRESET_TOP_LEFT)
	_banner.add_child(_banner_label)
	_banner.hide()
	_add(_banner, Control.PRESET_CENTER_TOP, 84)
	_add(_command_menu, Control.PRESET_BOTTOM_LEFT)
	_add(_target_prompt, Control.PRESET_CENTER_BOTTOM)
	var party_corner := VBoxContainer.new()
	party_corner.alignment = BoxContainer.ALIGNMENT_END
	party_corner.add_child(_flame_meter)
	party_corner.add_child(_party_panel)
	_add(party_corner, Control.PRESET_BOTTOM_RIGHT)
	_add(_result_panel, Control.PRESET_CENTER)
	_target_prompt.changed.connect(_on_targets_changed)
	_party_panel.row_clicked.connect(_target_prompt.pick_unit)


func setup(battle: Battle, views: Dictionary[int, BattleUnitView], camera: Camera3D) -> void:
	_battle = battle
	_views = views
	_camera = camera
	_party_panel.setup(battle)
	for unit: Unit in battle.units:
		if unit.is_foe():
			var tag := FoeTag.new()
			_world_layer.add_child(tag)
			tag.setup(views[unit.index], camera)
			tag.clicked.connect(_target_prompt.pick_unit)
			_foe_tags[unit.index] = tag
		else:
			# A name under each hero, so the stage says who is who.
			var hero_tag := HeroTag.new()
			_world_layer.add_child(hero_tag)
			hero_tag.setup(views[unit.index], camera)
			_hero_tags.append(hero_tag)
	_flame_meter.show_flames(battle.flames)


## Lets the player pick an action, a target and flames for the acting hero.
func choose_action(battle: Battle) -> BotChoice:
	while true:
		_command_menu.open(battle)
		var skill_id: String = await _command_menu.skill_chosen
		_command_menu.hide()
		_target_prompt.open(battle, skill_id)
		var choice: BotChoice = await _target_prompt.done
		_on_targets_changed([], 0)
		if choice != null:
			return choice
	return null


func show_turn(battle: Battle) -> void:
	_turn_order.show_order(battle)
	_party_panel.set_active(-1 if battle.actor.is_foe() else battle.actor.index)
	_set_active_hero(-1 if battle.actor.is_foe() else battle.actor.index)
	_flame_meter.show_flames(battle.flames)


func hide_turn() -> void:
	_party_panel.set_active(-1)
	_set_active_hero(-1)


func _set_active_hero(unit_index: int) -> void:
	for hero_tag: HeroTag in _hero_tags:
		hero_tag.set_active(hero_tag.unit_index == unit_index)


## The round number and, on the expedition, the bell's countdown. Returns
## true when the bell tolls at the start of the next round.
func show_round(round_number: int, bell_tolls: bool) -> bool:
	_round_label.text = "Round %d" % round_number
	_bell_label.visible = bell_tolls
	if not bell_tolls:
		return false
	# The bell rings as every third round begins (Battle.TOLL_EVERY).
	var rounds_left := Battle.TOLL_EVERY - round_number % Battle.TOLL_EVERY
	if rounds_left == 1:
		_bell_label.text = "Bell tolls next round: Defend!"
		_bell_label.modulate = Color(1.0, 0.55, 0.4)
		return true
	_bell_label.text = "Bell in %d rounds" % rounds_left
	_bell_label.modulate = Color(0.75, 0.85, 1.0)
	return false


## Shows a message under the turn order for a moment, and waits for it.
func announce(text: String, seconds: float) -> void:
	show_action(text)
	await get_tree().create_timer(seconds).timeout
	_banner.hide()


## Shows what is happening ("Tobin: Fire Ball") until the next message.
func show_action(text: String) -> void:
	_banner_label.text = text
	_banner.show()
	_banner.reset_size()
	_banner.position.x = (_banner.get_parent_area_size().x - _banner.size.x) / 2.0


## A number or word that floats up from a point in the room and fades.
func popup(world_point: Vector3, text: String, color: Color, big: bool = false) -> void:
	var label := BattleIcons.make_label(text, 34 if big else 24)
	label.modulate = color
	_world_layer.add_child(label)
	label.position = _camera.unproject_position(world_point) - label.get_minimum_size() / 2.0
	var tween := label.create_tween()
	tween.tween_property(label, "position:y", label.position.y - POPUP_RISE, 0.8).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.35).set_delay(0.55)
	tween.tween_callback(label.queue_free)


func change_hp(unit_index: int, delta: int) -> void:
	_party_panel.change_hp(unit_index, delta)
	if _foe_tags.has(unit_index):
		_foe_tags[unit_index].change_hp(delta)


func mark_hit(unit_index: int, weak: bool) -> void:
	if weak and _foe_tags.has(unit_index):
		_foe_tags[unit_index].mark_weak_hit()


func show_shattered(unit_index: int) -> void:
	if _foe_tags.has(unit_index):
		_foe_tags[unit_index].show_shattered()


## Shows the sim's real numbers (after the animation guessed along the way).
func sync(battle: Battle) -> void:
	_party_panel.sync(battle)
	for unit_index: int in _foe_tags:
		_foe_tags[unit_index].sync(battle.units[unit_index])
	_flame_meter.show_flames(battle.flames)


func show_result(end_event: BattleEvent, won: bool, state: GameState) -> void:
	_banner.hide()
	_turn_order.hide()
	if won:
		Audio.play_sound("level_up" if end_event.level_ups > 0 else "victory")
		_result_panel.show_victory(end_event, state)
	else:
		Audio.play_sound("defeat")
		_result_panel.show_defeat(Climb.on_expedition(state))
	await _result_panel.closed


func close_result() -> void:
	_result_panel.close()


func _on_targets_changed(target_indices: Array[int], flames: int) -> void:
	for unit_index: int in _views:
		_views[unit_index].set_targeted(target_indices.has(unit_index))
	for unit_index: int in _foe_tags:
		_foe_tags[unit_index].set_targeted(target_indices.has(unit_index))
	_flame_meter.show_flames(_battle.flames, flames)


# Adds a part pinned to a corner or edge of the screen; it grows away from it.
func _add(control: Control, preset: Control.LayoutPreset, top_margin: int = SCREEN_MARGIN) -> void:
	add_child(control)
	control.set_anchors_and_offsets_preset(preset, Control.PRESET_MODE_MINSIZE, SCREEN_MARGIN)
	_grow_away_from_edge(control)
	if preset == Control.PRESET_CENTER_TOP:
		control.offset_top = top_margin


# Controls pinned right or bottom must grow left or up as their content
# grows; centred ones grow both ways.
static func _grow_away_from_edge(control: Control) -> void:
	control.grow_horizontal = _grow_for(control.anchor_left, control.anchor_right)
	control.grow_vertical = _grow_for(control.anchor_top, control.anchor_bottom)


static func _grow_for(anchor_start: float, anchor_end: float) -> Control.GrowDirection:
	if anchor_start != anchor_end:
		return Control.GROW_DIRECTION_BOTH  # stretched across the screen
	if anchor_start == 0.5:
		return Control.GROW_DIRECTION_BOTH
	if anchor_start == 1.0:
		return Control.GROW_DIRECTION_BEGIN
	return Control.GROW_DIRECTION_END
