# Another tower to conquer, with its own special rule.
class_name ExpeditionDef
extends Resource

@export var display_name: String = ""
@export_multiline var rule: String = ""
@export var floors: Array[FloorDef] = []
