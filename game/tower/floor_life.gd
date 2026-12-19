# What a floor looks like while the player runs the tower: a prop for the
# floor's use, the residents posted here and some of tomorrow's adventurers.
# The core chamber holds the residents who have no floor yet.
# `show_floor()` rebuilds it all from the GameState, so call it after any change.
class_name FloorLife
extends Node3D

const USE_PROP_PATH := "res://game/art/props/use_%s.png"
const ADVENTURER_PATH := "res://game/art/characters/adventurer_%d.png"
const ADVENTURER_LOOKS := 3
## Never more than this many adventurers on one floor (to keep it readable).
const MAX_ADVENTURERS := 5
## Evolved residents are drawn this much bigger.
const EVOLVED_SCALE := 1.3
## Camera distance for looking at the whole floor.
const CAMERA_DISTANCE := 25.0
## How far left of a plot the camera aims (see look_at_chamber).
const PLOT_VIEW_SHIFT := 3.5
## Where the use prop stands, unless the room has a UseSpot marker.
const DEFAULT_USE_SPOT := Vector3(1.5, 0.0, -3.3)

## Where the use prop stands (the climb's chest spot).
var prop_spot: Vector3 = Vector3.ZERO
## Where adventurers come in.
var entrance: Vector3 = Vector3.ZERO
## What the camera looks at; look_at_chamber() moves it along the map.
var _view := Marker3D.new()


## Joins a room in tower mode: the camera pulls back to see the whole floor,
## and a soft light stands in for Tobin's lantern (he is not there).
func place_in(room: Node3D, camera: DioramaCamera) -> void:
	room.add_child(self)
	_view.position = Vector3(0.0, 0.0, -0.5)
	room.add_child(_view)
	camera.distance = CAMERA_DISTANCE
	camera.follow(_view)
	var overview_light := OmniLight3D.new()
	overview_light.position = Vector3(0.0, 5.0, 2.0)
	overview_light.light_color = Color(1.0, 0.9, 0.75)
	overview_light.light_energy = 0.9
	overview_light.omni_range = 14.0
	_view.add_child(overview_light)  # moves with the view along the map


## Pans the camera to a chamber of the floor map (0 = where residents live).
## With `beside_card`, the chamber shows right of centre, clear of the build card.
func look_at_chamber(chamber: int, beside_card: bool = false) -> void:
	_view.position.x = FloorMap.chamber_x(chamber) - (PLOT_VIEW_SHIFT if beside_card and chamber > 0 else 0.0)


func show_floor(state: GameState, floor_index: int) -> void:
	for child: Node in get_children():
		child.queue_free()
	_add_plots(state, floor_index)
	var use := state.floor_uses[floor_index]
	if use != Tower.USE_NONE:
		_add_use_prop(use)
	for resident: Resident in residents_here(state, floor_index):
		_add_resident(resident)
	var forecast := Tower.forecast(state)
	for number: int in adventurers_on(state, floor_index, forecast):
		_add_adventurer(number, forecast.mood)


## Residents shown on a floor: the ones posted there, and on the core floor
## the ones with no floor (not counting the one in the party).
static func residents_here(state: GameState, floor_index: int) -> Array[Resident]:
	var found: Array[Resident] = []
	for resident: Resident in state.residents:
		var unplaced := resident.floor_index == Resident.NOWHERE and resident.id != state.ally_id
		if resident.floor_index == floor_index or (unplaced and floor_index == Tower.CORE_FLOOR):
			found.append(resident)
	return found


## Adventurers shown on a floor: tomorrow's visitors shared between the
## floors that have a use.
static func adventurers_on(state: GameState, floor_index: int, forecast: Forecast) -> int:
	if state.floor_uses[floor_index] == Tower.USE_NONE:
		return 0
	var used_floors := 0
	for use: String in state.floor_uses:
		if use != Tower.USE_NONE:
			used_floors += 1
	return mini(MAX_ADVENTURERS, ceili(forecast.visitors / float(used_floors)))


# Every plot of the floor: its building, or an empty plot with a sign.
func _add_plots(state: GameState, floor_index: int) -> void:
	var floor_def := Content.data().floors[floor_index]
	var tint := ChamberDressing.tint(floor_def.theme)
	for plot: int in Buildings.plot_count(state, floor_index):
		var look := BuildingLook.make(Buildings.on_plot(state, floor_index, plot), "Empty plot %d" % (plot + 1), tint)
		look.name = "Plot%d" % (plot + 1)
		look.position = FloorMap.plot_position(floor_def.fights.size(), plot)
		add_child(look)


func _add_use_prop(use: String) -> void:
	var sprite := PixelSprite3D.new()
	sprite.texture = load(USE_PROP_PATH % use) as Texture2D
	sprite.position = prop_spot
	add_child(sprite)


func _add_resident(resident: Resident) -> void:
	var sprite := PixelSprite3D.new()
	sprite.texture = UnitArt.monster_texture(resident.species)
	sprite.hframes = 2
	sprite.idle_fps = randf_range(2.0, 3.0)
	if resident.tier >= 2 and resident.species != "warden":
		sprite.scale = Vector3.ONE * EVOLVED_SCALE
	var wanderer := Wanderer.new()
	wanderer.walk_speed = 0.6
	wanderer.position = Wanderer.random_spot()
	wanderer.setup(sprite)
	add_child(wanderer)


# Keen adventurers stroll; scared ones hurry about.
func _add_adventurer(number: int, mood: String) -> void:
	var sprite := CharacterSprite3D.new()
	sprite.texture = load(ADVENTURER_PATH % (number % ADVENTURER_LOOKS + 1)) as Texture2D
	var wanderer := Wanderer.new()
	wanderer.walk_speed = 2.6 if mood == Forecast.MOOD_SCARED else 1.4
	wanderer.pause_max = 1.0 if mood == Forecast.MOOD_SCARED else 3.0
	# The first one is just coming in; the rest are already about.
	wanderer.position = entrance if number == 0 else Wanderer.random_spot()
	wanderer.setup(sprite)
	add_child(wanderer)
