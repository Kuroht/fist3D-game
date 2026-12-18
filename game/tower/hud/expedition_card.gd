# Pop-up before setting out for the expedition: the tower, its rule, its
# floors and what a loss means. ask() waits for the answer.
class_name ExpeditionCard
extends TowerCard

signal answered(go: bool)


## True if the player chose to set out.
func ask(state: GameState) -> bool:
	var expedition := Content.data().expedition
	start(expedition.display_name)
	add_line("A drowned tower out at sea. Its bell has rung since the lamps went out.", 17)
	add_line("Its rule: " + expedition.rule, 16, Color(1.0, 0.75, 0.5))
	var floor_names: Array[String] = []
	for floor_def: FloorDef in expedition.floors:
		floor_names.append(floor_def.display_name)
	add_line("Floors: " + ", ".join(floor_names), 15, Color(0.8, 0.85, 0.9))
	add_line("The party is level %d with gear %d. If they fall, they come home and can set out again later." % [state.level, state.gear], 15, Color(0.8, 0.8, 0.85))
	add_button("Set out").pressed.connect(func() -> void: _answer(true))
	add_button("Not yet").pressed.connect(func() -> void: _answer(false))
	open()
	var go: bool = await answered
	return go


func close() -> void:
	# Cancel (Esc) counts as "not yet".
	if visible:
		super()
		answered.emit(false)


func _answer(go: bool) -> void:
	hide()
	closed.emit()
	answered.emit(go)
