# Something thrown or shot at a target: Sefa's arrow, Maren's spear. It flies
# from where the unit stands on a low arc, pointing where it goes, and
# vanishes on impact (the hit's flash and numbers take over from there).
class_name Missile
extends Node3D

## Each missile: its model (a KayKit item, or parts from character_parts.glb),
## how big, how fast it flies (units a second) and how high it arcs.
const KINDS: Dictionary[String, Dictionary] = {
	"arrow": {"file": CharacterLooks.KAYKIT + "items/arrow_bow.gltf", "size": 1.0, "speed": 14.0, "arc": 0.25},
	"spear": {"parts": ["SpearShaft", "SpearHead"], "size": 1.0, "speed": 10.0, "arc": 0.6},
}


## Flies a missile from `from` to `to` (global); returns when it lands.
static func fly(parent: Node3D, kind: String, from: Vector3, to: Vector3) -> void:
	var settings := KINDS[kind]
	var missile := Missile.new()
	parent.add_child(missile)
	missile.global_position = from
	var model := _model(settings)
	model.scale = Vector3.ONE * float(settings["size"])
	missile.add_child(model)
	var time := maxf(from.distance_to(to) / float(settings["speed"]), 0.15)
	var arc := float(settings["arc"])
	var tween := missile.create_tween()
	tween.tween_method(func(progress: float) -> void:
		var point := from.lerp(to, progress) + Vector3.UP * arc * sin(progress * PI)
		if point.distance_to(missile.global_position) > 0.001:
			missile.look_at(point, Vector3.UP, true)  # models point along +Z
		missile.global_position = point, 0.0, 1.0, time)
	await tween.finished
	missile.queue_free()


static func _model(settings: Dictionary) -> Node3D:
	if settings.has("file"):
		return (load(str(settings["file"])) as PackedScene).instantiate() as Node3D
	# Parts from our own model file, gathered under one node.
	var holder := Node3D.new()
	var source := (load(CharacterExtras.PARTS_FILE) as PackedScene).instantiate()
	for part_name: String in settings["parts"]:
		var part := source.find_child(part_name, true, false) as Node3D
		part.owner = null  # it leaves its own scene
		part.get_parent().remove_child(part)
		holder.add_child(part)
	source.free()
	return holder
