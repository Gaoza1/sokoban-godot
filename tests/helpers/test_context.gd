extends RefCounted

var tests_passed: int = 0
var tests_failed: int = 0
var assertions_passed: int = 0
var assertions_failed: int = 0
var failures: Array[String] = []
var tree: SceneTree
var _suite: String = ""
var _case: String = ""


func begin_suite(suite_name: String) -> void:
	_suite = suite_name
	print("[SUITE] %s" % _suite)


func test(case_name: String, body: Callable) -> void:
	_case = case_name
	var failed_before := assertions_failed
	body.call()
	if assertions_failed == failed_before:
		tests_passed += 1
		print("[PASS] %s :: %s" % [_suite, _case])
	else:
		tests_failed += 1
		print("[FAIL] %s :: %s" % [_suite, _case])


func check(condition: bool, message: String) -> void:
	if condition:
		assertions_passed += 1
		return
	assertions_failed += 1
	var detail := "%s :: %s :: %s" % [_suite, _case, message]
	failures.append(detail)
	print("[ASSERTION FAILED] %s" % detail)


func equal(actual: Variant, expected: Variant, message: String) -> void:
	check(actual == expected, "%s (expected=%s actual=%s)" % [message, str(expected), str(actual)])


func not_equal(actual: Variant, unexpected: Variant, message: String) -> void:
	check(actual != unexpected, "%s (unexpected=%s actual=%s)" % [message, str(unexpected), str(actual)])


func print_summary() -> void:
	print("[SUMMARY] tests_passed=%d tests_failed=%d assertions_passed=%d assertions_failed=%d" % [
		tests_passed, tests_failed, assertions_passed, assertions_failed
	])
	if not failures.is_empty():
		print("[FAILURE DETAILS]")
		for detail in failures:
			print(" - %s" % detail)
