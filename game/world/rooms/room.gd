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
## Conversation the first time the party arrives here ("" = none).
@export var arrival_talk: String = ""
## Conversation just before the floor's last fight, such as the boss's ("" = none).
@export var last_fight_talk: String = ""
## Conversation after the floor's last fight ("" = none).
@export var cleared_talk: String = ""

## Camera distance for looking at the whole floor in tower mode.
const TOWER_CAMERA_DISTANCE := 25.0
## Where the floor's use prop stands, unless the room has a UseSpot marker.
const DEFAULT_USE_SPOT := Vector3(1.5, 0.0, -3.3)

## Set before the room enters the tree: show the floor being run, not climbed.
var tower_mode: bool = false
## The floor's residents and adventurers (tower mode only).
var life: FloorLife = null
## The bot plays the party's turns ("--autoplay", and tests).
var autoplay_battles: bool = DebugArgs.has("autoplay")
## True while a fight, conversation or move between floors is going on.
var _busy: bool = false
var _encounter: Encounter = null
var _chest: Chest = null
## Made in _ready, and only when climbing (the tower screen has its own HUD).
var _hud: RoomHud

@onready var _player: Player = $Player
@onready var _camera: DioramaCamera = $DioramaCamera
@onready var _battle_spot: Marker3D = $BattleSpot
@onready var _fight_spots: Array[Marker3D] = [$FightSpot1, $FightSpot2]


func _ready() -> void:
	if tower_mode:
		_start_tower_mode()
		return
	_hud = RoomHud.new()
	add_child(_hud)
	if Session.state.floor_index != floor_index or Session.state.phase != "climb":
		# Opened straight from the editor (F6) or with --floor: play up to here.
		Session.state = ClimbSkip.state_at_floor(floor_index, Session.rng)
	_player.global_position = ($Arrival as Marker3D).global_position
	_place_chest()
	_place_next_encounter()
	($StairsUp as Area3D).body_entered.connect(_on_stairs_entered)
	_arrive.call_deferred()


func _start_tower_mode() -> void:
	_player.set_exploring(false)
	life = FloorLife.new()
	var use_spot := get_node_or_null("UseSpot") as Marker3D
	life.prop_spot = use_spot.position if use_spot != null else DEFAULT_USE_SPOT
	life.entrance = ($Arrival as Marker3D).position
	add_child(life)
	life.show_floor(Session.state, floor_index)
	# Look at the middle of the floor from further back.
	var middle := Marker3D.new()
	middle.position = Vector3(0.0, 0.0, -0.5)
	add_child(middle)
	_camera.distance = TOWER_CAMERA_DISTANCE
	_camera.follow(middle)
	# Tobin's lantern is gone, so a soft light from above stands in for it.
	var overview_light := OmniLight3D.new()
	overview_light.position = Vector3(0.0, 5.0, 1.5)
	overview_light.light_color = Color(1.0, 0.9, 0.75)
	overview_light.light_energy = 0.9
	overview_light.omni_range = 14.0
	add_child(overview_light)


func _arrive() -> void:
	var floor_def := Climb.floor_def(Session.state)
	_hud.show_floor_title(floor_index + 1, floor_def.display_name)
	Session.save()
	await _talk(arrival_talk)
	if DebugArgs.has("start-battle"):
		start_next_fight()


## Starts the floor's next fight at once (debug and tests).
func start_next_fight() -> void:
	if _encounter != null:
		_on_encounter_triggered(_encounter)


func _place_next_encounter() -> void:
	var foes := Climb.next_foes(Session.state)
	if foes.is_empty():
		return
	_encounter = Encounter.new()
	_encounter.setup(foes)
	add_child(_encounter)
	var spot := _fight_spots[mini(Session.state.fight_index, _fight_spots.size() - 1)]
	_encounter.global_position = spot.global_position
	_encounter.triggered.connect(_on_encounter_triggered)


func _place_chest() -> void:
	if Climb.floor_def(Session.state).chest.is_empty():
		return
	_chest = Chest.new()
	add_child(_chest)
	_chest.global_position = ($ChestSpot as Marker3D).global_position
	_chest.show_open(Climb.chest_opened(Session.state))
	_chest.touched.connect(_on_chest_touched)


func _on_encounter_triggered(encounter: Encounter) -> void:
	if _busy:
		return
	_busy = true
	var is_last_fight := Session.state.fight_index == Climb.floor_def(Session.state).fights.size() - 1
	if is_last_fight:
		# The monsters are still standing there while they speak.
		await _talk(last_fight_talk)
	encounter.set_active(false)
	_apply_debug_options()
	await FightRunner.run(self, encounter.foe_ids, _battle_spot, _player, _camera, autoplay_battles)
	if Climb.floor_cleared(Session.state) and cleared_talk != "":
		# The beaten guardian stays standing to speak (and hand over the tower).
		encounter.visible = true
		await _talk(cleared_talk)
	encounter.queue_free()
	_encounter = null
	if Climb.floor_cleared(Session.state) and Climb.is_last_floor(Session.state):
		await _finish_climb()
		return
	_place_next_encounter()
	Session.save()
	_busy = false


func _on_chest_touched() -> void:
	if _busy or Climb.chest_opened(Session.state):
		return
	if not Climb.floor_cleared(Session.state):
		_hud.show_message("The chest won't budge while monsters are about.")
		return
	var found := Climb.open_chest(Session.state)
	_chest.show_open(true)
	_hud.show_message("Found " + ChestText.describe(found) + ".")
	Session.save()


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
	Session.save()
	Session.go_to_current_floor()


# The claim: the key light flares, the card says the tower is yours, and
# the game moves on to running it (Session opens the tower screen).
func _finish_climb() -> void:
	Climb.finish(Session.state)
	Session.save()
	_player.set_frozen(true)
	var key_light := get_node_or_null("KeyLight") as Light3D
	if key_light != null:
		var tween := create_tween()
		tween.tween_property(key_light, "light_energy", key_light.light_energy * 3.0, 1.2)
		tween.tween_property(key_light, "light_energy", key_light.light_energy * 1.5, 1.0)
		await tween.finished
	_hud.show_end_card()
	await _hud.end_card_closed
	Session.go_to_current_floor()


# Plays a conversation the first time only, with the explorer standing still.
func _talk(talk_id: String) -> void:
	if talk_id == "" or not Climb.see_talk(Session.state, talk_id):
		return
	if DebugArgs.has("skip-talk"):
		return
	_player.set_frozen(true)
	await _hud.dialogue.play(Content.data().talk[talk_id])
	_player.set_frozen(false)


# Debug: "--party-hp=0.1" and "--tonics=0" set up a fight that is hard to win
# (to see the defeat screen).
func _apply_debug_options() -> void:
	var party_hp := DebugArgs.value("party-hp")
	if party_hp != "":
		for hero_id: String in Session.state.party:
			Session.state.hp_ratio[hero_id] = float(party_hp)
	var tonics := DebugArgs.value("tonics")
	if tonics != "":
		Session.state.tonics = int(tonics)
