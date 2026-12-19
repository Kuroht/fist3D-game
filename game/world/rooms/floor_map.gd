# Turns a room into a floor map: a row of chambers, left to right, each the
# size of the room shell (16 x 9 units), joined by archways in the walls
# between them. Chamber 0 is the shell itself (where the party arrives); the
# shell's stairs, stair light and chest move to the last chamber.
#
# The layout follows the floor's fights (see Room):
#   chamber 0             arrival
#   chamber 1 .. F        one fight each, a gate on the way out
#   chamber F + 1         the chest and the stairs up
#   chamber F + 2 ..      sealed areas (rules v2), opened by tower rank
class_name FloorMap
extends RefCounted

## From one chamber's centre to the next: 16 units inside plus a 1-unit wall.
const SPACING := 17.0
## The archway in each wall between chambers (along z, the walking depth).
const ARCH_WIDTH := 3.4
const ARCH_CENTER_Z := 1.0
## The walls between chambers run as deep as the shell's side walls.
const WALL_BACK_Z := -5.5
const WALL_FRONT_Z := 6.5
const WALL_HEIGHT := 5.0
const FRONT_WALL_HEIGHT := 1.0
## Shell parts that belong to the stairs, moved to the last chamber.
const STAIR_PARTS: Array[String] = ["DoorJambLeft", "DoorJambRight", "DoorLintel", "StairFloor", "Step1", "Step2", "Step3", "StairWallLeft", "StairWallRight", "StairWallBack", "BackWall/Doorway"]
## Shell parts repeated in every chamber.
const REPEATED_PARTS: Array[String] = ["PillarLeft", "PillarRight"]


## Plots for buildings (rules v2) stand in the back half of a chamber.
const PLOT_Z := -1.6


## Which chamber a plot is in: plot 0 in the first fight's chamber, and one
## more in each open area after that (Buildings, Areas).
static func plot_chamber(fight_count: int, plot: int) -> int:
	return 1 if plot == 0 else area_chamber(fight_count, plot - 1)


static func plot_position(fight_count: int, plot: int) -> Vector3:
	return Vector3(chamber_x(plot_chamber(fight_count, plot)), 0.0, PLOT_Z)


## How many chambers a floor with this many fights and areas gets.
static func chamber_count(fight_count: int, area_count: int = 0) -> int:
	return fight_count + 2 + area_count


## The chamber with the chest and the stairs up.
static func stairs_chamber(fight_count: int) -> int:
	return fight_count + 1


## The chamber of a floor's n-th sealed area.
static func area_chamber(fight_count: int, area_number: int) -> int:
	return fight_count + 2 + area_number


## The x of a chamber's centre (chamber 0 is the shell, at 0).
static func chamber_x(chamber: int) -> float:
	return chamber * SPACING


## Which chamber a fight is in.
static func fight_chamber(fight_index: int) -> int:
	return fight_index + 1


## Widens the shell's geometry to `count` chambers and builds the walls
## between them; the stairs and chest go to `stairs_at` (the last chamber
## when -1). Returns the x of each wall between chambers (for gates).
static func build(room: Node3D, count: int, stairs_at: int = -1) -> Array[float]:
	var geometry := room.get_node("Geometry") as RoomGeometry
	var extra := (count - 1) * SPACING
	_stretch(geometry.get_node("Floor") as CSGBox3D, extra)
	_stretch(geometry.get_node("FrontLip") as CSGBox3D, extra)
	_stretch(geometry.get_node("BackWall/Wall") as CSGBox3D, extra)
	var stairs_x := chamber_x(count - 1 if stairs_at < 0 else stairs_at)
	for part: String in STAIR_PARTS:
		(geometry.get_node(part) as Node3D).position.x += stairs_x
	(geometry.get_node("RightWall") as Node3D).position.x += extra
	for node_name: String in ["StairsUp", "StairGlow", "ChestSpot"]:
		var node := room.get_node_or_null(node_name) as Node3D
		if node != null:
			node.position.x += stairs_x
	_widen_fence(room.get_node("FrontFence/Shape") as CollisionShape3D, extra)
	var wall_xs: Array[float] = []
	for chamber: int in range(1, count):
		for part: String in REPEATED_PARTS:
			var copy := geometry.get_node(part).duplicate() as Node3D
			copy.position.x += chamber_x(chamber)
			geometry.add_child(copy)
		var wall_x := chamber_x(chamber) - SPACING / 2.0
		geometry.add_child(_wall_with_arch(wall_x))
		wall_xs.append(wall_x)
	geometry.apply_materials()
	return wall_xs


# A box that grows to the right by `extra`, keeping its left edge.
static func _stretch(box: CSGBox3D, extra: float) -> void:
	box.size.x += extra
	box.position.x += extra / 2.0


static func _widen_fence(shape_node: CollisionShape3D, extra: float) -> void:
	var shape := shape_node.shape.duplicate() as BoxShape3D  # shared by every room
	shape.size.x += extra
	shape_node.shape = shape
	shape_node.position.x += extra / 2.0


# The wall between two chambers: full height behind the archway, and only
# waist-high in front of it, so the camera (looking in from the front) still
# sees into the next chamber. A Kenney arch (MapGate) frames the gap.
static func _wall_with_arch(x: float) -> Node3D:
	var combiner := CSGCombiner3D.new()
	combiner.name = "Divider"
	combiner.use_collision = true
	var arch_back := ARCH_CENTER_Z - ARCH_WIDTH / 2.0
	var arch_front := ARCH_CENTER_Z + ARCH_WIDTH / 2.0
	combiner.add_child(_wall_part(x, WALL_BACK_Z, arch_back, WALL_HEIGHT))
	combiner.add_child(_wall_part(x, arch_front, WALL_FRONT_Z, FRONT_WALL_HEIGHT))
	return combiner


static func _wall_part(x: float, from_z: float, to_z: float, height: float) -> CSGBox3D:
	var part := CSGBox3D.new()
	part.size = Vector3(1.0, height, to_z - from_z)
	part.position = Vector3(x, height / 2.0, (from_z + to_z) / 2.0)
	part.add_to_group("wall_surface")
	return part
