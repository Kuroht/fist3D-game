# Stages one of the floor's fights in the room: steps the explorer out,
# zooms the camera in, plays the battle, and on a loss rests the party and
# tries again (the climb's rule, sim/climb.gd). Returns once it is won.
class_name FightRunner
extends RefCounted

const BATTLE_STAGE := preload("res://game/battle/battle_stage.tscn")
## The camera moves in this close for battles.
const BATTLE_CAMERA_DISTANCE := 14.0
const CAMERA_MOVE_SECONDS := 0.6


static func run(room: Node3D, foe_ids: Array[String], battle_spot: Marker3D, player: Player, camera: DioramaCamera, autoplay: bool) -> void:
	player.set_exploring(false)
	var explore_distance := camera.distance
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
		Climb.lose_fight(Session.state)
	Climb.win_fight(Session.state)
	camera.follow(player)
	_move_camera(room, camera, explore_distance)
	player.set_exploring(true)


static func _move_camera(room: Node3D, camera: DioramaCamera, distance: float) -> void:
	var tween := room.create_tween()
	tween.tween_property(camera, "distance", distance, CAMERA_MOVE_SECONDS).set_trans(Tween.TRANS_SINE)
