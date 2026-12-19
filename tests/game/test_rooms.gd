# Checks the rules every room must follow, so later rooms that copy the
# cellar can't drift: one pixel density, one shadowed key light, a camera
# that follows the player, and input on keyboard, gamepad and mouse.
extends TestCase

## Add each new room here.
const ROOMS: Array[String] = [
	"res://game/world/rooms/cellar/cellar_room.tscn",
	"res://game/world/rooms/fungus/fungus_room.tscn",
	"res://game/world/rooms/library/library_room.tscn",
	"res://game/world/rooms/forge/forge_room.tscn",
	"res://game/world/rooms/core/core_room.tscn",
	"res://game/world/rooms/drowned/drowned_room.tscn",
]


func test_rooms_load_with_player_camera_and_environment() -> void:
	for path: String in ROOMS:
		var room := _open(path)
		check(room.find_child("Player") is Player, path + " has a Player")
		check(room.find_child("DioramaCamera") is DioramaCamera, path + " has a DioramaCamera")
		check(_all(room, "WorldEnvironment").size() == 1, path + " has one WorldEnvironment")
		_close(room)


func test_one_shadowed_key_light_per_room() -> void:
	for path: String in ROOMS:
		var room := _open(path)
		var shadowed := 0
		for node: Node in _all(room, "Light3D"):
			if (node as Light3D).shadow_enabled:
				shadowed += 1
		check_equal(shadowed, 1, path + " shadowed lights")
		_close(room)


func test_sprites_use_16_pixels_per_unit() -> void:
	for path: String in ROOMS:
		var room := _open(path)
		for node: Node in _all(room, "Sprite3D"):
			var sprite := node as Sprite3D
			check_near(sprite.pixel_size, 1.0 / 16.0, "%s: %s pixel size" % [path, sprite.get_path()])
			check(sprite.material_override is ShaderMaterial, "%s: %s uses the pixel sprite shader" % [path, sprite.name])
		_close(room)


func test_materials_use_16_pixels_per_unit() -> void:
	for path: String in ROOMS:
		var room := _open(path)
		for node: Node in _all(room, "CSGShape3D"):
			var material := (node as CSGShape3D).get("material") as StandardMaterial3D
			if material == null or material.albedo_texture == null:
				continue
			var expected := PixelArt.triplanar_scale(material.albedo_texture.get_width())
			check_near(material.uv1_scale.x, expected, "%s: %s texture scale" % [path, node.name])
			check(material.uv1_world_triplanar, "%s: %s uses world triplanar" % [path, node.name])
		_close(room)


func test_movement_works_on_keyboard_gamepad_and_mouse() -> void:
	for action: String in ["move_left", "move_right", "move_up", "move_down"]:
		var has_key := false
		var has_pad := false
		for event: InputEvent in InputMap.action_get_events(action):
			has_key = has_key or event is InputEventKey
			has_pad = has_pad or event is InputEventJoypadButton or event is InputEventJoypadMotion
		check(has_key, action + " has a key")
		check(has_pad, action + " has a gamepad input")
	var has_mouse := false
	for event: InputEvent in InputMap.action_get_events("walk_to_click"):
		has_mouse = has_mouse or event is InputEventMouseButton
	check(has_mouse, "walk_to_click uses the mouse")


func test_toon_character_turns_and_walks() -> void:
	var character := ToonCharacter.create("tobin")
	_tree().root.add_child(character)
	check_equal(character.current_action(), "idle", "starts idle")
	character.show_movement(Vector2.LEFT, 1.0)
	check_equal(character.current_action(), "walk", "walks while moving")
	check(absf(character.rotation.y + PI / 2.0) < 0.001, "turned to face left")
	character.show_movement(Vector2.ZERO, 1.0)
	check_equal(character.current_action(), "idle", "idle when stopped")
	character.free()


func test_toon_characters_load_at_their_height() -> void:
	for look_id: String in CharacterLooks.LOOKS:
		var character := ToonCharacter.create(look_id)
		_tree().root.add_child(character)
		var top := 0.0
		for mesh: MeshInstance3D in character.find_children("*", "MeshInstance3D", true, false):
			if not _is_extra(mesh):  # held items, ears and tails stick out of the model
				top = maxf(top, (mesh.global_transform * mesh.get_aabb()).end.y)
		check(absf(top - float(CharacterLooks.LOOKS[look_id]["height"])) < 0.05, "%s stands %.2f tall" % [look_id, top])
		check(character.action_length("attack") > 0.0, look_id + " has an attack")
		character.free()


# True for parts CharacterExtras added (they hang under an attachment it marks).
func _is_extra(node: Node) -> bool:
	while node != null:
		if node.has_meta(CharacterExtras.EXTRA):
			return true
		node = node.get_parent()
	return false


func test_heroes_hold_items_and_wear_race_parts() -> void:
	var maren := ToonCharacter.create("maren")
	_tree().root.add_child(maren)
	for part: String in ["BeastTail_Wolf", "BeastEar_Wolf", "Knight_Body", "Rogue_Head"]:
		check(maren.find_child(part, true, false) != null, "Maren has " + part)
	check(maren.find_child("Rogue_Body", true, false) == null, "Maren's head is on the Knight's armour")
	maren.free()


# Tobin's look evolves with the party level: wings at the Sky stage, and
# an early-level Tobin has none.
func test_tobin_evolves_with_party_level() -> void:
	var hatchling := ToonCharacter.create("tobin", 1)
	var sky := ToonCharacter.create("tobin", 10)
	_tree().root.add_child(hatchling)
	_tree().root.add_child(sky)
	check(hatchling.find_child("DragonTail", true, false) != null, "the Hatchling has a dragon tail")
	check(hatchling.find_child("DragonMembrane", true, false) == null, "the Hatchling has no wings")
	check(sky.find_child("DragonMembrane", true, false) != null, "the Sky Sovereign has wings")
	check(CharacterLooks.evolution_name("tobin", 16) == "Elder Sovereign", "level 16 is the Elder stage")
	hatchling.free()
	sky.free()


func test_character_sprite_faces_where_it_walks() -> void:
	var sprite := CharacterSprite3D.new()
	sprite.texture = load("res://game/art/characters/tobin.png")
	_tree().root.add_child(sprite)
	sprite.show_movement(Vector2.LEFT, 0.0)
	check_equal(sprite.facing, CharacterSprite3D.Facing.LEFT, "left")
	check(sprite.flip_h, "left reuses the side row, flipped")
	sprite.show_movement(Vector2(0.2, -1.0), 0.0)
	check_equal(sprite.facing, CharacterSprite3D.Facing.UP, "mostly up")
	check_equal(sprite.frame, CharacterSprite3D.ROW_UP * CharacterSprite3D.FRAMES_PER_ROW, "up row, first frame")
	sprite.free()


# Adds the room to the running tree, so its _ready() code runs.
func _open(path: String) -> Node:
	var room := (load(path) as PackedScene).instantiate()
	_tree().root.add_child(room)
	return room


func _close(room: Node) -> void:
	room.free()


func _tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree


# Every node under root of a class (including subclasses).
func _all(root: Node, class_label: String) -> Array[Node]:
	var found: Array[Node] = []
	for node: Node in root.find_children("*", class_label, true, false):
		found.append(node)
	return found
