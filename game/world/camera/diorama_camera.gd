# The miniature-diorama camera: narrow field of view, looking down at about
# 20 degrees, following the party smoothly, with depth of field focused on
# the party so the foreground and background blur like a tilt-shift photo.
# Every room uses this same camera scene.
class_name DioramaCamera
extends Camera3D

## The node to follow and keep in focus (usually the Player).
@export var target_path: NodePath
## How far behind the target the camera sits, in world units.
@export var distance: float = 20.0
## How steeply it looks down, in degrees.
@export var pitch_degrees: float = 20.0
## Aim this far above the target's feet (about chest height).
@export var aim_height: float = 0.8
## Aim this far behind the target (towards the back wall), so the room
## fills the frame instead of the floor's front edge.
@export var aim_behind: float = 0.0
## The camera's aim point stays inside this box (x and z), so it never
## shows past the edges of the room.
@export var follow_min: Vector2 = Vector2(-3.0, -2.0)
@export var follow_max: Vector2 = Vector2(3.0, 2.0)
## Higher = snappier following.
@export var follow_speed: float = 4.0
## Depth of field: things this much nearer or farther than the target blur.
@export var near_sharp_range: float = 2.5
@export var far_sharp_range: float = 2.5

var _target: Node3D
var _aim_point: Vector3


func _ready() -> void:
	_target = get_node_or_null(target_path) as Node3D
	if _target != null:
		_aim_point = _clamped_aim(_target.global_position)
	_place_camera()


## Follows another node from now on (the battle stage during a fight).
func follow(node: Node3D) -> void:
	_target = node


func _process(delta: float) -> void:
	if _target == null:
		return
	# Frame-rate independent smoothing: move a share of the way each frame.
	var weight := 1.0 - exp(-follow_speed * delta)
	_aim_point = _aim_point.lerp(_clamped_aim(_target.global_position), weight)
	_place_camera()
	_focus_on_target()


func _clamped_aim(target_position: Vector3) -> Vector3:
	return Vector3(
		clampf(target_position.x, follow_min.x, follow_max.x),
		aim_height,
		clampf(target_position.z - aim_behind, follow_min.y, follow_max.y))


# Sits `distance` back from the aim point, raised by the pitch angle.
func _place_camera() -> void:
	var pitch := deg_to_rad(pitch_degrees)
	global_position = _aim_point + Vector3(0.0, sin(pitch), cos(pitch)) * distance
	look_at(_aim_point, Vector3.UP)


# Moves the sharp zone so the target is always in focus.
func _focus_on_target() -> void:
	var camera_attributes := attributes as CameraAttributesPractical
	if camera_attributes == null:
		return
	var focus_distance := global_position.distance_to(_target.global_position + Vector3.UP * aim_height)
	camera_attributes.dof_blur_near_distance = maxf(0.1, focus_distance - near_sharp_range)
	camera_attributes.dof_blur_far_distance = focus_distance + far_sharp_range
