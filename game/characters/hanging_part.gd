# Keeps whatever is under it hanging straight down, however the thing it
# hangs from turns (Tobin's lantern on his staff).
class_name HangingPart
extends Node3D


func _process(_delta: float) -> void:
	# Drop the parent's turn but keep its scale (the model is scaled to height).
	global_basis = Basis.IDENTITY.scaled(global_basis.get_scale())
