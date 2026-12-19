# How each building looks on its plot: a few Kenney models (KenneyProp) and
# our own pixel sprites arranged on a stone base. Empty plots show the base
# and a small floating sign. Swap a look by editing its row in LOOKS.
class_name BuildingLook
extends RefCounted

const PROP_PATH := "res://game/art/props/%s.png"
const MUSHROOMS := preload("res://game/world/props/glow_mushrooms.tscn")
const CANDLES := preload("res://game/world/props/candles.tscn")
## The plot's stone base (a Kenney floor tile, 1 unit square), stretched
## to this many units across and deep.
const BASE_SIZE := Vector3(6.5, 2.5, 4.4)
const SIGN_COLOR := Color(1.0, 0.88, 0.6)

## Building id -> pieces: [what, x, z, turn in degrees]. "what" is a
## KenneyProp model, "sprite:<file in game/art/props>", or "mushrooms" or
## "candles" (our scenes).
const LOOKS: Dictionary[String, Array] = {
	"herb_beds": [["sprite:use_garden", 0.0, -0.6, 0.0], ["mushrooms", -2.0, 0.4, 0.0], ["mushrooms", 1.8, 0.6, 0.0], ["pot", 2.4, -0.8, 30.0]],
	"pantry": [["sprite:use_town", 0.0, -0.8, 0.0], ["barrel", -2.2, -0.6, 0.0], ["barrel", -1.6, 0.4, 40.0], ["table", 2.0, 0.2, 90.0]],
	"spore_pit": [["sprite:use_den", 0.0, -0.6, 0.0], ["rocks", -2.2, 0.0, 0.0], ["mushrooms", 2.0, 0.3, 0.0], ["stones", 1.8, -1.1, 70.0]],
	"sparring_ring": [["wood_structure", 0.0, -0.4, 0.0], ["shield_round", -2.4, 0.6, 20.0], ["spear", 2.4, 0.6, 0.0], ["barrel", 2.6, -1.0, 0.0]],
	"reading_nook": [["sprite:use_school", 0.0, -0.9, 0.0], ["table", -1.4, 0.4, 0.0], ["chair", -1.4, 1.2, 180.0], ["candles", -1.4, 0.4, 0.0]],
	"scribe_desk": [["table", 0.0, -0.2, 0.0], ["chair", 0.0, 0.6, 180.0], ["candles", 0.3, -0.3, 0.0], ["banner", -1.8, 0.4, 0.0], ["pot", 2.0, 0.0, 0.0]],
	"anvil": [["sprite:anvil", 0.0, -0.2, 0.0], ["barrel", -2.2, -0.6, 0.0], ["rocks", 2.2, -0.4, 0.0], ["sword", 1.4, 0.8, 30.0]],
	"bellows": [["sprite:use_forge", 0.0, -0.8, 0.0], ["barrel", -2.0, 0.2, 0.0], ["barrel", 2.0, 0.2, 0.0]],
	"inn": [["table", -1.4, 0.0, 0.0], ["chair", -1.4, 0.8, 180.0], ["table", 1.6, -0.4, 20.0], ["chair", 1.6, 0.4, 200.0], ["barrel", -2.8, -1.0, 0.0], ["candles", -1.4, 0.0, 0.0]],
}


## The building (or an empty plot when building_id is ""), ready to add.
static func make(building_id: String, plot_label: String, tint: Color) -> Node3D:
	var root := Node3D.new()
	root.name = "Plot"
	var base := KenneyProp.make("floor_detail", tint)
	base.scale = BASE_SIZE
	root.add_child(base)
	if building_id == "":
		root.add_child(sign_label(plot_label))
		return root
	for piece: Array in LOOKS.get(building_id, []):
		var node := _piece(str(piece[0]), tint)
		node.position = Vector3(float(piece[1]), 0.0, float(piece[2]))
		node.rotation_degrees.y = float(piece[3])
		root.add_child(node)
	return root


static func _piece(what: String, tint: Color) -> Node3D:
	if what.begins_with("sprite:"):
		var sprite := PixelSprite3D.new()
		sprite.texture = load(PROP_PATH % what.trim_prefix("sprite:")) as Texture2D
		return sprite
	match what:
		"mushrooms":
			return MUSHROOMS.instantiate()
		"candles":
			return CANDLES.instantiate()
	return KenneyProp.make(what, tint)


## A floating sign (an empty plot, a sealed gate), always facing the camera.
static func sign_label(text: String) -> Label3D:
	var label := Label3D.new()
	label.text = text
	label.font = load("res://game/ui/fonts/AlegreyaSans-Bold.ttf")
	label.font_size = 48
	label.pixel_size = 0.01
	label.outline_size = 12
	label.modulate = SIGN_COLOR
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position = Vector3(0.0, 1.2, 0.0)
	return label
