# A sealed area on a floor of the home tower (rules v2). Ranking the tower
# up to `rank` opens it: the party finds what was left inside, and it gives
# the floor one more plot to build on.
class_name AreaDef
extends Resource

@export var id: String = ""
@export var display_name: String = ""
## Which floor of the home tower (0 = the cellar).
@export var floor_index: int = 0
## The tower rank that opens it.
@export var rank: int = 2
@export var description: String = ""
## Found on opening: tonics, coins, essence or gear, like a chest.
@export var find: Dictionary[String, int] = {}
## Equipment found on opening ("" for none).
@export var item: String = ""
