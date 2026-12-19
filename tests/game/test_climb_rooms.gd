# The climb in the real rooms: each floor's room shows its next fight from
# the content, the chest waits for the fights, and winning moves things on.
extends TestCase

const SPEED_UP := 10.0
const TIME_LIMIT := 30.0
const CELLAR := "res://game/world/rooms/cellar/cellar_room.tscn"


func test_every_floor_has_a_room_named_after_its_theme() -> void:
	for floor_index: int in Content.data().floors.size():
		var path := Session.room_path(floor_index)
		check(ResourceLoader.exists(path), "room for floor %d at %s" % [floor_index + 1, path])
		var room := (load(path) as PackedScene).instantiate() as Room
		check_equal(room.floor_index, floor_index, path + " knows its floor")
		room.free()


func test_expedition_floors_have_a_room() -> void:
	var state := GameState.skip_to_tower()
	Climb.set_out(state)
	for floor_def: FloorDef in Content.data().expedition.floors:
		var path := Session.ROOM_PATH % [floor_def.theme, floor_def.theme]
		check(ResourceLoader.exists(path), "room for " + floor_def.display_name)


func test_room_shows_the_next_fight_from_the_content() -> void:
	var room := _open_cellar()
	var encounters := room.find_children("*", "Encounter", true, false)
	check_equal(encounters.size(), 1, "one group of monsters at a time")
	if encounters.size() == 1:
		check_equal((encounters[0] as Encounter).foe_ids, Climb.next_foes(Session.state), "the floor's next fight")
	room.free()


func test_winning_the_cellar_fight_unlocks_the_chest() -> void:
	var room := _open_cellar()
	room.autoplay_battles = true
	Engine.time_scale = SPEED_UP
	room.start_next_fight()
	var started := Time.get_ticks_msec()
	while not Climb.floor_cleared(Session.state) and Time.get_ticks_msec() - started < TIME_LIMIT * 1000.0:
		await _tree().process_frame
	Engine.time_scale = 1.0
	check(Climb.floor_cleared(Session.state), "the cellar's only fight was won")
	check(Climb.can_open_chest(Session.state), "chest can open now")
	await _tree().create_timer(1.0).timeout
	check(not room._gates[0]._rubble.visible, "the way on is open")
	room.free()


func test_floor_map_puts_each_fight_in_its_own_chamber() -> void:
	Session.new_game()
	Session.state.floor_index = 1  # the fungus hall: two fights
	Climb.arrive(Session.state)
	Session.state.seen_talks["sefa"] = true
	var room := (load(Session.room_path(1)) as PackedScene).instantiate() as Room
	_tree().root.add_child(room)
	var fights := Climb.floor_def(Session.state).fights.size()
	var encounters := room.find_children("*", "Encounter", true, false)
	check_equal(encounters.size(), fights, "every fight waits in the map")
	for node: Node in encounters:
		var encounter := node as Encounter
		var chamber := roundi(encounter.position.x / FloorMap.SPACING)
		check_equal(chamber, FloorMap.fight_chamber(encounter.fight_index), "fight %d in its chamber" % encounter.fight_index)
	var gates := room.find_children("*", "MapGate", true, false)
	var areas := Areas.on_floor(Session.state, 1).size()
	check_equal(room.chamber_count, FloorMap.chamber_count(fights, areas), "fights, stairs, then sealed areas")
	check_equal(gates.size(), room.chamber_count - 1, "an archway between each pair of chambers")
	check_equal(room._gates.size(), fights, "a gate out of each fight's chamber")
	check(room._gates[0]._rubble.visible, "blocked until the first fight is won")
	var last_gate := gates[gates.size() - 1] as MapGate
	check(last_gate._rubble.visible, "the sealed area stays shut while climbing")
	var stairs := room.get_node("StairsUp") as Node3D
	check_equal(roundi(stairs.position.x / FloorMap.SPACING), FloorMap.stairs_chamber(fights), "the stairs come after the fights")
	room.free()


func _open_cellar() -> Room:
	Session.new_game()
	# Skip the opening conversation, which waits for a key press.
	Session.state.seen_talks["intro"] = true
	var room := (load(CELLAR) as PackedScene).instantiate() as Room
	_tree().root.add_child(room)
	return room



func _tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree
