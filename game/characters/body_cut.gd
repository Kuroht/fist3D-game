# A base body under an outfit would poke through the clothes, so we keep
# only its head and neck: the triangles that the head or neck bone moves.
class_name BodyCut
extends RefCounted

const KEPT_BONES: Array[String] = ["Head", "neck_01"]

## Cut meshes by source mesh, so each body is only cut once.
static var _cache: Dictionary = {}


## Replaces the mesh of `body` with its head-and-neck part.
static func keep_head(body: MeshInstance3D) -> void:
	if not _cache.has(body.mesh):
		_cache[body.mesh] = _cut(body)
	body.mesh = _cache[body.mesh]


static func _cut(body: MeshInstance3D) -> ArrayMesh:
	var kept_binds := _head_binds(body)
	var cut := ArrayMesh.new()
	for surface: int in body.mesh.get_surface_count():
		var arrays := body.mesh.surface_get_arrays(surface)
		var triangles := _head_triangles(arrays, kept_binds)
		if triangles.is_empty():
			continue
		arrays[Mesh.ARRAY_INDEX] = triangles
		cut.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		cut.surface_set_material(cut.get_surface_count() - 1, body.get_active_material(surface))
	return cut


# The mesh's bone numbers are its skin's binds; a bind names its bone or,
# from glTF, points at it by number.
static func _head_binds(body: MeshInstance3D) -> Array[int]:
	var skeleton := body.get_node(body.skeleton) as Skeleton3D
	var kept: Array[int] = []
	for bind: int in body.skin.get_bind_count():
		var bone_name := str(body.skin.get_bind_name(bind))
		if bone_name == "":
			bone_name = skeleton.get_bone_name(body.skin.get_bind_bone(bind))
		if KEPT_BONES.has(bone_name):
			kept.append(bind)
	return kept


# A triangle stays when at least two corners are moved mostly by a kept bone.
static func _head_triangles(arrays: Array, kept_binds: Array[int]) -> PackedInt32Array:
	var vertex_count := (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
	var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
	var per_vertex := bones.size() / vertex_count
	var indices := PackedInt32Array()
	if arrays[Mesh.ARRAY_INDEX] != null:
		indices = arrays[Mesh.ARRAY_INDEX]
	if indices.is_empty():
		# A surface without an index list draws its vertices in order.
		indices = PackedInt32Array(range(vertex_count))
	var kept := PackedInt32Array()
	for corner: int in range(0, indices.size(), 3):
		var head_corners := 0
		for offset: int in 3:
			if kept_binds.has(_strongest_bone(indices[corner + offset], bones, weights, per_vertex)):
				head_corners += 1
		if head_corners >= 2:
			kept.append_array([indices[corner], indices[corner + 1], indices[corner + 2]])
	return kept


static func _strongest_bone(vertex: int, bones: PackedInt32Array, weights: PackedFloat32Array, per_vertex: int) -> int:
	var best := 0
	for slot: int in per_vertex:
		if weights[vertex * per_vertex + slot] > weights[vertex * per_vertex + best]:
			best = slot
	return bones[vertex * per_vertex + best]
