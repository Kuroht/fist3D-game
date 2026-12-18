# Base class for tests. Every method whose name starts with "test_" is run
# by tests/run_tests.gd. Use check() and check_equal() to record failures.
class_name TestCase
extends RefCounted

var failures: Array[String] = []


func check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)


func check_equal(actual: Variant, expected: Variant, message: String) -> void:
	if actual != expected:
		failures.append("%s: expected %s, got %s" % [message, str(expected), str(actual)])


func check_near(actual: float, expected: float, message: String, tolerance: float = 1e-9) -> void:
	if absf(actual - expected) > tolerance:
		failures.append("%s: expected %s, got %s" % [message, str(expected), str(actual)])
