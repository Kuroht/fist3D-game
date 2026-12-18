# A tower floor: the fights on the way up, its chest, and the use it is
# naturally good at once the player runs the tower.
class_name FloorDef
extends Resource

@export var display_name: String = ""
## Art theme, such as "cellar". Picks the room's palette and light.
@export var theme: String = ""
## The use this floor is naturally good at. Empty = none (the core).
@export var fits: String = ""
@export var fights: Array[FightDef] = []
## What the chest holds: item name -> amount, e.g. {"tonics": 2}. Empty = no chest.
@export var chest: Dictionary[String, int] = {}
