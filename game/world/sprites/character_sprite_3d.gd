# A walking character drawn from a sprite sheet laid out like
# game/art/characters/tobin.png: 4 frames across (stand, step, stand, step)
# and 3 rows down (facing the camera, facing away, facing right).
# Facing left reuses the right-facing row, flipped.
@tool
class_name CharacterSprite3D
extends PixelSprite3D

enum Facing { DOWN, UP, LEFT, RIGHT }

const FRAMES_PER_ROW := 4
const ROW_DOWN := 0
const ROW_UP := 1
const ROW_SIDE := 2
## Walk frames per second.
const WALK_SPEED := 8.0

var facing: Facing = Facing.DOWN
var _walk_time: float = 0.0
var _moving: bool = false


func _ready() -> void:
	hframes = FRAMES_PER_ROW
	vframes = 3
	super()


## Call every frame with the character's movement on the ground (x = right, y = towards the camera).
func show_movement(direction: Vector2, delta: float) -> void:
	_moving = direction.length() > 0.01
	if _moving:
		facing = _facing_for(direction)
		_walk_time += delta * WALK_SPEED
	else:
		_walk_time = 0.0
	var column := int(_walk_time) % FRAMES_PER_ROW if _moving else 0
	frame = _row_for(facing) * FRAMES_PER_ROW + column
	flip_h = facing == Facing.LEFT


## Shows the standing frame facing one way (used in battle).
func face(direction: Facing) -> void:
	facing = direction
	_walk_time = 0.0
	frame = _row_for(facing) * FRAMES_PER_ROW
	flip_h = facing == Facing.LEFT


# The bigger of the two directions wins, so diagonals pick a side.
func _facing_for(direction: Vector2) -> Facing:
	if absf(direction.x) > absf(direction.y):
		return Facing.RIGHT if direction.x > 0.0 else Facing.LEFT
	return Facing.DOWN if direction.y > 0.0 else Facing.UP


func _row_for(direction: Facing) -> int:
	match direction:
		Facing.UP:
			return ROW_UP
		Facing.LEFT, Facing.RIGHT:
			return ROW_SIDE
	return ROW_DOWN
