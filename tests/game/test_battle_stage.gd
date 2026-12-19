# Plays real battles through the stage, HUD and animations (the bot picks
# the party's moves), and checks what the menus offer.
extends TestCase

const CELLAR := "res://game/world/rooms/cellar/cellar_room.tscn"
const STAGE := "res://game/battle/battle_stage.tscn"
## Battles play this much faster than normal so the test is quick.
const SPEED_UP := 10.0
## Give up on a battle after this many real seconds (it should take ~2).
const TIME_LIMIT := 30.0


func test_bot_wins_the_cellar_fight_on_stage() -> void:
	var state := GameState.new_game()
	var outcome := await _play_battle(state)
	check_equal(outcome, "win", "full-health party beats two Gloops")
	check(state.coins > 0, "victory paid coins")


func test_a_hopeless_fight_ends_in_defeat() -> void:
	var state := GameState.new_game()
	state.tonics = 0
	for hero_id: String in state.party:
		state.hp_ratio[hero_id] = 0.02
	var outcome := await _play_battle(state)
	check_equal(outcome, "lose", "party with 2% health and no tonics loses")


func test_bell_warning_comes_the_round_before_it_tolls() -> void:
	var hud := BattleHud.new()
	_tree().root.add_child(hud)
	check(not hud.show_round(1, true), "round 1: bell in 2 rounds")
	check(hud.show_round(2, true), "round 2: it tolls as round 3 begins")
	check(not hud.show_round(3, true), "round 3: just rang")
	check(hud.show_round(5, true), "round 5: tolls before round 6")
	check(not hud.show_round(2, false), "no bell outside the expedition")
	hud.free()


func test_menu_offers_skills_then_defend_and_tonic() -> void:
	var battle := _battle_on_hero_turn(GameState.new_game())
	var menu := CommandMenu.new()
	_tree().root.add_child(menu)
	menu.open(battle)
	var buttons := menu.find_children("*", "Button", true, false)
	check_equal(buttons.size(), battle.actor.skills.size() + 2, "one button per skill, plus Defend and Tonic")
	check_equal((buttons[-1] as Button).text.begins_with("Tonic"), true, "Tonic is last")
	menu.free()


func test_menu_greys_out_tonic_when_there_are_none() -> void:
	var state := GameState.new_game()
	state.tonics = 0
	var battle := _battle_on_hero_turn(state)
	var menu := CommandMenu.new()
	_tree().root.add_child(menu)
	menu.open(battle)
	var buttons := menu.find_children("*", "Button", true, false)
	check((buttons[-1] as Button).disabled, "Tonic is disabled with 0 tonics")
	menu.free()


func test_only_tonics_can_target_knocked_out_allies() -> void:
	var battle := _battle_on_hero_turn(GameState.new_game())
	var fallen := battle.alive(Unit.SIDE_PARTY)[-1]
	fallen.hp = 0
	var tonic_targets := TargetRules.candidates(battle, Content.data().skill("tonic"))
	check(tonic_targets.has(fallen), "a tonic can reach a knocked-out ally")
	var attack_targets := TargetRules.candidates(battle, Content.data().skill("kindle"))
	for unit: Unit in attack_targets:
		check(unit.is_foe(), "Fire Ball only offers enemies")


func test_healing_starts_on_the_most_hurt_ally() -> void:
	var battle := _battle_on_hero_turn(GameState.new_game())
	var party := battle.alive(Unit.SIDE_PARTY)
	party[1].hp = 1
	var tonic := Content.data().skill("tonic")
	var candidates := TargetRules.candidates(battle, tonic)
	check_equal(candidates[TargetRules.default_choice(tonic, candidates)], party[1], "cursor starts on the hurt ally")


func test_keyboard_or_gamepad_can_choose_an_action() -> void:
	var room := (load(CELLAR) as PackedScene).instantiate()
	_tree().root.add_child(room)
	var stage := (load(STAGE) as PackedScene).instantiate() as BattleStage
	room.add_child(stage)
	stage.prepare(GameState.new_game(), ["gloop", "gloop"], Rng.new(3))
	var battle := stage.battle
	_move_to_hero_turn(battle)
	var picked: Array[BotChoice] = []
	var pick := func() -> void: picked.append(await stage.hud.choose_action(battle))
	pick.call()
	await _tree().process_frame
	# Menu opens on the first skill: accept it, move to the next enemy,
	# add a flame, and confirm.
	for action: String in ["ui_accept", "ui_right", "flame_more", "ui_accept"]:
		_press(action)
		await _tree().process_frame
	check_equal(picked.size(), 1, "a choice was made")
	if picked.size() == 1:
		var foes := battle.alive(Unit.SIDE_FOES)
		check_equal(picked[0].skill_id, battle.actor.skills[0], "first skill")
		check_equal(picked[0].target_index, foes[1].index, "second enemy")
		check_equal(picked[0].flames, 1, "one flame")
	room.free()


# Sends an input action (what any key or gamepad button bound to it sends).
func _press(action: String) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = pressed
		_tree().root.push_input(event)


# Puts a stage in the cellar, lets the bot play, and returns "win", "lose"
# or "timeout".
func _play_battle(state: GameState) -> String:
	var room := (load(CELLAR) as PackedScene).instantiate()
	_tree().root.add_child(room)
	var stage := (load(STAGE) as PackedScene).instantiate() as BattleStage
	room.add_child(stage)
	stage.autoplay = true
	Engine.time_scale = SPEED_UP
	var outcome := {"result": ""}
	stage.finished.connect(func(won: bool) -> void: outcome["result"] = "win" if won else "lose")
	stage.start(state, ["gloop", "gloop"], Rng.new(3))
	var started := Time.get_ticks_msec()
	while outcome["result"] == "" and Time.get_ticks_msec() - started < TIME_LIMIT * 1000.0:
		await _tree().process_frame
	Engine.time_scale = 1.0
	room.free()
	return "timeout" if outcome["result"] == "" else String(outcome["result"])


# A battle moved on to the first party member's turn.
func _battle_on_hero_turn(state: GameState) -> Battle:
	var battle := Battle.new(state, ["gloop", "gloop"], Rng.new(3))
	_move_to_hero_turn(battle)
	return battle


func _move_to_hero_turn(battle: Battle) -> void:
	battle.advance()
	while battle.actor.is_foe():
		battle.foe_act()
		battle.advance()


func _tree() -> SceneTree:
	return Engine.get_main_loop() as SceneTree
