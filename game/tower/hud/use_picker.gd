# Pop-up for choosing what a floor is used for. The first use is free; a
# change costs Tower.SWAP_COST coins. The sim (Tower.set_use) has the final say.
class_name UsePicker
extends TowerCard

## The state changed (a use was set).
signal changed


func open_for(state: GameState, floor_index: int) -> void:
	var floor_def := Content.data().floors[floor_index]
	var current := state.floor_uses[floor_index]
	var cost := 0 if current == Tower.USE_NONE else Tower.SWAP_COST
	start("Use for the " + floor_def.display_name)
	add_line("Changing it costs %d coins. The first use is free." % Tower.SWAP_COST if cost > 0 else "The first use is free.", 15, Color(0.8, 0.8, 0.85))
	for use: String in Content.data().uses:
		if use == Tower.USE_NONE:
			continue
		var text := TowerText.use_name(use)
		if use == floor_def.fits:
			text += "  (good here: +50%)"
		if use == current:
			text += "  (now)"
		var button := add_button(text, use != current and state.coins >= cost)
		button.tooltip_text = Content.data().uses[use].info
		button.pressed.connect(_pick.bind(state, floor_index, use))
		add_line(Content.data().uses[use].info, 14, Color(0.75, 0.75, 0.8))
	add_button("Cancel").pressed.connect(close)
	open()


func _pick(state: GameState, floor_index: int, use: String) -> void:
	if Tower.set_use(state, floor_index, use):
		changed.emit()
	close()
