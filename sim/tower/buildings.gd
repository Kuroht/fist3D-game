# Building on floors (rules v2): each floor of the home tower has plots, in
# the chambers the party fought through. A building on a plot makes its
# output every day, on top of the floor's use. A resident on the same floor
# who likes the building's kind of work makes it produce WORKER_BONUS more.
# With `state.cheats` off there are no plots, so the JS rules are untouched.
class_name Buildings
extends RefCounted

## Plots on each buildable floor at the start; each open area adds one
## (Areas). One each keeps the expedition close to its targets
## (docs/redesign-plan.md).
const BASE_PLOTS := 1
const WORKER_BONUS := 1.5
## Mood keys in a building's output: they change danger and comfort, not stock.
const MOOD_KEYS: Array[String] = ["comfort", "danger"]


## How many plots a floor has. 0 = none (the core chamber, or cheats off).
static func plot_count(state: GameState, floor_index: int) -> int:
	if not state.cheats or floor_index >= state.floor_uses.size():
		return 0
	# Grown floors (Growth) are bigger: one plot more than a home floor starts with.
	if Growth.depth_of(floor_index) > 0:
		return BASE_PLOTS + 1
	if not BuildingList.ALL_FLOORS.has(floor_index):
		return 0
	return BASE_PLOTS + Areas.open_count(state, floor_index)


## The building on a plot, or "" if it is empty.
static func on_plot(state: GameState, floor_index: int, plot: int) -> String:
	return state.buildings.get(_key(floor_index, plot), "")


## Buildings that can go on this floor, in list order. A grown floor takes
## what its theme's home floor takes.
static func choices(floor_index: int) -> Array[String]:
	var found: Array[String] = []
	for building_id: String in BuildingList.all_ids():
		if BuildingList.building(building_id).floors.has(Growth.base_floor(floor_index)):
			found.append(building_id)
	return found


static func can_afford(state: GameState, building_id: String) -> bool:
	var def := BuildingList.building(building_id)
	return state.coins >= def.coins and state.essence >= def.essence


## Builds on an empty plot. Returns false if not allowed or not affordable.
static func build(state: GameState, floor_index: int, plot: int, building_id: String) -> bool:
	var def := BuildingList.building(building_id)
	if def == null or plot < 0 or plot >= plot_count(state, floor_index):
		return false
	if on_plot(state, floor_index, plot) != "" or not choices(floor_index).has(building_id) or not can_afford(state, building_id):
		return false
	state.coins -= def.coins
	state.essence -= def.essence
	state.buildings[_key(floor_index, plot)] = building_id
	return true


## Clears a plot (nothing is refunded).
static func tear_down(state: GameState, floor_index: int, plot: int) -> void:
	state.buildings.erase(_key(floor_index, plot))


## Does a resident on this floor like this building's work?
static func has_worker(state: GameState, floor_index: int, building_id: String) -> bool:
	var kind := BuildingList.building(building_id).kind
	for resident: Resident in Tower.residents_on(state, floor_index):
		if Content.data().species_def(resident.species).likes == kind:
			return true
	return false


## One building's daily output on this floor, with the worker bonus.
static func output(state: GameState, floor_index: int, building_id: String) -> Dictionary[String, int]:
	var def := BuildingList.building(building_id)
	var bonus := WORKER_BONUS if has_worker(state, floor_index, building_id) else 1.0
	var result: Dictionary[String, int] = {}
	for key: String in def.output:
		# Danger and comfort are a building's nature, not its work.
		result[key] = def.output[key] if MOOD_KEYS.has(key) else JsMath.round_half_up(def.output[key] * bonus)
	return result


## Adds every building on a floor to its share of the forecast.
static func add_to_yield(state: GameState, floor_index: int, floor_yield: FloorYield) -> void:
	for plot: int in plot_count(state, floor_index):
		var building_id := on_plot(state, floor_index, plot)
		if building_id == "":
			continue
		var made := output(state, floor_index, building_id)
		floor_yield.coins += made.get("coins", 0)
		floor_yield.essence += made.get("essence", 0)
		floor_yield.xp += made.get("xp", 0)
		floor_yield.tonics += made.get("tonics", 0)
		floor_yield.forge += made.get("forge", 0)


## Adds the buildings' danger and comfort to the forecast (before visitors).
static func add_mood(state: GameState, forecast: Forecast) -> void:
	for floor_index: int in state.floor_uses.size():
		for plot: int in plot_count(state, floor_index):
			var building_id := on_plot(state, floor_index, plot)
			if building_id == "":
				continue
			var def := BuildingList.building(building_id)
			forecast.comfort += def.output.get("comfort", 0)
			forecast.danger += def.output.get("danger", 0)


static func _key(floor_index: int, plot: int) -> String:
	return "%d:%d" % [floor_index, plot]
