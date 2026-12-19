# One floor of the tower. While climbing, it places the floor's next group of
# monsters, the chest and the stairs, plays the floor's conversations, and
# moves on when the party climbs the stairs. The rules (fight order, chest,
# Sefa joining, resting) are in sim/climb.gd; this only puts them on screen.
# In tower mode (set by the TowerScreen) the same room shows the floor being
# run instead: its residents, adventurers and use, through FloorLife.
# Every floor's room inherits room_shell.tscn, which has this script.
class_name Room
extends Node3D

## Which floor of the tower this room is (0 = Mossy cellar).
@export var floor_index: int = 0
## A room of the expedition's tower. One room serves all of its floors, so
## floor_index comes from the save, and nodes in the group "only_on_floor_N"
## show on floor N only.
@export var expedition_room: bool = false
## Conversation the first time the party arrives here ("" = none).
@export var arrival_talk: String = ""
## Conversation just before the tower's final fight, the boss's ("" = none).
@export var last_fight_talk: String = ""
## Conversation after the tower's final fight ("" = none).
@export var cleared_talk: String = ""

## Set before the room enters the tree: show the floor being run, not climbed.
var tower_mode: bool = false
## The floor's residents and adventurers (tower mode only).
var life: FloorLife = null
## The bot plays the party's turns ("--autoplay", and tests).
var autoplay_battles: bool = DebugArgs.has("autoplay")
## True while a fight, conversation or move between floors is going on.
var _busy: bool = false
## The floor's fights still to win, by fight index (one per chamber).
var _encounters: Dictionary[int, Encounter] = {}
## The gate out of each fight's chamber, by fight index.
var _gates: Dictionary[int, MapGate] = {}
## How many chambers the floor map has (FloorMap).
var chamber_count: int = 1
var _chest: Chest = null
## Made in _ready, and only when climbing (the tower screen has its own HUD).
var _hud: RoomHud

@onready var _player: Player = $Player
@onready var _camera: DioramaCamera = $DioramaCamera
@onready var _battle_spot: Marker3D = $BattleSpot
## Where the monsters of a fight stand in their chamber (from its centre).
const FIGHT_OFFSET := Vector3(2.5, 0.0, 0.5)
const AREA_SIGN_HEIGHT := 2.2
## The end cards with the JS rules (the prototype's words).
const JS_CLAIM_CARD: Array = ["The tower is yours.", ["Every floor you climbed is now a floor you run."], "Run the tower"]
const JS_ENDING_CARD: Array = ["The bell is silent.", ["Two lamps are lit on the horizon.", "Somewhere out there, a third one should be."], "Back to Lanternspire"]


func _ready() -> void:
	if not tower_mode:
		floor_index = ClimbSkip.prepare_room(floor_index, expedition_room)
	_build_map()
	if tower_mode:
		_start_tower_mode()
		return
	PauseMenu.add_to(self)
	_hud = RoomHud.new()
	add_child(_hud)
	_show_floor_only_props()
	_player.position = _start_position()
	_place_chest()
	_place_encounters()
	($StairsUp as Area3D).body_entered.connect(_on_stairs_entered)
	_arrive.call_deferred()


# The floor as a row of chambers (FloorMap): one per fight, gates between
# them, the chest and stairs, then the sealed areas (rules v2) that tower
# rank opens. Opened straight from the
# editor (F6) or with --floor / --expedition, ClimbSkip (in _ready) has the
# bot play up to this floor first.
func _build_map() -> void:
	var floor_def := _shown_floor()
	var fight_count := floor_def.fights.size()
	var areas := _shown_areas()
	chamber_count = FloorMap.chamber_count(fight_count, areas.size())
	var stairs_at := FloorMap.stairs_chamber(fight_count)
	var wall_xs := FloorMap.build(self, chamber_count, stairs_at)
	var open_areas := 0
	for area: AreaDef in areas:
		if Areas.is_open(Session.state, area):
			open_areas += 1
	ChamberDressing.dress(self, floor_def.theme, chamber_count, stairs_at, stairs_at + 1 + open_areas)
	var tint := ChamberDressing.tint(floor_def.theme)
	for wall: int in wall_xs.size():
		# Wall 0 leads out of the arrival chamber; wall w > 0 out of fight w - 1.
		# Walls past the stairs lead into area w - stairs_at.
		var fight := wall - 1
		var area: AreaDef = areas[wall - stairs_at] if wall >= stairs_at else null
		var closed := not tower_mode and fight >= 0 and fight >= Session.state.fight_index
		if area != null:
			closed = not Areas.is_open(Session.state, area)
		var gate := MapGate.new()
		add_child(gate)
		gate.position = Vector3(wall_xs[wall], 0.0, FloorMap.ARCH_CENTER_Z)
		gate.setup(tint, closed)
		if area != null and closed:
			_add_area_sign(area, FloorMap.chamber_x(wall + 1))
		elif fight >= 0 and fight < fight_count:
			_gates[fight] = gate
	# The camera may follow along the whole row (tower mode pans to plots).
	_camera.follow_max.x += (chamber_count - 1) * FloorMap.SPACING


# A sign in the middle of a dark, sealed area: its name and when it opens.
func _add_area_sign(area: AreaDef, x: float) -> void:
	var label := BuildingLook.sign_label("%s\nOpens at tower rank %d" % [area.display_name, area.rank])
	label.position = Vector3(x, AREA_SIGN_HEIGHT, -1.0)
	add_child(label)


# The home tower's floors have sealed areas; the expedition's don't.
func _shown_areas() -> Array[AreaDef]:
	if not tower_mode and Climb.on_expedition(Session.state):
		return []
	return Areas.on_floor(Session.state, floor_index if tower_mode else Session.state.floor_index)


# In tower mode the room shows a floor of the home tower; climbing, the
# floor the save is on.
func _shown_floor() -> FloorDef:
	if tower_mode:
		return Growth.floor_at(floor_index)
	return Climb.floor_def(Session.state)


func _show_floor_only_props() -> void:
	for floor_number: int in Climb.floors(Session.state).size():
		for node: Node in get_tree().get_nodes_in_group("only_on_floor_%d" % floor_number):
			if node is Node3D and is_ancestor_of(node):
				(node as Node3D).visible = floor_number == floor_index


func _start_tower_mode() -> void:
	_player.set_exploring(false)
	life = FloorLife.new()
	var use_spot := get_node_or_null("UseSpot") as Marker3D
	life.prop_spot = use_spot.position if use_spot != null else FloorLife.DEFAULT_USE_SPOT
	life.entrance = ($Arrival as Marker3D).position
	life.place_in(self, _camera)
	life.show_floor(Session.state, floor_index)


# Where the explorer appears: where the save left them on this floor, or
# else the entrance.
func _start_position() -> Vector3:
	var arrival := ($Arrival as Marker3D).position
	# Debug: "--chamber=N" starts in the middle of chamber N (for screenshots).
	if DebugArgs.value("chamber") != "":
		return Vector3(FloorMap.chamber_x(int(DebugArgs.value("chamber"))) - 3.0, arrival.y, 2.5)
	var spot := Session.state.explore_spot
	if spot.is_empty() or spot.get("phase") != Session.state.phase or int(spot.get("floor", -1)) != floor_index:
		return arrival
	return Vector3(float(spot["x"]), arrival.y, float(spot["z"]))


# Saves with the explorer's spot, so Continue puts them back where they stood.
func _save_with_spot() -> void:
	# Local position: it still works while the room is leaving the tree, and
	# the player is a direct child of the room.
	var spot := _player.position
	Session.state.explore_spot = {"phase": Session.state.phase, "floor": floor_index, "x": spot.x, "z": spot.z}
	Session.save()


# Quitting (window closed, or Quit to title) while exploring keeps the spot.
func _notification(what: int) -> void:
	var leaving := what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_EXIT_TREE
	if leaving and not tower_mode and not _busy and _hud != null:
		_save_with_spot()


func _arrive() -> void:
	Audio.play_music("sea" if expedition_room else "climb")
	var floor_def := Climb.floor_def(Session.state)
	var place := "Floor %d" % (floor_index + 1)
	if expedition_room:
		place = "%s, floor %d" % [Content.data().expedition.display_name, floor_index + 1]
	_hud.show_floor_title(place, floor_def.display_name)
	Session.save()
	if not Growth.diving(Session.state):  # grown floors borrow a room, not its talk
		await _talk(arrival_talk)
	_show_explore_hints()
	if DebugArgs.has("start-battle"):
		start_next_fight()


## Starts the floor's next fight at once (debug and tests).
func start_next_fight() -> void:
	var next := _encounters.get(Session.state.fight_index) as Encounter
	if next != null:
		_on_encounter_triggered(next)


# Every fight still to win waits in its own chamber. The gates keep the
# party from reaching one before the one before it is won.
func _place_encounters() -> void:
	var fights := Climb.floor_def(Session.state).fights
	for fight: int in range(Session.state.fight_index, fights.size()):
		var encounter := Encounter.new()
		encounter.setup(fights[fight].foe_ids)
		encounter.fight_index = fight
		add_child(encounter)
		encounter.position = Vector3(FloorMap.chamber_x(FloorMap.fight_chamber(fight)), 0.0, 0.0) + FIGHT_OFFSET
		encounter.triggered.connect(_on_encounter_triggered)
		_encounters[fight] = encounter


func _place_chest() -> void:
	if not Climb.has_chest(Session.state):
		return
	_chest = Chest.new()
	add_child(_chest)
	_chest.global_position = ($ChestSpot as Marker3D).global_position
	_chest.show_open(Climb.chest_opened(Session.state))
	_chest.touched.connect(_on_chest_touched)


func _on_encounter_triggered(encounter: Encounter) -> void:
	if _busy or encounter.fight_index != Session.state.fight_index:
		return
	_busy = true
	if Climb.is_final_fight(Session.state):
		# The monsters are still standing there while they speak.
		await _talk(last_fight_talk)
	encounter.set_active(false)
	ClimbSkip.apply_fight_options(Session.state)
	_hud.prompts.show_hints([])  # the battle has its own controls
	# The battle is staged in the middle of the monsters' chamber.
	_battle_spot.position.x = FloorMap.chamber_x(FloorMap.fight_chamber(encounter.fight_index))
	var won := await FightRunner.run(self, encounter.foe_ids, _battle_spot, _player, _camera, autoplay_battles)
	if not won:
		await _retreat()
		return
	var tower_beaten := Climb.floor_cleared(Session.state) and Climb.is_last_floor(Session.state)
	if tower_beaten and cleared_talk != "":
		# The beaten boss stays standing to speak (the Warden hands over the tower).
		encounter.visible = true
		await _talk(cleared_talk)
	encounter.queue_free()
	_encounters.erase(encounter.fight_index)
	# Rules v2: the first time Tobin awakens a cheat past his first, the party notices.
	if not tower_beaten and Cheats.known(Session.state).size() > 1:
		await _talk("awakening")
	if _gates.has(encounter.fight_index):
		_gates[encounter.fight_index].open()
	if tower_beaten:
		await _finish_climb()
		return
	_save_with_spot()
	_show_explore_hints()
	_busy = false


func _on_chest_touched() -> void:
	if _busy or Climb.chest_opened(Session.state):
		return
	if not Climb.floor_cleared(Session.state):
		_hud.show_message("The chest won't budge while monsters are about.")
		return
	var found := Climb.open_chest(Session.state)
	_chest.show_open(true)
	Audio.play_sound("chest")
	_hud.show_message("Found " + ChestText.describe(found) + ".")
	_save_with_spot()


func _on_stairs_entered(body: Node3D) -> void:
	if _busy or not body is Player:
		return
	if not Climb.floor_cleared(Session.state):
		_hud.show_message("Monsters block the stairs.")
		return
	if Climb.is_last_floor(Session.state):
		return
	_busy = true
	Climb.go_up(Session.state)
	Session.state.explore_spot = {}  # the next floor starts at its entrance
	Session.save()
	Session.go_to_current_floor()


# Lost on the expedition: the party is already home in the save.
func _retreat() -> void:
	Session.save()
	_hud.show_message("The party retreats to Lanternspire.")
	await get_tree().create_timer(2.0).timeout
	Session.go_to_current_floor()


# The claim: the key light flares, the card says the tower is yours, and
# the game moves on to running it (Session opens the tower screen).
func _finish_climb() -> void:
	var was_expedition := Climb.on_expedition(Session.state)
	var was_dive := Growth.diving(Session.state)
	Climb.finish(Session.state)
	Session.save()
	_player.set_frozen(true)
	var key_light := get_node_or_null("KeyLight") as Light3D
	if key_light != null:
		var tween := create_tween()
		tween.tween_property(key_light, "light_energy", key_light.light_energy * 3.0, 1.2)
		tween.tween_property(key_light, "light_energy", key_light.light_energy * 1.5, 1.0)
		await tween.finished
	if was_dive:
		_show_end_card(StoryList.GROWTH_CARD)
	elif was_expedition:
		_show_end_card(StoryList.ENDING_CARD if Session.state.cheats else JS_ENDING_CARD)
	else:
		_show_end_card(StoryList.CLAIM_CARD if Session.state.cheats else JS_CLAIM_CARD)
	await _hud.end_card_closed
	Session.go_to_current_floor()


# An end card from [title, lines, button] (StoryList has the v2 ones).
func _show_end_card(card: Array) -> void:
	var lines: Array[String] = []
	lines.assign(card[1])
	_hud.show_end_card(str(card[0]), lines, str(card[2]))


# Plays a conversation the first time only, with the explorer standing still.
# The rules v2 story (StoryList) plays with the cheats on, the JS one without.
func _talk(talk_id: String) -> void:
	var conversation := StoryList.talk(talk_id, Session.state.cheats)
	if conversation == null or not Climb.see_talk(Session.state, talk_id):
		return
	if DebugArgs.has("skip-talk"):
		return
	_player.set_frozen(true)
	_hud.prompts.show_hints([["ui_accept", "Next"]])
	await _hud.dialogue.play(conversation)
	_show_explore_hints()
	_player.set_frozen(false)


func _show_explore_hints() -> void:
	_hud.prompts.show_hints([[InputPrompts.move_name, "Move"], ["pause", "Pause"]])
