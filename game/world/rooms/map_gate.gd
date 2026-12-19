# The archway between two chambers of a floor map (FloorMap): Kenney's
# stone arch, and while the chamber's fight is unbeaten, a pile of rubble
# that blocks the way. (Bars in the arch would face sideways, out of the
# camera's sight; rubble reads from the front.) open() sinks the rubble.
class_name MapGate
extends Node3D

const OPEN_SECONDS := 0.8
## Rubble pieces: [model, z across the archway (from its middle), turn in degrees].
const RUBBLE: Array[Array] = [["rocks", -1.1, 0.0], ["stones", -0.1, 40.0], ["rocks", 0.8, 110.0], ["stones", 1.5, 200.0]]

var _rubble := Node3D.new()
var _blocker := StaticBody3D.new()


## Builds the arch facing along x (the walking direction), blocked or open.
func setup(tint: Color, closed: bool) -> void:
	var arch := KenneyProp.make("gate", tint)
	arch.rotation_degrees.y = 90.0
	add_child(arch)
	for piece: Array in RUBBLE:
		var model := KenneyProp.make(str(piece[0]), tint)
		model.position = Vector3(0.0, 0.0, float(piece[1]))
		model.rotation_degrees.y = float(piece[2])
		_rubble.add_child(model)
	add_child(_rubble)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.0, FloorMap.WALL_HEIGHT, FloorMap.ARCH_WIDTH)
	shape.shape = box
	shape.position.y = FloorMap.WALL_HEIGHT / 2.0
	_blocker.add_child(shape)
	add_child(_blocker)
	_set_closed(closed)


## The rubble sinks into the floor and the way is open.
func open() -> void:
	if not _rubble.visible:
		return
	_blocker.process_mode = Node.PROCESS_MODE_DISABLED
	Audio.play_sound("shatter", 0.7)
	var tween := create_tween()
	tween.tween_property(_rubble, "position:y", -1.6, OPEN_SECONDS).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(_set_closed.bind(false))


func _set_closed(closed: bool) -> void:
	_rubble.visible = closed
	_rubble.position.y = 0.0
	_blocker.process_mode = Node.PROCESS_MODE_INHERIT if closed else Node.PROCESS_MODE_DISABLED

