# The row of portraits at the top: who acts now, who is still to act this
# round, and (after a divider) the order for next round.
class_name TurnOrderBar
extends HBoxContainer

const PARTY_COLOR := Color(0.2, 0.32, 0.5, 0.9)
const FOE_COLOR := Color(0.5, 0.18, 0.16, 0.9)
const ACTOR_BORDER := Color(1.0, 0.56, 0.48)  # rose, the theme's accent


func _ready() -> void:
	add_theme_constant_override("separation", 4)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func show_order(battle: Battle) -> void:
	for child: Node in get_children():
		child.queue_free()
	if battle.actor != null:
		add_child(_portrait(battle.actor, true))
	for unit_index: int in battle.turns_this_round():
		add_child(_portrait(battle.units[unit_index], false))
	add_child(BattleIcons.make_label("  Next ", 14))
	for unit_index: int in battle.turns_next_round():
		var portrait := _portrait(battle.units[unit_index], false)
		portrait.modulate = Color(1, 1, 1, 0.6)
		add_child(portrait)


func _portrait(unit: Unit, is_actor: bool) -> PanelContainer:
	var frame := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = FOE_COLOR if unit.is_foe() else PARTY_COLOR
	style.set_corner_radius_all(3)
	style.set_content_margin_all(2)
	if is_actor:
		style.set_border_width_all(2)
		style.border_color = ACTOR_BORDER
	frame.add_theme_stylebox_override("panel", style)
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var picture := BattleIcons.make_rect(UnitArt.portrait(unit), 2)
	# Same box for every unit, so wide monsters and tall heroes line up.
	picture.custom_minimum_size = Vector2(48, 48) if is_actor else Vector2(36, 36)
	frame.add_child(picture)
	frame.tooltip_text = unit.display_name
	return frame
