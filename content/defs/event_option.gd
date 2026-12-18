# One of the two answers to a tower event, and what it changes.
class_name EventOption
extends Resource

@export var label: String = ""
## What happens, shown after picking it.
@export_multiline var say: String = ""
## Coins needed to pick this answer. 0 = always allowed. [need]
@export var need_coins: int = 0
@export var coins: int = 0
@export var comfort: int = 0
@export var xp: int = 0
