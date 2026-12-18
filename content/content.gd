# Gives the rest of the code access to the game content.
# Loaded once, the first time it is asked for.
class_name Content
extends RefCounted

const DATA_PATH := "res://content/data/game_data.tres"

static var _data: GameData = null


static func data() -> GameData:
	if _data == null:
		_data = load(DATA_PATH) as GameData
		assert(_data != null, "Could not load " + DATA_PATH + ". Run: npm run content")
	return _data
