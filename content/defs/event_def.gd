# A small story choice that appears on a set day of running the tower.
class_name EventDef
extends Resource

@export var day: int = 0
## Hero who brings it up. [who]
@export var speaker: String = ""
@export var title: String = ""
@export_multiline var text: String = ""
@export var option_a: EventOption
@export var option_b: EventOption
