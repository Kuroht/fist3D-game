# All game content in one place. Port of the DATA object in reference/data.js.
# Built by tools/build_content.gd; load it with Content.data().
class_name GameData
extends Resource

## Damage type id -> display name.
@export var damage_types: Dictionary[String, String] = {}
@export var skills: Dictionary[String, SkillDef] = {}
@export var heroes: Dictionary[String, HeroDef] = {}
@export var foes: Dictionary[String, FoeDef] = {}
## The home tower, bottom floor first. The last one is the guardian's core.
@export var floors: Array[FloorDef] = []
@export var expedition: ExpeditionDef
@export var uses: Dictionary[String, UseDef] = {}
@export var species: Dictionary[String, SpeciesDef] = {}
## Rank 1 is ranks[0].
@export var ranks: Array[RankDef] = []
## Day number -> event.
@export var events: Dictionary[int, EventDef] = {}
@export var talk: Dictionary[String, Conversation] = {}


# Lookups that fail loudly, so a typo in an id is caught at once.
func skill(skill_id: String) -> SkillDef:
	assert(skills.has(skill_id), "Unknown skill: " + skill_id)
	return skills[skill_id]


func hero(hero_id: String) -> HeroDef:
	assert(heroes.has(hero_id), "Unknown hero: " + hero_id)
	return heroes[hero_id]


func foe(foe_id: String) -> FoeDef:
	assert(foes.has(foe_id), "Unknown foe: " + foe_id)
	return foes[foe_id]


func species_def(species_id: String) -> SpeciesDef:
	assert(species.has(species_id), "Unknown species: " + species_id)
	return species[species_id]
