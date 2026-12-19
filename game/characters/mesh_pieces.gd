# Splits a mesh surface into its separate pieces (an eye, an eyebrow, the
# hair): vertices joined by triangles, or sitting at the same spot (glTF
# splits a vertex where its colour or texture seam changes).
class_name MeshPieces
extends RefCounted


## Each piece as a list of vertex numbers.
static func find(arrays: Array) -> Array[PackedInt32Array]:
	var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var indices := PackedInt32Array()
	if arrays[Mesh.ARRAY_INDEX] != null:
		indices = arrays[Mesh.ARRAY_INDEX]
	if indices.is_empty():
		indices = PackedInt32Array(range(vertices.size()))
	var group: Array = range(vertices.size())  # an Array: changed in place by _join
	var by_spot := {}
	for vertex: int in vertices.size():
		var spot := vertices[vertex].snappedf(0.0001)
		if by_spot.has(spot):
			_join(group, vertex, by_spot[spot])
		else:
			by_spot[spot] = vertex
	for corner: int in range(0, indices.size(), 3):
		_join(group, indices[corner], indices[corner + 1])
		_join(group, indices[corner], indices[corner + 2])
	var pieces := {}
	for vertex: int in vertices.size():
		var root := _root(group, vertex)
		if not pieces.has(root):
			pieces[root] = []
		(pieces[root] as Array).append(vertex)
	var result: Array[PackedInt32Array] = []
	for root: int in pieces:
		result.append(PackedInt32Array(pieces[root]))
	return result


static func box(vertices: PackedVector3Array, piece: PackedInt32Array) -> AABB:
	var result := AABB(vertices[piece[0]], Vector3.ZERO)
	for vertex: int in piece:
		result = result.expand(vertices[vertex])
	return result


# Union-find: each vertex points towards its group's first vertex.
static func _root(group: Array, vertex: int) -> int:
	while group[vertex] != vertex:
		group[vertex] = group[group[vertex]]
		vertex = group[vertex]
	return vertex


static func _join(group: Array, first: int, second: int) -> void:
	group[_root(group, first)] = _root(group, second)
