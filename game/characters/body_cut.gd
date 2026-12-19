# A base body under an outfit would poke through the clothes, so we keep
# only the parts the outfit leaves bare (head, forearms, hands): the
# triangles moved mostly by those bones.
class_name BodyCut
extends RefCounted

## Cut meshes by source mesh and kept bones, so each body is only cut once.
static var _cache: Dictionary = {}


## Replaces the mesh of `body` with the part moved by bones whose names
## start with one of `bone_prefixes` (e.g. "hand" keeps both hands).
static func keep_bones(body: MeshInstance3D, bone_prefixes: Array) -> void:
	var key := [body.mesh, bone_prefixes]
	if not _cache.has(key):
		_cache[key] = _cut(body, bone_prefixes)
	body.mesh = _cache[key]


static func _cut(body: MeshInstance3D, bone_prefixes: Array) -> ArrayMesh:
	var kept_binds := _kept_binds(body, bone_prefixes)
	var cut := ArrayMesh.new()
	for surface: int in body.mesh.get_surface_count():
		var arrays := body.mesh.surface_get_arrays(surface)
		var triangles := _kept_triangles(arrays, kept_binds)
		if triangles.is_empty():
			continue
		arrays[Mesh.ARRAY_INDEX] = triangles
		# Extra custom channels (from some exports) need format flags to be
		# rebuilt; the toon look doesn't use them, so they are dropped.
		for channel: int in [Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_CUSTOM1, Mesh.ARRAY_CUSTOM2, Mesh.ARRAY_CUSTOM3]:
			arrays[channel] = null
		cut.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		cut.surface_set_material(cut.get_surface_count() - 1, body.get_active_material(surface))
	return cut


# The mesh's bone numbers are its skin's binds; a bind names its bone or,
# from glTF, points at it by number.
static func _kept_binds(body: MeshInstance3D, bone_prefixes: Array) -> Array[int]:
	var skeleton := body.get_node(body.skeleton) as Skeleton3D
	var kept: Array[int] = []
	for bind: int in body.skin.get_bind_count():
		var bone_name := str(body.skin.get_bind_name(bind))
		if bone_name == "":
			bone_name = skeleton.get_bone_name(body.skin.get_bind_bone(bind))
		for prefix: String in bone_prefixes:
			if bone_name.begins_with(prefix):
				kept.append(bind)
				break
	return kept


# A triangle stays when at least two corners are moved mostly by a kept bone.
static func _kept_triangles(arrays: Array, kept_binds: Array[int]) -> PackedInt32Array:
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
		var kept_corners := 0
		for offset: int in 3:
			if kept_binds.has(_strongest_bone(indices[corner + offset], bones, weights, per_vertex)):
				kept_corners += 1
		if kept_corners >= 2:
			kept.append_array([indices[corner], indices[corner + 1], indices[corner + 2]])
	return kept


static func _strongest_bone(vertex: int, bones: PackedInt32Array, weights: PackedFloat32Array, per_vertex: int) -> int:
	var best := 0
	for slot: int in per_vertex:
		if weights[vertex * per_vertex + slot] > weights[vertex * per_vertex + best]:
			best = slot
	return bones[vertex * per_vertex + best]
