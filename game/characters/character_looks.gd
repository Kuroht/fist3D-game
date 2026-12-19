# What each 3D character is made of: model, colours, what it holds, the
# parts that make its race, size, and which animation plays for each action.
# ToonCharacter builds them from this. The heroes are chibi KayKit models
# (CC0, see CREDITS.md) recoloured as our cast; `npm run models` copies them
# into game/art/models/. Ears and tails come from tools/blender/beast_parts.py.
class_name CharacterLooks
extends RefCounted

const MODELS := "res://game/art/models/quaternius/"
const KAYKIT := "res://game/art/models/kaykit/"
## Every KayKit hero shares one skeleton, so they share these animations.
const KAYKIT_ANIMATIONS: Array[String] = [
	KAYKIT + "animations/Rig_Medium_General.glb",
	KAYKIT + "animations/Rig_Medium_MovementBasic.glb",
	KAYKIT + "animations/Rig_Medium_CombatMelee.glb",
	KAYKIT + "animations/Rig_Medium_CombatRanged.glb",
	KAYKIT + "animations/Rig_Medium_Simulation.glb",
]
## The actions the game asks for, with the KayKit animations most heroes use.
const HERO_ACTIONS: Dictionary[String, String] = {
	"idle": "Idle_A",
	"walk": "Walking_A",
	"run": "Running_A",
	"ready": "Melee_2H_Idle",
	"attack": "Melee_1H_Attack_Slice_Diagonal",
	"cast": "Ranged_Magic_Shoot",
	"hit": "Hit_A",
	"fall": "Death_A",
	"cheer": "Cheering",
}
## Actions that repeat; the rest play once and hold their last pose.
const LOOPING: Array[String] = ["idle", "walk", "run", "ready", "cheer"]
## KayKit swatches (column, row): hair, and the eyebrows FaceShape moves to their own.
const HAIR := Vector2i(1, 0)
const BROWS := FaceShape.BROW_SWATCH
## How wide chibi bodies stay (BodySlim): KayKit's are chunky.
const SLIM := 0.66
## A softer, anime face (FaceShape): bigger eyes, thin brows.
const SOFT_FACE := {"eyes": Vector2(1.35, 1.75), "brows": 0.5}

## Each look:
##   parts: model files; the first is the body whose skeleton the rest join.
##   body_shows: bones whose part of the base body stays (an outfit covers the rest);
##     leave it out to show the whole first part.
##   hidden: meshes left off (a helmet, a hood).
##   animations: "" = the first part's own animations, else a file (or files) to take them from.
##   actions: action -> animation name.
##   palette: KayKit swatch (column, row) -> its new colour.
##   slim: how wide the body stays (BodySlim). face: eyes and brows (FaceShape).
##   tints: mesh name (or part of it) -> colour multiplied into its texture.
##   held: hand slot bone -> item model.
##   ears / tail: race parts from beast_parts.glb: which, where on the model at
##     rest, how turned (degrees) and sized. Ears are given for the right side; the left is mirrored.
##   height: standing height in world units. turn: degrees to face +Z (the camera).
const LOOKS: Dictionary[String, Dictionary] = {
	# Tobin, reborn: a young human swordsman, bare-headed, in steel with a blue cape.
	"tobin": {
		"parts": [KAYKIT + "characters/Knight.glb"],
		"hidden": ["Knight_Helmet", "Knight_HelmetVisor"],
		"animations": KAYKIT_ANIMATIONS,
		"actions": HERO_ACTIONS,
		"palette": {
			HAIR: Color(0.8, 0.42, 0.18),
			Vector2i(0, 1): Color(0.2, 0.36, 0.8),
		},
		"slim": SLIM,
		"tints": {},
		"held": {"handslot.r": KAYKIT + "items/sword_1handed.gltf"},
		"height": 1.8,
		"turn": 0.0,
	},
	# Maren, the wall guard: wolf-folk, silver haired, in red, shield up.
	"maren": {
		"parts": [KAYKIT + "characters/Rogue.glb"],
		"animations": KAYKIT_ANIMATIONS,
		"actions": {
			"idle": "Idle_A", "walk": "Walking_A", "run": "Running_A",
			"ready": "Melee_Blocking", "attack": "Melee_Block_Attack", "cast": "Ranged_Magic_Shoot",
			"hit": "Melee_Block_Hit", "fall": "Death_A", "cheer": "Cheering",
		},
		"palette": {
			HAIR: Color(0.84, 0.86, 0.92),
			BROWS: Color(0.36, 0.37, 0.48),
			Vector2i(0, 1): Color(0.62, 0.12, 0.18),
			Vector2i(1, 1): Color(0.86, 0.2, 0.24),
		},
		"slim": SLIM,
		"face": SOFT_FACE,
		"tints": {"BeastEar": Color(0.74, 0.76, 0.84), "BeastTail": Color(0.74, 0.76, 0.84)},
		"held": {
			"handslot.r": KAYKIT + "items/sword_1handed.gltf",
			"handslot.l": KAYKIT + "items/shield_round_color.gltf",
		},
		"ears": {"parts": ["BeastEar_Wolf", "InnerEar_Wolf"], "at": Vector3(0.34, 2.0, -0.02), "turn": Vector3(-6.0, 0.0, -24.0), "size": 1.6},
		"tail": {"parts": ["BeastTail_Wolf"], "at": Vector3(0.0, 0.42, -0.26), "turn": Vector3(0.0, 0.0, 0.0), "size": 1.3},
		"height": 1.8,
		"turn": 0.0,
	},
	# Sefa, the frost healer: an elf in ice blues with a staff.
	"sefa": {
		"parts": [KAYKIT + "characters/Mage.glb"],
		"animations": KAYKIT_ANIMATIONS,
		"actions": {
			"idle": "Idle_A", "walk": "Walking_A", "run": "Running_A",
			"ready": "Idle_B", "attack": "Melee_1H_Attack_Chop", "cast": "Ranged_Magic_Shoot",
			"hit": "Hit_A", "fall": "Death_A", "cheer": "Cheering",
		},
		"palette": {
			HAIR: Color(0.86, 0.93, 1.0),
			BROWS: Color(0.42, 0.52, 0.74),
			Vector2i(1, 1): Color(0.32, 0.52, 0.9),
			Vector2i(0, 1): Color(0.9, 0.94, 1.0),
			Vector2i(2, 1): Color(0.3, 0.44, 0.86),
		},
		"slim": SLIM,
		"face": SOFT_FACE,
		"tints": {},
		"held": {"handslot.r": KAYKIT + "items/staff.gltf"},
		"ears": {"parts": ["ElfEar"], "at": Vector3(0.52, 1.6, -0.05), "turn": Vector3(-15.0, 0.0, -68.0)},
		"height": 2.1,
		"turn": 0.0,
	},
	"gloop": {
		"parts": [MODELS + "monsters/Slime.fbx"],
		"animations": "",
		"actions": {
			"idle": "Armature|Slime_Idle",
			"walk": "Armature|Slime_Walk",
			"ready": "Armature|Slime_Idle",
			"attack": "Armature|Slime_Attack",
			"cast": "Armature|Slime_Attack",
			"hit": "Armature|Slime_Idle",
			"fall": "Armature|Slime_Death",
		},
		"tints": {"Slime": Color(0.62, 1.0, 0.7)},
		"height": 1.0,
		"turn": 0.0,
	},
}


static func has_look(look_id: String) -> bool:
	return LOOKS.has(look_id)
