# How the balance bot plays a party turn. Port of choose() in reference/balance.js.
# "smart" is the careful player; otherwise it is the sloppy one, who misjudges
# values and often forgets to spend flames.
# The order of the random rolls matters: it must match the JavaScript exactly.
class_name BotPolicy
extends RefCounted


static func choose(battle: Battle, smart: bool, rng: Rng) -> BotChoice:
	var user := battle.actor
	var party := battle.alive(Unit.SIDE_PARTY)
	var foes := battle.alive(Unit.SIDE_FOES)

	var heal_choice := _choose_healing(battle, user, party)
	if heal_choice != null:
		return heal_choice

	var charged := false
	for foe: Unit in foes:
		if foe.charge_move != "" and foe.shatter_turns == 0:
			charged = true
	# The careful bot sometimes braces for the bell, and defends against a
	# big attack it can't break in time.
	if smart and battle.toll and battle.round_number % 3 == 2 and not charged and rng.next_float() < 0.5:
		return BotChoice.new("defend", user.index, 0)
	if smart and charged and foes[0].guard > 3:
		return BotChoice.new("defend", user.index, 0)

	return _choose_attack(battle, user, foes, smart, rng)


# Revive with a tonic, heal the group, or heal the weakest. null = no need.
static func _choose_healing(battle: Battle, user: Unit, party: Array[Unit]) -> BotChoice:
	var by_health := party.duplicate()
	JsMath.stable_sort(by_health, func(a: Unit, b: Unit) -> float: return a.health_ratio() - b.health_ratio())
	var lowest: Unit = by_health[0]
	var lowest_ratio := lowest.health_ratio()

	var downed: Unit = null
	for unit: Unit in battle.units:
		if unit.side == Unit.SIDE_PARTY and unit.hp <= 0:
			downed = unit
			break
	if downed != null and battle.can_use("tonic"):
		return BotChoice.new("tonic", downed.index, 0)

	var hurt_count := 0
	for unit: Unit in party:
		if unit.health_ratio() < 0.55:
			hurt_count += 1
	if hurt_count > 1:
		for heal_id: String in ["vigil", "balm"]:
			if _has_skill(battle, user, heal_id):
				return BotChoice.new(heal_id, 0, mini(2, battle.flames))

	if lowest_ratio < 0.45:
		if _has_skill(battle, user, "mend"):
			return BotChoice.new("mend", lowest.index, 1 if battle.flames > 2 else 0)
		if lowest_ratio < 0.35 and battle.can_use("tonic"):
			return BotChoice.new("tonic", lowest.index, 0)
	return null


# Scores every damaging skill on every enemy and picks the best, then
# decides how many flames to spend.
static func _choose_attack(battle: Battle, user: Unit, foes: Array[Unit], smart: bool, rng: Rng) -> BotChoice:
	var best_value := 0.0
	var best_skill: SkillDef = null
	var best_foe: Unit = null
	var best_weak := false
	for skill_id: String in user.skills:
		var skill := Content.data().skill(skill_id)
		if skill.damage_type == "" or not battle.can_use(skill_id):
			continue
		for foe: Unit in foes:
			# The bot "guesses" unknown weaknesses 40% of the time.
			var weak := foe.weaknesses.has(skill.damage_type) and (foe.known.has(skill.damage_type) or rng.next_float() < 0.4)
			var spread := foes.size() * 0.8 if skill.target == "foes" else 1.0
			var value := skill.power * user.stat(skill.stat) * spread * (1.35 if weak else 1.0) \
				+ (14.0 if weak and foe.shatter_turns == 0 else 0.0) \
				+ (12.0 if foe.shatter_turns > 0 else 0.0) \
				- skill.sp_cost * 0.8
			if not smart:
				value *= 0.4 + rng.next_float() * 1.2
			if best_skill == null or value > best_value:
				best_value = value
				best_skill = skill
				best_foe = foe
				best_weak = weak

	var flames := 0
	if best_foe.shatter_turns > 0:
		flames = mini(3, battle.flames)
	elif best_weak and best_skill.basic and best_foe.guard <= battle.flames + 1:
		flames = mini(3, best_foe.guard - 1)
	elif battle.flames >= 5:
		flames = 2
	if not smart and rng.next_float() < 0.5:
		flames = 0
	return BotChoice.new(best_skill.id, best_foe.index, flames)


static func _has_skill(battle: Battle, user: Unit, skill_id: String) -> bool:
	return user.skills.has(skill_id) and battle.can_use(skill_id)
