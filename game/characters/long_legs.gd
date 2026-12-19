# Gives a chibi model longer legs. The knee and ankle bones are moved
# further down the leg; the animations only turn those bones (never move
# them), and the leg's skin is weighted smoothly between them, so the legs
# simply stretch and every animation still works.
class_name LongLegs
extends RefCounted

## Bones moved down; each one's offset from its parent is one leg segment.
const SEGMENTS: Array[String] = ["lowerleg.l", "lowerleg.r", "foot.l", "foot.r"]


## Makes thigh and shin `amount` times as long (1 = unchanged). Returns how
## much longer a leg is, in model units: the model must stand that much higher.
static func lengthen(skeleton: Skeleton3D, amount: float) -> float:
	if is_equal_approx(amount, 1.0):
		return 0.0
	var added := 0.0
	for bone_name: String in SEGMENTS:
		var bone := skeleton.find_bone(bone_name)
		var rest := skeleton.get_bone_rest(bone)
		if bone_name.ends_with(".l"):
			added += rest.origin.length() * (amount - 1.0)
		rest.origin *= amount
		skeleton.set_bone_rest(bone, rest)
		skeleton.reset_bone_pose(bone)
	return added
