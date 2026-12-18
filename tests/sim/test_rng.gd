# The seeded generator. (Exact JavaScript values are checked in test_parity.gd.)
extends TestCase


func test_same_seed_same_numbers() -> void:
	var first := Rng.new(42)
	var second := Rng.new(42)
	for step: int in 20:
		check_equal(first.next_float(), second.next_float(), "step %d" % step)


func test_numbers_stay_between_0_and_1() -> void:
	var rng := Rng.new(7)
	for step: int in 1000:
		var value := rng.next_float()
		check(value >= 0.0 and value < 1.0, "value %f out of range" % value)


func test_next_index_stays_in_range() -> void:
	var rng := Rng.new(3)
	for step: int in 200:
		var index := rng.next_index(4)
		check(index >= 0 and index < 4, "index %d out of range" % index)
