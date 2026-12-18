# Someone strolling around a floor of the tower: a resident monster or a
# visiting adventurer. Walks to a random spot, waits a moment, picks another.
# Only for show: where they walk has no effect on the rules.
class_name Wanderer
extends Node3D

## The part of the floor they may walk on (x and z, in room space).
const AREA_MIN := Vector2(-6.0, -3.2)
const AREA_MAX := Vector2(6.0, 2.4)

## World units per second.
var walk_speed: float = 1.0
## Seconds to stand still between walks (random between these).
var pause_min: float = 0.8
var pause_max: float = 3.0

var _sprite: PixelSprite3D
var _target: Vector3
var _pause_left: float = 0.0


## Puts the sprite on its feet here. Adventurer sheets walk (CharacterSprite3D);
## monster sheets just bob and turn.
func setup(sprite: PixelSprite3D) -> void:
	_sprite = sprite
	_sprite.layers = 2  # characters are on layer 2 so floor decals skip them
	add_child(_sprite)
	_pause_left = randf_range(0.0, pause_max)
	_target = position


func _process(delta: float) -> void:
	if _pause_left > 0.0:
		_pause_left -= delta
		_show_movement(Vector2.ZERO, delta)
		if _pause_left <= 0.0:
			_target = random_spot()
		return
	var to_target := _target - position
	to_target.y = 0.0
	var step := walk_speed * delta
	if to_target.length() <= step:
		position = _target
		_pause_left = randf_range(pause_min, pause_max)
		return
	var direction := to_target.normalized()
	position += direction * step
	_show_movement(Vector2(direction.x, direction.z), delta)


func _show_movement(direction: Vector2, delta: float) -> void:
	if _sprite is CharacterSprite3D:
		(_sprite as CharacterSprite3D).show_movement(direction, delta)
	elif absf(direction.x) > 0.01:
		# Monster sheets are drawn facing right (towards the party in battle).
		_sprite.flip_h = direction.x < 0.0


static func random_spot() -> Vector3:
	return Vector3(randf_range(AREA_MIN.x, AREA_MAX.x), 0.0, randf_range(AREA_MIN.y, AREA_MAX.y))
