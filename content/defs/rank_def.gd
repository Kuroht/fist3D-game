# One tower rank. Higher ranks allow more residents per floor.
class_name RankDef
extends Resource

## Party level needed. This is how "the hero always fights" is enforced. [need]
@export var need_level: int = 0
@export var cost: int = 0
## Residents allowed on each floor.
@export var slots: int = 0
