# One battle, turn by turn. Port of class Battle in reference/sim.js.
# It never draws anything: each call returns a list of BattleEvent, and the
# battle scene plays them back as animation.
#
# How to drive it:
#   advance()    -> moves to the next unit that can act (see `actor`)
#   act(...)     -> the actor (a party member) uses a skill
#   foe_act()    -> the actor (an enemy) picks and uses its move
# Repeat until is_over().
class_name Battle
extends RefCounted

const MAX_FLAMES := 6
## Flames spent on one action can't go above this.
const MAX_FLAMES_PER_ACTION := 3
## A boss's second turn comes this much "speed" later than its first.
const BOSS_SECOND_TURN_DELAY := 6.0
## Second-tower rule: the bell rings every this many rounds.
const TOLL_EVERY := 3
## Bell damage as a share of max HP. It never knocks anyone out.
const TOLL_DAMAGE := 0.14
## Damage multipliers.
const WEAK_BONUS := 1.35
const SHATTERED_BONUS := 1.8
const DEFENDING_FACTOR := 0.5
const WALL_FACTOR := 0.55
## Rounds a shatter lasts: the rest of this round and the next one.
const SHATTER_ROUNDS := 2
## Safety limit for advance(), as in sim.js.
const MAX_SKIPS := 60
const RESULT_WIN := "win"
const RESULT_LOSE := "lose"

var state: GameState
var rng: Rng
## True in the second tower: the bell rule is on.
var toll: bool = false
## How far above the core this fight is (Growth); 0 = foes as written.
var foe_depth: int = 0
var units: Array[Unit] = []
## The party's shared pool of flames.
var flames: int = 1
var round_number: int = 0  # [round]
## Unit indexes still to act this round, in order.
var queue: Array[int] = []
## Turn order already rolled for next round (shown in the turn order bar).
var next_queue: Array[int] = []
## "" while the battle runs, then RESULT_WIN or RESULT_LOSE. [over]
var result: String = ""
## The unit whose turn it is, or null.
var actor: Unit = null


## `depth` > 0 makes the foes stronger and richer (floors grown by diving, Growth).
func _init(game_state: GameState, foe_ids: Array[String], random: Rng, bell_tolls: bool = false, depth: int = 0) -> void:
	state = game_state
	foe_depth = depth
	rng = random
	toll = bell_tolls
	units = UnitFactory.party_units(state)
	for foe_id: String in foe_ids:
		var foe := UnitFactory.make_foe(foe_id)
		Growth.scale_foe(foe, depth)
		units.append(foe)
	_number_units(foe_ids)
	if Cheats.has(state, Cheats.LAMPS_FAVOUR):
		flames = Cheats.FAVOUR_FLAMES
	next_queue = _roll_order()


func is_over() -> bool:
	return result != ""


## Living units on one side (Unit.SIDE_PARTY or Unit.SIDE_FOES).
func alive(side: String) -> Array[Unit]:
	var living: Array[Unit] = []
	for unit: Unit in units:
		if unit.side == side and unit.hp > 0:
			living.append(unit)
	return living


## Who still acts this round (for the turn order bar). [timeline().now]
func turns_this_round() -> Array[int]:
	var turns: Array[int] = []
	for unit_index: int in queue:
		var unit := units[unit_index]
		if unit.hp > 0 and unit.shatter_turns == 0:
			turns.append(unit_index)
	return turns


## Who acts next round. A unit shattered this round will have recovered. [timeline().next]
func turns_next_round() -> Array[int]:
	var turns: Array[int] = []
	for unit_index: int in next_queue:
		var unit := units[unit_index]
		if unit.hp > 0 and unit.shatter_turns < SHATTER_ROUNDS:
			turns.append(unit_index)
	return turns


## Moves on to the next unit that can act and stores it in `actor`
## (null if the battle is over). Returns what happened on the way,
## such as a new round starting.
func advance() -> Array[BattleEvent]:
	var events: Array[BattleEvent] = []
	actor = null
	if is_over():
		return events
	for attempt: int in MAX_SKIPS:
		if queue.is_empty():
			_start_round(events)
		if queue.is_empty():
			continue
		var unit := units[queue.pop_front()]
		if unit.hp <= 0 or unit.shatter_turns > 0:
			continue
		unit.guarding = false  # defending lasts until your next turn
		actor = unit
		return events
	return events


## Can this unit (the actor by default) use the skill right now? [can]
func can_use(skill_id: String, unit: Unit = null) -> bool:
	var user := unit if unit != null else actor
	var skill := Content.data().skill(skill_id)
	if skill.item != "":
		return state.get_item(skill.item) > 0
	return user.sp >= skill.sp_cost


## The actor uses a skill on the unit at target_index, spending up to 3 flames.
## Enemies call this too (through foe_act), but never spend flames.
func act(skill_id: String, target_index: int, flames_wanted: int = 0) -> Array[BattleEvent]:
	var user := actor
	var skill := Content.data().skill(skill_id)
	var events: Array[BattleEvent] = []
	var is_party := user.side == Unit.SIDE_PARTY
	var spent := 0
	if is_party and not skill.no_flame:
		spent = clampi(flames_wanted, 0, mini(MAX_FLAMES_PER_ACTION, flames))
	user.sp -= skill.sp_cost
	if skill.item != "":
		state.add_item(skill.item, -1)
	var targets := _pick_targets(skill, user, target_index)

	var use_event := BattleEvent.new(BattleEvent.USE, user.index)
	use_event.skill = skill_id
	use_event.flames = spent
	for target: Unit in targets:
		use_event.targets.append(target.index)
	events.append(use_event)

	if skill.charge_move != "":
		user.charge_move = skill.charge_move
		var charge_event := BattleEvent.new(BattleEvent.CHARGE, user.index)
		charge_event.text = skill.tell
		events.append(charge_event)
	if skill.guard:
		user.guarding = true
		events.append(BattleEvent.new(BattleEvent.GUARD, user.index))
	if skill.wall_rounds > 0:
		# +1 because a round tick happens before it is useful; 2+ flames add a round.
		user.wall_rounds = skill.wall_rounds + 1 + (1 if spent > 1 else 0)
		events.append(BattleEvent.new(BattleEvent.GUARD, user.index))
	if skill.reveal:
		_reveal(targets, spent, events)
	if skill.heal:
		_heal(skill, user, targets, spent, events)
	if skill.damage_type != "":
		_damage(skill, user, targets, spent, events)

	if is_party:
		# Spending no flames earns one; Defend earns two.
		var earned := 0
		if skill.guard:
			earned = 2
		elif spent == 0:
			earned = 1
		flames = clampi(flames - spent + earned, 0, MAX_FLAMES)
	if alive(Unit.SIDE_FOES).is_empty():
		_finish(true, events)
	elif alive(Unit.SIDE_PARTY).is_empty():
		_finish(false, events)
	return events


## The actor (an enemy) picks its move and a random party target. [foeAct]
func foe_act() -> Array[BattleEvent]:
	var user := actor
	var def := Content.data().foe(user.key)
	var move_id := ""
	if user.charge_move != "":
		# A wind-up from last turn goes off now.
		move_id = user.charge_move
		user.charge_move = ""
	elif not def.cycle.is_empty():
		move_id = def.cycle[user.cycle_step % def.cycle.size()]
		user.cycle_step += 1
	else:
		move_id = _pick_weighted_move(def)
	var party := alive(Unit.SIDE_PARTY)
	var target := party[rng.next_index(party.size())]
	return act(move_id, target.index)


# Gives every unit its index, copies known weaknesses, and names repeated
# enemies "Gloop A", "Gloop B" and so on.
func _number_units(foe_ids: Array[String]) -> void:
	var seen_count: Dictionary[String, int] = {}
	for index: int in units.size():
		var unit := units[index]
		unit.index = index
		if unit.side != Unit.SIDE_FOES:
			continue
		for weakness: Variant in state.known_weaknesses.get(unit.key, []):
			unit.known.append(str(weakness))
		# Appraisal: Tobin sees every weakness at a glance.
		if Cheats.has(state, Cheats.APPRAISAL):
			for weakness: String in unit.weaknesses:
				if not unit.known.has(weakness):
					unit.known.append(weakness)
		if foe_ids.count(unit.key) > 1:
			seen_count[unit.key] = seen_count.get(unit.key, 0) + 1
			unit.display_name += " " + "ABC"[seen_count[unit.key] - 1]


# Rolls a turn order: speed plus a little luck, fastest first.
# Bosses get a second, later turn. [order]
func _roll_order() -> Array[int]:
	var rolls: Array = []  # pairs of [unit index, score]
	for unit: Unit in units:
		if unit.hp <= 0:
			continue
		rolls.append([unit.index, unit.speed + rng.next_float() * 3.0])
		if unit.boss:
			rolls.append([unit.index, unit.speed - BOSS_SECOND_TURN_DELAY + rng.next_float() * 3.0])
	JsMath.stable_sort(rolls, func(a: Array, b: Array) -> float: return float(b[1]) - float(a[1]))
	var order: Array[int] = []
	for roll: Array in rolls:
		order.append(int(roll[0]))
	return order


# A new round: take the order rolled last time, roll the next one, tick
# shatters and walls, and ring the bell if the tower has one. [startRound]
func _start_round(events: Array[BattleEvent]) -> void:
	round_number += 1
	var order: Array[int] = []
	for unit_index: int in next_queue:
		if units[unit_index].hp > 0:
			order.append(unit_index)
	queue = order
	next_queue = _roll_order()
	for unit: Unit in units:
		if unit.shatter_turns > 0:
			unit.shatter_turns -= 1
			if unit.shatter_turns == 0 and unit.hp > 0:
				unit.guard = unit.guard_max
				events.append(BattleEvent.new(BattleEvent.RECOVER, unit.index))
		if unit.wall_rounds > 0:
			unit.wall_rounds -= 1
	var round_event := BattleEvent.new(BattleEvent.ROUND)
	round_event.count = round_number
	events.append(round_event)
	if toll and round_number % TOLL_EVERY == 0:
		_ring_bell(events)


# Second-tower rule: hurts everyone in the party who isn't defending
# (never below 1 HP), and every enemy that isn't shattered gets a guard pip back.
func _ring_bell(events: Array[BattleEvent]) -> void:
	events.append(BattleEvent.new(BattleEvent.TOLL))
	for unit: Unit in alive(Unit.SIDE_PARTY):
		if unit.guarding:
			continue
		var damage := mini(unit.hp - 1, JsMath.round_half_up(unit.hp_max * TOLL_DAMAGE))
		unit.hp -= damage
		var hit := BattleEvent.new(BattleEvent.HIT, BattleEvent.BELL)
		hit.target = unit.index
		hit.damage = damage
		hit.damage_type = "light"
		events.append(hit)
	for unit: Unit in alive(Unit.SIDE_FOES):
		if unit.shatter_turns == 0 and unit.guard < unit.guard_max:
			unit.guard += 1
			events.append(BattleEvent.new(BattleEvent.RECOVER, unit.index))


# Who a skill affects. Enemies must hit a walling unit if there is one.
# A bad target index falls back to a sensible default. [targets]
func _pick_targets(skill: SkillDef, user: Unit, target_index: int) -> Array[Unit]:
	var other_side := Unit.SIDE_FOES if user.side == Unit.SIDE_PARTY else Unit.SIDE_PARTY
	var chosen := _unit_at(target_index)
	match skill.target:
		"foes":
			return alive(other_side)
		"allies":
			return alive(user.side)
		"self":
			return [user]
		"ally":
			if chosen != null and chosen.side == user.side:
				return [chosen]
			return [user]
	# "foe": one enemy of the user.
	var opponents := alive(other_side)
	if user.side == Unit.SIDE_FOES:
		for opponent: Unit in opponents:
			if opponent.wall_rounds > 0:
				return [opponent]
	if chosen != null and chosen.side == other_side and chosen.hp > 0:
		return [chosen]
	return [opponents[0]]


func _unit_at(unit_index: int) -> Unit:
	if unit_index < 0 or unit_index >= units.size():
		return null
	return units[unit_index]


# Read: reveals up to 2 hidden weaknesses, plus 1 per flame spent.
func _reveal(targets: Array[Unit], spent: int, events: Array[BattleEvent]) -> void:
	for target: Unit in targets:
		var hidden: Array[String] = []
		for weakness: String in target.weaknesses:
			if not target.known.has(weakness) and hidden.size() < 2 + spent:
				hidden.append(weakness)
		for weakness: String in hidden:
			_learn(target, weakness)
		var reveal_event := BattleEvent.new(BattleEvent.REVEAL, target.index)
		reveal_event.count = hidden.size()
		events.append(reveal_event)


# Heals. Only items (tonics) can bring back a knocked-out unit.
# Each flame adds 50% to a skill heal.
func _heal(skill: SkillDef, user: Unit, targets: Array[Unit], spent: int, events: Array[BattleEvent]) -> void:
	var uses_item := skill.item != ""
	for target: Unit in targets:
		if target.hp <= 0 and not uses_item:
			continue
		var amount := 0
		if skill.heal_percent > 0.0:
			amount = JsMath.round_half_up(target.hp_max * skill.heal_percent)
		else:
			amount = JsMath.round_half_up(user.stat(skill.stat) * skill.power * (1.0 + 0.5 * spent) * (0.95 + rng.next_float() * 0.1))
		var revived := target.hp <= 0
		target.hp = mini(target.hp_max, maxi(0, target.hp) + amount)
		if uses_item:
			# A tonic also gives back 35% SP.
			target.sp = mini(target.sp_max, target.sp + JsMath.round_half_up(target.sp_max * 0.35))
		var heal_event := BattleEvent.new(BattleEvent.HEAL)
		heal_event.target = target.index
		heal_event.amount = amount
		heal_event.revived = revived
		events.append(heal_event)


# Deals damage. Flames add extra hits to basic attacks and +55% power each
# to other skills. Weak hits remove guard pips; at zero the target shatters
# (and loses any wind-up), and the party gains a flame.
func _damage(skill: SkillDef, user: Unit, targets: Array[Unit], spent: int, events: Array[BattleEvent]) -> void:
	var hits := 1 + spent if skill.basic else 1
	var power := skill.power * (1.0 if skill.basic else 1.0 + 0.55 * spent)
	for hit_number: int in hits:
		for target: Unit in targets:
			if target.hp <= 0:
				continue
			var weak := target.side == Unit.SIDE_FOES and target.weaknesses.has(skill.damage_type)
			# Same order of maths as sim.js, so the rounding matches.
			var raw := user.stat(skill.stat) * power * 12.0 / (12.0 + target.defense) * (0.93 + rng.next_float() * 0.14)
			if weak:
				raw *= WEAK_BONUS
			if target.shatter_turns > 0:
				raw *= SHATTERED_BONUS
			if target.guarding:
				raw *= DEFENDING_FACTOR
			if target.wall_rounds > 0:
				raw *= WALL_FACTOR
			var damage := maxi(1, JsMath.round_half_up(raw))
			target.hp = maxi(0, target.hp - damage)
			var hit := BattleEvent.new(BattleEvent.HIT, user.index)
			hit.target = target.index
			hit.damage = damage
			hit.damage_type = skill.damage_type
			hit.weak = weak
			events.append(hit)
			if weak:
				_learn(target, skill.damage_type)
				if target.shatter_turns == 0 and target.hp > 0:
					target.guard -= 1
					if target.guard <= 0:
						_shatter(target, events)
			if target.hp <= 0:
				target.charge_move = ""
				target.wall_rounds = 0
				target.guarding = false
				events.append(BattleEvent.new(BattleEvent.KO, target.index))


func _shatter(target: Unit, events: Array[BattleEvent]) -> void:
	target.guard = 0
	target.shatter_turns = SHATTER_ROUNDS
	target.charge_move = ""  # shattering cancels a boss's big attack
	flames = mini(MAX_FLAMES, flames + 1)
	events.append(BattleEvent.new(BattleEvent.SHATTER, target.index))


# Remembers a weakness in the save and on every unit of the same kind.
func _learn(target: Unit, weakness: String) -> void:
	if not state.known_weaknesses.has(target.key):
		state.known_weaknesses[target.key] = []
	var known_list: Array = state.known_weaknesses[target.key]
	if not known_list.has(weakness):
		known_list.append(weakness)
	for unit: Unit in units:
		if unit.key == target.key and not unit.known.has(weakness):
			unit.known.append(weakness)


# Picks a move at random, weighted. A move with weight 3 is three times as
# likely as one with weight 1.
func _pick_weighted_move(def: FoeDef) -> String:
	var total := 0
	for weight: int in def.move_weights:
		total += weight
	var roll := rng.next_float() * total
	for index: int in def.move_ids.size():
		roll -= def.move_weights[index]
		if roll < 0.0:
			return def.move_ids[index]
	return def.move_ids[-1]


# Ends the battle. Saves HP/SP shares (at least 15% HP), and on a win hands
# out experience and coins and rests the party a little (fully on a level-up).
func _finish(win: bool, events: Array[BattleEvent]) -> void:
	result = RESULT_WIN if win else RESULT_LOSE
	var end_event := BattleEvent.new(BattleEvent.END)
	end_event.win = win
	for unit: Unit in units:
		if unit.side == Unit.SIDE_PARTY:
			state.hp_ratio[unit.key] = maxf(0.15, float(unit.hp) / float(unit.hp_max))
			state.sp_ratio[unit.key] = float(unit.sp) / float(maxi(unit.sp_max, 1))
	if win:
		for unit: Unit in units:
			if unit.side == Unit.SIDE_FOES:
				var def := Content.data().foe(unit.key)
				end_event.xp += JsMath.round_half_up(def.xp * Growth.reward(foe_depth))
				end_event.coins += JsMath.round_half_up(def.coins * Growth.reward(foe_depth))
		state.coins += end_event.coins
		end_event.level_ups = PartyRules.gain_xp(state, end_event.xp)
		PartyRules.rest(state, 1.0 if end_event.level_ups > 0 else 0.35)
	events.append(end_event)
