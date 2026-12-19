# The left panel while running the tower: the floor on screen, what it is
# used for, who works there and what it will make tomorrow.
class_name FloorPanel
extends PanelContainer

signal change_use_pressed
signal residents_pressed
signal build_pressed

const WIDTH := 290.0

var change_use_button := Button.new()
var residents_button := Button.new()
var build_button := Button.new()
var _lines := VBoxContainer.new()


func _ready() -> void:
	custom_minimum_size.x = WIDTH
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 8)
	_lines.add_theme_constant_override("separation", 4)
	layout.add_child(_lines)
	change_use_button.text = "Change use"
	change_use_button.pressed.connect(func() -> void: change_use_pressed.emit())
	residents_button.text = "Residents"
	residents_button.pressed.connect(func() -> void: residents_pressed.emit())
	build_button.text = "Build"
	build_button.pressed.connect(func() -> void: build_pressed.emit())
	layout.add_child(change_use_button)
	layout.add_child(build_button)
	layout.add_child(residents_button)
	add_child(layout)


func show_floor(state: GameState, floor_index: int, forecast: Forecast) -> void:
	for child: Node in _lines.get_children():
		child.queue_free()
	var floor_def := Content.data().floors[floor_index]
	_add("Floor %d" % (floor_index + 1), 15, Color(0.75, 0.75, 0.8))
	_add(floor_def.display_name, 24, Color(1.0, 0.85, 0.5))
	if floor_index == Tower.CORE_FLOOR:
		_show_core(state)
		return
	change_use_button.show()
	build_button.visible = Buildings.plot_count(state, floor_index) > 0
	var use := state.floor_uses[floor_index]
	_add("Good for: " + TowerText.use_name(floor_def.fits), 15, Color(0.7, 0.9, 0.7))
	_add(TowerText.use_name(use) + (" (+50%)" if use == floor_def.fits else ""), 20)
	_add(Content.data().uses[use].info, 15, Color(0.8, 0.8, 0.85))
	var here := Tower.residents_on(state, floor_index)
	_add("Residents %d/%d" % [here.size(), Tower.slots(state)], 17, Color(1.0, 0.85, 0.5))
	for resident: Resident in here:
		_add("  %s  %s" % [TowerText.resident_name(resident), TowerText.growth_text(resident)], 15)
	_show_buildings(state, floor_index)
	_add("Tomorrow: " + TowerText.yield_text(forecast.floors[floor_index]), 16, Color(0.6, 0.85, 1.0))
	if use == Tower.USE_NONE:
		_add("Give this floor a use to put it to work.", 15, Color(1.0, 0.7, 0.5))


# The floor's plots and what stands on them (rules v2).
func _show_buildings(state: GameState, floor_index: int) -> void:
	var plots := Buildings.plot_count(state, floor_index)
	if plots == 0:
		return
	var built := 0
	for plot: int in plots:
		if Buildings.on_plot(state, floor_index, plot) != "":
			built += 1
	_add("Buildings %d/%d" % [built, plots], 17, Color(1.0, 0.85, 0.5))
	for plot: int in plots:
		var building_id := Buildings.on_plot(state, floor_index, plot)
		if building_id != "":
			_add("  " + BuildingList.building(building_id).display_name, 15)


# The core has no use: it holds the guardian and residents with no floor.
func _show_core(state: GameState) -> void:
	change_use_button.hide()
	build_button.hide()
	_add("The guardian's floor. It has no use.", 15, Color(0.8, 0.8, 0.85))
	var waiting := FloorLife.residents_here(state, Tower.CORE_FLOOR)
	_add("Waiting here: %d" % waiting.size(), 17, Color(1.0, 0.85, 0.5))
	for resident: Resident in waiting:
		_add("  " + TowerText.resident_name(resident), 15)


func _add(text: String, font_size: int, color: Color = Color.WHITE) -> void:
	var label := BattleIcons.make_label(text, font_size)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.custom_minimum_size.x = WIDTH - 24.0
	label.modulate = color
	_lines.add_child(label)
