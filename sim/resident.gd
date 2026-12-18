# A monster that lives in the player's tower. Part of the save.
# JS object: { id, sp, tier, grow, at }.
class_name Resident
extends RefCounted

## Not on any floor (in the party, or waiting to be placed).
const NOWHERE := -1

var id: int = 0
var species: String = ""  # [sp]
## 1 = normal, 2 = evolved.
var tier: int = 1
## Growth points towards evolving. [grow]
var growth: int = 0
## Floor index it works on, or NOWHERE. [at]
var floor_index: int = NOWHERE


func _init(resident_id: int = 0, species_id: String = "", start_tier: int = 1) -> void:
	id = resident_id
	species = species_id
	tier = start_tier
