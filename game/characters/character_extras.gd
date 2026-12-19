# The things a look adds to its model: what it holds (a weapon, a shield),
# its hair, the parts that make its race (beast-folk ears and tails, elf
# ears) and the shine in its eyes. Each is fixed to a bone with a
# BoneAttachment3D, so it moves with every animation. ToonCharacter calls
# `add` once the model is built.
class_name CharacterExtras
extends RefCounted

const PARTS_FILE := "res://game/art/models/custom/character_parts.glb"
## Hair is modelled around a skull of radius 1; it is fitted over the real
## cranium, this much bigger each way: KayKit heads are boxy, so a ball
## that only touches their sides would leave the corners poking through.
const HAIR_ROOM := Vector3(1.22, 1.12, 1.2)
## Eye shine floats this far in front of the eye (model units), so the
## eye's curve doesn't hide it.
const SHINE_LIFT := 0.012
const SHINE_COLOUR := Color(1.0, 1.0, 1.0)
const BLUSH_COLOUR := Color(1.0, 0.45, 0.5, 0.45)


static func add(skeleton: Skeleton3D, look: Dictionary) -> void:
	var held: Dictionary = look.get("held", {})
	for bone: String in held:
		var item := (load(str(held[bone])) as PackedScene).instantiate() as Node3D
		_attach(skeleton, bone).add_child(item)
	var head := _head(skeleton)
	if look.has("hair") and head != null:
		_add_parts(skeleton, "head", [look["hair"]], _over_cranium(FaceShape.skull(head)))
	if look.has("ears"):
		var ears: Dictionary = look["ears"]
		var at: Vector3 = ears["at"]
		var turn: Vector3 = ears["turn"]
		var size := float(ears.get("size", 1.0))
		# The right ear as written, the left one mirrored across the middle.
		_add_parts(skeleton, "head", ears["parts"], _placed(at, turn, size))
		_add_parts(skeleton, "head", ears["parts"], _placed(Vector3(-at.x, at.y, at.z), Vector3(turn.x, -turn.y, -turn.z), size))
	if look.has("tail"):
		var tail: Dictionary = look["tail"]
		_add_parts(skeleton, "hips", tail["parts"], _placed(tail["at"], tail["turn"], float(tail.get("size", 1.0))))
	var face: Dictionary = look.get("face", {})
	if head != null and face.get("shine", false):
		_add_shine(skeleton, head, face.get("blush", false))


static func _head(skeleton: Skeleton3D) -> MeshInstance3D:
	for mesh: MeshInstance3D in skeleton.find_children("*_Head", "MeshInstance3D", false, false):
		return mesh
	return null


# The skin box runs from chin to crown; the cranium is a ball as deep as
# the head, hanging from the crown.
static func _over_cranium(skull: AABB) -> Transform3D:
	var radius := skull.size.z * 0.5
	var middle := Vector3(skull.get_center().x, skull.end.y - radius, skull.get_center().z)
	return Transform3D(Basis.from_scale(HAIR_ROOM * radius), middle)


static func _placed(at: Vector3, turn: Vector3, size: float) -> Transform3D:
	return Transform3D(Basis.from_euler(turn * PI / 180.0).scaled(Vector3.ONE * size), at)


# Places parts where they sit on the model at rest (model units).
static func _add_parts(skeleton: Skeleton3D, bone: String, names: Array, placed: Transform3D) -> void:
	var source := (load(PARTS_FILE) as PackedScene).instantiate()
	for part_name: String in names:
		var part := source.find_child(part_name, true, false) as Node3D
		part.owner = null  # it leaves its own scene
		part.get_parent().remove_child(part)
		part.transform = Transform3D.IDENTITY
		_place(skeleton, bone, part, placed)
	source.free()


# A white glint in the top of each eye and maybe a soft blush under it: the
# anime eye. Drawn flat, with no outline (they keep their own material).
static func _add_shine(skeleton: Skeleton3D, head: MeshInstance3D, blush: bool) -> void:
	for eye: AABB in FaceShape.eyes(head):
		var middle := eye.get_center()
		var front := eye.end.z + SHINE_LIFT
		var glint := eye.size.x * 0.2
		_place(skeleton, "head", _dot(glint, SHINE_COLOUR),
				_flat(Vector3(middle.x - eye.size.x * 0.15, middle.y + eye.size.y * 0.18, front)))
		_place(skeleton, "head", _dot(glint * 0.5, SHINE_COLOUR),
				_flat(Vector3(middle.x + eye.size.x * 0.2, middle.y - eye.size.y * 0.2, front)))
		if not blush:
			continue
		var outwards := signf(middle.x)
		_place(skeleton, "head", _dot(eye.size.x * 0.5, BLUSH_COLOUR),
				_flat(Vector3(middle.x + outwards * eye.size.x * 0.35, eye.position.y - eye.size.y * 0.3, front - 0.04)))


# Squashed front to back, so a dot lies flat on the face.
static func _flat(at: Vector3) -> Transform3D:
	return Transform3D(Basis.from_scale(Vector3(1.0, 1.0, 0.3)), at)


static func _dot(radius: float, colour: Color) -> MeshInstance3D:
	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	sphere.radial_segments = 12
	sphere.rings = 6
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = colour
	if colour.a < 1.0:
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sphere.material = material
	var dot := MeshInstance3D.new()
	dot.mesh = sphere
	dot.set_meta(ToonCharacter.OWN_MATERIAL, true)
	return dot


static func _place(skeleton: Skeleton3D, bone: String, part: Node3D, placed: Transform3D) -> void:
	var bone_rest := skeleton.get_bone_global_rest(skeleton.find_bone(bone))
	part.transform = bone_rest.affine_inverse() * placed
	_attach(skeleton, bone).add_child(part)


static func _attach(skeleton: Skeleton3D, bone: String) -> BoneAttachment3D:
	var attachment := BoneAttachment3D.new()
	attachment.bone_name = bone
	skeleton.add_child(attachment)
	return attachment
