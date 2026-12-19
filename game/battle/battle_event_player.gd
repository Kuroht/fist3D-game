# Turns the sim's BattleEvents into animation, one after another: the
# attacker lunges, the target flashes, numbers pop up, bars go down.
class_name BattleEventPlayer
extends RefCounted

const DAMAGE_COLOR := Color(1.0, 0.95, 0.85)
const WEAK_COLOR := Color(1.0, 0.78, 0.25)
const HEAL_COLOR := Color(0.55, 1.0, 0.6)
const INFO_COLOR := Color(0.7, 0.85, 1.0)

## The END event, once the battle is over (for the result screen).
var end_event: BattleEvent = null

var _stage: BattleStage


func _init(stage: BattleStage) -> void:
	_stage = stage


func play_all(events: Array[BattleEvent]) -> void:
	for event: BattleEvent in events:
		await _play(event)
	# The animation guessed some numbers along the way; now show the real ones.
	_stage.hud.sync(_stage.battle)
	for view: BattleUnitView in _stage.views.values():
		view.sync_state()


func _play(event: BattleEvent) -> void:
	var hud := _stage.hud
	match event.kind:
		BattleEvent.USE:
			await _play_use(event)
		BattleEvent.HIT:
			await _play_hit(event)
		BattleEvent.HEAL:
			Audio.play_sound("heal")
			hud.popup(_view(event.target).head_position(), "+%d" % event.amount, HEAL_COLOR)
			hud.change_hp(event.target, event.amount)
			if event.revived:
				_view(event.target).show_revive()
			await _wait(0.35)
		BattleEvent.SHATTER:
			Audio.play_sound("shatter")
			_view(event.unit).show_hit(true)
			hud.popup(_view(event.unit).body_position(), "BREAK!", WEAK_COLOR, true)
			hud.show_shattered(event.unit)
			await _wait(0.5)
		BattleEvent.KO:
			Audio.play_sound("knock_out")
			await _view(event.unit).show_knock_out()
		BattleEvent.REVEAL:
			var found := "No new weakness" if event.count == 0 else "Weakness found!"
			hud.popup(_view(event.unit).head_position(), found, INFO_COLOR)
			hud.sync(_stage.battle)
			await _wait(0.5)
		BattleEvent.GUARD:
			hud.popup(_view(event.unit).head_position(), "Guard", INFO_COLOR)
			await _wait(0.3)
		BattleEvent.CHARGE:
			await hud.announce(event.text, 1.2)
		BattleEvent.RECOVER:
			hud.popup(_view(event.unit).head_position(), "Guard back", INFO_COLOR)
			_view(event.unit).sync_state()
			await _wait(0.3)
		BattleEvent.ROUND:
			if hud.show_round(event.count, _stage.battle.toll):
				await hud.announce("The bell will toll before the next round. Defend!", 1.4)
		BattleEvent.TOLL:
			Audio.play_sound("bell_toll")
			await hud.announce("The bell tolls!", 0.9)
		BattleEvent.END:
			end_event = event


func _play_use(event: BattleEvent) -> void:
	var user := _view(event.unit)
	var skill := Content.data().skill(event.skill)
	var title := "%s: %s" % [user.unit.display_name, skill.display_name]
	if event.flames > 0:
		Audio.play_sound("flame")
		title += "  +%d flame%s" % [event.flames, "" if event.flames == 1 else "s"]
	_stage.hud.show_action(title)
	var attacks_other_side := false
	for target_index: int in event.targets:
		if _stage.battle.units[target_index].side != user.unit.side:
			attacks_other_side = true
	var shot := user.shot_for(skill.id)
	if attacks_other_side and shot != "":
		# Arrows and spears fly from where the unit stands.
		await user.shoot()
		var aimed := _view(event.targets[0])
		var from := user.body_position() + (aimed.global_position - user.global_position).normalized() * 0.4
		await Missile.fly(_stage, shot, from, aimed.body_position())
	elif attacks_other_side and skill.damage_type != "" and skill.stat == "mag":
		# Spells (driven by MAG) are cast from where the caster stands; a
		# fireball or ice arrow then flies to a single target.
		await user.cast_spell()
		if event.targets.size() == 1 and SpellEffect.has_projectile(skill.damage_type):
			var target := _view(event.targets[0])
			var start := user.body_position() + (target.global_position - user.global_position).normalized() * 0.5
			await SpellEffect.fly(_stage, skill.damage_type, start, target.body_position())
	elif attacks_other_side and skill.damage_type != "":
		var action := "spin" if skill.target == "foes" else "attack"
		await user.lunge_toward(_view(event.targets[0]).position, action)
	else:
		await user.perform(_pose_for(skill))
	_show_effects(skill, event.targets)


# The pose for a move used in place: guarding, an item, Appraise or a cast.
func _pose_for(skill: SkillDef) -> String:
	if skill.guard or skill.wall_rounds > 0:
		return "guard"
	if skill.item != "":
		return "item"
	if skill.reveal:
		return "look"
	return "cast"


# Fire, frost and light moves burst on their targets as they land; heals sparkle.
func _show_effects(skill: SkillDef, targets: Array[int]) -> void:
	var kind := skill.damage_type
	if skill.heal:
		kind = "heal"
	if not SpellEffect.has_kind(kind):
		return
	# Spells on every enemy rain down on each of them.
	var raining := skill.target == "foes"
	for target_index: int in targets:
		var view := _view(target_index)
		SpellEffect.burst(_stage, kind, view.global_position, UnitArt.height(view.unit), raining)


func _play_hit(event: BattleEvent) -> void:
	var target := _view(event.target)
	# A little pitch wobble so repeated hits don't sound identical.
	Audio.play_sound("weak_hit" if event.weak else "hit", randf_range(0.92, 1.08))
	target.show_hit(event.weak)
	var color := WEAK_COLOR if event.weak else DAMAGE_COLOR
	_stage.hud.popup(target.head_position(), str(event.damage), color, event.weak)
	if event.weak:
		_stage.hud.popup(target.head_position() + Vector3.UP * 0.35, "WEAK", WEAK_COLOR)
	_stage.hud.change_hp(event.target, -event.damage)
	_stage.hud.mark_hit(event.target, event.weak)
	await _wait(0.28)


func _view(unit_index: int) -> BattleUnitView:
	return _stage.views[unit_index]


func _wait(seconds: float) -> void:
	await _stage.get_tree().create_timer(seconds).timeout
