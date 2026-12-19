# The two pop-ups at the end of a day: the report of what came in, and the
# day's event (a story choice from the content) when there is one.
class_name DayPopUps
extends TowerCard


## What the day brought: the totals and any news. Waits until closed.
func show_report(report: DayReport, state: GameState) -> void:
	can_cancel = true
	start("Day %d is done" % (state.day - 1))
	var day := report.forecast
	add_line("%d adventurers came." % day.visitors, 18)
	var earned := FloorYield.new()
	earned.coins = day.coins
	earned.essence = day.essence
	earned.xp = day.xp
	earned.tonics = day.tonics
	earned.forge = day.forge
	add_line(TowerText.yield_text(earned), 18, Color(0.6, 0.85, 1.0))
	for news: TowerNews in report.news:
		add_line(TowerText.news_text(news), 18, Color(1.0, 0.85, 0.4))
	add_line("The party rested.", 15, Color(0.75, 0.75, 0.8))
	add_button("Continue").pressed.connect(close)
	open()
	await closed


## The waiting event: who brings it up, and two answers. Answers that cost
## more coins than the player has are greyed out. Waits until answered.
func show_event(state: GameState) -> void:
	var event := Content.data().events[state.event_day]
	can_cancel = false
	start(event.title)
	var speaker := HBoxContainer.new()
	speaker.add_theme_constant_override("separation", 12)
	speaker.add_child(BattleIcons.make_rect(UnitArt.speaker_portrait(event.speaker), 3))
	var text := BattleIcons.make_label(event.text, 17)
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.custom_minimum_size.x = WIDTH - 110.0
	speaker.add_child(text)
	add_part(speaker)
	for pick: String in ["a", "b"]:
		var option := event.option_a if pick == "a" else event.option_b
		var allowed := option.need_coins == 0 or state.coins >= option.need_coins
		add_button(option.label, allowed).pressed.connect(_answer.bind(state, pick))
	open()
	await closed


func _answer(state: GameState, pick: String) -> void:
	var answer := Tower.answer_event(state, pick)
	if answer == null:
		return
	start("")
	add_line(answer.say, 18)
	if answer.level_ups > 0:
		add_line("The party reached level %d." % state.level, 18, Color(1.0, 0.85, 0.4))
		for cheat_name: String in Cheats.learned_between(state, state.level - answer.level_ups, state.level):
			add_line(Cheats.learned_line(cheat_name), 18, Color(0.55, 0.85, 1.0))
	can_cancel = true
	add_button("Continue").pressed.connect(close)
	focus_first_button()
