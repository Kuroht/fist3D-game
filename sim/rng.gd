# Seeded random numbers: the "mulberry32" generator from reference/balance.js.
# Why not Godot's RandomNumberGenerator: we need the exact same numbers as
# the JavaScript, so a battle with seed 8 plays out the same in both.
class_name Rng
extends RefCounted

const MASK_32 := 0xFFFFFFFF

## The whole generator state. Save it to continue the same sequence later.
var state: int = 0


func _init(seed_value: int = 0) -> void:
	state = seed_value & MASK_32


## Returns a float from 0 (included) to 1 (excluded), like Math.random().
func next_float() -> float:
	# JavaScript works on 32-bit integers here. GDScript ints are 64-bit,
	# so every step is masked back down to 32 bits.
	state = (state + 0x6D2B79F5) & MASK_32
	var t := _multiply_32(state ^ (state >> 15), 1 | state)
	t = ((t + _multiply_32(t ^ (t >> 7), 61 | t)) & MASK_32) ^ t
	return float((t ^ (t >> 14)) & MASK_32) / 4294967296.0


## A whole number from 0 to count - 1.
func next_index(count: int) -> int:
	return int(floor(next_float() * count))


# Math.imul() from JavaScript: multiply and keep the low 32 bits.
# The multiplication is split in two halves so it never overflows 64 bits.
static func _multiply_32(a: int, b: int) -> int:
	var a_high := (a >> 16) & 0xFFFF
	var a_low := a & 0xFFFF
	return (a_low * b + (((a_high * b) & 0xFFFF) << 16)) & MASK_32
