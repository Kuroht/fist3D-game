# Runs every test headless. Start it with: npm test
# (which runs: godot --headless --script res://tests/run_tests.gd)
# Exits with code 1 if anything failed, so scripts can rely on it.
extends SceneTree

## Add new test files here.
const TEST_FILES: Array[String] = [
	"res://tests/sim/test_js_math.gd",
	"res://tests/sim/test_rng.gd",
	"res://tests/sim/test_content.gd",
	"res://tests/sim/test_party_rules.gd",
	"res://tests/sim/test_battle.gd",
	"res://tests/sim/test_tower.gd",
	"res://tests/sim/test_save.gd",
	"res://tests/sim/test_climb.gd",
	"res://tests/parity/test_parity.gd",
	"res://tests/game/test_rooms.gd",
	"res://tests/game/test_battle_stage.gd",
	"res://tests/game/test_climb_rooms.gd",
	"res://tests/game/test_tower_screen.gd",
	"res://tests/game/test_polish.gd",
	"res://tests/sim/test_expedition.gd",
	"res://tests/sim/test_cheats.gd",
	"res://tests/sim/test_buildings.gd",
	"res://tests/sim/test_story.gd",
	"res://tests/sim/test_growth.gd",
]


# Counts engine and script errors, so a test that crashes half-way counts as
# a failure. (GDScript has no exceptions: a runtime error just stops the
# function and prints an error.)
class ErrorCounter:
	extends Logger

	var count: int = 0

	func _log_error(_function: String, _file: String, _line: int, _code: String, _rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		# Warnings are not failures.
		if error_type != ERROR_TYPE_WARNING:
			count += 1


func _initialize() -> void:
	# Wait for the first frame: before it, the scene tree isn't running yet,
	# so nodes that tests add to it wouldn't get their _ready() call.
	process_frame.connect(_run_all, CONNECT_ONE_SHOT)


func _run_all() -> void:
	# Tests must never overwrite the player's save.
	root.get_node("Session").set("autosave", false)
	var errors := ErrorCounter.new()
	OS.add_logger(errors)
	var passed := 0
	var failed := 0
	for path: String in TEST_FILES:
		var script := load(path) as GDScript
		if script == null or not script.can_instantiate():
			print("FAIL  %s could not be loaded" % path)
			failed += 1
			continue
		for method: Dictionary in script.get_script_method_list():
			var method_name: String = method["name"]
			if not method_name.begins_with("test_"):
				continue
			var test := script.new() as TestCase
			var errors_before := errors.count
			# await also works for tests that never wait, and lets others play animations.
			await test.call(method_name)
			var crashed := errors.count > errors_before
			if test.failures.is_empty() and not crashed:
				passed += 1
				continue
			failed += 1
			print("FAIL  %s :: %s" % [path.get_file(), method_name])
			for failure: String in test.failures:
				print("        ", failure)
			if crashed:
				print("        (script error, see above)")
	OS.remove_logger(errors)
	print("\n%d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
