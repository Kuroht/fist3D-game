# The right panel while running the tower: what tomorrow will bring, shown
# before the player ends the day (sim: Tower.forecast), and the tower's rank.
class_name ForecastPanel
extends PanelContainer

signal rank_up_pressed

const WIDTH := 270.0

var rank_up_button := Button.new()
var _lines := VBoxContainer.new()
var _rank_lines := VBoxContainer.new()


func _ready() -> void:
	custom_minimum_size.x = WIDTH
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 6)
	layout.add_child(_lines)
	layout.add_child(HSeparator.new())
	layout.add_child(_rank_lines)
	rank_up_button.text = "Rank up"
	rank_up_button.pressed.connect(func() -> void: rank_up_pressed.emit())
	layout.add_child(rank_up_button)
	add_child(layout)


func show_forecast(state: GameState, forecast: Forecast) -> void:
	_clear(_lines)
	_add(_lines, "Tomorrow", 22, Color(1.0, 0.85, 0.5))
	_add(_lines, "Adventurers: %d" % forecast.visitors, 18)
	_add(_lines, TowerText.MOOD_TEXT[forecast.mood], 14, _mood_color(forecast.mood))
	_add(_lines, "Danger %d   Comfort %d" % [forecast.danger, forecast.comfort], 16, Color(0.85, 0.85, 0.9))
	_add(_lines, "+%d coins (gate fees %d)" % [forecast.coins, forecast.visitors], 16)
	for entry: Array in [[forecast.essence, "essence"], [forecast.xp, "experience"], [forecast.tonics, "tonics"], [forecast.forge, "forge"]]:
		if int(entry[0]) > 0:
			_add(_lines, "+%d %s" % [entry[0], entry[1]], 16)
	_show_rank(state)


# Rank-ups need party level too: the hero always fights.
func _show_rank(state: GameState) -> void:
	_clear(_rank_lines)
	_add(_rank_lines, "Tower rank %d: %d residents a floor" % [state.rank, Tower.slots(state)], 16, Color(0.8, 0.85, 1.0))
	var next := Tower.next_rank(state)
	if next == null:
		_add(_rank_lines, "Highest rank.", 14, Color(0.7, 0.7, 0.75))
		rank_up_button.hide()
		return
	_add(_rank_lines, "Next: party level %d and %d coins" % [next.need_level, next.cost], 14, Color(0.8, 0.8, 0.85))
	rank_up_button.show()
	rank_up_button.disabled = not Tower.can_rank_up(state)


static func _mood_color(mood: String) -> Color:
	match mood:
		Forecast.MOOD_KEEN:
			return Color(0.6, 1.0, 0.6)
		Forecast.MOOD_SCARED:
			return Color(1.0, 0.55, 0.45)
	return Color(0.85, 0.85, 0.7)


static func _clear(box: VBoxContainer) -> void:
	for child: Node in box.get_children():
		child.queue_free()


func _add(box: VBoxContainer, text: String, font_size: int, color: Color = Color.WHITE) -> void:
	var label := BattleIcons.make_label(text, font_size)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = WIDTH - 24.0
	label.modulate = color
	box.add_child(label)
