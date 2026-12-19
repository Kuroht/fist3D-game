# Pop-up for building on a floor's plots (rules v2). First it lists the
# plots; picking one pans the camera to it and lists what can be built
# there, with the price, the daily output and who would work there.
# The sim (Buildings.build) has the final say.
class_name BuildPanel
extends TowerCard

## The state changed (something was built or torn down).
signal changed
## The camera should look at this chamber of the floor map.
signal look_at(chamber: int)

const NOTE_COLOR := Color(0.75, 0.75, 0.8)
const GOOD_COLOR := Color(0.6, 0.9, 0.6)

var _state: GameState
var _floor_index: int = 0


## Lists the floor's plots.
func open_for(state: GameState, floor_index: int) -> void:
	_state = state
	_floor_index = floor_index
	start("Build on the " + Content.data().floors[floor_index].display_name)
	add_line("Buildings make something every day. A resident on this floor who likes the work makes it produce 50% more.", 15, NOTE_COLOR)
	for plot: int in Buildings.plot_count(state, floor_index):
		var building_id := Buildings.on_plot(state, floor_index, plot)
		var text := "Plot %d:  %s" % [plot + 1, BuildingList.building(building_id).display_name if building_id != "" else "empty"]
		add_button(text).pressed.connect(_show_plot.bind(plot))
	add_button("Close").pressed.connect(close)
	open()


## Back to the residents' chamber when the card closes.
func close() -> void:
	look_at.emit(0)
	super.close()


# One plot: what stands there, and what could.
func _show_plot(plot: int) -> void:
	look_at.emit(FloorMap.plot_chamber(Content.data().floors[_floor_index].fights.size(), plot))
	var current := Buildings.on_plot(_state, _floor_index, plot)
	start("Plot %d" % (plot + 1))
	if current != "":
		var def := BuildingList.building(current)
		add_line("%s: %s each day." % [def.display_name, _output_text(current)], 17, GOOD_COLOR)
		add_button("Tear down (no refund)").pressed.connect(_tear_down.bind(plot))
	else:
		begin_scroll(330.0)
		for building_id: String in Buildings.choices(_floor_index):
			var def := BuildingList.building(building_id)
			var button := add_button("%s  (%s)" % [def.display_name, def.cost_text()], Buildings.can_afford(_state, building_id))
			button.tooltip_text = def.description
			button.pressed.connect(_build.bind(plot, building_id))
			add_line(def.output_text() + _worker_note(building_id), 14, NOTE_COLOR)
		end_scroll()
	add_button("Back").pressed.connect(open_for.bind(_state, _floor_index))
	open()
	# To the left, so the plot the camera now shows stays in sight.
	set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT, Control.PRESET_MODE_MINSIZE, 12)
	grow_horizontal = Control.GROW_DIRECTION_END


# The output as it would be here today (with the worker bonus if earned).
func _output_text(building_id: String) -> String:
	var parts: Array[String] = []
	var made := Buildings.output(_state, _floor_index, building_id)
	for key: String in made:
		parts.append("+%d %s" % [made[key], BuildingDef.OUTPUT_NAMES.get(key, key)])
	return ", ".join(parts)


func _worker_note(building_id: String) -> String:
	if Buildings.has_worker(_state, _floor_index, building_id):
		return "   (a resident here will work it: +50%)"
	return ""


func _build(plot: int, building_id: String) -> void:
	if Buildings.build(_state, _floor_index, plot, building_id):
		Audio.play_sound("coins")
		changed.emit()
	_show_plot(plot)


func _tear_down(plot: int) -> void:
	Buildings.tear_down(_state, _floor_index, plot)
	changed.emit()
	_show_plot(plot)
