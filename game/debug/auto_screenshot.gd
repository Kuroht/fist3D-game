# Saves a screenshot and quits when the game is started with
#   -- --screenshot=<file.png>
# Used by tools/screenshot.js so each milestone can be checked by eye.
# It is an autoload (a node Godot creates at startup for every scene), and it
# does nothing at all unless that argument is given.
extends Node

const ARGUMENT := "--screenshot="
## Frames to wait so the scene, lights and effects have settled.
const FRAMES_TO_WAIT := 30


func _ready() -> void:
	var path := _screenshot_path()
	if path == "":
		return
	for frame: int in FRAMES_TO_WAIT:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	var error := image.save_png(path)
	if error != OK:
		push_error("Could not save screenshot to " + path)
	get_tree().quit()


# Reads the path from the arguments after "--" on the command line.
func _screenshot_path() -> String:
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with(ARGUMENT):
			return argument.substr(ARGUMENT.length())
	return ""
