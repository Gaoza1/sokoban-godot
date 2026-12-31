class_name BoardView
extends Control

const PULSE_DURATION := 0.32

var definition: LevelDefinition
var cell_size: int = ThemeTokens.CELL_SIZE
var _floor_texture: Texture2D
var _wall_texture: Texture2D
var _goal_texture: Texture2D
var _crate_texture: Texture2D
var _settled_texture: Texture2D
var _player_texture: Texture2D
var _silver_shader: Shader
var _goal_nodes: Dictionary = {}
var _box_nodes: Array[TextureRect] = []
var _player_node: TextureRect
var _player_tween: Tween
var _box_tweens: Dictionary = {}
var _goal_pulses: Dictionary = {}
var _box_logical: Array[Vector2i] = []
var _player_logical: Vector2i = Vector2i.ZERO


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_process(true)


func setup(level_definition: LevelDefinition, chosen_cell_size: int = ThemeTokens.CELL_SIZE) -> void:
	definition = level_definition
	cell_size = chosen_cell_size
	_floor_texture = load(ThemeTokens.BOARD_FLOOR) as Texture2D
	_wall_texture = load(ThemeTokens.BOARD_WALL) as Texture2D
	_goal_texture = load(ThemeTokens.BOARD_GOAL) as Texture2D
	_crate_texture = load(ThemeTokens.BOARD_CRATE) as Texture2D
	_settled_texture = load(ThemeTokens.BOARD_CRATE_SETTLED) as Texture2D
	_player_texture = load(ThemeTokens.BOARD_PLAYER) as Texture2D
	_silver_shader = load(ThemeTokens.SHADER_SILVER) as Shader

	for child in get_children():
		child.queue_free()
	_goal_nodes.clear()
	_box_nodes.clear()
	_box_tweens.clear()
	_goal_pulses.clear()
	_player_tween = null

	custom_minimum_size = Vector2(definition.width * cell_size, definition.height * cell_size)
	size = custom_minimum_size
	clip_contents = false

	for goal_cell: Vector2i in definition.goals:
		var marker := _make_piece(_goal_texture)
		marker.name = "Goal_%d_%d" % [goal_cell.x, goal_cell.y]
		marker.position = _cell_origin(goal_cell)
		marker.z_index = 1
		var material := UiTheme.make_overlay_material(ThemeTokens.SHADER_SILVER)
		material.set_shader_parameter("flow_speed", 0.62)
		marker.material = material
		add_child(marker)
		_goal_nodes[goal_cell] = marker

	for index in range(definition.initial_boxes.size()):
		var box_node := _make_piece(_crate_texture)
		box_node.name = "Crate_%d" % index
		box_node.z_index = 2
		add_child(box_node)
		_box_nodes.append(box_node)

	_player_node = _make_piece(_player_texture)
	_player_node.name = "LanternPiece"
	_player_node.z_index = 3
	add_child(_player_node)

	var initial := BoardState.new(definition)
	snap_to_state(initial)
	queue_redraw()


func snap_to_state(state: BoardState) -> void:
	_kill_all_tweens()
	_goal_pulses.clear()
	_player_logical = state.player
	_box_logical = state.boxes.duplicate()
	if _player_node != null:
		_player_node.position = _cell_origin(state.player)
		_player_node.scale = Vector2.ONE
	for index in range(_box_nodes.size()):
		var cell := state.boxes[index]
		var box_node := _box_nodes[index]
		box_node.position = _cell_origin(cell)
		box_node.scale = Vector2.ONE
		box_node.texture = _settled_texture if definition.is_goal(cell) else _crate_texture
	for goal_cell: Vector2i in _goal_nodes:
		var marker: TextureRect = _goal_nodes[goal_cell]
		marker.scale = Vector2.ONE
		marker.modulate = Color.WHITE
	queue_redraw()


func apply_outcome(outcome: MoveOutcome, state: BoardState) -> void:
	if outcome.kind == MoveOutcome.Kind.WALK:
		_player_logical = outcome.player_to
		_retarget_player(outcome.player_to, ThemeTokens.WALK_DURATION)
	elif outcome.kind == MoveOutcome.Kind.PUSH:
		_player_logical = outcome.player_to
		_box_logical[outcome.box_index] = outcome.box_to
		_retarget_player(outcome.player_to, ThemeTokens.PUSH_DURATION)
		_retarget_box(outcome.box_index, outcome.box_to, ThemeTokens.PUSH_DURATION)
		var box_node := _box_nodes[outcome.box_index]
		box_node.texture = _settled_texture if definition.is_goal(outcome.box_to) else _crate_texture
		if outcome.arrived_on_goal:
			_goal_pulses[outcome.box_to] = PULSE_DURATION
			if _goal_nodes.has(outcome.box_to):
				var goal_marker: TextureRect = _goal_nodes[outcome.box_to]
				goal_marker.pivot_offset = Vector2(cell_size, cell_size) * 0.5
		# Keep authoritative state as the source for textures if a fast follow-up arrives.
		if state.status == BoardState.Status.WON:
			_player_logical = state.player


func is_animating() -> bool:
	return (_player_tween != null and _player_tween.is_valid() and _player_tween.is_running()) or _has_running_box_tween()


func _process(delta: float) -> void:
	if _goal_pulses.is_empty():
		return
	for cell: Vector2i in _goal_pulses.keys():
		var remaining: float = float(_goal_pulses[cell]) - delta
		if remaining <= 0.0:
			_goal_pulses.erase(cell)
			if _goal_nodes.has(cell):
				var marker: TextureRect = _goal_nodes[cell]
				marker.scale = Vector2.ONE
				marker.modulate = Color.WHITE
			continue
		_goal_pulses[cell] = remaining
		var progress := 1.0 - remaining / PULSE_DURATION
		var amplitude := sin(progress * PI)
		if _goal_nodes.has(cell):
			var marker: TextureRect = _goal_nodes[cell]
			marker.scale = Vector2.ONE * (1.0 + amplitude * 0.14)
			marker.modulate = Color(1.0, 1.0, 1.0).lerp(Color(1.0, 0.95, 0.78), amplitude * 0.55)


func _draw() -> void:
	if definition == null:
		return
	# A dark recessed tray behind each cell keeps shadows and transparent art legible.
	draw_rect(Rect2(Vector2(-5.0, -5.0), size + Vector2(10.0, 10.0)), ThemeTokens.NIGHT_DEEP)
	for y in range(definition.height):
		for x in range(definition.width):
			var cell := Vector2i(x, y)
			var rect := Rect2(Vector2(x * cell_size, y * cell_size), Vector2(cell_size, cell_size))
			match definition.terrain_at(cell):
				LevelDefinition.Terrain.WALL:
					draw_texture_rect(_wall_texture, rect, false)
				LevelDefinition.Terrain.FLOOR:
					var checker := Color(1.0, 1.0, 1.0) if (x + y) % 2 == 0 else Color(0.91, 0.94, 1.0)
					draw_texture_rect(_floor_texture, rect, false, checker)
				_:
					draw_rect(rect, ThemeTokens.NIGHT_DEEP)
					draw_rect(rect.grow(-1.0), Color(ThemeTokens.NIGHT_PLUM, 0.55), false, 1.0)
	draw_rect(Rect2(Vector2.ZERO, size), Color(ThemeTokens.GOLD, 0.72), false, 3.0)
	draw_rect(Rect2(Vector2(2.0, 2.0), size - Vector2(4.0, 4.0)), Color(ThemeTokens.NIGHT_DEEP, 0.55), false, 1.0)


func _make_piece(texture: Texture2D) -> TextureRect:
	var piece := TextureRect.new()
	piece.texture = texture
	piece.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	piece.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	piece.position = Vector2.ZERO
	piece.size = Vector2(cell_size, cell_size)
	piece.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return piece


func _cell_origin(cell: Vector2i) -> Vector2:
	return Vector2(cell.x * cell_size, cell.y * cell_size)


func _retarget_player(target_cell: Vector2i, duration: float) -> void:
	if _player_node == null:
		return
	_retarget_node(_player_node, _player_tween, _cell_origin(target_cell), duration)
	_player_tween = _player_node.get_meta("_active_tween", null)


func _retarget_box(index: int, target_cell: Vector2i, duration: float) -> void:
	if index < 0 or index >= _box_nodes.size():
		return
	var node := _box_nodes[index]
	var active: Variant = _box_tweens.get(index, null)
	var previous_tween: Tween = active if active is Tween else null
	_retarget_node(node, previous_tween, _cell_origin(target_cell), duration)
	_box_tweens[index] = node.get_meta("_active_tween", null)


func _retarget_node(node: TextureRect, previous: Tween, target: Vector2, duration: float) -> void:
	if previous != null and previous.is_valid():
		previous.kill()
	var start := node.position
	if start.distance_to(target) < 0.25:
		node.position = target
		node.set_meta("_active_tween", null)
		return
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_QUAD)
	tween.set_ease(Tween.EASE_OUT)
	tween.tween_property(node, "position", target, duration)
	node.set_meta("_active_tween", tween)


func _has_running_box_tween() -> bool:
	for index in _box_tweens:
		var tween: Variant = _box_tweens[index]
		if tween is Tween and tween.is_valid() and tween.is_running():
			return true
	return false


func _kill_all_tweens() -> void:
	if _player_tween != null and _player_tween.is_valid():
		_player_tween.kill()
	_player_tween = null
	if _player_node != null:
		_player_node.set_meta("_active_tween", null)
	for index in _box_tweens.keys():
		var tween: Variant = _box_tweens[index]
		if tween is Tween and tween.is_valid():
			tween.kill()
	_box_tweens.clear()
	for node in _box_nodes:
		node.set_meta("_active_tween", null)
