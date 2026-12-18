# The floor's treasure chest. Opens when the party walks into it, but only
# once the floor's monsters are beaten (the room decides; see sim/climb.gd).
class_name Chest
extends Area3D

signal touched

const CHEST_ART := preload("res://game/art/props/chest.png")

var _sprite := PixelSprite3D.new()


func _ready() -> void:
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.4, 1.5, 1.4)
	shape.shape = box
	shape.position.y = 0.75
	add_child(shape)
	_sprite.texture = CHEST_ART
	_sprite.hframes = 2
	_sprite.layers = 2
	add_child(_sprite)
	body_entered.connect(func(body: Node3D) -> void:
		if body is Player:
			touched.emit())


func show_open(open: bool) -> void:
	_sprite.frame = 1 if open else 0
