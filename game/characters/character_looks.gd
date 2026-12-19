# What each 3D character is made of: model, colours, what it holds, the
# parts that make its race, size, and which animation plays for each action.
# ToonCharacter builds them from this. The heroes are chibi KayKit models
# (CC0, see CREDITS.md) recoloured as our cast; `npm run models` copies them
# into game/art/models/. Hair, ears and tails come from tools/blender/character_parts.py.
class_name CharacterLooks
extends RefCounted

const MODELS := "res://game/art/models/quaternius/"
const MONSTERS := MODELS + "ultimate/"
const KAYKIT := "res://game/art/models/kaykit/"
## Every KayKit hero shares one skeleton, so they share these animations.
const KAYKIT_ANIMATIONS: Array[String] = [
	KAYKIT + "animations/Rig_Medium_General.glb",
	KAYKIT + "animations/Rig_Medium_MovementBasic.glb",
	KAYKIT + "animations/Rig_Medium_CombatMelee.glb",
	KAYKIT + "animations/Rig_Medium_CombatRanged.glb",
	KAYKIT + "animations/Rig_Medium_Simulation.glb",
]
## Animations by Ultimate Monsters body type (each pack folder names them alike).
const BLOB_ACTIONS: Dictionary[String, String] = {
	"idle": "Idle", "walk": "Walk", "ready": "Idle", "attack": "Bite_Front",
	"cast": "Jump", "hit": "HitRecieve", "fall": "Death", "cheer": "Dance",
}
const FLYER_ACTIONS: Dictionary[String, String] = {
	"idle": "Flying_Idle", "walk": "Fast_Flying", "ready": "Flying_Idle", "attack": "Headbutt",
	"cast": "Punch", "hit": "HitReact", "fall": "Death", "cheer": "Yes",
}
const BIG_ACTIONS: Dictionary[String, String] = {
	"idle": "Idle", "walk": "Walk", "ready": "Idle", "attack": "Weapon",
	"cast": "Punch", "hit": "HitReact", "fall": "Death", "cheer": "Wave",
}
## Actions that repeat; the rest play once and hold their last pose.
const LOOPING: Array[String] = ["idle", "walk", "run", "ready", "cheer"]
## KayKit swatches (column, row): the hair, and the eyebrows once FaceShape gives them their own.
const HAIR := Vector2i(1, 0)
const BROWS := FaceShape.BROW_SWATCH
## How wide chibi bodies stay (BodySlim): KayKit's are chunky.
const SLIM := 0.66
## How much longer legs get (LongLegs): less stubby, still chibi.
const LEGS := 1.3
## An anime face (FaceShape, CharacterExtras): bigger eyes with a shine,
## thin brows, a blush. Both girls are races with
## their own ears (wolf-folk, elf), so the human ears come off.
const GIRL_FACE := {"eyes": Vector2(1.35, 1.75), "brows": 0.5, "shine": true, "blush": true, "human_ears": false}
const BOY_FACE := {"eyes": Vector2(1.15, 1.35), "brows": 0.75, "shine": true}

## Each look:
##   parts: model files; the first is the body whose skeleton the rest join.
##     KayKit heroes share one skeleton, so one's head can go on another's outfit.
##   body_shows: bones whose part of the base body stays (an outfit covers the rest);
##     leave it out to show the whole first part.
##   hidden: meshes left off (a helmet, the other model's head or body).
##   animations: "" = the first part's own animations, else a file (or files) to take them from.
##   actions: action -> animation name. Battles also use, when a look has them:
##     spin (attacks on every enemy), guard (Defend, Iron Wall), item (Tonic),
##     look (Appraise), shoot (moves in `shots`); otherwise attack or cast.
##   shots: move id -> what it shoots from where the unit stands ("arrow",
##     "spear"; see Missile) instead of stepping up to the target.
##   palette: KayKit swatch (column, row) -> its new colour; with several
##     models, one palette per model, by texture name ("knight": {...}).
##   slim: how wide the body stays (BodySlim). legs: how much longer (LongLegs).
##   face: FaceShape's settings, plus "shine" and "blush" (CharacterExtras).
##   tints: mesh name (or part of it) -> colour multiplied into its texture.
##   held: hand slot bone -> item model, or {file, size, turn (degrees)}.
##   hung: parts from character_parts.glb hung on a held item: bone, parts, at.
##   ears / tail: race parts from character_parts.glb: which, where on the model at
##     rest, how turned (degrees) and sized. Ears are given for the right side; the left is mirrored.
##   height: standing height in world units. turn: degrees to face +Z (the camera).
const LOOKS: Dictionary[String, Dictionary] = {
	# Tobin, reborn, the lamplighter: a Dragon-Spirit Sovereign (first evolution,
	# the Hatchling: small golden horns, a crimson dragon tail with a spirit wisp
	# burning at its tip) with a lantern staff (his Lamp strike) and fire magic;
	# dark hair, a navy tunic with a red scarf and cape (the Knight's head on the Ranger's outfit).
	"tobin": {
		"parts": [KAYKIT + "characters/Knight.glb", KAYKIT + "characters/Ranger.glb"],
		"hidden": ["Knight_Body", "Knight_ArmLeft", "Knight_ArmRight", "Knight_LegLeft", "Knight_LegRight",
				"Knight_Cape", "Knight_Helmet", "Knight_HelmetVisor", "Ranger_Head", "Ranger_Quiver"],
		"animations": KAYKIT_ANIMATIONS,
		"actions": {
			"idle": "Idle_A", "walk": "Walking_A", "run": "Running_A",
			"ready": "Melee_2H_Idle", "attack": "Melee_2H_Attack_Chop", "cast": "Ranged_Magic_Shoot",
			"hit": "Hit_A", "fall": "Death_A", "cheer": "Cheering",
			"spin": "Melee_2H_Attack_Spin", "guard": "Melee_Block", "item": "Use_Item",
			"look": "Ranged_Magic_Spellcasting",
		},
		"palette": {
			"knight": {HAIR: Color(0.22, 0.17, 0.17), BROWS: Color(0.14, 0.1, 0.1)},
			"ranger": {
				Vector2i(0, 1): Color(0.86, 0.2, 0.2),
				Vector2i(5, 0): Color(0.26, 0.34, 0.66),
				Vector2i(6, 0): Color(0.26, 0.34, 0.66),
			},
		},
		"slim": SLIM,
		"legs": LEGS,
		"face": BOY_FACE,
		"tints": {
			"DragonHorn": Color(0.98, 0.84, 0.52),
			"DragonSpine": Color(0.98, 0.84, 0.52),
			"DragonTail": Color(0.66, 0.16, 0.16),
			"DragonWingArm": Color(0.5, 0.1, 0.12),
			"DragonMembrane": Color(0.88, 0.36, 0.3),
		},
		"held": {"handslot.r": KAYKIT + "items/staff.gltf"},
		"ears": {"parts": ["DragonHorn"], "at": Vector3(0.24, 2.0, 0.06), "turn": Vector3(-8.0, 0.0, -10.0), "size": 1.9},
		"tail": {"parts": ["DragonTail", "DragonSpine", "DragonTailGlow"], "at": Vector3(0.0, 0.46, -0.24), "turn": Vector3(0.0, 0.0, 0.0), "size": 1.4},
		"hung": {"bone": "handslot.r", "parts": ["LanternFrame", "LanternGlow"], "at": Vector3(0.3, 0.98, 0.0), "size": 1.25},
		"height": 2.0,
		"turn": 0.0,
	},
	# Maren, the wall guard: a wolf-folk girl, silver haired, in the
	# Knight's armour with a crimson cape, sword (Hew) and crest
	# shield; she throws a spear (Spear Throw).
	"maren": {
		"parts": [KAYKIT + "characters/Rogue.glb", KAYKIT + "characters/Knight.glb"],
		"hidden": ["Rogue_Body", "Rogue_ArmLeft", "Rogue_ArmRight", "Rogue_LegLeft", "Rogue_LegRight",
				"Rogue_Cape", "Knight_Head", "Knight_Helmet", "Knight_HelmetVisor"],
		"animations": KAYKIT_ANIMATIONS,
		"actions": {
			"idle": "Idle_B", "walk": "Walking_B", "run": "Running_A",
			"ready": "Melee_Blocking", "attack": "Melee_Block_Attack", "cast": "Ranged_Magic_Raise",
			"hit": "Melee_Block_Hit", "fall": "Death_B", "cheer": "Cheering",
			"spin": "Melee_2H_Attack_Spin", "guard": "Melee_Block", "item": "Use_Item", "shoot": "Throw",
		},
		"palette": {
			"rogue": {HAIR: Color(0.86, 0.88, 0.95), BROWS: Color(0.4, 0.42, 0.54)},
			"knight": {Vector2i(0, 1): Color(0.76, 0.14, 0.24)},
		},
		"slim": SLIM,
		"legs": LEGS,
		"face": GIRL_FACE,
		"tints": {
			"Hair_": Color(0.86, 0.88, 0.95),
			"BeastEar": Color(0.8, 0.82, 0.9),
			"BeastTail": Color(0.8, 0.82, 0.9),
		},
		"held": {
			"handslot.r": KAYKIT + "items/sword_1handed.gltf",
			"handslot.l": KAYKIT + "items/shield_badge_color.gltf",
		},
		"shots": {"cast": "spear"},
		"ears": {"parts": ["BeastEar_Wolf", "InnerEar_Wolf"], "at": Vector3(0.34, 2.0, -0.02), "turn": Vector3(-6.0, 0.0, -22.0), "size": 1.6},
		"tail": {"parts": ["BeastTail_Wolf"], "at": Vector3(0.0, 0.42, -0.26), "turn": Vector3(0.0, 0.0, 0.0), "size": 1.3},
		"height": 1.95,
		"turn": 0.0,
	},
	# Sefa, the frost healer: an elf girl with long ice-blue hair, a white
	# and blue coat (the Mage without her hat) and her short bow (Loose, an arrow she shoots).
	"sefa": {
		"parts": [KAYKIT + "characters/Mage.glb"],
		"hidden": ["Mage_Hat"],
		"animations": KAYKIT_ANIMATIONS,
		"actions": {
			"idle": "Idle_A", "walk": "Walking_C", "run": "Running_B",
			"ready": "Ranged_Bow_Idle", "attack": "Ranged_Bow_Release", "cast": "Ranged_Magic_Raise",
			"hit": "Hit_B", "fall": "Death_A", "cheer": "Cheering",
			"shoot": "Ranged_Bow_Release", "guard": "Melee_Block", "item": "Use_Item",
		},
		"palette": {
			HAIR: Color(0.66, 0.82, 1.0),
			BROWS: Color(0.38, 0.5, 0.78),
			Vector2i(0, 1): Color(0.92, 0.95, 1.0),
			Vector2i(2, 1): Color(0.3, 0.46, 0.88),
			Vector2i(1, 1): Color(0.34, 0.54, 0.92),
		},
		"slim": SLIM,
		"legs": LEGS,
		"face": GIRL_FACE,
		"tints": {"Hair_": Color(0.66, 0.82, 1.0)},
		"held": {"handslot.l": KAYKIT + "items/bow_withString.gltf"},
		"shots": {"loose": "arrow"},
		"ears": {"parts": ["ElfEar"], "at": Vector3(0.48, 1.6, -0.05), "turn": Vector3(-15.0, 0.0, -68.0)},
		"height": 1.9,
		"turn": 0.0,
	},
	# The foes: Quaternius Ultimate Monsters (the Warden is a KayKit skeleton).
	# Monsters are foes only; their sizes follow the old sprites, a little bigger
	# (flyers measure taller than they look: their raised wings count). Flyers lean
	# forward as they fly, so they turn 40 degrees more towards the camera (they are only foes).
	"gloop": {"parts": [MONSTERS + "blob/GreenBlob.gltf"], "animations": "", "actions": BLOB_ACTIONS, "height": 1.1, "turn": 0.0, "tints": {"Green_Blob": Color(1.5, 2.0, 1.3)}},
	"capling": {"parts": [MONSTERS + "blob/Mushnub.gltf"], "animations": "", "actions": BLOB_ACTIONS, "height": 1.35, "turn": 0.0},
	"pagewing": {"parts": [MONSTERS + "flying/Pigeon.gltf"], "animations": "", "actions": FLYER_ACTIONS, "height": 2.0, "turn": -40.0},
	# A little red demon with a trident.
	"imp": {"parts": [MONSTERS + "big/Demon.gltf"], "animations": "", "actions": BIG_ACTIONS, "height": 1.6, "turn": 0.0},
	"drownling": {"parts": [MONSTERS + "big/Fish.gltf"], "animations": "", "actions": BIG_ACTIONS, "height": 1.8, "turn": 0.0},
	# Alpaking's hood is shaped like a bell; the evolved one is a great golden bell.
	"chimer": {"parts": [MONSTERS + "flying/Alpaking.gltf"], "animations": "", "actions": FLYER_ACTIONS, "height": 2.2, "turn": -40.0},
	"tidebell": {"parts": [MONSTERS + "flying/Alpaking_Evolved.gltf"], "animations": "", "actions": FLYER_ACTIONS, "height": 3.3, "turn": -40.0},
	# The Hollow Warden: an armoured skeleton with the tower's great iron key.
	"warden": {
		"parts": [KAYKIT + "skeletons/Skeleton_Warrior.glb"],
		"animations": KAYKIT_ANIMATIONS,
		"actions": {
			"idle": "Idle_B", "walk": "Walking_B", "run": "Running_A",
			"ready": "Melee_2H_Idle", "attack": "Melee_2H_Attack_Chop", "cast": "Melee_2H_Attack_Spin",
			"hit": "Hit_A", "fall": "Death_A", "cheer": "Cheering",
		},
		"held": {"handslot.r": {"file": KAYKIT + "dungeon/key.gltf", "size": 1.9, "turn": Vector3(0.0, 0.0, 90.0)}},
		"height": 3.0,
		"turn": 0.0,
	},
}


## Looks that change as the party levels up (Tobin's evolutions, see
## docs/spell-schools-plan.md): [party level, name, what changes]. Each stage
## keeps the ones before it; its keys replace the look's (ears, tail, tints,
## worn). The levels are a first guess.
const EVOLUTIONS: Dictionary[String, Array] = {
	"tobin": [
		[5, "Young Sovereign", {
			"ears": {"parts": ["DragonHorn"], "at": Vector3(0.24, 2.0, 0.06), "turn": Vector3(-8.0, 0.0, -10.0), "size": 2.5},
			"tail": {"parts": ["DragonTail", "DragonSpine", "DragonTailGlow"], "at": Vector3(0.0, 0.46, -0.24), "turn": Vector3.ZERO, "size": 1.75},
		}],
		[10, "Sky Sovereign", {
			"worn": [TOBIN_WINGS],
		}],
		[16, "Elder Sovereign", {
			"worn": [TOBIN_WINGS, TOBIN_CROWN],
		}],
	],
}
## Open dragon wings on his back, spread in a V (Sky Sovereign).
## (One part holds both wings.)
const TOBIN_WINGS := {"bone": "hips", "parts": ["DragonWingArm", "DragonMembrane"], "at": Vector3(0.0, 0.95, -0.24),
		"turn": Vector3(-10.0, 0.0, 0.0), "size": 2.3}
## A second, smaller pair of horns in front: a crown of horns (Elder Sovereign).
const TOBIN_CROWN := {"bone": "head", "parts": ["DragonHorn"], "at": Vector3(0.12, 2.12, 0.22),
		"turn": Vector3(-20.0, 0.0, -4.0), "size": 1.6, "mirrored": true}


## The look as it is at a party level: the base look with every evolution
## reached so far laid over it.
static func look_at_level(look_id: String, level: int) -> Dictionary:
	var look: Dictionary = LOOKS[look_id].duplicate()
	for stage: Array in EVOLUTIONS.get(look_id, []):
		if level >= int(stage[0]):
			look.merge(stage[2], true)
	return look


## The name of the evolution reached at a party level ("" for a look without any).
static func evolution_name(look_id: String, level: int) -> String:
	var stages: Array = EVOLUTIONS.get(look_id, [])
	var reached := "Hatchling Sovereign" if not stages.is_empty() else ""
	for stage: Array in stages:
		if level >= int(stage[0]):
			reached = str(stage[1])
	return reached


static func has_look(look_id: String) -> bool:
	return LOOKS.has(look_id)
