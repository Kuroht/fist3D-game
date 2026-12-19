# Growing the tower (rules v2, milestone 13). Once the expedition is won the
# party can dive deeper: a new floor waits on top of the home tower. Beating
# it adds it to the tower (a use, residents, plots), and the next one waits
# above, stronger. There is no last floor, to match Tobin's endless growth.
#
# Floors are made from the depth alone (seeded Rng), so the save only keeps
# how many have been claimed (`GameState.grown_floors`). Depth 1 is the
# first floor above the core. Its rooms reuse the home floors' themes.
class_name Growth
extends RefCounted

const PHASE_DIVE := "dive"
## The home floors' themes, in the order new floors take them. Each is like
## the home floor at the same position (its use, its buildings).
const THEMES: Array[String] = ["cellar", "fungus", "library", "forge"]
const FITS: Dictionary[String, String] = {"cellar": "garden", "fungus": "den", "library": "school", "forge": "forge"}
## Name parts: an adjective for the depth, a place for the theme.
const ADJECTIVES: Array[String] = ["Hushed", "Gilded", "Hollow", "Ember", "Sunken", "Whispering", "Lantern", "Starlit", "Bramble", "Iron", "Tidal", "Ashen"]
const PLACES: Dictionary[String, Array] = {
	"cellar": ["vault", "root store", "undercroft"],
	"fungus": ["grotto", "spore garden", "mire"],
	"library": ["archive", "reading hall", "scriptorium"],
	"forge": ["foundry", "smeltery", "anvil hall"],
}
## The home monsters each theme draws on; deeper floors make them stronger.
const FOES: Dictionary[String, Array] = {
	"cellar": ["gloop", "capling", "imp"],
	"fungus": ["capling", "gloop", "pagewing"],
	"library": ["pagewing", "capling", "imp"],
	"forge": ["imp", "pagewing", "gloop"],
}
## Depth 1 foes are about as strong as the expedition's; each floor adds more.
## Power scales attack and rewards; health grows faster, so fights stay long.
const BASE_POWER := 3.0
const POWER_PER_DEPTH := 0.6
const REWARD_PER_DEPTH := 0.5
const BASE_HEALTH := 9.0
const HEALTH_PER_DEPTH := 4.0
## Floors from this depth on have a third fight.
const THIRD_FIGHT_DEPTH := 4
const SEED_SALT := 7919

static var _floors: Dictionary[int, FloorDef] = {}


## Every floor of the home tower: the climb's five, then the grown ones.
static func tower_floors(state: GameState) -> Array[FloorDef]:
	var all_floors: Array[FloorDef] = Content.data().floors.duplicate()
	for depth: int in range(1, state.grown_floors + 1):
		all_floors.append(floor_def(depth))
	return all_floors


static func floor_count(state: GameState) -> int:
	return Content.data().floors.size() + state.grown_floors


## A floor of the home tower by its index (grown ones included).
static func floor_at(floor_index: int) -> FloorDef:
	var home := Content.data().floors
	if floor_index < home.size():
		return home[floor_index]
	return floor_def(floor_index - home.size() + 1)


## How far above the core a floor is (0 for the climb's own floors).
static func depth_of(floor_index: int) -> int:
	return maxi(0, floor_index - Content.data().floors.size() + 1)


## The home floor a grown floor is modelled on (itself for home floors).
static func base_floor(floor_index: int) -> int:
	var depth := depth_of(floor_index)
	if depth == 0:
		return floor_index
	return THEMES.find(floor_at(floor_index).theme)


## The floor at this depth, the same every time.
static func floor_def(depth: int) -> FloorDef:
	if _floors.has(depth):
		return _floors[depth]
	var rng := Rng.new(depth * SEED_SALT)
	var theme := THEMES[(depth - 1) % THEMES.size()]
	var places: Array = PLACES[theme]
	var result := FloorDef.new()
	result.theme = theme
	result.fits = FITS[theme]
	result.display_name = "%s %s" % [ADJECTIVES[rng.next_index(ADJECTIVES.size())], str(places[rng.next_index(places.size())])]
	var pool: Array = FOES[theme]
	var fight_count := 3 if depth >= THIRD_FIGHT_DEPTH else 2
	for fight_number: int in fight_count:
		var fight := FightDef.new()
		for slot: int in 2 + mini(fight_number, 1):
			fight.foe_ids.append(str(pool[rng.next_index(pool.size())]))
		result.fights.append(fight)
	result.chest.assign({"coins": 40 * depth, "tonics": 2} if depth % 2 == 1 else {"gear": 1, "tonics": 1})
	_floors[depth] = result
	return result


## Can the party dive for a new floor? After the expedition, from the tower.
static func can_dive(state: GameState) -> bool:
	return state.cheats and state.won and state.phase == Climb.PHASE_MANAGE


## Leaves the tower screen for the next new floor.
static func dive(state: GameState) -> void:
	state.phase = PHASE_DIVE
	state.floor_index = floor_count(state)
	state.fight_index = 0
	Climb.arrive(state)


static func diving(state: GameState) -> bool:
	return state.phase == PHASE_DIVE


## The new floor is won: it joins the tower, with no use yet.
static func claim_floor(state: GameState) -> void:
	state.grown_floors += 1
	state.floor_uses.append(Tower.USE_NONE)


## How much harder foes hit, and pay, at this depth (1.0 at depth 0).
static func power(depth: int) -> float:
	if depth <= 0:
		return 1.0
	return BASE_POWER + POWER_PER_DEPTH * (depth - 1)


## How much more experience and coins foes pay at this depth. Less than
## their strength grows, or the party would level as fast as floors get harder.
static func reward(depth: int) -> float:
	return 1.0 + REWARD_PER_DEPTH * maxi(depth, 0)


## How much more health foes have at this depth (1.0 at depth 0).
static func health(depth: int) -> float:
	if depth <= 0:
		return 1.0
	return BASE_HEALTH + HEALTH_PER_DEPTH * (depth - 1)


## Makes a foe as strong as its depth: more health and attack, a little
## more defence. (Battle pays out reward(depth) for it.)
static func scale_foe(unit: Unit, depth: int) -> void:
	if depth <= 0:
		return
	var factor := power(depth)
	unit.hp_max = JsMath.round_half_up(unit.hp_max * health(depth))
	unit.hp = unit.hp_max
	unit.atk *= factor
	unit.mag *= factor
	unit.defense *= 1.0 + (factor - 1.0) * 0.5
	unit.guard += depth / 3
	unit.guard_max = unit.guard
