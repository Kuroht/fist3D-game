# Running the tower: one call to pass_day() is one day.
# Port of the "running the tower" part of reference/sim.js, plus claimTower().
class_name Tower
extends RefCounted

## The guardian's floor. It never gets a use.
const CORE_FLOOR := 4
## Changing a floor that already has a use costs this many coins. [SWAP]
const SWAP_COST := 20
## Each resident (not the guardian) makes the next summon this much dearer.
const SUMMON_SURCHARGE := 6
## A resident evolves after this many growth points.
const GROWTH_TO_EVOLVE := 6
## A floor used for what it is naturally good at makes 50% more.
const FIT_BONUS := 1.5
const MAX_TONICS := 9
const MAX_GARDEN_TONICS := 3
const USE_NONE := "none"


## Beating the guardian: the tower becomes the player's, and the guardian
## stays on as a resident. [claimTower]
static func claim(state: GameState) -> void:
	state.phase = "manage"
	state.floor_index = 0
	state.fight_index = 0
	state.day = 1
	state.coins += 60
	state.essence += 45
	state.residents.append(Resident.new(_take_resident_id(state), "warden", 2))
	PartyRules.rest(state)


## Residents working on one floor. [at]
static func residents_on(state: GameState, floor_index: int) -> Array[Resident]:
	var found: Array[Resident] = []
	for resident: Resident in state.residents:
		if resident.floor_index == floor_index:
			found.append(resident)
	return found


## Residents allowed per floor at the current rank. [slots]
static func slots(state: GameState) -> int:
	return Areas.ranks(state)[state.rank - 1].slots  # rules v2 adds ranks


## How hard a resident works on a floor: its tier, +1 if it likes the use. [power]
static func resident_power(resident: Resident, use: String) -> int:
	var likes := Content.data().species_def(resident.species).likes
	return resident.tier + (1 if likes == use else 0)


## Forge progress needed for the next gear level. [forgeNeed]
static func forge_need(state: GameState) -> int:
	return 8 + state.gear * 5


## What one day will bring, with each floor's share, before you commit.
static func forecast(state: GameState) -> Forecast:
	var result := Forecast.new()
	_add_danger_and_comfort(state, result)
	Buildings.add_mood(state, result)  # rules v2 (nothing with cheats off)
	var gap := result.danger - result.comfort
	# Danger draws adventurers; danger above comfort scares them off.
	result.visitors = maxi(1, JsMath.round_half_up(3 + state.rank * 2 + mini(result.danger, result.comfort) * 1.6 - maxi(0, gap) * 1.5))
	result.mood = _mood(result.danger, gap)
	for floor_index: int in state.floor_uses.size():
		var floor_yield := _floor_yield(state, floor_index, result.visitors)
		Buildings.add_to_yield(state, floor_index, floor_yield)
		result.floors.append(floor_yield)
		result.coins += floor_yield.coins
		result.essence += floor_yield.essence
		result.xp += floor_yield.xp
		result.tonics += floor_yield.tonics
		result.forge += floor_yield.forge
	result.coins += result.visitors  # every visitor pays a gate fee
	return result


## Ends the day: collects the forecast, grows residents, rests the party,
## and queues the day's event if there is one. [passDay]
static func pass_day(state: GameState) -> DayReport:
	var report := DayReport.new()
	var today := forecast(state)
	report.forecast = today
	state.day += 1
	state.coins += today.coins
	state.essence += today.essence
	state.tonics = mini(MAX_TONICS, state.tonics + today.tonics)
	var level_ups := 0
	if today.xp > 0:
		level_ups = PartyRules.gain_xp(state, today.xp)
	state.forge_progress += today.forge
	var gear_ups := 0
	while state.forge_progress >= forge_need(state):
		state.forge_progress -= forge_need(state)
		state.gear += 1
		gear_ups += 1
	_grow_residents(state, report)
	if level_ups > 0:
		report.news.append(TowerNews.new(TowerNews.LEVEL, "", state.level))
		for cheat_name: String in Cheats.learned_between(state, state.level - level_ups, state.level):
			var news := TowerNews.new(TowerNews.CHEAT)
			news.cheat_name = cheat_name
			report.news.append(news)
	if gear_ups > 0:
		report.news.append(TowerNews.new(TowerNews.GEAR, "", state.gear))
	PartyRules.rest(state)
	if Content.data().events.has(state.day):
		state.event_day = state.day
	return report


## Gives a floor a use. The first use is free; changing it costs SWAP_COST.
## Returns false if not allowed. [setUse]
static func set_use(state: GameState, floor_index: int, use: String) -> bool:
	if floor_index >= CORE_FLOOR or state.floor_uses[floor_index] == use:
		return false
	var cost := 0 if state.floor_uses[floor_index] == USE_NONE else SWAP_COST
	if state.coins < cost:
		return false
	state.coins -= cost
	state.floor_uses[floor_index] = use
	return true


## Essence needed to summon a species. [summonCost]
static func summon_cost(state: GameState, species_id: String) -> int:
	var owned := 0
	for resident: Resident in state.residents:
		if resident.species != "warden":
			owned += 1
	return Content.data().species_def(species_id).cost + owned * SUMMON_SURCHARGE


## Summons a new resident (not placed anywhere yet). Returns null if the
## player can't afford it.
static func summon(state: GameState, species_id: String) -> Resident:
	var cost := summon_cost(state, species_id)
	if state.essence < cost:
		return null
	state.essence -= cost
	var resident := Resident.new(_take_resident_id(state), species_id, 1)
	state.residents.append(resident)
	return resident


## Takes a resident into the party (fully healed). The guardian can't come.
## [place(G, id, 'party')]
static func place_in_party(state: GameState, resident_id: int) -> bool:
	var resident := state.find_resident(resident_id)
	if Content.data().species_def(resident.species).fixed:
		return false
	state.ally_id = resident_id
	resident.floor_index = Resident.NOWHERE
	state.hp_ratio["ally"] = 1.0
	state.sp_ratio["ally"] = 1.0
	return true


## Posts a resident to a floor, or takes it off with Resident.NOWHERE.
## The floor needs a use and a free slot. [place(G, id, floor)]
static func place_on_floor(state: GameState, resident_id: int, floor_index: int) -> bool:
	var resident := state.find_resident(resident_id)
	if floor_index >= 0:
		if state.floor_uses[floor_index] == USE_NONE or residents_on(state, floor_index).size() >= slots(state):
			return false
	if state.ally_id == resident_id:
		state.ally_id = 0
	resident.floor_index = floor_index
	return true


## The next rank, or null at the top. [nextRank]
static func next_rank(state: GameState) -> RankDef:
	var ranks := Areas.ranks(state)
	if state.rank >= ranks.size():
		return null
	return ranks[state.rank]


## Rank-ups need party level as well as coins: the hero always fights.
static func can_rank_up(state: GameState) -> bool:
	var rank := next_rank(state)
	return rank != null and state.level >= rank.need_level and state.coins >= rank.cost


static func rank_up(state: GameState) -> bool:
	if not can_rank_up(state):
		return false
	state.coins -= next_rank(state).cost
	state.rank += 1
	Areas.claim_finds(state)  # rules v2: nothing with cheats off
	return true


## Answers the waiting event with "a" or "b". Returns null if the player
## can't afford that answer. [answer]
static func answer_event(state: GameState, pick: String) -> EventAnswer:
	var event := Content.data().events[state.event_day]
	var option := event.option_a if pick == "a" else event.option_b
	if option.need_coins > 0 and state.coins < option.need_coins:
		return null
	state.coins += option.coins
	state.comfort += option.comfort
	var answer := EventAnswer.new()
	answer.say = option.say
	if option.xp > 0:
		answer.level_ups = PartyRules.gain_xp(state, option.xp)
	state.event_day = 0
	return answer


# Dens bring danger; towns and gardens bring comfort.
static func _add_danger_and_comfort(state: GameState, result: Forecast) -> void:
	result.comfort = 2 + state.comfort
	for floor_index: int in state.floor_uses.size():
		if floor_index == CORE_FLOOR:
			continue
		var residents := residents_on(state, floor_index)
		match state.floor_uses[floor_index]:
			"den":
				result.danger += 1
				for resident: Resident in residents:
					result.danger += resident.tier
			"town":
				result.comfort += 3 + residents.size()
			"garden":
				result.comfort += 2


static func _mood(danger: int, gap: int) -> String:
	if danger == 0:
		return Forecast.MOOD_BORED
	if gap > 0:
		return Forecast.MOOD_SCARED
	if gap < -3:
		return Forecast.MOOD_CALM
	return Forecast.MOOD_KEEN


# One floor's output for a day. More (and happier) residents make more.
static func _floor_yield(state: GameState, floor_index: int, visitors: int) -> FloorYield:
	var result := FloorYield.new()
	var use := state.floor_uses[floor_index]
	if floor_index >= CORE_FLOOR or use == USE_NONE:
		return result
	var power := 0
	for resident: Resident in residents_on(state, floor_index):
		power += resident_power(resident, use)
	var fit := FIT_BONUS if Content.data().floors[floor_index].fits == use else 1.0
	match use:
		"den":
			result.essence = JsMath.round_half_up((3 + power * 2 + visitors * 0.7) * fit)
		"town":
			result.coins = JsMath.round_half_up(visitors * (1.6 + power * 0.35) * fit)
		"garden":
			result.tonics = mini(MAX_GARDEN_TONICS, JsMath.round_half_up((0.7 + power * 0.25) * fit))
		"school":
			result.xp = JsMath.round_half_up((9 + power * 5) * fit)
		"forge":
			result.forge = JsMath.round_half_up((2 + power * 1.4) * fit)
	return result


# Residents on a floor grow each day, twice as fast on a floor they like.
static func _grow_residents(state: GameState, report: DayReport) -> void:
	for resident: Resident in state.residents:
		if resident.floor_index < 0 or resident.tier >= 2:
			continue
		var likes := Content.data().species_def(resident.species).likes
		resident.growth += 2 if likes == state.floor_uses[resident.floor_index] else 1
		if resident.growth >= GROWTH_TO_EVOLVE:
			resident.tier = 2
			report.news.append(TowerNews.new(TowerNews.EVOLVE, resident.species))


static func _take_resident_id(state: GameState) -> int:
	var resident_id := state.next_resident_id
	state.next_resident_id += 1
	return resident_id
