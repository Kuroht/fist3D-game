# Makes a small flame light (lantern, candle, brazier) flicker gently.
class_name FlickeringLight
extends OmniLight3D

## How much the brightness wobbles, as a share of its normal energy.
@export_range(0.0, 1.0) var flicker_amount: float = 0.15
@export var flicker_speed: float = 7.0

var _base_energy: float
var _time: float


func _ready() -> void:
	_base_energy = light_energy
	# Start each light at a different point so they don't pulse together.
	_time = randf() * 100.0


func _process(delta: float) -> void:
	_time += delta * flicker_speed
	# Two sine waves at odd speeds look irregular enough for a flame.
	var wobble := sin(_time) * 0.6 + sin(_time * 2.7 + 1.3) * 0.4
	light_energy = _base_energy * (1.0 + wobble * flicker_amount)
