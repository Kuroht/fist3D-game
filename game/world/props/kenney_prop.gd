# Places one of the Kenney models (CC0, game/art/models/kenney/) at our
# world's scale, re-skinned with kenney_pixel.gdshader so it matches the
# pixel-art rooms. Usage: KenneyProp.make("barrel", tint).
class_name KenneyProp
extends RefCounted

const MODEL_DIR := "res://game/art/models/kenney/"
const SHADER := preload("res://game/world/props/kenney_pixel.gdshader")
const GRAIN := preload("res://game/art/models/pixel_grain.png")
## Kenney's Mini Dungeon is 1 unit per tile; this makes a barrel about half
## a hero's height in our world (16 pixels per unit).
const MINI_SCALE := 2.5

## Model name -> [file, scale].
const MODELS: Dictionary[String, Array] = {
	"banner": ["mini_dungeon/banner.glb", MINI_SCALE],
	"barrel": ["mini_dungeon/barrel.glb", MINI_SCALE],
	"chair": ["mini_dungeon/chair.glb", MINI_SCALE],
	"column": ["mini_dungeon/column.glb", 4.6],  # floor to ceiling
	"pot": ["mini_dungeon/pot.glb", MINI_SCALE],
	"rocks": ["mini_dungeon/rocks.glb", MINI_SCALE],
	"stones": ["mini_dungeon/stones.glb", MINI_SCALE],
	"table": ["mini_dungeon/table.glb", MINI_SCALE],
	"trap": ["mini_dungeon/trap.glb", MINI_SCALE],
	"wood_structure": ["mini_dungeon/wood-structure.glb", 4.0],
	"wood_support": ["mini_dungeon/wood-support.glb", 4.0],
	"shield_round": ["mini_dungeon/shield-round.glb", MINI_SCALE],
	"shield_rectangle": ["mini_dungeon/shield-rectangle.glb", MINI_SCALE],
	"spear": ["mini_dungeon/weapon-spear.glb", MINI_SCALE],
	"sword": ["mini_dungeon/weapon-sword.glb", MINI_SCALE],
	"dirt": ["mini_dungeon/dirt.glb", MINI_SCALE],
	"floor_detail": ["mini_dungeon/floor-detail.glb", MINI_SCALE],
	"gate": ["modular_dungeon/gate.glb", 0.8],
	"gate_bars": ["modular_dungeon/gate-metal-bars.glb", 0.8],
	"gate_door": ["modular_dungeon/gate-door.glb", 0.8],
}

static var _materials: Dictionary[String, ShaderMaterial] = {}


## A new model, scaled and re-skinned. Add it to the tree yourself.
static func make(model_name: String, tint: Color = Color.WHITE) -> Node3D:
	var entry: Array = MODELS[model_name]
	var model := (load(MODEL_DIR + str(entry[0])) as PackedScene).instantiate() as Node3D
	model.name = model_name.to_pascal_case()
	model.scale = Vector3.ONE * float(entry[1])
	for mesh_instance: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		mesh_instance.layers = 1  # room layer: floor decals may paint on it
		for surface: int in mesh_instance.mesh.get_surface_count():
			var original := mesh_instance.mesh.surface_get_material(surface) as BaseMaterial3D
			if original != null and original.albedo_texture != null:
				mesh_instance.set_surface_override_material(surface, _material(original.albedo_texture, tint))
	return model


# One material per colormap and tint, shared by every prop that uses them.
static func _material(colormap: Texture2D, tint: Color) -> ShaderMaterial:
	var key := "%s|%s" % [colormap.resource_path, tint.to_html()]
	if not _materials.has(key):
		var material := ShaderMaterial.new()
		material.shader = SHADER
		material.set_shader_parameter("colormap", colormap)
		material.set_shader_parameter("grain", GRAIN)
		material.set_shader_parameter("tint", tint)
		_materials[key] = material
	return _materials[key]
