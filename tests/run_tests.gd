extends SceneTree

const TestContext = preload("res://tests/helpers/test_context.gd")
const SUITES: Array[Script] = [
	preload("res://tests/unit/test_level_definition.gd"),
	preload("res://tests/unit/test_rule_engine.gd"),
	preload("res://tests/unit/test_game_session.gd"),
	preload("res://tests/unit/test_project_contract.gd"),
	preload("res://tests/unit/test_save_service.gd"),
	preload("res://tests/unit/test_audio_and_input.gd")
]


func _init() -> void:
	print("GODOT_HEADLESS_TEST_RUNNER engine=%s" % Engine.get_version_info().get("string", "unknown"))
	var context := TestContext.new()
	context.tree = self
	for suite_script in SUITES:
		var suite: RefCounted = suite_script.new()
		suite.run(context)
	context.print_summary()
	if context.tests_failed > 0 or context.assertions_failed > 0:
		quit(1)
	else:
		quit(0)
