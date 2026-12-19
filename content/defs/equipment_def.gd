# One piece of equipment (rules v2, not in reference/data.js).
# Its bonuses are added on top of a hero's stats from level and gear.
class_name EquipmentDef
extends Resource

const WEAPON := "weapon"
const ARMOR := "armor"
const CHARM := "charm"
const SLOTS: Array[String] = [WEAPON, ARMOR, CHARM]

@export var id: String = ""
@export var display_name: String = ""
## WEAPON, ARMOR or CHARM. A hero wears one of each.
@export var slot: String = ""
## Only this hero can use it (weapons). Empty = anyone.
@export var hero_id: String = ""
@export var description: String = ""
@export var hp: int = 0
@export var sp: int = 0
@export var atk: int = 0
@export var mag: int = 0
@export var defense: int = 0
@export var speed: int = 0


## Short bonus text such as "+5 ATK, +2 DEF".
func bonus_text() -> String:
	var parts: Array[String] = []
	for pair: Array in [[hp, "HP"], [sp, "SP"], [atk, "ATK"], [mag, "MAG"], [defense, "DEF"], [speed, "SPD"]]:
		if int(pair[0]) != 0:
			parts.append("%+d %s" % [pair[0], pair[1]])
	return ", ".join(parts)
