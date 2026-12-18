# Milestone 1 preview: no art yet, just proof that the rules run inside the
# game. Shows a seeded battle log on the right and a tower forecast on the left.
# Press Space (or the gamepad's A button) to replay with a new seed.
extends Control

@onready var _forecast_label: RichTextLabel = %ForecastLabel
@onready var _battle_label: RichTextLabel = %BattleLabel
@onready var _seed_label: Label = %SeedLabel

var _seed: int = 1


func _ready() -> void:
	_show_all()


func _unhandled_input(event: InputEvent) -> void:
	# "ui_accept" is Godot's built-in action for Enter, Space and the gamepad's A.
	if event.is_action_pressed("ui_accept"):
		_seed += 1
		_show_all()


func _show_all() -> void:
	_seed_label.text = "Seed %d  -  press Space / A for another" % _seed
	_forecast_label.text = _forecast_text()
	_battle_label.text = _battle_text()


# A sample tower: the bot's usual layout, the day after claiming it.
func _forecast_text() -> String:
	var state := GameState.skip_to_tower()
	Tower.set_use(state, 0, "town")
	Tower.set_use(state, 1, "den")
	Tower.set_use(state, 2, "school")
	Tower.set_use(state, 3, "forge")
	Tower.place_on_floor(state, Tower.summon(state, "imp").id, 3)
	var forecast := Tower.forecast(state)
	var lines: Array[String] = ["[b]Tomorrow at the tower[/b]  (day %d)\n" % state.day]
	var floors := Content.data().floors
	for floor_index: int in floors.size():
		var floor_yield := forecast.floors[floor_index]
		lines.append("%s  [color=#c9a86a]%s[/color]  %s" % [
			floors[floor_index].display_name, state.floor_uses[floor_index], _yield_text(floor_yield)])
	lines.append("\nVisitors %d, adventurers feel [b]%s[/b]" % [forecast.visitors, forecast.mood])
	lines.append("Danger %d  /  comfort %d" % [forecast.danger, forecast.comfort])
	lines.append("Total: +%d coins  +%d essence  +%d xp  +%d forge" % [forecast.coins, forecast.essence, forecast.xp, forecast.forge])
	return "\n".join(lines)


func _yield_text(floor_yield: FloorYield) -> String:
	var parts: Array[String] = []
	if floor_yield.coins > 0:
		parts.append("+%d coins" % floor_yield.coins)
	if floor_yield.essence > 0:
		parts.append("+%d essence" % floor_yield.essence)
	if floor_yield.xp > 0:
		parts.append("+%d xp" % floor_yield.xp)
	if floor_yield.tonics > 0:
		parts.append("+%d tonics" % floor_yield.tonics)
	if floor_yield.forge > 0:
		parts.append("+%d forge" % floor_yield.forge)
	return ", ".join(parts) if not parts.is_empty() else "-"


# The first fight of the climb, played by the careful balance bot.
func _battle_text() -> String:
	var state := GameState.new_game()
	var rng := Rng.new(_seed)
	var battle := Battle.new(state, Content.data().floors[1].fights[0].foe_ids, rng)
	var lines: Array[String] = ["[b]Fungus hall, first fight[/b] (played by the bot)\n"]
	while not battle.is_over():
		for battle_event: BattleEvent in battle.advance():
			_add_event_line(lines, battle, battle_event)
		if battle.actor == null:
			break
		var events: Array[BattleEvent] = []
		if battle.actor.is_foe():
			events = battle.foe_act()
		else:
			var choice := BotPolicy.choose(battle, true, rng)
			events = battle.act(choice.skill_id, choice.target_index, choice.flames)
		for battle_event: BattleEvent in events:
			_add_event_line(lines, battle, battle_event)
	return "\n".join(lines)


# One readable line per event. The real battle scene will animate these.
func _add_event_line(lines: Array[String], battle: Battle, battle_event: BattleEvent) -> void:
	match battle_event.kind:
		BattleEvent.ROUND:
			lines.append("\n[color=#8fb3d9]Round %d[/color]   flames %d" % [battle_event.count, battle.flames])
		BattleEvent.USE:
			var flame_text := " (+%d flames)" % battle_event.flames if battle_event.flames > 0 else ""
			lines.append("%s uses %s%s" % [_name(battle, battle_event.unit), Content.data().skill(battle_event.skill).display_name, flame_text])
		BattleEvent.HIT:
			var weak_text := " [color=#e0c060]WEAK[/color]" if battle_event.weak else ""
			lines.append("    %s takes %d%s" % [_name(battle, battle_event.target), battle_event.damage, weak_text])
		BattleEvent.HEAL:
			lines.append("    %s heals %d" % [_name(battle, battle_event.target), battle_event.amount])
		BattleEvent.SHATTER:
			lines.append("    [color=#ff8060]%s SHATTERS![/color]" % _name(battle, battle_event.unit))
		BattleEvent.KO:
			lines.append("    %s is down" % _name(battle, battle_event.unit))
		BattleEvent.END:
			var outcome := "[color=#90e090]Victory[/color]" if battle_event.win else "[color=#e09090]Defeat[/color]"
			lines.append("\n%s  +%d xp  +%d coins" % [outcome, battle_event.xp, battle_event.coins])


func _name(battle: Battle, unit_index: int) -> String:
	return battle.units[unit_index].display_name
