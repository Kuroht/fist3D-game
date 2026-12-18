# One battle action: a hero skill, a monster skill or an enemy move.
# Mirrors an entry of "skills" in reference/data.js (JS names in brackets).
class_name SkillDef
extends Resource

@export var id: String = ""
@export var display_name: String = ""  # [name]
## Damage type such as "fire". Empty for skills that deal no damage. [type]
@export var damage_type: String = ""
## Which unit stat drives the skill: "atk" or "mag". Empty if none.
@export var stat: String = ""
@export var power: float = 0.0  # [pow]
@export var sp_cost: int = 0  # [sp]
## Who it affects: "foe", "foes", "ally", "allies" or "self". [to]
@export var target: String = "foe"
## A basic attack: flames add extra hits instead of extra power.
@export var basic: bool = false
## Reveals hidden weaknesses.
@export var reveal: bool = false
## Rounds of "wall" (draws attacks, takes less damage). 0 = not a wall skill. [wall]
@export var wall_rounds: int = 0
## The Defend action. [guard]
@export var guard: bool = false
## Spending flames does nothing for this action. [noFlame]
@export var no_flame: bool = false
@export var heal: bool = false
## Heals this share of max HP instead of using a stat. 0 = unused. [pct]
@export var heal_percent: float = 0.0
## The GameState item this uses up, such as "tonics". Empty = none.
@export var item: String = ""
## For wind-up moves: the move used on the unit's next turn. [charge]
@export var charge_move: String = ""
## Warning shown while a wind-up is pending.
@export var tell: String = ""
@export_multiline var info: String = ""
