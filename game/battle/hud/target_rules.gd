# Who a skill can be aimed at, as the menu offers it. The sim makes the
# final call (Battle._pick_targets); this only decides what to show.
class_name TargetRules
extends RefCounted


## Skills that hit a whole side at once: no single target to choose.
static func hits_all(skill: SkillDef) -> bool:
	return skill.target == "foes" or skill.target == "allies" or skill.target == "self"


static func candidates(battle: Battle, skill: SkillDef) -> Array[Unit]:
	var user := battle.actor
	match skill.target:
		"self":
			return [user]
		"ally":
			# Only items (tonics) can bring back a knocked-out ally.
			if skill.item != "":
				return _side(battle, user.side, true)
			return battle.alive(user.side)
		"allies":
			return battle.alive(user.side)
	return battle.alive(Unit.SIDE_FOES)


## Which candidate the cursor starts on: the most hurt ally for healing,
## otherwise the first one.
static func default_choice(skill: SkillDef, unit_list: Array[Unit]) -> int:
	if not skill.heal:
		return 0
	var best := 0
	for position_in_list: int in unit_list.size():
		if unit_list[position_in_list].health_ratio() < unit_list[best].health_ratio():
			best = position_in_list
	return best


static func _side(battle: Battle, side: String, include_knocked_out: bool) -> Array[Unit]:
	var side_units: Array[Unit] = []
	for unit: Unit in battle.units:
		if unit.side == side and (include_knocked_out or unit.is_alive()):
			side_units.append(unit)
	return side_units
