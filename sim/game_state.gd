# Everything that is saved: party, progress and the tower.
# Port of the object made by newGame() in reference/sim.js.
# The JS name is in brackets where it differs.
class_name GameState
extends RefCounted

## "climb" (fighting up the tower), "manage" (running it) or "expedition".
var phase: String = "climb"
var floor_index: int = 0  # [floor]
var fight_index: int = 0  # [fight]
var opened_chests: Array[int] = []  # [chests]
## Expedition floors whose chest was opened (not in the JS: its runs never repeat).
var expedition_chests: Array[int] = []
## Conversations already shown, by id. [seen]
var seen_talks: Dictionary[String, bool] = {}
## Hero ids in the party.
var party: Array[String] = ["tobin", "maren"]
## The party shares one level. [lv]
var level: int = 1
var xp: int = 0
var gear: int = 0
## Progress towards the next gear upgrade. [forge]
var forge_progress: int = 0
## Health as a share of max, 0 to 1, per hero id plus "ally". Missing = full. [hp]
var hp_ratio: Dictionary[String, float] = {}
## Skill points as a share of max, like hp_ratio. [sp]
var sp_ratio: Dictionary[String, float] = {}
var tonics: int = 2
var coins: int = 0
var essence: int = 0
var day: int = 1
var rank: int = 1
var comfort: int = 0
## Day of the tower event waiting for an answer. 0 = none. [event]
var event_day: int = 0
## The use of each floor of the home tower, such as "den". [floors]
var floor_uses: Array[String] = []
var residents: Array[Resident] = []  # [res]
var next_resident_id: int = 1  # [nextId]
## Id of the resident fighting in the party. 0 = none. [ally]
var ally_id: int = 0
var won: bool = false
## Weaknesses the player has found: foe id -> list of damage types. [known]
## (Godot can't type the inner list, so it holds Strings by convention.)
var known_weaknesses: Dictionary[String, Array] = {}
## Where the explorer last stood, so Continue puts them back there:
## {"phase", "floor", "x", "z"}. Empty = at the floor's entrance.
## Not a rule of the game (the JS has no map), only where the save left off.
var explore_spot: Dictionary = {}
## Rules v2: Tobin's cheats (see Cheats). False plays by reference/*.js exactly,
## which the parity tests and the balance comparison with Node use.
var cheats: bool = true
## Rules v2: equipment the party owns (item ids, see EquipmentList)...
var equipment: Array[String] = []
## ...and who wears what: hero id -> {slot: item id}.
var equipped: Dictionary[String, Dictionary] = {}
## Rules v2: buildings on plots, "floor:plot" -> building id (see Buildings).
var buildings: Dictionary[String, String] = {}
## Rules v2: floors added on top of the home tower by diving (see Growth).
var grown_floors: int = 0


## A brand new game at the bottom of the tower.
static func new_game() -> GameState:
	var state := GameState.new()
	for floor_def: FloorDef in Content.data().floors:
		state.floor_uses.append("none")
	Equipment.give_starting_kit(state)
	return state


## A save that starts right after the climb, for testing the second half.
static func skip_to_tower() -> GameState:
	var state := new_game()
	state.party = ["tobin", "maren", "sefa"]
	state.level = 5
	state.gear = 1
	state.tonics = 4
	state.coins = 90
	for talk_id: String in ["intro", "sefa", "library", "warden", "claim"]:
		state.seen_talks[talk_id] = true
	Tower.claim(state)
	return state


## Items that skills and chests refer to by name, such as "tonics".
## (JS reads these as G[name].)
func get_item(item_name: String) -> int:
	match item_name:
		"tonics":
			return tonics
		"coins":
			return coins
		"essence":
			return essence
		"gear":
			return gear
	push_error("Unknown item: " + item_name)
	return 0


func add_item(item_name: String, amount: int) -> void:
	match item_name:
		"tonics":
			tonics += amount
		"coins":
			coins += amount
		"essence":
			essence += amount
		"gear":
			gear += amount
		_:
			push_error("Unknown item: " + item_name)


func find_resident(resident_id: int) -> Resident:
	for resident: Resident in residents:
		if resident.id == resident_id:
			return resident
	return null
