# Debug: plays the climb in the sim (the balance bot picks every move) up to
# a given floor, so a later floor can be opened straight from the editor or
# with "--floor=N" and still have a fair party: right level, Sefa, chests.
# state_on_expedition() does the same for the expedition, after the bot has
# run the tower for EXPEDITION_DAYS days.
class_name ClimbSkip
extends RefCounted

## Give up on a fight after this many losses (the bot always wins in practice).
const MAX_TRIES := 12
## The conversation that greets the party on each floor, marked as seen for
## the floors skipped past.
const ARRIVAL_TALKS: Array[String] = ["intro", "sefa", "library"]
## Days the bot runs the tower before a skipped-to expedition (the balance bot
## wins it most of the time after 10).
const EXPEDITION_DAYS := 10


## A new game played by the bot up to the start of the given floor.
static func state_at_floor(target_floor: int, rng: Rng) -> GameState:
	var state := GameState.new_game()
	Climb.arrive(state)
	while state.floor_index < target_floor:
		while not Climb.floor_cleared(state):
			_win_next_fight(state, rng)
		Climb.open_chest(state)
		if Cheats.known(state).size() > 1:
			state.seen_talks["awakening"] = true  # the bot already saw it
		if state.floor_index < ARRIVAL_TALKS.size():
			state.seen_talks[ARRIVAL_TALKS[state.floor_index]] = true
		Climb.go_up(state)
	return state


## A tower whose expedition is won, with grown floors (debug: "--dive",
## "--grown=N"). The bot runs it for some days first.
static func state_after_expedition(days: int, grown: int) -> GameState:
	var state := GameState.skip_to_tower()
	TowerBot.manage(state, days)
	state.event_day = 0
	state.won = true
	for floor_number: int in grown:
		Growth.claim_floor(state)
	return state


## The tower run by the bot for some days, then the expedition played up to a floor.
static func state_on_expedition(target_floor: int, rng: Rng, days: int = EXPEDITION_DAYS) -> GameState:
	var state := GameState.skip_to_tower()
	TowerBot.manage(state, days)
	state.event_day = 0
	Climb.set_out(state)
	if target_floor > 0:
		state.seen_talks["carillon"] = true
	while state.floor_index < target_floor:
		while not Climb.floor_cleared(state):
			_win_next_fight(state, rng)
		Climb.open_chest(state)
		Climb.go_up(state)
	return state


## For a room opened on its own (F6, --floor, --expedition): if the save is
## not on this floor, the bot plays up to it. Returns the floor to show (an
## expedition room serves every expedition floor, so it takes the save's).
static func prepare_room(room_floor: int, expedition_room: bool) -> int:
	if Growth.diving(Session.state):
		return Session.state.floor_index
	if expedition_room:
		if not Climb.on_expedition(Session.state):
			Session.state = state_on_expedition(0, Session.rng)
		return Session.state.floor_index
	if Session.state.floor_index != room_floor or Session.state.phase != Climb.PHASE_CLIMB:
		Session.state = state_at_floor(room_floor, Session.rng)
	return room_floor


## "--party-hp=0.1" and "--tonics=0" set up a fight that is hard to win
## (to see the defeat screen).
static func apply_fight_options(state: GameState) -> void:
	var party_hp := DebugArgs.value("party-hp")
	if party_hp != "":
		for hero_id: String in state.party:
			state.hp_ratio[hero_id] = float(party_hp)
	var tonics := DebugArgs.value("tonics")
	if tonics != "":
		state.tonics = int(tonics)


static func _win_next_fight(state: GameState, rng: Rng) -> void:
	for attempt: int in MAX_TRIES:
		var battle := Battle.new(state, Climb.next_foes(state), rng, Climb.bell_tolls(state), Climb.foe_depth(state))
		while not battle.is_over():
			battle.advance()
			if battle.actor == null:
				break
			if battle.actor.is_foe():
				battle.foe_act()
			else:
				var choice := BotPolicy.choose(battle, true, rng)
				battle.act(choice.skill_id, choice.target_index, choice.flames)
		if battle.result == Battle.RESULT_WIN:
			break
		# A rest and another go, even on the expedition: this is only a debug skip.
		PartyRules.rest(state)
	Climb.win_fight(state)
