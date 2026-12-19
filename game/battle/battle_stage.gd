# Plays one battle inside the room. sim/battle/Battle decides everything;
# this node places the fighters, asks the player (or the bot) for each party
# turn, and hands every event to the BattleEventPlayer to animate.
class_name BattleStage
extends Node3D

signal finished(won: bool)

## Pause before an enemy acts, so the player can see whose turn it is.
const ENEMY_THINK_SECONDS := 0.45
## Space between fighters on the same side.
const ROW_SPACING := 1.5
## A side never spreads deeper than this, so a fourth fighter (the party's
## monster) still fits on screen.
const MAX_SIDE_DEPTH := 3.0

## The bot plays the party's turns (debug, screenshots and tests).
var autoplay: bool = false
var battle: Battle
var views: Dictionary[int, BattleUnitView] = {}

var _bot_rng := Rng.new(7)
var _event_player: BattleEventPlayer

@onready var hud: BattleHud = $BattleHud
## What the room camera looks at during the fight: a little left of centre,
## so the action menu in the bottom-left corner covers nobody.
@onready var camera_focus: Marker3D = $CameraFocus


func start(state: GameState, foe_ids: Array[String], rng: Rng) -> void:
	prepare(state, foe_ids, rng)
	_run.call_deferred()


## Sets up the fighters and the HUD without starting the fight (tests use this).
func prepare(state: GameState, foe_ids: Array[String], rng: Rng) -> void:
	battle = Battle.new(state, foe_ids, rng, Climb.bell_tolls(state), Climb.foe_depth(state))
	_place_units()
	hud.setup(battle, views, get_viewport().get_camera_3d())
	_event_player = BattleEventPlayer.new(self)


func _run() -> void:
	await hud.announce("Monsters!", 0.9)
	while not battle.is_over():
		await _event_player.play_all(battle.advance())
		if battle.actor == null:
			break
		hud.show_turn(battle)
		var events: Array[BattleEvent] = []
		if battle.actor.is_foe():
			await get_tree().create_timer(ENEMY_THINK_SECONDS).timeout
			events = battle.foe_act()
		else:
			var choice := await _choose_party_action()
			events = battle.act(choice.skill_id, choice.target_index, choice.flames)
		hud.hide_turn()
		await _event_player.play_all(events)
	var won := battle.result == Battle.RESULT_WIN
	if won:
		for view: BattleUnitView in views.values():
			if not view.unit.is_foe():
				view.cheer()
	if autoplay:
		print("Battle over (%s) at frame %d" % [battle.result, Engine.get_process_frames()])
		get_tree().create_timer(3.0).timeout.connect(hud.close_result)
	await hud.show_result(_event_player.end_event, won, battle.state)
	finished.emit(won)


func _choose_party_action() -> BotChoice:
	if autoplay:
		await get_tree().create_timer(0.3).timeout
		return BotPolicy.choose(battle, true, _bot_rng)
	return await hud.choose_action(battle)


# Party on the right, enemies on the left, each side in a slanted row so
# nobody hides behind anybody else.
func _place_units() -> void:
	for side: String in [Unit.SIDE_PARTY, Unit.SIDE_FOES]:
		var side_units: Array[Unit] = []
		for unit: Unit in battle.units:
			if unit.side == side:
				side_units.append(unit)
		var direction := 1.0 if side == Unit.SIDE_PARTY else -1.0
		for row: int in side_units.size():
			var view := BattleUnitView.new()
			add_child(view)
			view.setup(side_units[row], _spot(row, side_units.size(), direction))
			views[side_units[row].index] = view


static func _spot(row: int, count: int, direction: float) -> Vector3:
	var spacing := ROW_SPACING if count <= 3 else MAX_SIDE_DEPTH / (count - 1)
	var depth := (row - (count - 1) / 2.0) * spacing
	# Front units stand further out, so the back ones stay visible between them.
	return Vector3(direction * (2.4 + depth * 0.9), 0.0, depth)
