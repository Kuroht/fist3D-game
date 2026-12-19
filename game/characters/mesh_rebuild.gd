# Adds a changed surface to a new mesh. Shared by the helpers that reshape
# character meshes (BodySlim, FaceShape).
class_name MeshRebuild
extends RefCounted


static func add_surface(mesh: ArrayMesh, arrays: Array, material: Material) -> void:
	# Extra custom channels (from some exports) need format flags to be
	# rebuilt; the toon look doesn't use them, so they are dropped.
	for channel: int in [Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_CUSTOM1, Mesh.ARRAY_CUSTOM2, Mesh.ARRAY_CUSTOM3]:
		arrays[channel] = null
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh.surface_set_material(mesh.get_surface_count() - 1, material)
