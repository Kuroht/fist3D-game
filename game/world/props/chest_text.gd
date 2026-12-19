# Turns a chest's contents into words: {"tonics": 2} -> "2 tonics".
class_name ChestText
extends RefCounted

## Singular and plural names for each item a chest can hold.
const NAMES: Dictionary[String, Array] = {
	"tonics": ["tonic", "tonics"],
	"coins": ["coin", "coins"],
	"gear": ["better gear for the party", "better gear for the party"],
}


static func describe(found: Dictionary[String, int]) -> String:
	var parts: PackedStringArray = []
	for item_name: String in found:
		var amount := found[item_name]
		var names: Array = NAMES.get(item_name, [item_name, item_name])
		var equipment := EquipmentList.item(item_name)
		if equipment != null:
			parts.append("the " + equipment.display_name)
		elif item_name == "gear":
			parts.append(String(names[0]))
		else:
			parts.append("%d %s" % [amount, names[0] if amount == 1 else names[1]])
	return ", ".join(parts)
