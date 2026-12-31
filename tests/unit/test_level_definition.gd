extends RefCounted

const Fixtures = preload("res://tests/helpers/test_fixtures.gd")


func run(t: RefCounted) -> void:
	t.begin_suite("LevelDefinition")
	t.test("loads bundled teaching level JSON", func() -> void:
		var result := LevelDefinition.load_from_file("res://data/levels/builtin_001.json")
		t.check(result.ok, "bundled teaching level should parse")
		if result.ok:
			var level: LevelDefinition = result.level
			t.equal(level.id, "builtin_001", "id")
			t.equal(level.width, 10, "width")
			t.equal(level.height, 8, "height")
			t.equal(level.initial_player, Vector2i(5, 1), "initial player")
			t.equal(level.initial_boxes.size(), 2, "box count")
			t.equal(level.goals.size(), 2, "goal count")
			t.check(level.is_wall(Vector2i(0, 0)), "outer wall is wall")
			t.check(level.is_goal(Vector2i(5, 5)), "empty goal is goal")
			t.check(level.is_goal(Vector2i(7, 5)), "occupied goal is goal")
	)

	t.test("rejects a valid-shaped level when counts are right", func() -> void:
		var result := LevelDefinition.parse(Fixtures.base_level())
		t.check(result.ok, "control fixture parses")
	)

	t.test("rejects unsupported schema version", func() -> void:
		var data := Fixtures.base_level()
		data["schema_version"] = 2
		t.check(LevelDefinition.parse(data).has_error("ERR_SCHEMA_VERSION"), "schema version")
	)

	t.test("rejects dimensions outside 4..20", func() -> void:
		var small := Fixtures.base_level()
		small["width"] = 3
		t.check(LevelDefinition.parse(small).has_error("ERR_DIMENSIONS_RANGE"), "too narrow")
		var huge := Fixtures.base_level()
		huge["height"] = 21
		t.check(LevelDefinition.parse(huge).has_error("ERR_DIMENSIONS_RANGE"), "too tall")
		var text := Fixtures.base_level()
		text["width"] = "7"
		t.check(LevelDefinition.parse(text).has_error("ERR_DIMENSIONS_TYPE"), "wrong type")
	)

	t.test("rejects row count and row width mismatches", func() -> void:
		var count := Fixtures.base_level()
		var fewer: Array = count["rows"]
		fewer.pop_back()
		t.check(LevelDefinition.parse(count).has_error("ERR_ROW_COUNT"), "row count")
		var width := Fixtures.base_level()
		var rows: Array = width["rows"]
		rows[2] = "#____#"
		t.check(LevelDefinition.parse(width).has_error("ERR_ROW_WIDTH"), "row width")
	)

	t.test("rejects unknown cell glyphs", func() -> void:
		var data := Fixtures.base_level()
		var rows: Array = data["rows"]
		rows[2] = "#__X__#"
		t.check(LevelDefinition.parse(data).has_error("ERR_UNKNOWN_CELL"), "unknown X")
	)

	t.test("requires exactly one player", func() -> void:
		var none := Fixtures.base_level()
		var rows_none: Array = none["rows"]
		rows_none[1] = "#___$.#"
		t.check(LevelDefinition.parse(none).has_error("ERR_PLAYER_COUNT"), "zero players")
		var two := Fixtures.base_level()
		var rows_two: Array = two["rows"]
		rows_two[2] = "#_@___#"
		t.check(LevelDefinition.parse(two).has_error("ERR_PLAYER_COUNT"), "two players")
	)

	t.test("requires at least one box and equal boxes/goals", func() -> void:
		var no_box := Fixtures.base_level()
		var rows_no_box: Array = no_box["rows"]
		rows_no_box[1] = "#@___.#"
		t.check(LevelDefinition.parse(no_box).has_error("ERR_NO_BOXES"), "no boxes")
		var mismatch := Fixtures.base_level()
		var rows_mismatch: Array = mismatch["rows"]
		# Original has one box and one goal; adding a goal makes one box != two goals.
		rows_mismatch[2] = "#_.___#"
		t.check(LevelDefinition.parse(mismatch).has_error("ERR_BOX_GOAL_MISMATCH"), "more goals than boxes")
	)

	t.test("rejects a level already solved at start", func() -> void:
		var data := Fixtures.base_level()
		var rows: Array = data["rows"]
		rows[1] = "#@_*__#"
		t.check(LevelDefinition.parse(data).has_error("ERR_ALREADY_SOLVED"), "already solved")
	)

	t.test("rejects malformed JSON explicitly", func() -> void:
		t.check(LevelDefinition.from_json_text("{bad").has_error("ERR_JSON"), "parse error")
		t.check(LevelDefinition.from_json_text("[]").has_error("ERR_ROOT_TYPE"), "root type")
		t.check(LevelDefinition.load_from_file("res://missing.json").has_error("ERR_FILE_NOT_FOUND"), "missing file")
	)
