class_name GameplayController
extends Control

const TEACHING_LEVEL_PATH := "res://data/levels/builtin_001.json"
const ACTION_DIRECTIONS := {
	"move_up": Vector2i.UP,
	"move_down": Vector2i.DOWN,
	"move_left": Vector2i.LEFT,
	"move_right": Vector2i.RIGHT
}

var level: LevelDefinition
var session: GameSession
var board_view: BoardView
var hud: GameHud
var notes: CaseNotesPanel
var victory: VictoryOverlay
var audio: AudioDirector
var _victory_generation: int = 0
var _locale_code: String = "en"
var _right_paper: NinePatchRect


func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(ThemeTokens.DESIGN_WIDTH, ThemeTokens.DESIGN_HEIGHT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_locale_code = String(Bootstrap.locale.current_locale)
	theme = UiTheme.build(_locale_code)
	_load_level()
	if level == null:
		return
	session = GameSession.new(level)
	audio = AudioDirector.new()
	audio.name = "AudioDirector"
	add_child(audio)
	_build_scene()
	Bootstrap.locale.locale_changed.connect(retranslate)
	hud.update_state(session.state)
	audio.start_music()
	print("GAMEPLAY_READY locale=%s level=%s steps=%d pushes=%d goals=%d/%d" % [
		_locale_code, level.id, session.state.steps, session.state.pushes,
		session.state.boxes_on_goals(), level.goals.size()
	])


func retranslate(locale_code: String) -> void:
	_locale_code = locale_code
	theme = UiTheme.build(locale_code)
	if notes != null:
		notes.setup(level, locale_code)
	if victory != null:
		victory.retranslate(locale_code)
	if hud != null:
		hud.retranslate(locale_code)


func perform_direction(direction: Vector2i) -> MoveOutcome:
	if session == null:
		return null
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
	if session == null:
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
	session.restart()
	board_view.snap_to_state(session.state)
	victory.hide_result()
	hud.update_state(session.state)


func snapshot_state() -> Dictionary:
	return {
		"steps": session.state.steps,
		"pushes": session.state.pushes,
		"player": session.state.player,
		"boxes": session.state.boxes.duplicate(),
		"on_goals": session.state.boxes_on_goals(),
		"goals": level.goals.size(),
		"won": session.completed(),
		"history": session.history_size()
	}


func _unhandled_input(event: InputEvent) -> void:
	if session == null:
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
	if victory.visible or session.completed():
		return
	for action_name: String in ACTION_DIRECTIONS:
		if event.is_action_pressed(action_name):
			get_viewport().set_input_as_handled()
			perform_direction(ACTION_DIRECTIONS[action_name])
			return


func _load_level() -> void:
	var parsed := LevelDefinition.load_from_file(TEACHING_LEVEL_PATH)
	if not parsed.ok:
		push_error("Could not load M1 teaching level: %s" % ", ".join(parsed.errors))
		return
	level = parsed.level


func _build_scene() -> void:
	_right_paper = _make_paper(Rect2(548.0, 112.0, 704.0, 580.0))

	var frame := BrassBoardFrame.new()
	frame.name = "BrassBoardFrame"
	frame.position = Vector2(568.0, 132.0)
	frame.size = Vector2(672.0, 544.0)
	frame.z_index = 1
	add_child(frame)

	board_view = preload("res://scenes/components/board_view.tscn").instantiate()
	board_view.position = Vector2(584.0, 148.0)
	board_view.z_index = 2
	add_child(board_view)
	board_view.setup(level)

	notes = CaseNotesPanel.new()
	notes.name = "CaseNotes"
	notes.position = Vector2(28.0, 116.0)
	add_child(notes)
	notes.setup(level, _locale_code)
	notes.undo_requested.connect(func() -> void: undo_move())
	notes.restart_requested.connect(restart_level)
	notes.ui_feedback_requested.connect(func() -> void: audio.play_sfx("ui"))

	hud = preload("res://scenes/ui/hud.tscn").instantiate()
	hud.name = "Hud"
	hud.position = Vector2(28.0, 16.0)
	hud.z_index = 5
	add_child(hud)

	victory = preload("res://scenes/ui/victory_overlay.tscn").instantiate()
	victory.name = "VictoryOverlay"
	victory.z_index = 20
	add_child(victory)
	victory.setup(_locale_code)
	victory.replay_requested.connect(func() -> void:
		audio.play_sfx("ui")
		restart_level()
	)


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
	if generation != _victory_generation or session == null or not session.completed():
		return
	victory.show_result(session.state.steps, session.state.pushes)
	print("VICTORY_PANEL_SHOWN steps=%d pushes=%d" % [session.state.steps, session.state.pushes])
