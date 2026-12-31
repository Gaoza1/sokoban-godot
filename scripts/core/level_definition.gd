class_name LevelDefinition
extends RefCounted

enum Terrain { VOID, FLOOR, WALL }

const SCHEMA_VERSION := 1
const MIN_DIMENSION := 4
const MAX_DIMENSION := 20
const ALLOWED_CHARS := "#_.$*@+ "

var id: String = ""
var title_zh: String = ""
var title_en: String = ""
var width: int = 0
var height: int = 0
var rows: Array[String] = []
var terrain: PackedByteArray = PackedByteArray()
var goals: Dictionary = {}
var initial_player: Vector2i = Vector2i(-1, -1)
var initial_boxes: Array[Vector2i] = []
var difficulty: int = 0
var reference: Dictionary = {}
var art_theme: String = "rain_square"
var raw_metadata: Dictionary = {}


static func parse(data: Dictionary) -> LevelParseResult:
	var errors: Array[String] = []

	var schema_value: Variant = data.get("schema_version", null)
	if not _is_integral(schema_value) or int(schema_value) != SCHEMA_VERSION:
		errors.append("ERR_SCHEMA_VERSION")

	var parsed_id: Variant = data.get("id", null)
	if typeof(parsed_id) != TYPE_STRING or String(parsed_id).strip_edges().is_empty():
		errors.append("ERR_ID")

	var title_value: Variant = data.get("title", null)
	var title_zh_text := ""
	var title_en_text := ""
	if typeof(title_value) != TYPE_DICTIONARY:
		errors.append("ERR_TITLE")
	else:
		var title_dict: Dictionary = title_value
		if typeof(title_dict.get("zh_CN")) == TYPE_STRING:
			title_zh_text = String(title_dict.get("zh_CN")).strip_edges()
		if typeof(title_dict.get("en")) == TYPE_STRING:
			title_en_text = String(title_dict.get("en")).strip_edges()
		if title_zh_text.is_empty() or title_en_text.is_empty():
			errors.append("ERR_TITLE")

	var width_value: Variant = data.get("width", null)
	var height_value: Variant = data.get("height", null)
	var parsed_width := 0
	var parsed_height := 0
	if not _is_integral(width_value) or not _is_integral(height_value):
		errors.append("ERR_DIMENSIONS_TYPE")
	else:
		parsed_width = int(width_value)
		parsed_height = int(height_value)
		if parsed_width < MIN_DIMENSION or parsed_width > MAX_DIMENSION or parsed_height < MIN_DIMENSION or parsed_height > MAX_DIMENSION:
			errors.append("ERR_DIMENSIONS_RANGE")

	var parsed_rows: Array[String] = []
	var rows_value: Variant = data.get("rows", null)
	var rows_are_strings := true
	var row_count_ok := false
	if typeof(rows_value) != TYPE_ARRAY:
		errors.append("ERR_ROWS_TYPE")
	else:
		var source_rows: Array = rows_value
		if source_rows.size() == parsed_height:
			row_count_ok = true
		else:
			errors.append("ERR_ROW_COUNT")
		for row_value: Variant in source_rows:
			if typeof(row_value) != TYPE_STRING:
				errors.append("ERR_ROWS_TYPE")
				rows_are_strings = false
				break
			parsed_rows.append(String(row_value))

	var dimensions_in_range := parsed_width >= MIN_DIMENSION and parsed_width <= MAX_DIMENSION \
		and parsed_height >= MIN_DIMENSION and parsed_height <= MAX_DIMENSION
	var shape_ready := dimensions_in_range and row_count_ok and rows_are_strings
	if shape_ready:
		for y in range(parsed_rows.size()):
			var row: String = parsed_rows[y]
			if row.length() != parsed_width:
				errors.append("ERR_ROW_WIDTH:%d" % y)
				shape_ready = false
				continue
			for x in range(parsed_width):
				var glyph := row.substr(x, 1)
				if not ALLOWED_CHARS.contains(glyph):
					errors.append("ERR_UNKNOWN_CELL:%d,%d" % [x, y])
					shape_ready = false
	if not shape_ready:
		return LevelParseResult.failure(errors)

	var world := LevelDefinition.new()
	world.id = String(parsed_id) if typeof(parsed_id) == TYPE_STRING else ""
	world.title_zh = title_zh_text
	world.title_en = title_en_text
	world.width = parsed_width
	world.height = parsed_height
	for y in range(parsed_rows.size()):
		world.rows.append(parsed_rows[y])
	world.terrain.resize(parsed_width * parsed_height)
	world.terrain.fill(Terrain.VOID)
	world.difficulty = int(data.get("difficulty", 0)) if _is_integral(data.get("difficulty", 0)) else 0
	var art_value: Variant = data.get("art_theme", "rain_square")
	if typeof(art_value) == TYPE_STRING and not String(art_value).is_empty():
		world.art_theme = String(art_value)
	var reference_value: Variant = data.get("reference", {})
	if typeof(reference_value) == TYPE_DICTIONARY:
		world.reference = (reference_value as Dictionary).duplicate(true)
	world.raw_metadata = data.duplicate(true)

	var player_count := 0
	var box_count := 0
	var goal_count := 0
	var boxes_on_goals := 0
	for y in range(parsed_height):
		var row: String = parsed_rows[y]
		for x in range(parsed_width):
			var glyph := row.substr(x, 1)
			var cell := Vector2i(x, y)
			var index := y * parsed_width + x
			match glyph:
				"#":
					world.terrain[index] = Terrain.WALL
				" ":
					world.terrain[index] = Terrain.VOID
				"_":
					world.terrain[index] = Terrain.FLOOR
				".":
					world.terrain[index] = Terrain.FLOOR
					world.goals[cell] = true
					goal_count += 1
				"$":
					world.terrain[index] = Terrain.FLOOR
					world.initial_boxes.append(cell)
					box_count += 1
				"*":
					world.terrain[index] = Terrain.FLOOR
					world.goals[cell] = true
					world.initial_boxes.append(cell)
					goal_count += 1
					box_count += 1
					boxes_on_goals += 1
				"@":
					world.terrain[index] = Terrain.FLOOR
					world.initial_player = cell
					player_count += 1
				"+":
					world.terrain[index] = Terrain.FLOOR
					world.goals[cell] = true
					world.initial_player = cell
					player_count += 1
					goal_count += 1

	if player_count != 1:
		errors.append("ERR_PLAYER_COUNT:%d" % player_count)
	if box_count == 0:
		errors.append("ERR_NO_BOXES")
	if box_count != goal_count:
		errors.append("ERR_BOX_GOAL_MISMATCH:%d:%d" % [box_count, goal_count])
	if box_count > 0 and box_count == goal_count and boxes_on_goals == box_count:
		errors.append("ERR_ALREADY_SOLVED")

	if not errors.is_empty():
		return LevelParseResult.failure(errors)
	return LevelParseResult.success(world)


static func from_json_text(json_text: String) -> LevelParseResult:
	var parser := JSON.new()
	var parse_error := parser.parse(json_text)
	if parse_error != OK:
		var messages: Array[String] = ["ERR_JSON:%d:%s" % [parser.get_error_line(), parser.get_error_message()]]
		return LevelParseResult.failure(messages)
	if typeof(parser.data) != TYPE_DICTIONARY:
		var root_error: Array[String] = ["ERR_ROOT_TYPE"]
		return LevelParseResult.failure(root_error)
	return parse(parser.data)


static func load_from_file(path: String) -> LevelParseResult:
	if not FileAccess.file_exists(path):
		var missing: Array[String] = ["ERR_FILE_NOT_FOUND"]
		return LevelParseResult.failure(missing)
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		var unreadable: Array[String] = ["ERR_FILE_OPEN"]
		return LevelParseResult.failure(unreadable)
	return from_json_text(file.get_as_text())


static func _is_integral(value: Variant) -> bool:
	match typeof(value):
		TYPE_INT:
			return true
		TYPE_FLOAT:
			var number: float = value
			return is_finite(number) and is_equal_approx(number, floor(number))
		_:
			return false


func is_inside(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < width and cell.y < height


func terrain_at(cell: Vector2i) -> int:
	if not is_inside(cell):
		return Terrain.VOID
	return terrain[cell.y * width + cell.x]


func is_walkable(cell: Vector2i) -> bool:
	return is_inside(cell) and terrain_at(cell) == Terrain.FLOOR


func is_wall(cell: Vector2i) -> bool:
	return is_inside(cell) and terrain_at(cell) == Terrain.WALL


func is_void(cell: Vector2i) -> bool:
	return not is_inside(cell) or terrain_at(cell) == Terrain.VOID


func is_goal(cell: Vector2i) -> bool:
	return goals.has(cell)


func localized_title(locale_code: String) -> String:
	return title_zh if locale_code.begins_with("zh") else title_en
