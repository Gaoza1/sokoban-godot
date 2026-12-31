extends RefCounted


static func base_level() -> Dictionary:
	return {
		"schema_version": 1,
		"id": "fixture_base",
		"source": "fixture",
		"title": {"zh_CN": "测试案卷", "en": "Test Case"},
		"width": 7,
		"height": 6,
		"rows": [
			"#######",
			"#@__$.#",
			"#_____#",
			"#_____#",
			"#_____#",
			"#######"
		]
	}


static func box_against_wall_level() -> Dictionary:
	return {
		"schema_version": 1,
		"id": "fixture_box_wall",
		"title": {"zh_CN": "箱前为墙", "en": "Box Against Wall"},
		"width": 8,
		"height": 4,
		"rows": [
			"########",
			"#@$#__.#",
			"#______#",
			"########"
		]
	}


static func double_box_level() -> Dictionary:
	return {
		"schema_version": 1,
		"id": "fixture_double_box",
		"title": {"zh_CN": "双箱", "en": "Double Box"},
		"width": 9,
		"height": 4,
		"rows": [
			"#########",
			"#@$$__..#",
			"#_______#",
			"#########"
		]
	}


static func state_from(data: Dictionary) -> BoardState:
	var parsed := LevelDefinition.parse(data)
	if not parsed.ok:
		push_error("Fixture did not parse: %s" % str(parsed.errors))
		return null
	return BoardState.new(parsed.level)
