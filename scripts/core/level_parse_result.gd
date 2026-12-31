class_name LevelParseResult
extends RefCounted

var ok: bool = false
var level: RefCounted
var errors: Array[String] = []


static func success(parsed_level: RefCounted) -> LevelParseResult:
	var result := LevelParseResult.new()
	result.ok = true
	result.level = parsed_level
	return result


static func failure(messages: Array[String]) -> LevelParseResult:
	var result := LevelParseResult.new()
	result.ok = false
	result.errors = messages.duplicate()
	return result


func has_error(code: String) -> bool:
	for message in errors:
		if message == code or message.begins_with(code + ":"):
			return true
	return false
