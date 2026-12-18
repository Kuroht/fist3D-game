# The strip along the top while running the tower: day, coins, essence,
# tonics, the party's level and experience, gear and tower rank.
class_name ResourceBar
extends PanelContainer

var _row := HBoxContainer.new()


func _ready() -> void:
	_row.add_theme_constant_override("separation", 22)
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(_row)


func show_state(state: GameState) -> void:
	for child: Node in _row.get_children():
		child.queue_free()
	_add_text("Day %d" % state.day, Color(1.0, 0.85, 0.5))
	_add_value("res_coins", str(state.coins), "Coins")
	_add_value("res_essence", str(state.essence), "Essence: summons monsters")
	_add_value("res_tonics", "%d/%d" % [state.tonics, Tower.MAX_TONICS], "Tonics for the party")
	_add_value("res_xp", "Lv %d  %d/%d" % [state.level, state.xp, PartyRules.xp_need(state.level)], "Party level and experience")
	_add_value("res_gear", "Gear %d  %d/%d" % [state.gear, state.forge_progress, Tower.forge_need(state)], "Gear level and forge progress")
	_add_text("Rank %d" % state.rank, Color(0.8, 0.85, 1.0))


func _add_value(icon_name: String, text: String, tooltip: String) -> void:
	var pair := HBoxContainer.new()
	pair.add_theme_constant_override("separation", 6)
	pair.tooltip_text = tooltip
	pair.add_child(BattleIcons.make_rect(BattleIcons.named(icon_name)))
	pair.add_child(BattleIcons.make_label(text, 18))
	_row.add_child(pair)


func _add_text(text: String, color: Color) -> void:
	var label := BattleIcons.make_label(text, 18)
	label.modulate = color
	_row.add_child(label)
