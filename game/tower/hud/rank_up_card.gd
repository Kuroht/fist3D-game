# Pop-up after a rank-up: the new rank, and (rules v2) the sealed areas it
# opened, what the party found in each, and a button to go and look.
class_name RankUpCard
extends TowerCard

## Show this floor, looking at this chamber.
signal visit(floor_index: int, chamber: int)

const FIND_COLOR := Color(0.6, 0.9, 0.6)
const NOTE_COLOR := Color(0.8, 0.8, 0.85)


func open_for(state: GameState) -> void:
	start("Tower rank %d" % state.rank)
	add_line("Each floor now has room for %d residents." % Tower.slots(state), 17)
	for area: AreaDef in Areas.opened_by(state, state.rank):
		var floor_def := Content.data().floors[area.floor_index]
		add_line("%s opens on the %s. %s" % [area.display_name, floor_def.display_name, area.description], 16, NOTE_COLOR)
		add_line("Found: %s. One more plot to build on." % ChestText.describe(Areas.find_list(area)), 15, FIND_COLOR)
		var chamber := FloorMap.area_chamber(floor_def.fights.size(), Areas.on_floor(state, area.floor_index).find(area))
		add_button("Go and see the " + area.display_name).pressed.connect(_visit.bind(area.floor_index, chamber))
	add_button("Good").pressed.connect(close)
	open()


func _visit(floor_index: int, chamber: int) -> void:
	close()
	visit.emit(floor_index, chamber)
