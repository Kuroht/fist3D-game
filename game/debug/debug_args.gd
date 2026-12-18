# Reads debug options given after "--" on the command line, for example
#   godot -- --start-battle --autoplay --party-hp=0.1
# They exist so tools/screenshot.js can show any moment of the game.
class_name DebugArgs
extends RefCounted


## True if "--name" was given.
static func has(flag_name: String) -> bool:
	return OS.get_cmdline_user_args().has("--" + flag_name)


## The text after "--name=", or "" if it wasn't given.
static func value(option_name: String) -> String:
	var prefix := "--" + option_name + "="
	for argument: String in OS.get_cmdline_user_args():
		if argument.begins_with(prefix):
			return argument.substr(prefix.length())
	return ""
