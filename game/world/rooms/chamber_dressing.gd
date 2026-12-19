# Furnishes the chambers FloorMap adds (chamber 0 is the room's own,
# hand-placed scene): lanterns on the pillars, a soft warm fill light, and a
# few props in the floor's theme, mostly Kenney models (KenneyProp).
# Props keep to the back wall and the front corners, so the walking lane,
# the monsters and the battle in the middle stay clear.
class_name ChamberDressing
extends RefCounted

const LANTERN := preload("res://game/world/props/wall_lantern.tscn")
const MUSHROOMS := preload("res://game/world/props/glow_mushrooms.tscn")
const CANDLES := preload("res://game/world/props/candles.tscn")
## Where the shell's pillars carry their lanterns (x from the chamber centre).
const LANTERN_XS: Array[float] = [-4.0, 1.5]
const LANTERN_HEIGHT := 2.6
const LANTERN_Z := -3.85
## The back wall's face: things hung on the wall sit just in front of it.
const WALL_FACE_Z := -4.5
## Models whose mesh sits behind their origin, and by how much (scaled).
const HANG_DEPTH: Dictionary[String, float] = {"banner": 1.35}

## Each theme: a tint for the Kenney models, the fill light's colour, and
## props as [name, x, z, turn in degrees]. Names are KenneyProp models, or
## "mushrooms" / "candles" for our own sprite props. "hang:" puts a model
## on the back wall at y = 2.4. Even chambers swap their corners for variety.
const THEMES: Dictionary[String, Dictionary] = {
	"cellar": {"tint": Color(1.0, 0.82, 0.66), "light": Color(1.0, 0.7, 0.45), "props": [
		["wood_support", -1.2, -4.0, 0.0], ["barrel", -6.9, -4.0, 0.0], ["barrel", -6.0, -4.2, 30.0],
		["barrel", -6.6, -3.2, 70.0], ["stones", -6.4, 4.9, 20.0], ["pot", 6.4, 4.7, 0.0], ["mushrooms", 6.8, -3.9, 0.0]]},
	"fungus": {"tint": Color(0.85, 0.95, 0.85), "light": Color(0.55, 0.9, 0.75), "props": [
		["rocks", -6.6, -4.0, 0.0], ["mushrooms", -1.0, -4.0, 0.0], ["mushrooms", -7.1, -1.2, 0.0],
		["stones", -6.3, 4.9, 40.0], ["mushrooms", 6.5, 4.4, 0.0], ["dirt", 6.6, -3.9, 0.0]]},
	"library": {"tint": Color(0.95, 0.85, 0.8), "light": Color(1.0, 0.75, 0.5), "props": [
		["hang:banner", -1.2, 0.0, 0.0], ["table", -6.4, -3.6, 0.0], ["chair", -5.3, -3.0, -60.0],
		["candles", -6.4, -3.6, 0.0], ["pot", -6.6, 4.8, 0.0], ["stones", 6.3, 4.8, 0.0]]},
	"forge": {"tint": Color(1.0, 0.78, 0.62), "light": Color(1.0, 0.55, 0.3), "props": [
		["hang:shield_round", -1.9, 0.0, 0.0], ["hang:sword", -0.5, 0.0, 0.0], ["barrel", -6.8, -4.0, 0.0],
		["table", -6.2, -2.6, 90.0], ["rocks", -6.5, 4.9, 0.0], ["spear", 6.6, 4.6, 0.0]]},
	"core": {"tint": Color(0.9, 0.82, 1.0), "light": Color(0.75, 0.6, 1.0), "props": [
		["column", -6.8, -3.9, 0.0], ["hang:banner", -1.2, 0.0, 0.0], ["stones", -6.2, 4.9, 0.0],
		["stones", 6.6, 4.8, 0.0]]},
	"drowned": {"tint": Color(0.8, 0.92, 1.0), "light": Color(0.5, 0.8, 1.0), "props": [
		["rocks", -6.6, -4.0, 0.0], ["column", -1.2, -4.0, 0.0], ["stones", -6.4, 4.9, 0.0],
		["pot", 6.3, 4.8, 20.0]]},
}


## The tint a theme gives Kenney models (also used for the gates).
static func tint(theme: String) -> Color:
	return THEMES.get(theme, THEMES["cellar"])["tint"]


## Furnishes chambers 1 .. count - 1 of a room.
## The chest and stairs stand in `stairs_at` (the last chamber when -1).
## Chambers from `dark_from` on are sealed areas: left dark and bare.
static func dress(room: Node3D, theme: String, count: int, stairs_at: int = -1, dark_from: int = -1) -> void:
	var style: Dictionary = THEMES.get(theme, THEMES["cellar"])
	var holder := Node3D.new()
	holder.name = "MapDressing"
	room.add_child(holder)
	for chamber: int in range(1, count if dark_from < 0 else dark_from):
		var center_x := FloorMap.chamber_x(chamber)
		for lantern_x: float in LANTERN_XS:
			var lantern := LANTERN.instantiate() as Node3D
			holder.add_child(lantern)
			lantern.position = Vector3(center_x + lantern_x, LANTERN_HEIGHT, LANTERN_Z)
		holder.add_child(_fill_light(center_x, style["light"]))
		var mirror := -1.0 if chamber % 2 == 0 else 1.0
		var is_last := chamber == (count - 1 if stairs_at < 0 else stairs_at)
		for entry: Array in style["props"]:
			# Only corner props swap sides: middle ones line up with the pillars.
			var x := float(entry[1]) * (mirror if absf(float(entry[1])) > 4.0 else 1.0)
			# The last chamber's back right holds the stairs and the chest.
			if is_last and x > 3.0 and float(entry[2]) < 0.0:
				continue
			var prop := _make(str(entry[0]), style["tint"])
			holder.add_child(prop)
			var hanging := str(entry[0]).begins_with("hang:")
			var model_name := str(entry[0]).trim_prefix("hang:")
			var wall_z: float = WALL_FACE_Z + 0.1 + HANG_DEPTH.get(model_name, 0.0)
			prop.position = Vector3(center_x + x, 2.4 if hanging else 0.0, wall_z if hanging else float(entry[2]))
			prop.rotation_degrees.y = float(entry[3]) * mirror


static func _make(prop_name: String, prop_tint: Color) -> Node3D:
	match prop_name:
		"mushrooms":
			return MUSHROOMS.instantiate()
		"candles":
			return CANDLES.instantiate()
	return KenneyProp.make(prop_name.trim_prefix("hang:"), prop_tint)


# A soft light over the chamber, so it is as bright as the room's own.
static func _fill_light(center_x: float, color: Color) -> OmniLight3D:
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = 0.9
	light.omni_range = 9.0
	light.position = Vector3(center_x, 3.4, 1.0)
	return light
