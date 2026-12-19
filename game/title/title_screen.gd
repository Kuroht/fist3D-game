# The first screen: Continue (if there is a save), New game, Settings, Quit.
# Debug: "--floor=N" (1-5) or "--start-battle" skip straight into a floor;
# "--tower" skips the climb ("--days=N": the bot runs the tower N days first);
# "--expedition" (with "--floor=N", 1-3, and "--days=N") skips to the expedition.
extends Control

@onready var _continue_button: Button = %ContinueButton
@onready var _new_game_button: Button = %NewGameButton

var _settings: SettingsPanel


func _ready() -> void:
	if _skip_to_debug_floor():
		return
	Audio.play_music("title")
	_add_backdrop()
	_continue_button.disabled = not Session.has_save()
	_new_game_button.pressed.connect(_on_new_game)
	_continue_button.pressed.connect(_on_continue)
	(%QuitButton as Button).pressed.connect(get_tree().quit)
	(%SettingsButton as Button).pressed.connect(_open_settings)
	_settings = SettingsPanel.new()  # made here, so a debug skip leaks nothing
	add_child(_settings)
	_settings.closed.connect((%SettingsButton as Button).grab_focus)
	if _continue_button.disabled:
		_new_game_button.grab_focus()
	else:
		_continue_button.grab_focus()


# Lanternspire at night (game/art/ui/title_backdrop.png, 320x180 drawn at 4x),
# behind the menu.
func _add_backdrop() -> void:
	var backdrop := TextureRect.new()
	backdrop.texture = load("res://game/art/ui/title_backdrop.png") as Texture2D
	backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	move_child(backdrop, 1)  # just above the plain background


func _open_settings() -> void:
	_settings.open()


func _on_new_game() -> void:
	Session.new_game()
	Session.go_to_current_floor()


func _on_continue() -> void:
	if not Session.load_save():
		_continue_button.text = "Save could not be read"
		_continue_button.disabled = true
		return
	Session.go_to_current_floor()


func _skip_to_debug_floor() -> bool:
	if DebugArgs.has("expedition"):
		Session.autosave = false
		var target := DebugArgs.value("floor")
		var days := DebugArgs.value("days")
		Session.state = ClimbSkip.state_on_expedition(int(target) - 1 if target != "" else 0, Session.rng, int(days) if days != "" else ClimbSkip.EXPEDITION_DAYS)
		Session.go_to_current_floor()
		return true
	var grown := DebugArgs.value("grown")
	if DebugArgs.has("dive") or grown != "":
		# "--dive" starts on the next new floor; "--tower --grown=N" shows N grown floors.
		Session.autosave = false
		var dive_days := DebugArgs.value("days")
		Session.state = ClimbSkip.state_after_expedition(int(dive_days) if dive_days != "" else ClimbSkip.EXPEDITION_DAYS, int(grown))
		if DebugArgs.has("dive"):
			Growth.dive(Session.state)
		Session.go_to_current_floor()
		return true
	if DebugArgs.has("tower"):
		Session.autosave = false
		Session.state = GameState.skip_to_tower()
		var days := DebugArgs.value("days")
		if days != "":
			TowerBot.manage(Session.state, int(days))
		Session.go_to_current_floor()
		return true
	var floor_text := DebugArgs.value("floor")
	if floor_text == "" and not DebugArgs.has("start-battle"):
		return false
	var floor_number := int(floor_text) if floor_text != "" else 1
	Session.autosave = false  # debug runs never overwrite the real save
	Session.state = ClimbSkip.state_at_floor(floor_number - 1, Session.rng)
	Session.go_to_current_floor()
	return true
