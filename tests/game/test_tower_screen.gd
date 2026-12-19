# Running the tower on screen: the rooms in tower mode, who walks where, and
# the tower screen's buttons calling the sim (Tower) correctly.
extends TestCase

const TOWER_SCREEN := "res://game/tower/tower_screen.tscn"


func test_every_room_opens_in_tower_mode() -> void:
	Session.state = GameState.skip_to_tower()
	for floor_index: int in Content.data().floors.size():
		var room := (load(Session.room_path(floor_index)) as PackedScene).instantiate() as Room
		room.tower_mode = true
		_tree().root.add_child(room)
		check(room.life != null, "floor %d shows its life" % (floor_index + 1))
		check(not (room.get_node("Player") as Node3D).visible, "no explorer while running the tower")
		room.free()


func test_unplaced_residents_wait_in_the_core() -> void:
	var state := GameState.skip_to_tower()
	var warden := state.residents[0]
	check_equal(FloorLife.residents_here(state, Tower.CORE_FLOOR), [warden], "the Warden waits in the core")
	Tower.set_use(state, 1, "den")
	Tower.place_on_floor(state, warden.id, 1)
	check_equal(FloorLife.residents_here(state, 1), [warden], "posted to the fungus hall")
	check(FloorLife.residents_here(state, Tower.CORE_FLOOR).is_empty(), "the core is empty now")


func test_adventurers_only_visit_floors_with_a_use() -> void:
	var state := GameState.skip_to_tower()
	Tower.set_use(state, 0, "town")
	var forecast := Tower.forecast(state)
	check(FloorLife.adventurers_on(state, 0, forecast) > 0, "adventurers in the town")
	check_equal(FloorLife.adventurers_on(state, 1, forecast), 0, "none on an empty floor")
	check_equal(FloorLife.adventurers_on(state, Tower.CORE_FLOOR, forecast), 0, "none in the core")


func test_tower_screen_switches_floors_and_ends_the_day() -> void:
	var screen := _open_screen()
	check_equal(screen.floor_index, 0, "starts on the cellar")
	screen.hud.floor_step.emit(1)
	check_equal(screen.floor_index, 1, "up to the fungus hall")
	screen.hud.floor_step.emit(-1)
	screen.hud.floor_step.emit(-1)
	check_equal(screen.floor_index, 0, "can't go below the cellar")
	screen.end_day()
	check_equal(Session.state.day, 2, "a day passed")
	check(screen.hud.day_pop_ups.visible, "the report is showing")
	screen.hud.day_pop_ups.close()
	screen.free()


func test_use_picker_sets_the_floor_use() -> void:
	var screen := _open_screen()
	screen.hud.use_picker.open_for(Session.state, 0)
	var garden := _find_button(screen.hud.use_picker, "Garden")
	check(garden != null, "garden is offered")
	if garden != null:
		garden.pressed.emit()
	check_equal(Session.state.floor_uses[0], "garden", "the cellar is a garden")
	check(not screen.hud.use_picker.visible, "the picker closed")
	screen.free()


func test_resident_panel_summons_with_essence() -> void:
	var screen := _open_screen()
	var essence_before := Session.state.essence
	screen.hud.resident_panel.open_for(Session.state, 0)
	var gloop := _find_button(screen.hud.resident_panel, "Gloop")
	check(gloop != null and not gloop.disabled, "can afford a gloop")
	if gloop != null:
		gloop.pressed.emit()
	check_equal(Session.state.residents.size(), 2, "the Warden and a new gloop")
	check(Session.state.essence < essence_before, "essence was spent")
	screen.free()


func test_build_panel_builds_on_a_plot_and_shows_it() -> void:
	var screen := _open_screen()
	var plots_before := screen._room.life.find_children("Plot*", "", false, false).size()
	check_equal(plots_before, Buildings.plot_count(Session.state, 0), "a plot shown for each")
	screen.hud.build_panel.open_for(Session.state, 0)
	var plot_button := _find_button(screen.hud.build_panel, "Plot 1")
	check(plot_button != null, "plot 1 is listed")
	if plot_button != null:
		plot_button.pressed.emit()
	var beds := _find_button(screen.hud.build_panel, "Herb beds")
	check(beds != null and not beds.disabled, "herb beds offered and affordable")
	if beds != null:
		beds.pressed.emit()
	check_equal(Buildings.on_plot(Session.state, 0, 0), "herb_beds", "built")
	screen.free()


func test_rank_up_opens_an_area_and_can_go_and_see_it() -> void:
	var screen := _open_screen()
	Session.state.coins = 500
	Session.state.level = 6
	screen._on_rank_up()
	check(screen.hud.rank_up_card.visible, "the rank-up card shows")
	var visit := _find_button(screen.hud.rank_up_card, "Go and see the Spore grotto")
	check(visit != null, "the spore grotto is listed")
	if visit != null:
		visit.pressed.emit()
	check_equal(screen.floor_index, 1, "on the fungus hall")
	check_equal(screen.view_chamber, screen._room.chamber_count - 2, "looking at its first area")
	screen.free()


func _open_screen() -> TowerScreen:
	Session.state = GameState.skip_to_tower()
	var screen := (load(TOWER_SCREEN) as PackedScene).instantiate() as TowerScreen
	_tree().root.add_child(screen)
	return screen


func _find_button(root: Node, text_start: String) -> Button:
	for button: Button in root.find_children("*", "Button", true, false):
		if button.text.begins_with(text_start) and not button.is_queued_for_deletion():
			return button
	return null


func _tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree
