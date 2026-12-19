# One 3D character in the toon look, built from CharacterLooks: its parts
# joined on one skeleton, toon materials with an outline, scaled to its
# height, and named actions ("idle", "walk", "attack"...) to play.
# The node's position is where the feet are; it faces +Z at turn 0.
class_name ToonCharacter
extends Node3D

signal action_finished(action: String)

## Seconds to blend from one animation to the next.
const BLEND := 0.15
## How fast the character turns to face where it walks (radians per second).
const TURN_SPEED := 12.0
## Meta set on meshes that keep their own material (eye shine, blush).
const OWN_MATERIAL := "own_material"

var look_id: String = ""
## 0 = normal, 1 = glowing white. Tween this for hit flashes.
var flash: float = 0.0:
	set(value):
		flash = value
		for material: StandardMaterial3D in _materials:
			material.emission_energy_multiplier = value
## Multiplied into every colour (knocked out, shattered...).
var tint: Color = Color.WHITE:
	set(value):
		tint = value
		_apply_colours()
## Spirit form (Tobin's Two Natures): washed with a pale golden glow and a
## bright rim of light. (A see-through body muddied the face, so it stays
## solid.) Not used in battle until that rule is built.
var spirit: bool = false:
	set(value):
		spirit = value
		for material: StandardMaterial3D in _materials:
			material.rim_enabled = value
			material.rim = 1.0
			material.rim_tint = 0.0
		_apply_colours()

var _look: Dictionary
var _model := Node3D.new()
var _player: AnimationPlayer
var _materials: Array[StandardMaterial3D] = []
var _base_colours: Array[Color] = []
var _action: String = ""
var _facing_angle: float = 0.0

## Spirit form's colour wash and how much of it.
const SPIRIT_COLOUR := Color(1.0, 0.88, 0.55)
const SPIRIT_WASH := 0.35

## Animation libraries by file, so each is loaded once.
static var _libraries: Dictionary = {}


## A character with a look; `level` is the party level, for looks that
## evolve (Tobin's).
static func create(id: String, level: int = 1) -> ToonCharacter:
	var character := ToonCharacter.new()
	character.look_id = id
	character._look = CharacterLooks.look_at_level(id, level)
	return character


func _ready() -> void:
	if _look.is_empty():  # made with new() and a look_id
		_look = CharacterLooks.look_at_level(look_id, 1)
	add_child(_model)
	var skeleton := _add_parts()
	_player = _find_player(skeleton)
	_player.animation_finished.connect(_on_animation_finished)
	_set_loops()
	var longer := LongLegs.lengthen(skeleton, float(_look.get("legs", 1.0)))
	var model_scale := float(_look["height"]) / maxf(_rest_height() + longer, 0.001)
	_model.scale = Vector3.ONE * model_scale
	_model.position.y = longer * model_scale  # longer legs lift the body
	CharacterExtras.add(skeleton, _look)  # after measuring: a raised sword isn't height
	_style_meshes(model_scale)
	_model.rotation_degrees.y = float(_look["turn"])
	play("idle")


## Plays an action; looping ones repeat, others hold their last pose and
## send action_finished.
func play(action: String) -> void:
	var animation_name := str((_look["actions"] as Dictionary).get(action, ""))
	if animation_name == "" or not _player.has_animation(animation_name):
		return
	_action = action
	_player.play(animation_name, BLEND)


func current_action() -> String:
	return _action


# Each material's own colour, times the tint, washed gold in spirit form.
func _apply_colours() -> void:
	for index: int in _materials.size():
		var colour := _base_colours[index] * tint
		if spirit:
			colour = colour.lerp(SPIRIT_COLOUR, SPIRIT_WASH)
		_materials[index].albedo_color = colour


## True when this look has an animation for the action.
func has_action(action: String) -> bool:
	return _player.has_animation(str((_look["actions"] as Dictionary).get(action, "")))


## How long an action takes, in seconds (0 if this look doesn't have it).
func action_length(action: String) -> float:
	var animation_name := str((_look["actions"] as Dictionary).get(action, ""))
	if not _player.has_animation(animation_name):
		return 0.0
	return _player.get_animation(animation_name).length


## Turns to face a direction on the ground right away (x = right, y = towards the camera).
func face(direction: Vector2) -> void:
	if direction.length() > 0.01:
		_facing_angle = atan2(direction.x, direction.y)
		rotation.y = _facing_angle


## Call every frame with the movement on the ground (x = right, y = towards
## the camera): turns smoothly that way and walks, or stands idle.
func show_movement(direction: Vector2, delta: float) -> void:
	var moving := direction.length() > 0.01
	if moving:
		_facing_angle = atan2(direction.x, direction.y)
	rotation.y = lerp_angle(rotation.y, _facing_angle, minf(1.0, TURN_SPEED * delta))
	var wanted := "walk" if moving else "idle"
	if _action != wanted:
		play(wanted)


# Loads every part; the first part's skeleton keeps every mesh, so one
# animation moves them all. Returns that skeleton.
func _add_parts() -> Skeleton3D:
	var parts: Array = _look["parts"]
	var body := (load(str(parts[0])) as PackedScene).instantiate() as Node3D
	_model.add_child(body)
	var skeleton := body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D
	var hidden: Array = _look.get("hidden", [])
	for mesh: MeshInstance3D in skeleton.find_children("*", "MeshInstance3D", false, false):
		if hidden.has(str(mesh.name)):
			mesh.free()
			continue
		if _look.has("face") and str(mesh.name).ends_with("_Head"):
			FaceShape.apply(mesh, _look["face"])
		if _look.has("slim"):
			BodySlim.slim(mesh, float(_look["slim"]))
	var bare: Array = _look.get("body_shows", [])
	if not bare.is_empty():
		for mesh: MeshInstance3D in skeleton.find_children("*", "MeshInstance3D", false, false):
			if mesh.skin != null and str(mesh.name).to_lower().begins_with("superhero"):
				BodyCut.keep_bones(mesh, bare)
	for index: int in range(1, parts.size()):
		var part := (load(str(parts[index])) as PackedScene).instantiate() as Node3D
		for mesh: MeshInstance3D in part.find_children("*", "MeshInstance3D", true, false):
			if hidden.has(str(mesh.name)):
				continue
			mesh.owner = null  # it leaves its own scene
			mesh.get_parent().remove_child(mesh)
			skeleton.add_child(mesh)
			mesh.skeleton = NodePath("..")
		part.free()
	return skeleton


# Characters on a shared skeleton take a library from animation files (one
# file, or several merged); a monster brings its own player.
func _find_player(skeleton: Skeleton3D) -> AnimationPlayer:
	var source: Variant = _look["animations"]
	if str(source) == "":
		return _model.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	var player := AnimationPlayer.new()
	var body := skeleton.get_parent().get_parent()
	body.add_child(player)
	player.root_node = player.get_path_to(body)
	var files: Array = source if source is Array else [source]
	player.add_animation_library("", _library(files))
	return player


func _library(files: Array) -> AnimationLibrary:
	var key := ",".join(files)
	if not _libraries.has(key):
		var merged := AnimationLibrary.new()
		for path: String in files:
			var holder := (load(path) as PackedScene).instantiate()
			var source := holder.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
			var library := source.get_animation_library("")
			for animation_name: StringName in library.get_animation_list():
				if not merged.has_animation(animation_name):
					merged.add_animation(animation_name, library.get_animation(animation_name))
			holder.free()
		_libraries[key] = merged
	return _libraries[key]


# The packs don't all mark their loops, so the looping actions are set here.
func _set_loops() -> void:
	var actions: Dictionary = _look["actions"]
	for action: String in CharacterLooks.LOOPING:
		var animation_name := str(actions.get(action, ""))
		if _player.has_animation(animation_name):
			_player.get_animation(animation_name).loop_mode = Animation.LOOP_LINEAR


func _on_animation_finished(_animation_name: StringName) -> void:
	action_finished.emit(_action)


# Every mesh: toon materials with an outline, on the characters' render layer.
func _style_meshes(model_scale: float) -> void:
	var tints: Dictionary = _look.get("tints", {})
	for mesh: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
		mesh.layers = 2  # characters are on layer 2 so floor decals skip them
		if mesh.has_meta(OWN_MATERIAL):
			continue
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		var part_tint := Color.WHITE
		for key: String in tints:
			if str(mesh.name).contains(key):
				part_tint = tints[key]
		var mesh_scale := _scale_within_model(mesh) * model_scale
		for surface: int in mesh.mesh.get_surface_count():
			var source := mesh.get_active_material(surface) as BaseMaterial3D
			if source == null:
				source = StandardMaterial3D.new()
			var material := ToonMaterials.make(source, part_tint, mesh_scale)
			if _is_body_texture(source.albedo_texture):
				material.albedo_texture = KayKitPalette.recolour(look_id, source.albedo_texture, _palette_for(source.albedo_texture))
			mesh.set_surface_override_material(surface, material)
			_materials.append(material)
			_base_colours.append(material.albedo_color)


# A look made of several KayKit characters' parts gives each one's texture
# its own palette, by name ("knight": {...}); a look of one gives just one.
func _palette_for(texture: Texture2D) -> Dictionary:
	var palette: Dictionary = _look.get("palette", {})
	var by_name := false
	for key: Variant in palette:
		if key is String:
			by_name = true
			if texture.resource_path.to_lower().contains(key):
				return palette[key]
	return {} if by_name else palette


# Only a KayKit character's own colour texture is recoloured, not its items'.
func _is_body_texture(texture: Texture2D) -> bool:
	return texture != null and texture.resource_path.contains("kaykit/characters/")


# The model's height before scaling, from its meshes' boxes (rest pose).
func _rest_height() -> float:
	var top := 0.0
	for mesh: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
		var box := _transform_within_model(mesh) * mesh.get_aabb()
		top = maxf(top, box.end.y)
	return top


func _transform_within_model(node: Node3D) -> Transform3D:
	var result := Transform3D.IDENTITY
	var current := node
	while current != _model and current != null:
		result = current.transform * result
		current = current.get_parent() as Node3D
	return result


func _scale_within_model(node: Node3D) -> float:
	return _transform_within_model(node).basis.get_scale().x
