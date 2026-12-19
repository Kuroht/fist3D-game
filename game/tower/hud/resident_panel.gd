# Pop-up for the tower's monsters: summon new ones with essence, post them
# to the floor on screen, take them off, or bring one along in the party.
# Every button calls the sim (Tower) and redraws, so costs stay up to date.
class_name ResidentPanel
extends TowerCard

## The state changed (a summon or a move).
signal changed

var _state: GameState
var _floor_index: int = 0


func open_for(state: GameState, floor_index: int) -> void:
	_state = state
	_floor_index = floor_index
	_redraw()
	open()


func _redraw() -> void:
	start("Residents")
	_add_summons()
	add_part(HSeparator.new())
	begin_scroll(minf(360.0, 62.0 * _state.residents.size()) + 10.0)
	_add_residents()
	end_scroll()
	add_button("Done").pressed.connect(close)


func _add_summons() -> void:
	add_line("Summon with essence (you have %d):" % _state.essence, 16, Color(1.0, 0.85, 0.5))
	var row := HBoxContainer.new()
	for species: SpeciesDef in Content.data().species.values():
		if species.fixed:
			continue
		var cost := Tower.summon_cost(_state, species.id)
		var button := Button.new()
		button.text = "%s  %d" % [species.display_name, cost]
		button.tooltip_text = "%s. Likes the %s." % [species.role, TowerText.use_name(species.likes).to_lower()]
		button.disabled = _state.essence < cost
		button.pressed.connect(_summon.bind(species.id))
		row.add_child(button)
	add_part(row)


func _add_residents() -> void:
	if _state.residents.is_empty():
		add_line("No residents yet.", 15)
		return
	var floor_name := Content.data().floors[_floor_index].display_name
	for resident: Resident in _state.residents:
		var species := Content.data().species_def(resident.species)
		var growth := TowerText.growth_text(resident)
		add_line("%s: %s%s. Likes the %s." % [
			TowerText.resident_name(resident), TowerText.resident_place(_state, resident),
			", " + growth if growth != "" else "", TowerText.use_name(species.likes).to_lower()], 15)
		var row := HBoxContainer.new()
		if resident.floor_index != _floor_index and _floor_index != Tower.CORE_FLOOR:
			_add_action(row, "Post to " + floor_name, _post.bind(resident.id, _floor_index))
		if resident.floor_index != Resident.NOWHERE:
			_add_action(row, "Take off floor", _post.bind(resident.id, Resident.NOWHERE))
		if not species.fixed and resident.id != _state.ally_id:
			_add_action(row, "Join the party", _join_party.bind(resident.id))
		add_part(row)


func _add_action(row: HBoxContainer, text: String, action: Callable) -> void:
	var button := Button.new()
	button.text = text
	button.add_theme_font_size_override("font_size", BattleIcons.readable_size(14))
	button.pressed.connect(action)
	row.add_child(button)


func _summon(species_id: String) -> void:
	if Tower.summon(_state, species_id) != null:
		_after_change()


func _post(resident_id: int, floor_index: int) -> void:
	if Tower.place_on_floor(_state, resident_id, floor_index):
		_after_change()


func _join_party(resident_id: int) -> void:
	if Tower.place_in_party(_state, resident_id):
		_after_change()


func _after_change() -> void:
	changed.emit()
	_redraw()
	focus_first_button()
