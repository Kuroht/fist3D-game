# What each 3D character is made of: model parts, colours, size, and which
# animation plays for each action. ToonCharacter builds them from this.
# Models are the CC0 Quaternius packs (see CREDITS.md), copied into
# game/art/models/quaternius/ by `npm run models`.
class_name CharacterLooks
extends RefCounted

const MODELS := "res://game/art/models/quaternius/"
## The animation library every human uses (all humans share one skeleton).
const HUMAN_ANIMATIONS := MODELS + "animations/UAL1_Standard.glb"

## The actions the game asks for. Each look maps them to its own animations.
## (Godot's importer drops a "_Loop" suffix from animation names.)
const HUMAN_ACTIONS: Dictionary[String, String] = {
	"idle": "Idle",
	"walk": "Walk",
	"run": "Jog_Fwd",
	"ready": "Sword_Idle",
	"attack": "Sword_Attack",
	"cast": "Spell_Simple_Shoot",
	"hit": "Hit_Chest",
	"fall": "Death01",
	"cheer": "Dance",
}
## Actions that repeat; the rest play once and hold their last pose.
const LOOPING: Array[String] = ["idle", "walk", "run", "ready", "cheer"]

## Each look:
##   parts: model files; the first is the body whose skeleton the rest join.
##   body_head_only: the body shows only its head and neck (an outfit covers the rest).
##   animations: "" = the first part's own animations, else a file to take them from.
##   actions: action -> animation name.
##   tints: mesh name (or part of it) -> colour multiplied into its texture.
##   height: standing height in world units. turn: degrees to face +Z (the camera).
const LOOKS: Dictionary[String, Dictionary] = {
	"tobin": {
		"parts": [
			MODELS + "bodies/Superhero_Male_FullBody.gltf",
			MODELS + "outfits/Male_Peasant.gltf",
			MODELS + "hair/Hair_SimpleParted.gltf",
		],
		"body_head_only": true,
		"animations": HUMAN_ANIMATIONS,
		"actions": HUMAN_ACTIONS,
		"tints": {"Hair": Color(0.62, 0.26, 0.14), "Peasant_Body": Color(1.0, 0.7, 0.42)},
		"height": 2.0,
		"turn": 0.0,
	},
	"gloop": {
		"parts": [MODELS + "monsters/Slime.fbx"],
		"body_head_only": false,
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
