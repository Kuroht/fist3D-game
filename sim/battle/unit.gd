# One fighter in a battle: a hero, the party's monster, or an enemy.
# Lives only while the battle runs; the save keeps only HP/SP ratios.
class_name Unit
extends RefCounted

const SIDE_PARTY := "us"
const SIDE_FOES := "foe"

## Position in Battle.units. Events refer to units by this number. [i]
var index: int = 0
## Hero id, "ally" for the party monster, or foe id.
var key: String = ""
## Which sprite to draw (hero id, species id or foe id).
var art: String = ""
var side: String = SIDE_PARTY
var display_name: String = ""  # [name]
## Monster tier (party monster only).
var tier: int = 0
var hp: int = 0
var hp_max: int = 0
var sp: int = 0
var sp_max: int = 0
var atk: float = 0.0
var mag: float = 0.0
var defense: float = 0.0  # [def]
var speed: float = 0.0  # [spd]
## Guard pips left (enemies only).
var guard: int = 0
var guard_max: int = 0
var weaknesses: Array[String] = []  # [weak]
var boss: bool = false
var skills: Array[String] = []
## Rounds left shattered. While above 0 the unit loses its turns. [shat]
var shatter_turns: int = 0
## Rounds left of drawing attacks with less damage taken. [wall]
var wall_rounds: int = 0
## Defending: half damage until the unit's next turn.
var guarding: bool = false
## Wind-up move to use on the next turn. Empty = none. [charge]
var charge_move: String = ""
## Weaknesses the player knows for this unit.
var known: Array[String] = []
## Position in a boss's move cycle. [cyc]
var cycle_step: int = 0


func is_alive() -> bool:
	return hp > 0


func is_foe() -> bool:
	return side == SIDE_FOES


func is_shattered() -> bool:
	return shatter_turns > 0


func health_ratio() -> float:
	return float(hp) / float(hp_max)


## Reads a stat by name, as skills store it ("atk" or "mag"). [u[s.stat]]
func stat(stat_name: String) -> float:
	match stat_name:
		"atk":
			return atk
		"mag":
			return mag
	push_error("Unknown stat: " + stat_name)
	return 0.0
