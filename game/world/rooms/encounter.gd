# A group of monsters waiting in a room: one sprite per foe of the fight.
# Walking into them starts the battle. The room makes one from the floor's
# content data, so the fights in reference/data.js decide who is here.
# An Area3D is Godot's node for "tell me when something enters this space".
class_name Encounter
extends Area3D

signal triggered(encounter: Encounter)

const TOUCH_RADIUS := 1.2
## Space between the monsters in the group.
const SPACING := 0.9

## The enemies of the fight, as foe ids from the content.
var foe_ids: Array[String] = []
## Which of the floor's fights this is (Climb's fight_index).
var fight_index: int = 0


## Builds the group: a sprite per foe and a touch zone around them.
func setup(foes: Array[String]) -> void:
	foe_ids = foes
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = TOUCH_RADIUS
	shape.shape = sphere
	shape.position.y = 0.5
	add_child(shape)
	for slot: int in foes.size():
		var sprite := PixelSprite3D.new()
		sprite.texture = UnitArt.monster_texture(foes[slot])
		sprite.hframes = 2
		sprite.idle_fps = randf_range(2.0, 3.0)
		sprite.layers = 2  # characters are on layer 2 so floor decals skip them
		# A loose cluster: side by side, every other one a step back.
		sprite.position = Vector3((slot - (foes.size() - 1) / 2.0) * SPACING, 0.0, -0.4 * (slot % 2))
		add_child(sprite)
	body_entered.connect(_on_body_entered)


## Hides the monsters and stops them triggering (during and after a fight).
func set_active(active: bool) -> void:
	visible = active
	# Physics settings can't change while physics is running, hence set_deferred.
	set_deferred("monitoring", active)


func _on_body_entered(body: Node3D) -> void:
	if body is Player:
		triggered.emit(self)
