# The pause menu (Esc, or Start on a gamepad): Resume, Party (stats and
# equipment), Settings, and Quit to the title. The game is saved after every
# step, so quitting loses nothing.
# Rooms and the tower screen add one as their FIRST child, so pop-ups and
# battle menus get Esc before it does (unhandled input reaches later
# children first).
class_name PauseMenu
extends CanvasLayer

var _card := PanelContainer.new()
var _resume_button := Button.new()
var _settings := SettingsPanel.new()
var _cheat_list := CheatList.new()
var _stats_page := StatsPage.new()


## Adds a pause menu to a scene as its first child (see above).
static func add_to(scene: Node) -> void:
	var menu := PauseMenu.new()
	scene.add_child(menu)
	scene.move_child(menu, 0)


func _ready() -> void:
	layer = 10  # above every other HUD
	process_mode = Node.PROCESS_MODE_ALWAYS
	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 10)
	var title := BattleIcons.make_title("Paused", 40)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(title)
	_resume_button.text = "Resume"
	_resume_button.pressed.connect(close)
	layout.add_child(_resume_button)
	var party_button := Button.new()
	party_button.text = "Party"
	party_button.pressed.connect(_open_stats)
	layout.add_child(party_button)
	var settings_button := Button.new()
	settings_button.text = "Settings"
	settings_button.pressed.connect(_open_settings)
	layout.add_child(settings_button)
	var quit_button := Button.new()
	quit_button.text = "Quit to title"
	quit_button.pressed.connect(_quit_to_title)
	layout.add_child(quit_button)
	# Buttons on the left, Tobin's cheats on the right.
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 28)
	layout.custom_minimum_size.x = 260
	columns.add_child(layout)
	_cheat_list.custom_minimum_size.x = 340
	_cheat_list.add_theme_constant_override("separation", 2)
	columns.add_child(_cheat_list)
	_card.theme_type_variation = &"CardPanel"
	_card.add_child(columns)
	var holder := Control.new()
	holder.set_anchors_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(dim)
	holder.add_child(_card)
	holder.add_child(_settings)
	holder.add_child(_stats_page)
	add_child(holder)
	_settings.closed.connect(_on_settings_closed)
	_stats_page.closed.connect(_on_stats_closed)
	_card.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	_card.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_card.grow_vertical = Control.GROW_DIRECTION_BOTH
	hide()
	# Debug: "--open=pause" or "--open=settings" (for screenshots).
	var debug_open := DebugArgs.value("open")
	if debug_open == "pause" or debug_open == "settings" or debug_open == "party":
		open.call_deferred()
	if debug_open == "settings":
		_open_settings.call_deferred()
	if debug_open == "party":
		_open_stats.call_deferred()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"):
		return
	if visible and (_settings.visible or _stats_page.visible):
		return  # those cards close themselves
	get_viewport().set_input_as_handled()
	if visible:
		close()
	else:
		open()


func open() -> void:
	_cheat_list.refresh(Session.state)
	show()
	get_tree().paused = true
	_resume_button.grab_focus()


func close() -> void:
	if visible:
		Audio.play_sound("ui_back")
	hide()
	get_tree().paused = false


func _open_settings() -> void:
	_card.hide()
	_settings.open()


func _on_settings_closed() -> void:
	_card.show()
	_resume_button.grab_focus()


# Equipment may have changed, so the game saves when the page closes.
func _open_stats() -> void:
	_card.hide()
	_stats_page.open(Session.state)


func _on_stats_closed() -> void:
	Session.save()
	_card.show()
	_resume_button.grab_focus()


func _quit_to_title() -> void:
	get_tree().paused = false
	Session.go_to_title()
