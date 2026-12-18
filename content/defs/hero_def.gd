# A party hero. Skills unlock at a party level.
# skill_ids[i] unlocks at skill_levels[i] (two lists of the same length).
class_name HeroDef
extends GrowingUnitDef

@export var skill_ids: Array[String] = []
@export var skill_levels: Array[int] = []
