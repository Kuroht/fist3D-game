# Builds battle units from content and the save.
# Port of grow(), hero(), allyUnit(), foe() and partyUnits() in reference/sim.js.
class_name UnitFactory
extends RefCounted

## Each gear level adds 8% attack and magic.
const GEAR_BONUS := 0.08
## Evolved monsters get 22% more of most stats.
const EVOLVED_BONUS := 1.22


## Heroes in party order, then the party monster if there is one.
static func party_units(state: GameState) -> Array[Unit]:
	var units: Array[Unit] = []
	for hero_id: String in state.party:
		units.append(make_hero(state, hero_id))
	if state.ally_id != 0:
		var resident := state.find_resident(state.ally_id)
		if resident != null:
			units.append(make_ally(state, resident))
	return units


static func make_hero(state: GameState, hero_id: String) -> Unit:
	var def := Content.data().hero(hero_id)
	var unit := Unit.new()
	unit.key = hero_id
	unit.art = hero_id
	unit.side = Unit.SIDE_PARTY
	unit.display_name = def.display_name
	_apply_growth(unit, def, state.level, state.gear, 1.0, _growth_multiplier(state, hero_id))
	_apply_equipment(unit, Equipment.bonuses(state, hero_id))
	for index: int in def.skill_ids.size():
		if def.skill_levels[index] <= state.level:
			unit.skills.append(def.skill_ids[index])
	_apply_saved_health(unit, state, hero_id)
	return unit


## The recruited monster. It gets half the gear bonus.
static func make_ally(state: GameState, resident: Resident) -> Unit:
	var def := Content.data().species_def(resident.species)
	var evolved := resident.tier > 1
	var unit := Unit.new()
	unit.key = "ally"
	unit.art = resident.species
	unit.tier = resident.tier
	unit.side = Unit.SIDE_PARTY
	unit.display_name = def.evolved_name if evolved else def.display_name
	_apply_growth(unit, def, state.level, state.gear * 0.5, EVOLVED_BONUS if evolved else 1.0)
	unit.skills.append_array(def.skill_ids)
	if evolved and def.evolved_skill != "":
		unit.skills.append(def.evolved_skill)
	_apply_saved_health(unit, state, "ally")
	return unit


static func make_foe(foe_id: String) -> Unit:
	var def := Content.data().foe(foe_id)
	var unit := Unit.new()
	unit.key = foe_id
	unit.art = foe_id
	unit.side = Unit.SIDE_FOES
	unit.display_name = def.display_name
	unit.hp = def.hp
	unit.hp_max = def.hp
	unit.atk = def.atk
	unit.mag = def.atk  # enemies use attack for everything
	unit.defense = def.defense
	unit.speed = def.speed
	unit.guard = def.guard
	unit.guard_max = def.guard
	unit.weaknesses = def.weaknesses.duplicate()
	unit.boss = def.boss
	return unit


# Boundless Growth: Tobin gains more per level than anyone else.
static func _growth_multiplier(state: GameState, hero_id: String) -> float:
	if hero_id == "tobin" and Cheats.has(state, Cheats.BOUNDLESS_GROWTH):
		return Cheats.GROWTH_MULTIPLIER
	return 1.0


# Equipment adds flat bonuses on top (rules v2; all zero with cheats off).
static func _apply_equipment(unit: Unit, bonus: Dictionary[String, int]) -> void:
	unit.hp_max += bonus["hp"]
	unit.sp_max += bonus["sp"]
	unit.atk += bonus["atk"]
	unit.mag += bonus["mag"]
	unit.defense += bonus["defense"]
	unit.speed += bonus["speed"]


# Stats at a level: base + growth * (level - 1), then gear and the multiplier.
# The order of the maths matches sim.js exactly, so rounding matches too. [grow]
# growth_speed scales the levels gained (Boundless Growth); 1 = the JS rule.
static func _apply_growth(unit: Unit, def: GrowingUnitDef, level: int, gear: float, multiplier: float, growth_speed: float = 1.0) -> void:
	var steps := float(level - 1) * growth_speed
	var gear_multiplier := (1.0 + gear * GEAR_BONUS) * multiplier
	unit.hp_max = JsMath.round_half_up((def.hp + def.hp_growth * steps) * multiplier)
	unit.sp_max = JsMath.round_half_up(def.sp + def.sp_growth * steps)
	unit.atk = (def.atk + def.atk_growth * steps) * gear_multiplier
	unit.mag = (def.mag + def.mag_growth * steps) * gear_multiplier
	unit.defense = (def.defense + def.defense_growth * steps) * multiplier + gear
	unit.speed = def.speed + steps * 0.5


# The save keeps HP and SP as shares of max, so they survive level-ups.
# A unit always starts a battle with at least 1 HP.
static func _apply_saved_health(unit: Unit, state: GameState, save_key: String) -> void:
	var hp_share := float(state.hp_ratio.get(save_key, 1.0))
	var sp_share := float(state.sp_ratio.get(save_key, 1.0))
	unit.hp = clampi(JsMath.round_half_up(hp_share * unit.hp_max), 1, unit.hp_max)
	unit.sp = clampi(JsMath.round_half_up(sp_share * unit.sp_max), 0, unit.sp_max)
