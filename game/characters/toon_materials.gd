# Turns a model's materials into the game's toon look: hard light bands, no
# shine, and a dark outline drawn by a second, slightly bigger back-face pass
# (the "inverted hull" trick, which works on animated meshes too).
class_name ToonMaterials
extends RefCounted

## Outline thickness in world units.
const OUTLINE_WIDTH := 0.022
const OUTLINE_COLOUR := Color(0.07, 0.04, 0.09)


## A toon copy of `source`, tinted, with its own outline pass. `mesh_scale`
## is how much the mesh is scaled in the world (the outline grows in mesh units).
static func make(source: BaseMaterial3D, tint: Color, mesh_scale: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_texture = source.albedo_texture
	material.albedo_color = source.albedo_color * tint
	material.vertex_color_use_as_albedo = false
	material.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	material.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	material.roughness = 1.0
	material.transparency = source.transparency
	material.alpha_scissor_threshold = source.alpha_scissor_threshold
	material.cull_mode = source.cull_mode
	# Emission stays on (at zero) so hit flashes only change its strength.
	material.emission_enabled = true
	material.emission = Color.WHITE
	material.emission_energy_multiplier = 0.0
	material.next_pass = _outline(mesh_scale)
	return material


# Unshaded, front faces culled, grown along the normals: only a dark rim
# around the model shows.
static func _outline(mesh_scale: float) -> StandardMaterial3D:
	var outline := StandardMaterial3D.new()
	outline.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	outline.cull_mode = BaseMaterial3D.CULL_FRONT
	outline.albedo_color = OUTLINE_COLOUR
	outline.grow = true
	outline.grow_amount = OUTLINE_WIDTH / maxf(mesh_scale, 0.0001)
	return outline
