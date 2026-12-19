# Running the tower: shows one floor's room in tower mode with the TowerHud
# over it. The player switches floors, sets uses, moves residents and ends
# the day. All rules are in sim/tower/tower.gd; this calls them, saves, and
# redraws. Session opens this scene whenever the game is in the "manage" phase.
class_name TowerScreen
extends Node

## The floor on screen. Only for viewing: it is not part of the save.
var floor_index: int = 0
## The chamber of the floor map in view (0 = where the residents live).
var view_chamber: int = 0
var hud := TowerHud.new()
var _room: Room = null


func _ready() -> void:
	# "--tower --floor=N" opens on floor N.
	var floor_text := DebugArgs.value("floor")
	if floor_text != "":
		floor_index = clampi(int(floor_text) - 1, 0, Growth.floor_count(Session.state) - 1)
	PauseMenu.add_to(self)
	add_child(hud)
	hud.floor_step.connect(_on_floor_step)
	hud.view_step.connect(func(step: int) -> void: look_at_chamber(view_chamber + step))
	hud.rank_up_card.visit.connect(_on_visit)
	hud.end_day_pressed.connect(end_day)
	hud.set_out_pressed.connect(_on_set_out)
	hud.floor_panel.change_use_pressed.connect(func() -> void: hud.use_picker.open_for(Session.state, floor_index))
	hud.floor_panel.build_pressed.connect(func() -> void: hud.build_panel.open_for(Session.state, floor_index))
	hud.build_panel.changed.connect(_after_change)
	hud.build_panel.look_at.connect(look_at_chamber.bind(true))
	hud.floor_panel.residents_pressed.connect(func() -> void: hud.resident_panel.open_for(Session.state, floor_index))
	hud.forecast_panel.rank_up_pressed.connect(_on_rank_up)
	hud.use_picker.changed.connect(_after_change)
	hud.resident_panel.changed.connect(_after_change)
	Audio.play_music("tower")
	show_floor(floor_index)
	# "--chamber=N" looks at that chamber of the floor map (for screenshots).
	if DebugArgs.value("chamber") != "":
		look_at_chamber(int(DebugArgs.value("chamber")))
	hud.focus_main()
	_open_debug_pop_up.call_deferred()


## Swaps the room on screen for another floor's.
func show_floor(index: int) -> void:
	floor_index = index
	if _room != null:
		_room.queue_free()
	_room = (load(Session.room_path(floor_index)) as PackedScene).instantiate() as Room
	_room.tower_mode = true
	_room.floor_index = index  # grown floors share their theme's room
	add_child(_room)
	view_chamber = 0
	hud.show_tower(Session.state, floor_index)


## Pans along the floor map to a chamber (sealed areas and plots are there).
func look_at_chamber(chamber: int, beside_card: bool = false) -> void:
	view_chamber = clampi(chamber, 0, _room.chamber_count - 1)
	_room.life.look_at_chamber(view_chamber, beside_card)


## Passes one day: the report, then the day's event if there is one.
func end_day() -> void:
	var report := Tower.pass_day(Session.state)
	Session.save()
	Audio.play_sound("coins")
	_redraw()
	await hud.day_pop_ups.show_report(report, Session.state)
	if Session.state.event_day != 0:
		await hud.day_pop_ups.show_event(Session.state)
		Session.save()
		_redraw()


## Asks first, then leaves for the expedition's first floor.
func _on_set_out() -> void:
	if Growth.can_dive(Session.state):
		_dive()
		return
	if not Climb.can_set_out(Session.state):
		return
	if not await hud.expedition_card.ask(Session.state):
		return
	Climb.set_out(Session.state)
	Session.save()
	Session.go_to_current_floor()


# Rules v2, after the expedition: asks first, then dives for a new floor.
func _dive() -> void:
	if not await hud.expedition_card.ask_dive(Session.state):
		return
	Growth.dive(Session.state)
	Session.save()
	Session.go_to_current_floor()


func _on_floor_step(step: int) -> void:
	var next := floor_index + step
	if next >= 0 and next < Growth.floor_count(Session.state):
		show_floor(next)


func _on_rank_up() -> void:
	if not Tower.rank_up(Session.state):
		return
	Session.save()
	Audio.play_sound("coins")
	# Rebuild the room: the rank may have opened its sealed areas.
	show_floor(floor_index)
	hud.rank_up_card.open_for(Session.state)


func _on_visit(index: int, chamber: int) -> void:
	show_floor(index)
	look_at_chamber(chamber)


# Something changed the state: save it and show the new numbers and residents.
func _after_change() -> void:
	Session.save()
	_redraw()


func _redraw() -> void:
	hud.show_tower(Session.state, floor_index)
	_room.life.show_floor(Session.state, floor_index)


# Debug: "--open=uses|build|build-plot|rank-up|dive|residents|end-day|event|set-out" opens that pop-up (for
# screenshots). "event" shows the first event in the content.
func _open_debug_pop_up() -> void:
	match DebugArgs.value("open"):
		"uses":
			hud.use_picker.open_for(Session.state, floor_index)
		"rank-up":
			Session.state.coins += Tower.next_rank(Session.state).cost
			Session.state.level = maxi(Session.state.level, Tower.next_rank(Session.state).need_level)
			_on_rank_up()
		"build":
			hud.build_panel.open_for(Session.state, floor_index)
		"build-plot":
			hud.build_panel.open_for(Session.state, floor_index)
			hud.build_panel._show_plot(0)
		"residents":
			hud.resident_panel.open_for(Session.state, floor_index)
		"end-day":
			end_day()
		"dive":
			_on_set_out()
		"set-out":
			_on_set_out()
		"event":
			Session.state.event_day = Content.data().events.keys()[0]
			hud.day_pop_ups.show_event(Session.state)
