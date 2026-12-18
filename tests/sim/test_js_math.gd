# JavaScript-style rounding and sorting.
extends TestCase


func test_round_half_up_matches_javascript() -> void:
	check_equal(JsMath.round_half_up(2.5), 3, "2.5")
	check_equal(JsMath.round_half_up(2.49), 2, "2.49")
	check_equal(JsMath.round_half_up(-2.5), -2, "-2.5 rounds up, not away from zero")
	check_equal(JsMath.round_half_up(-2.51), -3, "-2.51")


func test_to_fixed() -> void:
	check_equal(JsMath.to_fixed(12.5, 0), "13", "12.5 to 0 digits")
	check_equal(JsMath.to_fixed(3.0, 1), "3.0", "3 to 1 digit")
	check_equal(JsMath.to_fixed(84.25, 1), "84.3", "84.25 to 1 digit")


func test_stable_sort_keeps_equal_items_in_order() -> void:
	var items: Array = [["a", 1], ["b", 0], ["c", 1], ["d", 0]]
	JsMath.stable_sort(items, func(x: Array, y: Array) -> float: return float(x[1]) - float(y[1]))
	var names: Array[String] = []
	for item: Array in items:
		names.append(str(item[0]))
	check_equal(names, ["b", "d", "a", "c"] as Array[String], "order")
