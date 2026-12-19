# One kind of building for a floor's plot (rules v2). See BuildingList.
class_name BuildingDef
extends Resource

const OUTPUT_NAMES: Dictionary[String, String] = {
	"coins": "coins", "essence": "essence", "xp": "experience", "tonics": "tonic",
	"forge": "forge", "comfort": "comfort", "danger": "danger",
}

@export var id: String = ""
@export var display_name: String = ""
## Which work it is, matching a species' `likes` (den, town, garden, school, forge).
@export var kind: String = ""
## Floor indexes it can be built on.
@export var floors: Array[int] = []
@export var coins: int = 0
@export var essence: int = 0
@export var description: String = ""
## What it makes each day: coins, essence, xp, tonics, forge, comfort, danger.
@export var output: Dictionary[String, int] = {}


## The price as text, such as "45 coins" or "25 essence".
func cost_text() -> String:
	var parts: Array[String] = []
	if coins > 0:
		parts.append("%d coins" % coins)
	if essence > 0:
		parts.append("%d essence" % essence)
	return " + ".join(parts) if not parts.is_empty() else "free"


## The daily output as text, such as "+5 essence, +1 danger".
func output_text() -> String:
	var parts: Array[String] = []
	for key: String in output:
		parts.append("+%d %s" % [output[key], OUTPUT_NAMES.get(key, key)])
	return ", ".join(parts)
