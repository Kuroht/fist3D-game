# Turns Godot sim objects into the same dictionaries the JavaScript reference
# produces, so tests can compare them with tests/golden/*.json.
# Test-only: the sim itself never needs the JavaScript names.
class_name JsShapes
extends RefCounted


static func event(battle_event: BattleEvent) -> Dictionary:
	var shape: Dictionary = {"t": battle_event.kind}
	match battle_event.kind:
		BattleEvent.USE:
			shape["u"] = battle_event.unit
			shape["skill"] = battle_event.skill
			shape["flames"] = battle_event.flames
			shape["to"] = Array(battle_event.targets)
		BattleEvent.CHARGE:
			shape["u"] = battle_event.unit
			shape["text"] = battle_event.text
		BattleEvent.REVEAL:
			shape["u"] = battle_event.unit
			shape["n"] = battle_event.count
		BattleEvent.HEAL:
			shape["to"] = battle_event.target
			shape["amt"] = battle_event.amount
			shape["up"] = battle_event.revived
		BattleEvent.HIT:
			shape["u"] = battle_event.unit
			shape["to"] = battle_event.target
			shape["dmg"] = battle_event.damage
			shape["type"] = battle_event.damage_type
			if battle_event.unit != BattleEvent.BELL:
				shape["weak"] = battle_event.weak
		BattleEvent.ROUND:
			shape["n"] = battle_event.count
		BattleEvent.TOLL:
			pass
		BattleEvent.END:
			shape["win"] = battle_event.win
			shape["xp"] = battle_event.xp
			shape["coins"] = battle_event.coins
			shape["ups"] = battle_event.level_ups
		_:
			# guard, shatter, ko, recover
			shape["u"] = battle_event.unit
	return shape


static func party_snapshot(state: GameState) -> Dictionary:
	return {
		"lv": state.level, "xp": state.xp, "coins": state.coins, "tonics": state.tonics,
		"gear": state.gear, "hp": state.hp_ratio.duplicate(), "sp": state.sp_ratio.duplicate(),
		"known": state.known_weaknesses.duplicate(true),
	}


static func tower_snapshot(state: GameState) -> Dictionary:
	var residents: Array = []
	for resident: Resident in state.residents:
		residents.append({"id": resident.id, "sp": resident.species, "tier": resident.tier, "grow": resident.growth, "at": resident.floor_index})
	return {
		"day": state.day, "coins": state.coins, "essence": state.essence, "tonics": state.tonics,
		"lv": state.level, "xp": state.xp, "gear": state.gear, "forge": state.forge_progress,
		"rank": state.rank, "comfort": state.comfort,
		"ally": null if state.ally_id == 0 else state.ally_id,
		"event": null if state.event_day == 0 else state.event_day,
		"uses": state.floor_uses.duplicate(), "res": residents,
	}


static func forecast(result: Forecast) -> Dictionary:
	var floors: Array = []
	for floor_yield: FloorYield in result.floors:
		floors.append({"coins": floor_yield.coins, "essence": floor_yield.essence, "xp": floor_yield.xp, "tonics": floor_yield.tonics, "forge": floor_yield.forge})
	return {
		"coins": result.coins, "essence": result.essence, "xp": result.xp, "tonics": result.tonics,
		"forge": result.forge, "danger": result.danger, "comfort": result.comfort,
		"visitors": result.visitors, "mood": result.mood, "floors": floors,
	}


static func day_report(report: DayReport) -> Dictionary:
	var shape := forecast(report.forecast)
	var news: Array = []
	for item: TowerNews in report.news:
		if item.kind == TowerNews.EVOLVE:
			news.append({"t": item.kind, "sp": item.species})
		else:
			news.append({"t": item.kind, "n": item.value})
	shape["news"] = news
	return shape


static func rank(state: GameState) -> Variant:
	var next := Tower.next_rank(state)
	if next == null:
		return null
	return {"need": next.need_level, "cost": next.cost, "slots": next.slots, "ok": Tower.can_rank_up(state)}


static func answer(result: EventAnswer) -> Variant:
	if result == null:
		return null
	return {"say": result.say, "ups": result.level_ups}


## Compares two JSON-like values. Numbers compare by value (JSON makes every
## number a float). Returns "" if equal, else where the first difference is.
static func difference(actual: Variant, expected: Variant, path: String = "") -> String:
	var actual_is_number := actual is int or actual is float
	var expected_is_number := expected is int or expected is float
	if actual_is_number and expected_is_number:
		if absf(float(actual) - float(expected)) > 1e-12:
			return "%s: expected %s, got %s" % [path, str(expected), str(actual)]
		return ""
	if typeof(actual) != typeof(expected):
		return "%s: expected %s, got %s" % [path, JSON.stringify(expected), JSON.stringify(actual)]
	if expected is Array:
		var expected_list: Array = expected
		var actual_list: Array = actual
		if actual_list.size() != expected_list.size():
			return "%s: expected %d items, got %d" % [path, expected_list.size(), actual_list.size()]
		for index: int in expected_list.size():
			var found := difference(actual_list[index], expected_list[index], "%s[%d]" % [path, index])
			if found != "":
				return found
		return ""
	if expected is Dictionary:
		var expected_dict: Dictionary = expected
		var actual_dict: Dictionary = actual
		for key: Variant in expected_dict:
			if not actual_dict.has(key):
				return "%s.%s: missing" % [path, str(key)]
			var found := difference(actual_dict[key], expected_dict[key], "%s.%s" % [path, str(key)])
			if found != "":
				return found
		for key: Variant in actual_dict:
			if not expected_dict.has(key):
				return "%s.%s: unexpected" % [path, str(key)]
		return ""
	if actual != expected:
		return "%s: expected %s, got %s" % [path, str(expected), str(actual)]
	return ""
