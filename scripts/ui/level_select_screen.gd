class_name LevelSelectScreen
extends Control

signal back_requested
signal level_chosen(level_id: String)

var _sheet: NotebookSheet
var _save: SaveService
var _catalog: LevelCatalog
var _audio: AudioDirector
var _kicker: Label
var _heading: Label
var _rule_label: Label
var _progress_label: Label
var _progress_note: Label
var _fixture_note: Label
var _unlock_rule: Label
var _back_button: Button
var _cards_box: VBoxContainer
var _cards: Array[LevelSelectCard] = []
var _locked_feedback_active: bool = false
var _feedback_timer: Timer
var _locale_code: String = "zh_CN"


func _ready() -> void:
	size = Vector2(ThemeTokens.DESIGN_WIDTH, ThemeTokens.DESIGN_HEIGHT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var app := get_node("/root/AppContext")
	_save = app.saves
	_catalog = app.catalog
	_audio = app.audio
	_locale_code = String(Bootstrap.locale.current_locale)
	_build_shell()
	_build_cards()
	Bootstrap.locale.locale_changed.connect(retranslate)
	retranslate(_locale_code)
	call_deferred("_focus_initial")


func _build_shell() -> void:
	_sheet = NotebookSheet.new()
	_sheet.name = "OpenCaseArchive"
	_sheet.binding = NotebookSheet.Binding.CENTER
	_sheet.position = Vector2(40.0, 28.0)
	_sheet.size = Vector2(1200.0, 664.0)
	add_child(_sheet)

	_kicker = _label(Vector2(76.0, 76.0), Vector2(436.0, 26.0), HORIZONTAL_ALIGNMENT_LEFT)
	_heading = _label(Vector2(74.0, 114.0), Vector2(444.0, 108.0), HORIZONTAL_ALIGNMENT_LEFT)
	_heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_rule_label = _label(Vector2(76.0, 238.0), Vector2(436.0, 68.0), HORIZONTAL_ALIGNMENT_LEFT)
	_rule_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_rule_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP

	var magnifier := _icon(ThemeTokens.UI_MAGNIFIER, Rect2(78.0, 324.0, 72.0, 72.0))
	magnifier.rotation = -0.06
	_sheet.add_child(magnifier)
	_progress_label = _label(Vector2(164.0, 332.0), Vector2(338.0, 42.0), HORIZONTAL_ALIGNMENT_LEFT)
	_progress_note = _label(Vector2(78.0, 404.0), Vector2(430.0, 66.0), HORIZONTAL_ALIGNMENT_LEFT)
	_progress_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_progress_note.vertical_alignment = VERTICAL_ALIGNMENT_TOP

	var line := ColorRect.new()
	line.color = Color(ThemeTokens.GOLD_OLD, 0.42)
	line.position = Vector2(82.0, 496.0)
	line.size = Vector2(410.0, 1.0)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sheet.add_child(line)

	_back_button = Button.new()
	_back_button.name = "BackButton"
	_back_button.focus_mode = Control.FOCUS_ALL
	_back_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_back_button.position = Vector2(78.0, 514.0)
	_back_button.custom_minimum_size = Vector2(0.0, 64.0)
	_back_button.pressed.connect(func() -> void:
		_audio.play_sfx("ui")
		back_requested.emit()
	)
	_sheet.add_child(_back_button)
	_fixture_note = _label(Vector2(78.0, 588.0), Vector2(436.0, 34.0), HORIZONTAL_ALIGNMENT_LEFT)
	_fixture_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	_unlock_rule = _label(Vector2(668.0, 62.0), Vector2(468.0, 28.0), HORIZONTAL_ALIGNMENT_LEFT)
	_cards_box = VBoxContainer.new()
	_cards_box.position = Vector2(668.0, 98.0)
	_cards_box.size = Vector2(468.0, 550.0)
	_cards_box.add_theme_constant_override("separation", ThemeTokens.SPACE_1)
	_sheet.add_child(_cards_box)
	_feedback_timer = Timer.new()
	_feedback_timer.one_shot = true
	_feedback_timer.wait_time = 2.0
	_feedback_timer.timeout.connect(_clear_locked_feedback)
	add_child(_feedback_timer)


func _build_cards() -> void:
	for index in range(_catalog.count()):
		var entry := _catalog.entry_at(index)
		var level_id := String(entry["id"])
		var card := LevelSelectCard.new()
		card.name = "Card_%s" % level_id
		card.configure(entry, _save.is_unlocked(level_id), _save.is_completed(level_id), _save.best_steps(level_id))
		card.level_chosen.connect(_on_level_chosen)
		card.locked_requested.connect(_on_locked_requested)
		_cards_box.add_child(card)
		_cards.append(card)


func retranslate(locale_code: String) -> void:
	_locale_code = locale_code
	if _sheet == null:
		return
	var heading := UiTheme.font_heading(locale_code)
	var display := UiTheme.font_display(locale_code)
	var body := UiTheme.font_body(locale_code)
	var numeric := UiTheme.font_numeric()
	var completed := _save.completed_count()
	var total := _save.level_ids.size()
	_kicker.text = Loc.text("SELECT_KICKER")
	_kicker.add_theme_font_override("font", heading)
	_kicker.add_theme_font_size_override("font_size", 15)
	_kicker.add_theme_color_override("font_color", ThemeTokens.BRASS_DARK)
	_heading.text = Loc.text("SELECT_HEADING")
	_heading.add_theme_font_override("font", display if locale_code.begins_with("zh") else heading)
	_heading.add_theme_font_size_override("font_size", 38 if locale_code.begins_with("zh") else 34)
	_heading.add_theme_color_override("font_color", ThemeTokens.PAPER_INK)
	_rule_label.text = Loc.text("SELECT_UNLOCK_RULE")
	_rule_label.add_theme_font_override("font", body)
	_rule_label.add_theme_font_size_override("font_size", 18)
	_rule_label.add_theme_color_override("font_color", Color(ThemeTokens.PAPER_INK, 0.84))
	_progress_label.text = Loc.text("SELECT_PROGRESS_FORMAT", [completed, total])
	_progress_label.add_theme_font_override("font", numeric)
	_progress_label.add_theme_font_size_override("font_size", 25 if locale_code.begins_with("zh") else 22)
	_progress_label.add_theme_color_override("font_color", ThemeTokens.PAPER_INK)
	if completed == 0:
		_progress_note.text = Loc.text("SELECT_PROGRESS_NONE")
		_progress_note.visible = true
	else:
		_progress_note.text = Loc.text("MENU_TAGLINE")
		_progress_note.visible = true
	_progress_note.add_theme_font_override("font", body)
	_progress_note.add_theme_font_size_override("font_size", 17)
	_progress_note.add_theme_color_override("font_color", Color(ThemeTokens.PAPER_INK, 0.78))
	_back_button.text = Loc.text("SELECT_BACK")
	_back_button.add_theme_font_size_override("font_size", 19 if locale_code.begins_with("zh") else 17)
	_back_button.size = _back_button.get_combined_minimum_size()
	_fixture_note.text = Loc.text("SELECT_FIXTURE_NOTE")
	_fixture_note.add_theme_font_override("font", body)
	_fixture_note.add_theme_font_size_override("font_size", 12)
	_fixture_note.add_theme_color_override("font_color", ThemeTokens.BRASS_DARK)
	_unlock_rule.text = Loc.text("SELECT_LOCKED_FEEDBACK" if _locked_feedback_active else "SELECT_LOCKED_HINT")
	_unlock_rule.add_theme_font_override("font", body)
	_unlock_rule.add_theme_font_size_override("font_size", 14)
	_unlock_rule.add_theme_color_override("font_color", ThemeTokens.WAX_RED if _locked_feedback_active else ThemeTokens.BRASS_DARK)
	for card in _cards:
		card.retranslate(locale_code)


func _on_level_chosen(level_id: String) -> void:
	_audio.play_sfx("ui")
	level_chosen.emit(level_id)


func _on_locked_requested(_level_id: String) -> void:
	_audio.play_sfx("error")
	_locked_feedback_active = true
	_unlock_rule.text = Loc.text("SELECT_LOCKED_FEEDBACK")
	_unlock_rule.add_theme_color_override("font_color", ThemeTokens.WAX_RED)
	_feedback_timer.start()


func _clear_locked_feedback() -> void:
	_locked_feedback_active = false
	_unlock_rule.text = Loc.text("SELECT_LOCKED_HINT")
	_unlock_rule.add_theme_color_override("font_color", ThemeTokens.BRASS_DARK)


func is_locked_feedback_visible() -> bool:
	return _locked_feedback_active


func _focus_initial() -> void:
	var target: LevelSelectCard = null
	for card in _cards:
		if card._unlocked:
			target = card
			if not card._completed:
				break
	if target != null:
		target.grab_focus()
	else:
		_back_button.grab_focus()


func _label(label_position: Vector2, label_size: Vector2, alignment: HorizontalAlignment) -> Label:
	var label := Label.new()
	label.position = label_position
	label.size = label_size
	label.horizontal_alignment = alignment
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sheet.add_child(label)
	return label


func _icon(path: String, rect: Rect2) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = load(path) as Texture2D
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.position = rect.position
	icon.size = rect.size
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icon
