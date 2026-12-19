# Lists Tobin's cheats (rules v2, see sim/cheats.gd) in the pause menu:
# each one's name and what it does, plus the level the next one awakens at.
class_name CheatList
extends VBoxContainer

const NAME_COLOR := Color(0.55, 0.85, 1.0)
const NOTE_COLOR := Color(0.85, 0.78, 0.74)


## Rebuilds the list from the save (called each time the pause menu opens).
func refresh(state: GameState) -> void:
	for child: Node in get_children():
		child.queue_free()
	if state == null or not state.cheats:
		hide()
		return
	show()
	add_child(BattleIcons.make_title("Tobin's cheats", 26))
	for pair: Array in Cheats.known(state):
		var name_label := BattleIcons.make_label(str(pair[0]), 18)
		name_label.add_theme_color_override("font_color", NAME_COLOR)
		add_child(name_label)
		var text_label := BattleIcons.make_label(str(pair[1]), 15)
		text_label.add_theme_color_override("font_color", NOTE_COLOR)
		text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		add_child(text_label)
	var next_level := _next_unlock_level(state)
	if next_level > 0:
		var next_label := BattleIcons.make_label("Another awakens at level %d." % next_level, 15)
		next_label.add_theme_color_override("font_color", NOTE_COLOR)
		add_child(next_label)


# The party level of the next cheat still asleep, or 0 if all are awake.
func _next_unlock_level(state: GameState) -> int:
	for entry: Array in Cheats.LIST:
		if int(entry[1]) > state.level:
			return int(entry[1])
	return 0
