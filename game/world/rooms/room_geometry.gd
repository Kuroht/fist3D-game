# The room shell's walls, floor and stonework. Each floor's room sets its own
# three materials here and every part of the shell picks the right one by
# its group: "floor_surface", "wall_surface" or "trim_surface".
# @tool so the editor shows the floor's own materials too.
@tool
class_name RoomGeometry
extends Node3D

@export var floor_material: Material:
	set(value):
		floor_material = value
		_apply_materials()
@export var wall_material: Material:
	set(value):
		wall_material = value
		_apply_materials()
## Pillars, door frame, stairs and the front lip.
@export var trim_material: Material:
	set(value):
		trim_material = value
		_apply_materials()


func _ready() -> void:
	_apply_materials()


func _apply_materials() -> void:
	if not is_inside_tree():
		return
	var by_group: Dictionary[String, Material] = {
		"floor_surface": floor_material,
		"wall_surface": wall_material,
		"trim_surface": trim_material,
	}
	for group_name: String in by_group:
		if by_group[group_name] == null:
			continue
		for node: Node in get_tree().get_nodes_in_group(group_name):
			if is_ancestor_of(node):
				(node as CSGPrimitive3D).material = by_group[group_name]
