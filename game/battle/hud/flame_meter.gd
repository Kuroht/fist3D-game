# The party's shared flame pool (up to 6). While choosing an action, the
# flames about to be spent pulse.
class_name FlameMeter
extends HBoxContainer

var _icons: Array[TextureRect] = []
var _pulse: Tween


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(BattleIcons.make_label("Flames", 16))
	for slot: int in Battle.MAX_FLAMES:
		var icon := BattleIcons.make_rect(BattleIcons.named("flame_full"))
		_icons.append(icon)
		add_child(icon)


func show_flames(have: int, spending: int = 0) -> void:
	if _pulse != null:
		_pulse.kill()
	for slot: int in _icons.size():
		var icon := _icons[slot]
		icon.texture = BattleIcons.named("flame_full" if slot < have else "flame_empty")
		icon.modulate = Color.WHITE
	if spending <= 0:
		return
	_pulse = create_tween().set_loops()
	for slot: int in range(have - spending, have):
		_pulse.parallel().tween_property(_icons[slot], "modulate", Color(1.8, 1.5, 1.0), 0.3)
	for slot: int in range(have - spending, have):
		_pulse.chain().parallel().tween_property(_icons[slot], "modulate", Color(1, 1, 1, 0.55), 0.3)
