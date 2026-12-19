# Gives a KayKit head a softer, more anime face: bigger eyes, and thin
# eyebrows in their own colour (they share the hair's colour otherwise).
# The eyes and brows are small separate pieces of the head mesh, found by
# their size and colour swatch.
class_name FaceShape
extends RefCounted

const EYE_SWATCH := Vector2i(2, 0)
const HAIR_SWATCH := Vector2i(1, 0)
## A swatch no KayKit hero uses; a look's palette colours the brows there.
const BROW_SWATCH := Vector2i(7, 3)
## Pieces smaller than this (model units) are features, not hair or skin.
const FEATURE_SIZE := Vector2(0.3, 0.2)

## Reshaped heads by source mesh and face, so each is made once.
static var _cache: Dictionary = {}


## face: "eyes" (Vector2, how much wider and taller), "brows" (thickness kept, 0..1).
static func apply(head: MeshInstance3D, face: Dictionary) -> void:
	var key := [head.mesh, face]
	if not _cache.has(key):
		_cache[key] = _reshaped(head, face)
	head.mesh = _cache[key]


static func _reshaped(head: MeshInstance3D, face: Dictionary) -> ArrayMesh:
	var result := ArrayMesh.new()
	for surface: int in head.mesh.get_surface_count():
		var arrays := head.mesh.surface_get_arrays(surface)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
		for piece: PackedInt32Array in MeshPieces.find(arrays):
			var box := MeshPieces.box(vertices, piece)
			if box.size.x > FEATURE_SIZE.x or box.size.y > FEATURE_SIZE.y:
				continue
			var swatch := Vector2i(int(uvs[piece[0]].x * 8.0), int(uvs[piece[0]].y * 4.0))
			if swatch == EYE_SWATCH:
				var eyes: Vector2 = face.get("eyes", Vector2.ONE)
				vertices = _scaled_piece(vertices, piece, box, Vector3(eyes.x, eyes.y, 1.0))
			elif swatch == HAIR_SWATCH:
				vertices = _scaled_piece(vertices, piece, box, Vector3(0.9, float(face.get("brows", 1.0)), 1.0))
				for vertex: int in piece:
					uvs[vertex] = (Vector2(BROW_SWATCH) + Vector2(0.5, 0.5)) / Vector2(8.0, 4.0)
		arrays[Mesh.ARRAY_VERTEX] = vertices
		arrays[Mesh.ARRAY_TEX_UV] = uvs
		MeshRebuild.add_surface(result, arrays, head.get_active_material(surface))
	return result


# Grows or shrinks a piece around its middle. Returns the changed copy
# (packed arrays are copied when passed, so changes in here wouldn't stick).
static func _scaled_piece(vertices: PackedVector3Array, piece: PackedInt32Array, box: AABB, scale: Vector3) -> PackedVector3Array:
	var middle := box.get_center()
	for vertex: int in piece:
		vertices[vertex] = middle + (vertices[vertex] - middle) * scale
	return vertices
