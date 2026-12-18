# Saves a screenshot and quits when the game is started with
#   -- --screenshot=<file.png> [--hold=move_right,move_up] [--frames=90]
# --hold presses input actions until the shot is taken (to check walking).
# Used by tools/screenshot.js so each milestone can be checked by eye.
# It is an autoload (a node Godot creates at startup for every scene), and it
# does nothing at all unless --screenshot is given.
extends Node

## Frames to wait by default, so the scene, lights and effects have settled.
const DEFAULT_FRAMES := 30


func _ready() -> void:
	var path := _argument("--screenshot=")
	if path == "":
		return
	var held_actions := _argument("--hold=").split(",", false)
	for action: String in held_actions:
		Input.action_press(action)
	var frames_text := _argument("--frames=")
	var frames := int(frames_text) if frames_text != "" else DEFAULT_FRAMES
	for frame: int in frames:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	if image.save_png(path) != OK:
		push_error("Could not save screenshot to " + path)
	get_tree().quit()


# Reads "--name=value" from the arguments after "--" on the command line.
func _argument(prefix: String) -> String:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with(prefix):
			return argument.substr(prefix.length())
	return ""
