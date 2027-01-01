class_name GameplayController
extends Control

signal navigate_requested(route: StringName, payload: Dictionary)
signal settings_requested

const ACTION_DIRECTIONS := {
	"move_up": Vector2i.UP,
	"move_down": Vector2i.DOWN,
	"move_left": Vector2i.LEFT,
	"move_right": Vector2i.RIGHT
}

var level: LevelDefinition
var level_id: String = "builtin_001"
var level_number: int = 1
var session: GameSession
var board_view: BoardView
var hud: GameHud
var notes: CaseNotesPanel
var victory: VictoryOverlay
var pause_overlay: PauseOverlay
var audio: AudioDirector
var app: Node
var _configured_level_id: String = "builtin_001"
var _configured_app: Node
var _victory_generation: int = 0
var _pending_next_id: String = ""
var _victory_recorded: bool = false
var _paused: bool = false
var _locale_code: String = "zh_CN"
var _right_paper: NinePatchRect


func configure(requested_level_id: String, app_context: Node) -> void:
	_configured_level_id = requested_level_id
	_configured_app = app_context


func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(ThemeTokens.DESIGN_WIDTH, ThemeTokens.DESIGN_HEIGHT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_locale_code = String(Bootstrap.locale.current_locale)
	theme = UiTheme.build(_locale_code)
	app = _configured_app if _configured_app != null else get_node("/root/AppContext")
	audio = app.get("audio")
	_load_level_entry()
	if level == null:
		return
	level_id = level.id
	session = GameSession.new(level)
	_build_scene()
	Bootstrap.locale.locale_changed.connect(retranslate)
	hud.set_context(level, level_number, app.get("saves").best_steps(level_id))
	hud.update_state(session.state)
	print("GAMEPLAY_READY locale=%s level=%s number=%d best=%d steps=0 pushes=0 goals=%d/%d" % [
		_locale_code, level.id, level_number, app.get("saves").best_steps(level_id),
		session.state.boxes_on_goals(), level.goals.size()
	])


func retranslate(locale_code: String) -> void:
	_locale_code = locale_code
	theme = UiTheme.build(locale_code)
	if notes != null:
		notes.setup(level, locale_code)
	if victory != null:
		victory.retranslate(locale_code)
	if pause_overlay != null:
		pause_overlay.retranslate(locale_code)
	if hud != null:
		hud.retranslate(locale_code)


func perform_direction(direction: Vector2i) -> MoveOutcome:
	if session == null:
		return null
	if _paused or victory.visible:
		return MoveOutcome.blocked(&"modal_input_blocked", direction)
	var outcome := session.try_move(direction)
	if outcome.is_successful_move():
		board_view.apply_outcome(outcome, session.state)
		audio.play_outcome(outcome)
		hud.update_state(session.state)
		if outcome.won:
			_victory_generation += 1
			_schedule_victory(_victory_generation)
	else:
		audio.play_outcome(outcome)
	hud.update_state(session.state)
	return outcome


func undo_move() -> bool:
	if session == null or _paused or victory.visible:
		return false
	_victory_generation += 1
	victory.hide_result()
	var changed := session.undo()
	if changed:
		board_view.snap_to_state(session.state)
		hud.update_state(session.state)
	return changed


func restart_level() -> void:
	if session == null:
		return
	_victory_generation += 1
	_close_pause()
	session.restart()
	_victory_recorded = false
	_pending_next_id = ""
	board_view.snap_to_state(session.state)
	victory.hide_result()
	hud.update_state(session.state)


func toggle_pause() -> bool:
	if session == null or victory.visible or session.completed():
		return _paused
	if _paused:
		_close_pause()
	else:
		_paused = true
		pause_overlay.open(level, level_number)
	return _paused


func is_paused() -> bool:
	return _paused


func current_best_steps() -> int:
	return int(app.get("saves").best_steps(level_id))


func pending_next_level_id() -> String:
	return _pending_next_id


func snapshot_state() -> Dictionary:
	return {
		"level_id": level_id,
		"level_number": level_number,
		"steps": session.state.steps,
		"pushes": session.state.pushes,
		"player": session.state.player,
		"boxes": session.state.boxes.duplicate(),
		"on_goals": session.state.boxes_on_goals(),
		"goals": level.goals.size(),
		"won": session.completed(),
		"history": session.history_size(),
		"paused": _paused,
		"victory_visible": victory != null and victory.visible,
		"best_saved": int(app.get("saves").best_steps(level_id)),
		"victory_recorded": _victory_recorded
	}


func _unhandled_input(event: InputEvent) -> void:
	if session == null:
		return
	if event.is_action_pressed("pause_game"):
		get_viewport().set_input_as_handled()
		if not victory.visible and not session.completed():
			audio.play_sfx("ui")
			toggle_pause()
		return
	if _paused and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		audio.play_sfx("ui")
		_close_pause()
		return
	# Modal layers block movement, undo and restart shortcuts completely.
	if victory.visible or _paused:
		return
	if event.is_action_pressed("restart_level"):
		get_viewport().set_input_as_handled()
		audio.play_sfx("ui")
		restart_level()
		return
	if event.is_action_pressed("undo_move"):
		get_viewport().set_input_as_handled()
		audio.play_sfx("ui")
		undo_move()
		return
	for action_name: String in ACTION_DIRECTIONS:
		if event.is_action_pressed(action_name):
			get_viewport().set_input_as_handled()
			perform_direction(ACTION_DIRECTIONS[action_name])
			return


func _load_level_entry() -> void:
	var catalog: LevelCatalog = app.get("catalog")
	var entry := catalog.entry_for_id(_configured_level_id)
	if entry.is_empty() and catalog.count() > 0:
		entry = catalog.entry_at(0)
	if entry.is_empty():
		push_error("Could not load gameplay level: %s" % _configured_level_id)
		return
	level = entry["definition"]
	level_number = int(entry["number"])


func _build_scene() -> void:
	_right_paper = _make_paper(Rect2(548.0, 112.0, 704.0, 580.0))

	var frame := BrassBoardFrame.new()
	frame.name = "BrassBoardFrame"
	frame.position = Vector2(568.0, 132.0)
	frame.size = Vector2(672.0, 544.0)
	frame.z_index = 1
	add_child(frame)

	var board_pixel_width := level.width * ThemeTokens.CELL_SIZE
	var board_pixel_height := level.height * ThemeTokens.CELL_SIZE
	board_view = preload("res://scenes/components/board_view.tscn").instantiate()
	board_view.position = Vector2(
		584.0 + (640.0 - board_pixel_width) * 0.5,
		148.0 + (512.0 - board_pixel_height) * 0.5
	)
	board_view.z_index = 2
	add_child(board_view)
	board_view.setup(level)

	notes = CaseNotesPanel.new()
	notes.name = "CaseNotes"
	notes.position = Vector2(28.0, 116.0)
	add_child(notes)
	notes.setup(level, _locale_code)
	notes.undo_requested.connect(func() -> void:
		if not _paused and not victory.visible:
			undo_move()
	)
	notes.restart_requested.connect(func() -> void:
		if not _paused and not victory.visible:
			restart_level()
	)
	notes.ui_feedback_requested.connect(func() -> void:
		if not _paused and not victory.visible:
			audio.play_sfx("ui")
	)

	hud = preload("res://scenes/ui/hud.tscn").instantiate()
	hud.name = "Hud"
	hud.position = Vector2(28.0, 8.0)
	hud.z_index = 5
	add_child(hud)
	hud.pause_requested.connect(func() -> void:
		if not _paused and not victory.visible:
			audio.play_sfx("ui")
			toggle_pause()
	)
	hud.undo_requested.connect(func() -> void:
		if not _paused and not victory.visible:
			audio.play_sfx("ui")
			undo_move()
	)
	hud.restart_requested.connect(func() -> void:
		if not _paused and not victory.visible:
			audio.play_sfx("ui")
			restart_level()
	)

	pause_overlay = preload("res://scenes/ui/pause_overlay.tscn").instantiate()
	pause_overlay.name = "PauseOverlay"
	pause_overlay.z_index = 30
	add_child(pause_overlay)
	pause_overlay.resume_requested.connect(func() -> void:
		audio.play_sfx("ui")
		_close_pause()
	)
	pause_overlay.restart_requested.connect(func() -> void:
		audio.play_sfx("ui")
		restart_level()
	)
	pause_overlay.settings_requested.connect(func() -> void: settings_requested.emit())
	pause_overlay.main_menu_requested.connect(func() -> void:
		audio.play_sfx("ui")
		_victory_generation += 1
		_close_pause()
		navigate_requested.emit(&"main_menu", {})
	)

	victory = preload("res://scenes/ui/victory_overlay.tscn").instantiate()
	victory.name = "VictoryOverlay"
	victory.z_index = 20
	add_child(victory)
	victory.next_requested.connect(func() -> void:
		audio.play_sfx("ui")
		if not _pending_next_id.is_empty():
			navigate_requested.emit(&"gameplay", {"level_id": _pending_next_id})
	)
	victory.replay_requested.connect(func() -> void:
		audio.play_sfx("ui")
		restart_level()
	)
	victory.level_select_requested.connect(func() -> void:
		audio.play_sfx("ui")
		navigate_requested.emit(&"level_select", {})
	)
	victory.main_menu_requested.connect(func() -> void:
		audio.play_sfx("ui")
		navigate_requested.emit(&"main_menu", {})
	)


func _close_pause() -> void:
	_paused = false
	if pause_overlay != null:
		pause_overlay.close()


func _make_paper(rect: Rect2) -> NinePatchRect:
	var paper := NinePatchRect.new()
	paper.texture = load(ThemeTokens.UI_PARCHMENT_PANEL) as Texture2D
	paper.patch_margin_left = 54
	paper.patch_margin_right = 54
	paper.patch_margin_top = 54
	paper.patch_margin_bottom = 54
	paper.position = rect.position
	paper.size = rect.size
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(paper)
	var grain := ColorRect.new()
	grain.color = Color.WHITE
	grain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grain.material = UiTheme.make_overlay_material(ThemeTokens.SHADER_PARCHMENT)
	paper.add_child(grain)
	grain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return paper


func _schedule_victory(generation: int) -> void:
	await get_tree().create_timer(ThemeTokens.PUSH_DURATION + 0.07).timeout
	if generation != _victory_generation or session == null or not session.completed() or victory.visible:
		return
	var saves: SaveService = app.get("saves")
	var completion: Dictionary = saves.record_completion(level_id, session.state.steps)
	_victory_recorded = bool(completion.get("accepted", false))
	var best := int(completion.get("best_steps", 0))
	if best <= 0:
		best = session.state.steps
	_pending_next_id = String(completion.get("next_level_id", ""))
	if _pending_next_id.is_empty() and bool(completion.get("accepted", false)):
		var candidate: String = app.get("catalog").next_id(level_id)
		if not candidate.is_empty() and saves.is_unlocked(candidate):
			_pending_next_id = candidate
	var new_record := bool(completion.get("new_best", false))
	hud.set_best_steps(best)
	victory.show_result(level, level_number, session.state.steps, session.state.pushes, best, new_record, not _pending_next_id.is_empty())
	print("VICTORY_PANEL_SHOWN level=%s steps=%d pushes=%d best=%d new_record=%s recorded=%s next=%s" % [
		level_id, session.state.steps, session.state.pushes, best, str(new_record), str(_victory_recorded), _pending_next_id
	])
