# A Sprite3D set up for the HD-2D look: right pixel density, nearest
# filtering, and the shared pixel_sprite shader (billboard, lighting, alpha
# cut, shadows). Just set `texture` (and hframes/vframes for sheets).
# @tool makes it show correctly in the editor too, not only in the game.
@tool
class_name PixelSprite3D
extends Sprite3D

const SHADER := preload("res://game/world/sprites/pixel_sprite.gdshader")

@export var billboard_y: bool = true:
	set(value):
		billboard_y = value
		_update_material()
@export_range(0.0, 1.0) var normal_up_tilt: float = 0.45:
	set(value):
		normal_up_tilt = value
		_update_material()
@export_range(0.0, 16.0) var emission_energy: float = 0.0:
	set(value):
		emission_energy = value
		_update_material()
## Frames per second to loop through the sheet's first row while idle. 0 = off.
@export var idle_fps: float = 0.0

## 0 = normal, 1 = fully white. Tween this for hit flashes.
var flash: float = 0.0:
	set(value):
		flash = value
		var shader_material := material_override as ShaderMaterial
		if shader_material != null:
			shader_material.set_shader_parameter("flash", value)

var _idle_time: float = 0.0


func _ready() -> void:
	pixel_size = PixelArt.PIXEL_SIZE
	texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	# Draw from the bottom edge, so the node's position is where the feet are.
	centered = true
	_update_feet_offset()
	texture_changed.connect(_update_feet_offset)
	frame_changed.connect(_update_feet_offset)
	_update_material()


func _process(delta: float) -> void:
	if idle_fps <= 0.0 or Engine.is_editor_hint():
		return
	_idle_time += delta * idle_fps
	frame = int(_idle_time) % hframes


func _update_feet_offset() -> void:
	if texture == null:
		return
	offset.y = texture.get_height() / float(vframes) / 2.0


# Each sprite gets its own copy of the material, because the texture and
# settings differ per sprite.
func _update_material() -> void:
	if not is_inside_tree():
		return
	var shader_material := material_override as ShaderMaterial
	if shader_material == null:
		shader_material = ShaderMaterial.new()
		shader_material.shader = SHADER
		material_override = shader_material
	shader_material.set_shader_parameter("texture_albedo", texture)
	shader_material.set_shader_parameter("billboard", billboard_y)
	shader_material.set_shader_parameter("normal_up_tilt", normal_up_tilt)
	shader_material.set_shader_parameter("emission_energy", emission_energy)
