# Gives a KayKit head a softer, more anime face: bigger eyes, thin eyebrows
# in their own colour (they share the hair's colour otherwise), and can take
# off its hair (our own anime hair goes on instead) and human ears (for
# races with their own). The features are separate pieces of the head mesh,
# found by their size and colour swatch.
class_name FaceShape
extends RefCounted

const SKIN_SWATCH := Vector2i(0, 0)
const HAIR_SWATCH := Vector2i(1, 0)
const EYE_SWATCH := Vector2i(2, 0)
## A swatch no KayKit hero uses; a look's palette colours the brows there.
const BROW_SWATCH := Vector2i(7, 3)
## Pieces smaller than this (model units) are features, not hair or skin
## (tall enough for eyes after they are made bigger).
const FEATURE_SIZE := Vector2(0.3, 0.26)
## Narrow skin pieces this far from the middle are the ears.
const EAR_SIDE := 0.3
const EAR_WIDTH := 0.25

## Reshaped heads by source mesh and face, so each is made once.
static var _cache: Dictionary = {}


## face: "eyes" (Vector2, how much wider and taller), "brows" (thickness kept,
## 0..1), "bald" (take the hair off), "human_ears" (false takes them off).
static func apply(head: MeshInstance3D, face: Dictionary) -> void:
	var key := [head.mesh, face]
	if not _cache.has(key):
		_cache[key] = _reshaped(head, face)
	head.mesh = _cache[key]


## The skull: the box around the skin of the head's big pieces (model units).
static func skull(head: MeshInstance3D) -> AABB:
	var arrays := head.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var result := AABB()
	var found := false
	for piece: PackedInt32Array in MeshPieces.find(arrays):
		var box := MeshPieces.box(vertices, piece)
		if _is_feature(box) or _is_ear(box):
			continue
		for vertex: int in piece:
			if _swatch(arrays, vertex) != SKIN_SWATCH:
				continue
			result = result.expand(vertices[vertex]) if found else AABB(vertices[vertex], Vector3.ZERO)
			found = true
	return result


## The boxes around the eyes (model units).
static func eyes(head: MeshInstance3D) -> Array[AABB]:
	var arrays := head.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var result: Array[AABB] = []
	for piece: PackedInt32Array in MeshPieces.find(arrays):
		var box := MeshPieces.box(vertices, piece)
		if _swatch(arrays, piece[0]) == EYE_SWATCH and _is_feature(box):
			result.append(box)
	return result


static func _reshaped(head: MeshInstance3D, face: Dictionary) -> ArrayMesh:
	var result := ArrayMesh.new()
	for surface: int in head.mesh.get_surface_count():
		var arrays := head.mesh.surface_get_arrays(surface)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		var dropped := {}
		for piece: PackedInt32Array in MeshPieces.find(arrays):
			var box := MeshPieces.box(vertices, piece)
			var swatch := _swatch(arrays, piece[0])
			if swatch == SKIN_SWATCH and _is_ear(box):
				if not face.get("human_ears", true):
					_drop(dropped, piece)
			elif not _is_feature(box):
				if swatch == HAIR_SWATCH and face.get("bald", false):
					_drop(dropped, piece)
			elif swatch == EYE_SWATCH:
				var eye_scale: Vector2 = face.get("eyes", Vector2.ONE)
				vertices = _scaled_piece(vertices, piece, box, Vector3(eye_scale.x, eye_scale.y, 1.0))
			elif swatch == HAIR_SWATCH:
				vertices = _scaled_piece(vertices, piece, box, Vector3(0.9, float(face.get("brows", 1.0)), 1.0))
				for vertex: int in piece:
					uvs[vertex] = (Vector2(BROW_SWATCH) + Vector2(0.5, 0.5)) / Vector2(8.0, 4.0)
		if face.get("bald", false):
			# Hair can share a piece with the skin; its own triangles go too.
			for vertex: int in uvs.size():
				if Vector2i(int(uvs[vertex].x * 8.0), int(uvs[vertex].y * 4.0)) == HAIR_SWATCH:
					dropped[vertex] = true
		arrays[Mesh.ARRAY_VERTEX] = vertices
		arrays[Mesh.ARRAY_TEX_UV] = uvs
		arrays[Mesh.ARRAY_INDEX] = _kept_triangles(arrays, dropped)
		MeshRebuild.add_surface(result, arrays, head.get_active_material(surface))
	return result


static func _swatch(arrays: Array, vertex: int) -> Vector2i:
	var uv: Vector2 = (arrays[Mesh.ARRAY_TEX_UV] as PackedVector2Array)[vertex]
	return Vector2i(int(uv.x * 8.0), int(uv.y * 4.0))


static func _is_ear(box: AABB) -> bool:
	return absf(box.get_center().x) > EAR_SIDE and box.size.x < EAR_WIDTH


static func _is_feature(box: AABB) -> bool:
	return box.size.x <= FEATURE_SIZE.x and box.size.y <= FEATURE_SIZE.y


static func _drop(dropped: Dictionary, piece: PackedInt32Array) -> void:
	for vertex: int in piece:
		dropped[vertex] = true


static func _kept_triangles(arrays: Array, dropped: Dictionary) -> PackedInt32Array:
	var indices := PackedInt32Array()
	if arrays[Mesh.ARRAY_INDEX] != null:
		indices = arrays[Mesh.ARRAY_INDEX]
	if indices.is_empty():
		indices = PackedInt32Array(range((arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()))
	var kept := PackedInt32Array()
	for corner: int in range(0, indices.size(), 3):
		if not (dropped.has(indices[corner]) or dropped.has(indices[corner + 1]) or dropped.has(indices[corner + 2])):
			kept.append_array([indices[corner], indices[corner + 1], indices[corner + 2]])
	return kept


# Grows or shrinks a piece around its middle. Returns the changed copy
# (packed arrays are copied when passed, so changes in here wouldn't stick).
static func _scaled_piece(vertices: PackedVector3Array, piece: PackedInt32Array, box: AABB, scale: Vector3) -> PackedVector3Array:
	var middle := box.get_center()
	for vertex: int in piece:
		vertices[vertex] = middle + (vertices[vertex] - middle) * scale
	return vertices
