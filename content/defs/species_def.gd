# A monster species the player can summon, post to a floor or take into the party.
class_name SpeciesDef
extends GrowingUnitDef

## Name after it evolves (tier 2). [evo]
@export var evolved_name: String = ""
## Essence it costs to summon, before the per-resident surcharge.
@export var cost: int = 0
## The floor use it likes. It grows faster and works harder there.
@export var likes: String = ""
@export var skill_ids: Array[String] = []
## Extra skill learned on evolving. Empty = none. [evoSkill]
@export var evolved_skill: String = ""
## Fixed residents (the guardian) can never join the party.
@export var fixed: bool = false
