# Stages one of the floor's fights in the room: steps the explorer out,
# zooms the camera in, plays the battle, and on a loss follows the climb's
# rule (sim/climb.gd): rest and try again, or on the expedition, go home.
# Returns true once it is won, false if the party went home.
class_name FightRunner
extends RefCounted

const BATTLE_STAGE := preload("res://game/battle/battle_stage.tscn")
## The camera moves in this close for battles.
const BATTLE_CAMERA_DISTANCE := 16.0  # far enough for a full party of tall heroes
const CAMERA_MOVE_SECONDS := 0.6


static func run(room: Node3D, foe_ids: Array[String], battle_spot: Marker3D, player: Player, camera: DioramaCamera, autoplay: bool) -> bool:
	player.set_exploring(false)
	var explore_distance := camera.distance
	var explore_track := Audio.current_track
	Audio.play_music("boss" if _has_boss(foe_ids) else "battle")
	_move_camera(room, camera, BATTLE_CAMERA_DISTANCE)
	while true:
		var stage := BATTLE_STAGE.instantiate() as BattleStage
		room.add_child(stage)
		stage.global_position = battle_spot.global_position
		stage.autoplay = autoplay
		camera.follow(stage.camera_focus)
		stage.start(Session.state, foe_ids, Session.rng)
		var won: bool = await stage.finished
		stage.queue_free()
		if won:
			break
		if not Climb.lose_fight(Session.state):
			return false
	Audio.play_music(explore_track)
	Climb.win_fight(Session.state)
	camera.follow(player)
	_move_camera(room, camera, explore_distance)
	player.set_exploring(true)
	return true


static func _has_boss(foe_ids: Array[String]) -> bool:
	for foe_id: String in foe_ids:
		if Content.data().foe(foe_id).boss:
			return true
	return false


static func _move_camera(room: Node3D, camera: DioramaCamera, distance: float) -> void:
	var tween := room.create_tween()
	tween.tween_property(camera, "distance", distance, CAMERA_MOVE_SECONDS).set_trans(Tween.TRANS_SINE)
