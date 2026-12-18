# Monsters waiting in a room. Walking into them starts a battle.
# An Area3D is Godot's node for "tell me when something enters this space".
class_name Encounter
extends Area3D

signal triggered(encounter: Encounter)

## The enemies of the fight, as foe ids from the content.
@export var foe_ids: Array[String] = ["gloop", "gloop"]


func _ready() -> void:
	body_entered.connect(_on_body_entered)


## Hides the monsters and stops them triggering (during and after a fight).
func set_active(active: bool) -> void:
	visible = active
	# Physics settings can't change while physics is running, hence set_deferred.
	set_deferred("monitoring", active)


func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		triggered.emit(self)
