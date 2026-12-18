# A room the party explores. Starts a battle when the player walks into an
# Encounter, stages it right here in the room (HD-2D style: no separate
# battle map), and hands control back afterwards.
class_name Room
extends Node3D

const BATTLE_STAGE := preload("res://game/battle/battle_stage.tscn")
## The camera moves in this close for battles (exploring uses its own distance).
const BATTLE_CAMERA_DISTANCE := 14.0

@onready var _player: Player = $Player
@onready var _camera: DioramaCamera = $DioramaCamera
## Where battles in this room are staged: the middle of the open floor.
@onready var _battle_spot: Marker3D = $BattleSpot


func _ready() -> void:
	for node: Node in find_children("*", "Encounter", true, false):
		(node as Encounter).triggered.connect(_on_encounter_triggered)
	# Debug: jump straight into the first fight (used for screenshots).
	if DebugArgs.has("start-battle"):
		var first := find_children("*", "Encounter", true, false)
		if not first.is_empty():
			_on_encounter_triggered.call_deferred(first[0] as Encounter)


func _on_encounter_triggered(encounter: Encounter) -> void:
	encounter.set_active(false)
	_player.set_exploring(false)
	var explore_distance := _camera.distance
	create_tween().tween_property(_camera, "distance", BATTLE_CAMERA_DISTANCE, 0.6).set_trans(Tween.TRANS_SINE)
	# Keep a copy of the save from before the fight, for "Try again".
	var state_before := SaveCodec.copy(Session.state)
	_apply_debug_options()
	while true:
		var stage := BATTLE_STAGE.instantiate() as BattleStage
		add_child(stage)
		stage.global_position = _battle_spot.global_position
		stage.autoplay = DebugArgs.has("autoplay")
		_camera.follow(stage.camera_focus)
		stage.start(Session.state, encounter.foe_ids, Session.rng)
		var won: bool = await stage.finished
		stage.queue_free()
		if won:
			break
		# Lost: go back to how things were before the fight and try again.
		Session.state = SaveCodec.copy(state_before)
	_camera.follow(_player)
	create_tween().tween_property(_camera, "distance", explore_distance, 0.6).set_trans(Tween.TRANS_SINE)
	_player.set_exploring(true)
	encounter.queue_free()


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
