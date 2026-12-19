# One fighter on the battle stage: its 3D model (or its sprite, for units
# not yet in 3D), its blob shadow, and the small animations that play its
# events (lunge, hit flash, shatter, knock-out).
# It only shows things; the numbers live in the sim's Unit.
class_name BattleUnitView
extends Node3D

const BLOB_SHADOW := preload("res://game/art/decals/blob_shadow.png")
const SHATTERED_TINT := Color(0.62, 0.78, 1.0)
const CHARGING_TINT := Color(1.0, 0.62, 0.55)
const KNOCKED_OUT_TINT := Color(0.42, 0.38, 0.44)
## How long an attacker holds its swing at the target before stepping back:
## a model holds for its whole attack animation, up to SWING_HOLD_MAX.
const SWING_HOLD := 0.35
const SWING_HOLD_MAX := 1.4
## How far through a cast animation the spell goes off.
const SPELL_RELEASE := 0.6
## How far through a shot (bow release, throw) the missile leaves.
const SHOT_RELEASE := 0.45
## How far 3D models turn from their foes towards the camera, so faces show.
const TOWARDS_CAMERA := 0.6

var unit: Unit
## What is drawn: a ToonCharacter or a PixelSprite3D. Both have `flash`.
var _body: Node3D
var _model: ToonCharacter
var _sprite: PixelSprite3D
## Where the unit stands; lunges start and end here.
var _home: Vector3
## A slow pulse while the player is pointing at this unit.
var _target_tween: Tween


func setup(battle_unit: Unit, home: Vector3) -> void:
	unit = battle_unit
	_home = home
	position = home
	if CharacterLooks.has_look(unit.art):
		_add_model()
	else:
		_add_sprite()
	add_child(_make_blob_shadow())


# The party stands on the right and faces the foes on the left, turned a
# little towards the camera (TOWARDS_CAMERA).
func _add_model() -> void:
	_model = ToonCharacter.create(unit.art, Session.party_level())
	_body = _model
	add_child(_model)
	_model.face(Vector2(1.0 if unit.is_foe() else -1.0, TOWARDS_CAMERA))
	_model.play("ready")


func _add_sprite() -> void:
	var grid := UnitArt.frame_grid(unit)
	if UnitArt.is_hero(unit):
		_sprite = CharacterSprite3D.new()
	else:
		_sprite = PixelSprite3D.new()
		_sprite.idle_fps = randf_range(2.0, 3.0)
	_sprite.texture = UnitArt.texture(unit)
	_sprite.hframes = grid.x
	_sprite.vframes = grid.y
	_sprite.layers = 2  # characters are on layer 2 so floor decals skip them
	_body = _sprite
	add_child(_sprite)
	if _sprite is CharacterSprite3D:
		(_sprite as CharacterSprite3D).face(CharacterSprite3D.Facing.LEFT)


## The point just above the head, for numbers and markers.
func head_position() -> Vector3:
	return global_position + Vector3.UP * (UnitArt.height(unit) + 0.15)


## The middle of the body, for messages that shouldn't cover the numbers.
func body_position() -> Vector3:
	return global_position + Vector3.UP * UnitArt.height(unit) * 0.5


## Steps toward a point, swings, and steps back (an attack). `action` is
## "attack", or "spin" for a cut through every enemy (if the look has one).
func lunge_toward(point: Vector3, action: String = "attack") -> void:
	if not _has_action(action):
		action = "attack"
	var direction := point - position
	direction.y = 0.0
	var forward := _home + direction.normalized() * 0.8
	_play(action)
	var tween := create_tween()
	tween.tween_property(self, "position", forward, 0.13).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	if _model != null:
		# Let the swing play out before stepping back (it was cut off before).
		tween.tween_interval(clampf(_model.action_length(action) - 0.13, SWING_HOLD, SWING_HOLD_MAX))
	tween.tween_property(self, "position", _home, 0.2).set_ease(Tween.EASE_IN_OUT).set_trans(Tween.TRANS_QUAD)
	await tween.finished
	_play("ready")


## What this unit shoots for a move instead of stepping up ("arrow",
## "spear"), or "" (see CharacterLooks' `shots`).
func shot_for(skill_id: String) -> String:
	if not CharacterLooks.has_look(unit.art):
		return ""
	var shots: Dictionary = CharacterLooks.LOOKS[unit.art].get("shots", {})
	return str(shots.get(skill_id, ""))


## Shoots or throws from where it stands; returns as the missile leaves.
func shoot() -> void:
	if _model == null:
		await hop()
		return
	var action := "shoot" if _has_action("shoot") else "attack"
	_play(action)
	_back_to_ready_after(action)
	await get_tree().create_timer(clampf(_model.action_length(action) * SHOT_RELEASE, 0.2, SWING_HOLD_MAX)).timeout


## A move used in place (guarding, an item, Appraise): plays its own pose if
## the look has one, else the hop with a cast.
func perform(action: String) -> void:
	if not _has_action(action):
		await hop()
		return
	_play(action)
	_back_to_ready_after(action)
	await get_tree().create_timer(clampf(_model.action_length(action) * 0.5, SWING_HOLD, SWING_HOLD_MAX)).timeout


## Cheers after a won fight (models only; knocked-out heroes stay down).
func cheer() -> void:
	if _model != null and unit.is_alive():
		_play("cheer")


func _has_action(action: String) -> bool:
	return _model != null and _model.has_action(action)


## Casts a spell in place: a model plays its cast and returns once the spell
## goes off (partway through), so the damage lands then; sprites hop.
func cast_spell() -> void:
	if _model == null:
		await hop()
		return
	_play("cast")
	_back_to_ready_after("cast")
	await get_tree().create_timer(clampf(_model.action_length("cast") * SPELL_RELEASE, SWING_HOLD, SWING_HOLD_MAX)).timeout


## A small hop in place (healing, defending; spells for sprites).
func hop() -> void:
	_play("cast")
	var tween := create_tween()
	tween.tween_property(self, "position", _home + Vector3.UP * 0.25, 0.1).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "position", _home, 0.12).set_ease(Tween.EASE_IN)
	await tween.finished
	_back_to_ready_after("cast")


## Flashes white and shakes; harder for weak hits.
func show_hit(heavy: bool) -> void:
	_body.set("flash", 1.0)
	create_tween().tween_property(_body, "flash", 0.0, 0.3)
	_play("hit")
	_back_to_ready_after("hit")
	var strength := 0.14 if heavy else 0.07
	var shake := create_tween()
	for step: int in 4:
		var side := 1.0 if step % 2 == 0 else -1.0
		shake.tween_property(_body, "position:x", side * strength, 0.04)
	shake.tween_property(_body, "position:x", 0.0, 0.04)


func show_knock_out() -> void:
	if _model != null:
		await _fall_model()
		return
	if unit.is_foe():
		# Enemies melt away.
		var tween := create_tween()
		tween.tween_property(_sprite, "flash", 1.0, 0.1)
		tween.tween_property(_sprite, "scale", Vector3(1.4, 0.0, 1.0), 0.3).set_ease(Tween.EASE_IN)
		await tween.finished
		visible = false
	else:
		# Heroes slump, darkened, and can be brought back with a tonic.
		_sprite.modulate = KNOCKED_OUT_TINT
		create_tween().tween_property(_sprite, "scale", Vector3(1.0, 0.8, 1.0), 0.2)


# Models play their fall; foes then flash and sink away, heroes stay down, darkened.
func _fall_model() -> void:
	_model.play("fall")
	await get_tree().create_timer(minf(_model.action_length("fall"), 1.0)).timeout
	if unit.is_foe():
		var tween := create_tween()
		tween.tween_property(_model, "flash", 1.0, 0.1)
		tween.tween_property(_model, "scale", Vector3(1.0, 0.01, 1.0), 0.25).set_ease(Tween.EASE_IN)
		await tween.finished
		visible = false
	else:
		_model.tint = KNOCKED_OUT_TINT


func show_revive() -> void:
	if _model != null:
		_model.tint = Color.WHITE
		_model.play("ready")
		return
	_sprite.modulate = Color.WHITE
	create_tween().tween_property(_sprite, "scale", Vector3.ONE, 0.2)


## Starts or stops a slow white pulse while this unit is the chosen target.
func set_targeted(targeted: bool) -> void:
	if _target_tween != null:
		_target_tween.kill()
		_target_tween = null
	_body.set("flash", 0.0)
	if targeted:
		_target_tween = create_tween().set_loops()
		_target_tween.tween_property(_body, "flash", 0.35, 0.35)
		_target_tween.tween_property(_body, "flash", 0.0, 0.35)


## Matches the tint to the unit's state: shattered, winding up, or knocked out.
func sync_state() -> void:
	if not unit.is_alive():
		return
	var tint := Color.WHITE
	if unit.is_shattered():
		tint = SHATTERED_TINT
	elif unit.charge_move != "":
		tint = CHARGING_TINT
	if _model != null:
		_model.tint = tint
	else:
		_sprite.modulate = tint


# Sprites have no actions; only models play them.
func _play(action: String) -> void:
	if _model != null:
		_model.play(action)


# Once a one-off action ends, the model goes back to its battle stance
# (unless something else started meanwhile).
func _back_to_ready_after(action: String) -> void:
	if _model == null:
		return
	await get_tree().create_timer(_model.action_length(action)).timeout
	if is_instance_valid(_model) and _model.current_action() == action and unit.is_alive():
		_model.play("ready")


func _make_blob_shadow() -> Decal:
	var shadow := Decal.new()
	shadow.texture_albedo = BLOB_SHADOW
	shadow.size = Vector3(0.9, 0.6, 0.55)
	shadow.modulate = Color(1, 1, 1, 0.55)
	shadow.cull_mask = 1  # only the floor, not the sprites on layer 2
	return shadow
