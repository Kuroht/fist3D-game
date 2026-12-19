# Makes a chunky chibi body slimmer without breaking its animations: each
# vertex is pulled in towards the bones that move it (only across the bone,
# never along it), so arms, legs and the torso get thinner while lengths,
# joints and the big chibi head stay as they were.
class_name BodySlim
extends RefCounted

## Bones left at their own width (name starts).
const KEEP: Array[String] = ["head", "hand", "wrist"]

## Slimmed meshes by source mesh and amount, so each is made once.
static var _cache: Dictionary = {}


## `amount` is the width kept: 0.8 makes limbs and torso 20% thinner.
static func slim(body: MeshInstance3D, amount: float) -> void:
	if body.skin == null:
		return
	var key := [body.mesh, amount]
	if not _cache.has(key):
		_cache[key] = _slimmed(body, amount)
	body.mesh = _cache[key]


static func _slimmed(body: MeshInstance3D, amount: float) -> ArrayMesh:
	var squeezes := _squeezes(body, amount)
	var result := ArrayMesh.new()
	for surface: int in body.mesh.get_surface_count():
		var arrays := body.mesh.surface_get_arrays(surface)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		var per_vertex := bones.size() / vertices.size()
		for vertex: int in vertices.size():
			var moved := Vector3.ZERO
			for slot: int in per_vertex:
				var weight := weights[vertex * per_vertex + slot]
				moved += squeezes[bones[vertex * per_vertex + slot]] * vertices[vertex] * weight
			vertices[vertex] = moved
		arrays[Mesh.ARRAY_VERTEX] = vertices
		MeshRebuild.add_surface(result, arrays, body.get_active_material(surface))
	return result


# For each skin bind: into the bone's space (its Y runs along the bone),
# squeeze X and Z, and back out.
static func _squeezes(body: MeshInstance3D, amount: float) -> Array[Transform3D]:
	var skeleton := body.get_node(body.skeleton) as Skeleton3D
	var squeezes: Array[Transform3D] = []
	for bind: int in body.skin.get_bind_count():
		# A bind names its bone or, from some exports, points at it by number.
		var bone_name := str(body.skin.get_bind_name(bind))
		if bone_name == "":
			bone_name = skeleton.get_bone_name(body.skin.get_bind_bone(bind))
		var width := amount
		for prefix: String in KEEP:
			if bone_name.begins_with(prefix):
				width = 1.0
		var into_bone := body.skin.get_bind_pose(bind)
		var squeeze := Transform3D(Basis.from_scale(Vector3(width, 1.0, width)), Vector3.ZERO)
		squeezes.append(into_bone.affine_inverse() * squeeze * into_bone)
	return squeezes
