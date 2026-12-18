# Small helpers that copy JavaScript's number and sorting behaviour.
# Why: the rules come from reference/sim.js, and the Godot port must give
# exactly the same numbers as the JavaScript for the same seed.
class_name JsMath
extends RefCounted


## Math.round() from JavaScript: halves round up (2.5 -> 3, -2.5 -> -2).
## GDScript's round() rounds halves away from zero (-2.5 -> -3), so use this.
static func round_half_up(value: float) -> int:
	return int(floor(value + 0.5))


## Number.toFixed() from JavaScript, for printing (12.5 -> "13", 1.25 -> "1.3").
static func to_fixed(value: float, digits: int) -> String:
	var scale := pow(10.0, digits)
	var rounded := float(round_half_up(value * scale)) / scale
	return ("%." + str(digits) + "f") % rounded


## A stable sort: items that compare equal keep their order.
## compare(a, b) works like a JavaScript comparator: it returns a number,
## and a positive number means "b goes before a".
## Godot's sort_custom() is not stable, so equal items could swap places
## and the results would stop matching the JavaScript.
static func stable_sort(items: Array, compare: Callable) -> void:
	# Insertion sort: simple, stable, and fast for the short lists we sort.
	for index: int in range(1, items.size()):
		var current: Variant = items[index]
		var position := index - 1
		while position >= 0 and float(compare.call(items[position], current)) > 0.0:
			items[position + 1] = items[position]
			position -= 1
		items[position + 1] = current
