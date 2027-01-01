class_name VictoryOverlay
extends Control

signal next_requested
signal replay_requested
signal level_select_requested
signal main_menu_requested

const SHEET_POSITION := Vector2(230.0, 30.0)

var _dim: ColorRect
var _sheet: NotebookSheet
var _report_label: Label
var _title_label: Label
var _subtitle_label: Label
var _steps_value: Label
var _pushes_value: Label
var _best_value: Label
var _steps_caption: Label
var _pushes_caption: Label
var _best_caption: Label
var _record_label: Label
var _solved_note: Label
var _stamp_label: Label
var _next_button: Button
var _replay_button: Button
var _select_button: Button
var _menu_button: Button
var _show_tween: Tween
var _locale_code: String = "zh_CN"
var _level: LevelDefinition
var _level_number: int = 1
var _steps: int = 0
var _pushes: int = 0
var _best: int = 0
var _new_record: bool = false
var _has_next: bool = false


func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(ThemeTokens.DESIGN_WIDTH, ThemeTokens.DESIGN_HEIGHT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_locale_code = String(Bootstrap.locale.current_locale)
	_build()
	Bootstrap.locale.locale_changed.connect(retranslate)
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func show_result(level: LevelDefinition, number: int, steps: int, pushes: int, best_steps: int, new_record: bool, has_next: bool) -> void:
	_level = level
	_level_number = number
	_steps = steps
	_pushes = pushes
	_best = best_steps
	_new_record = new_record
	_has_next = has_next
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	retranslate(_locale_code)
	if _show_tween != null and _show_tween.is_valid():
		_show_tween.kill()
	modulate = Color(1, 1, 1, 0)
	_sheet.position = SHEET_POSITION + Vector2(0.0, 16.0)
	_show_tween = create_tween().set_parallel(true)
	_show_tween.tween_property(self, "modulate:a", 1.0, 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_show_tween.tween_property(_sheet, "position", SHEET_POSITION, 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_next_button.grab_focus()


func hide_result() -> void:
	if _show_tween != null and _show_tween.is_valid():
		_show_tween.kill()
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	modulate = Color.WHITE
	_sheet.position = SHEET_POSITION


func retranslate(locale_code: String) -> void:
	_locale_code = locale_code
	if _sheet == null:
		return
	var heading := UiTheme.font_heading(locale_code)
	var display := UiTheme.font_display(locale_code)
	var body := UiTheme.font_body(locale_code)
	var numeric := UiTheme.font_numeric()
	_report_label.text = Loc.text("WIN_REPORT_LABEL")
	_report_label.add_theme_font_override("font", heading)
	_report_label.add_theme_font_size_override("font_size", 15)
	_report_label.add_theme_color_override("font_color", ThemeTokens.BRASS_DARK)
	_title_label.text = Loc.text("WIN_FINAL_TITLE" if not _has_next and _level != null else "WIN_TITLE")
	_title_label.add_theme_font_override("font", display)
	_title_label.add_theme_font_size_override("font_size", 45 if locale_code.begins_with("zh") else 38)
	_title_label.add_theme_color_override("font_color", ThemeTokens.PAPER_INK)
	_subtitle_label.text = Loc.text("WIN_FINAL_SUMMARY" if not _has_next and _level != null else "WIN_SUBTITLE")
	_subtitle_label.add_theme_font_override("font", body)
	_subtitle_label.add_theme_font_size_override("font_size", 18)
	_subtitle_label.add_theme_color_override("font_color", Color(ThemeTokens.PAPER_INK, 0.82))
	for caption in [_steps_caption, _pushes_caption, _best_caption]:
		caption.add_theme_font_override("font", heading)
		caption.add_theme_font_size_override("font_size", 14)
		caption.add_theme_color_override("font_color", ThemeTokens.BRASS_DARK)
	for value_label in [_steps_value, _pushes_value, _best_value]:
		value_label.add_theme_font_override("font", numeric)
		value_label.add_theme_font_size_override("font_size", 36)
		value_label.add_theme_color_override("font_color", ThemeTokens.PAPER_INK)
	_steps_caption.text = Loc.text("WIN_MOVES")
	_pushes_caption.text = Loc.text("WIN_PUSHES")
	_best_caption.text = Loc.text("WIN_BEST")
	_steps_value.text = str(_steps)
	_pushes_value.text = str(_pushes)
	_best_value.text = str(_best)
	_record_label.text = Loc.text("WIN_NEW_RECORD" if _new_record else "WIN_RECORD_KEPT")
	_record_label.add_theme_font_override("font", heading)
	_record_label.add_theme_font_size_override("font_size", 19 if locale_code.begins_with("zh") else 17)
	_record_label.add_theme_color_override("font_color", ThemeTokens.WAX_RED if _new_record else ThemeTokens.BRASS_DARK)
	_solved_note.text = Loc.text("WIN_SOLVED_NOTE")
	_solved_note.add_theme_font_override("font", body)
	_solved_note.add_theme_font_size_override("font_size", 16)
	_solved_note.add_theme_color_override("font_color", ThemeTokens.BRASS_DARK)
	_stamp_label.text = Loc.text("WIN_STAMP")
	_stamp_label.add_theme_font_override("font", heading)
	_stamp_label.add_theme_font_size_override("font_size", 18 if locale_code.begins_with("zh") else 9)
	_stamp_label.add_theme_color_override("font_color", Color("#FFD8C7"))
	_stamp_label.add_theme_color_override("font_shadow_color", Color("#4D1218"))
	_stamp_label.add_theme_constant_override("shadow_offset_x", 1)
	_stamp_label.add_theme_constant_override("shadow_offset_y", 1)
	_next_button.text = Loc.text("WIN_NEXT" if _has_next else "WIN_LEVEL_SELECT")
	_replay_button.text = Loc.text("WIN_REPLAY")
	_select_button.text = Loc.text("WIN_LEVEL_SELECT")
	_menu_button.text = Loc.text("WIN_MAIN_MENU")
	_next_button.add_theme_font_size_override("font_size", 21 if locale_code.begins_with("zh") else 18)
	for button in [_replay_button, _select_button, _menu_button]:
		button.add_theme_font_size_override("font_size", 17 if locale_code.begins_with("zh") else 15)
	_select_button.visible = _has_next
	_next_button.size = _next_button.get_combined_minimum_size()
	call_deferred("_fit_buttons")


func _build() -> void:
	_dim = ColorRect.new()
	_dim.color = Color(ThemeTokens.NIGHT_DEEP, 0.62)
	_dim.position = Vector2.ZERO
	_dim.size = size
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_dim)

	_sheet = NotebookSheet.new()
	_sheet.name = "CaseClosedReportLeaf"
	_sheet.binding = NotebookSheet.Binding.LEFT
	_sheet.position = SHEET_POSITION
	_sheet.size = Vector2(820.0, 660.0)
	add_child(_sheet)

	var magnifier := _icon(ThemeTokens.UI_MAGNIFIER, Rect2(72.0, 48.0, 92.0, 92.0))
	magnifier.rotation = -0.08
	_sheet.add_child(magnifier)
	var wax := _icon(ThemeTokens.UI_WAX_SEAL, Rect2(690.0, 54.0, 94.0, 94.0))
	wax.rotation = 0.08
	_sheet.add_child(wax)
	_stamp_label = Label.new()
	_stamp_label.position = Vector2(692.0, 87.0)
	_stamp_label.size = Vector2(90.0, 28.0)
	_stamp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stamp_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_stamp_label.rotation = 0.08
	_stamp_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sheet.add_child(_stamp_label)

	_report_label = _label(Vector2(178.0, 70.0), Vector2(420.0, 28.0), HORIZONTAL_ALIGNMENT_CENTER)
	_title_label = _label(Vector2(112.0, 118.0), Vector2(596.0, 72.0), HORIZONTAL_ALIGNMENT_CENTER)
	_subtitle_label = _label(Vector2(126.0, 194.0), Vector2(568.0, 52.0), HORIZONTAL_ALIGNMENT_CENTER)
	_subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var divider := ColorRect.new()
	divider.color = Color(ThemeTokens.GOLD_OLD, 0.45)
	divider.position = Vector2(150.0, 258.0)
	divider.size = Vector2(520.0, 1.0)
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sheet.add_child(divider)

	_steps_value = _metric_column(204.0, ThemeTokens.UI_POCKET_WATCH)
	_pushes_value = _metric_column(410.0, ThemeTokens.UI_GEAR)
	_best_value = _metric_column(616.0, ThemeTokens.UI_MAGNIFIER)
	_steps_caption = _last_caption
	_pushes_caption = _last_caption
	_best_caption = _last_caption
	# Each call replaces _last_caption; fetch the captions stored by name instead.
	_steps_caption = _sheet.get_node("MetricCaption204") as Label
	_pushes_caption = _sheet.get_node("MetricCaption410") as Label
	_best_caption = _sheet.get_node("MetricCaption616") as Label
	for x in [307.0, 513.0]:
		var separator := ColorRect.new()
		separator.color = Color(ThemeTokens.GOLD_OLD, 0.30)
		separator.position = Vector2(x, 292.0)
		separator.size = Vector2(1.0, 112.0)
		separator.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_sheet.add_child(separator)

	_record_label = _label(Vector2(186.0, 414.0), Vector2(448.0, 30.0), HORIZONTAL_ALIGNMENT_CENTER)
	_solved_note = _label(Vector2(120.0, 448.0), Vector2(580.0, 40.0), HORIZONTAL_ALIGNMENT_CENTER)

	_next_button = _button("NextButton")
	_next_button.position = Vector2(250.0, 500.0)
	_next_button.pressed.connect(func() -> void:
		if _has_next:
			next_requested.emit()
		else:
			level_select_requested.emit()
	)
	_replay_button = _button("ReplayButton")
	_replay_button.pressed.connect(func() -> void: replay_requested.emit())
	_select_button = _button("SelectButton")
	_select_button.pressed.connect(func() -> void: level_select_requested.emit())
	_menu_button = _button("MenuButton")
	_menu_button.pressed.connect(func() -> void: main_menu_requested.emit())

	var secondary := HBoxContainer.new()
	secondary.name = "SecondaryActions"
	secondary.position = Vector2(48.0, 576.0)
	secondary.size = Vector2(724.0, 56.0)
	secondary.alignment = BoxContainer.ALIGNMENT_CENTER
	secondary.add_theme_constant_override("separation", ThemeTokens.SPACE_2)
	_sheet.add_child(secondary)
	for button in [_replay_button, _select_button, _menu_button]:
		_sheet.remove_child(button)
		button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		button.custom_minimum_size = Vector2(0.0, 56.0)
		secondary.add_child(button)


var _last_caption: Label


func _metric_column(center_x: float, icon_path: String) -> Label:
	var icon := _icon(icon_path, Rect2(center_x - 23.0, 284.0, 46.0, 46.0))
	_sheet.add_child(icon)
	var value := _label(Vector2(center_x - 86.0, 332.0), Vector2(172.0, 46.0), HORIZONTAL_ALIGNMENT_CENTER)
	var caption := _label(Vector2(center_x - 86.0, 378.0), Vector2(172.0, 28.0), HORIZONTAL_ALIGNMENT_CENTER)
	caption.name = "MetricCaption%d" % int(center_x)
	_last_caption = caption
	return value


func _fit_buttons() -> void:
	if not is_instance_valid(_next_button):
		return
	_next_button.size = _next_button.get_combined_minimum_size()
	_next_button.position.x = (820.0 - _next_button.size.x) * 0.5


func _button(node_name: String) -> Button:
	var button := Button.new()
	button.name = node_name
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_sheet.add_child(button)
	return button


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
