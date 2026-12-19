# The things a look adds to its model: what it holds (a weapon, a shield)
# and the parts that make its race (beast-folk ears and tails, elf ears).
# Each is fixed to a bone with a BoneAttachment3D, so it moves with every
# animation. ToonCharacter calls `add` once the model is built.
class_name CharacterExtras
extends RefCounted

const PARTS_FILE := "res://game/art/models/custom/beast_parts.glb"


static func add(skeleton: Skeleton3D, look: Dictionary) -> void:
	var held: Dictionary = look.get("held", {})
	for bone: String in held:
		var item := (load(str(held[bone])) as PackedScene).instantiate() as Node3D
		_attach(skeleton, bone).add_child(item)
	if look.has("ears"):
		var ears: Dictionary = look["ears"]
		var at: Vector3 = ears["at"]
		var turn: Vector3 = ears["turn"]
		# The right ear as written, the left one mirrored across the middle.
		var size := float(ears.get("size", 1.0))
		_add_parts(skeleton, "head", ears["parts"], at, turn, size)
		_add_parts(skeleton, "head", ears["parts"], Vector3(-at.x, at.y, at.z), Vector3(turn.x, -turn.y, -turn.z), size)
	if look.has("tail"):
		var tail: Dictionary = look["tail"]
		_add_parts(skeleton, "hips", tail["parts"], tail["at"], tail["turn"], float(tail.get("size", 1.0)))


# Places race parts by where they sit on the model at rest (model units,
# rotation in degrees, size), worked back into the bone's own space.
static func _add_parts(skeleton: Skeleton3D, bone: String, names: Array, at: Vector3, turn: Vector3, size: float) -> void:
	var bone_rest := skeleton.get_bone_global_rest(skeleton.find_bone(bone))
	var placed := Transform3D(Basis.from_euler(turn * PI / 180.0).scaled(Vector3.ONE * size), at)
	var holder := _attach(skeleton, bone)
	var source := (load(PARTS_FILE) as PackedScene).instantiate()
	for part_name: String in names:
		var part := source.find_child(part_name, true, false) as Node3D
		part.owner = null  # it leaves its own scene
		part.get_parent().remove_child(part)
		part.transform = bone_rest.affine_inverse() * placed
		holder.add_child(part)
	source.free()


static func _attach(skeleton: Skeleton3D, bone: String) -> BoneAttachment3D:
	var attachment := BoneAttachment3D.new()
	attachment.bone_name = bone
	skeleton.add_child(attachment)
	return attachment
