# Debug: plays the climb in the sim (the balance bot picks every move) up to
# a given floor, so a later floor can be opened straight from the editor or
# with "--floor=N" and still have a fair party: right level, Sefa, chests.
class_name ClimbSkip
extends RefCounted

## Give up on a fight after this many losses (the bot always wins in practice).
const MAX_TRIES := 12
## The conversation that greets the party on each floor, marked as seen for
## the floors skipped past.
const ARRIVAL_TALKS: Array[String] = ["intro", "sefa", "library"]


## A new game played by the bot up to the start of the given floor.
static func state_at_floor(target_floor: int, rng: Rng) -> GameState:
	var state := GameState.new_game()
	Climb.arrive(state)
	while state.floor_index < target_floor:
		while not Climb.floor_cleared(state):
			_win_next_fight(state, rng)
		Climb.open_chest(state)
		if state.floor_index < ARRIVAL_TALKS.size():
			state.seen_talks[ARRIVAL_TALKS[state.floor_index]] = true
		Climb.go_up(state)
	return state


static func _win_next_fight(state: GameState, rng: Rng) -> void:
	for attempt: int in MAX_TRIES:
		var battle := Battle.new(state, Climb.next_foes(state), rng)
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
		Climb.lose_fight(state)
	Climb.win_fight(state)
