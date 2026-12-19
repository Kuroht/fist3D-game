# The hero walking around a room. Moves with the keyboard (WASD / arrows),
# the gamepad (left stick / d-pad), or by clicking the floor with the mouse.
# A CharacterBody3D is Godot's node for something that moves under code
# control and slides along walls instead of passing through them.
class_name Player
extends CharacterBody3D

## World units per second.
@export var walk_speed: float = 3.2
## Click-to-walk stops this close to the clicked point.
@export var arrive_distance: float = 0.12

## Tobin's 3D model; it turns to where he walks and plays walk or idle.
var _model: ToonCharacter

## Where a mouse click asked us to walk to. null = no click target.
var _click_target: Variant = null


func _ready() -> void:
	_model = ToonCharacter.create("tobin", Session.party_level())
	_model.name = "Model"
	add_child(_model)


## Hides and freezes the explorer while a battle is staged, and brings it back.
func set_exploring(exploring: bool) -> void:
	visible = exploring
	set_frozen(not exploring)


## Stops walking but stays visible (during conversations).
func set_frozen(frozen: bool) -> void:
	set_physics_process(not frozen)
	set_process_unhandled_input(not frozen)
	_click_target = null
	if frozen:
		_model.show_movement(Vector2.ZERO, 0.0)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("walk_to_click"):
		var point: Variant = _floor_point_under_mouse()
		if point != null:
			_click_target = point


func _physics_process(delta: float) -> void:
	var direction := _input_direction()
	velocity = Vector3(direction.x, 0.0, direction.y) * walk_speed
	var position_before := global_position
	move_and_slide()
	# Give up on a click target we can't reach (we're pushing into a wall).
	if _click_target != null and global_position.distance_to(position_before) < walk_speed * delta * 0.2:
		_click_target = null
	_model.show_movement(direction, delta)


# Keyboard and gamepad win over a click target. Returns x = right, y = towards camera.
func _input_direction() -> Vector2:
	var direction := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if direction != Vector2.ZERO:
		_click_target = null
		return direction
	if _click_target == null:
		return Vector2.ZERO
	var target: Vector3 = _click_target
	var to_target := Vector2(target.x - global_position.x, target.z - global_position.z)
	if to_target.length() <= arrive_distance:
		_click_target = null
		return Vector2.ZERO
	return to_target.normalized()


# Where the mouse ray hits the floor (y = 0), or null if it doesn't.
func _floor_point_under_mouse() -> Variant:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return null
	var mouse := get_viewport().get_mouse_position()
	var floor_plane := Plane(Vector3.UP, 0.0)
	return floor_plane.intersects_ray(camera.project_ray_origin(mouse), camera.project_ray_normal(mouse))
