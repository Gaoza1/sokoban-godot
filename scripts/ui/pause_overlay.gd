class_name PauseOverlay
extends Control

signal resume_requested
signal restart_requested
signal settings_requested
signal main_menu_requested

var _dim: ColorRect
var _sheet: NotebookSheet
var _kicker: Label
var _case_label: Label
var _heading: Label
var _subtitle: Label
var _resume_button: Button
var _restart_button: Button
var _settings_button: Button
var _menu_button: Button
var _level: LevelDefinition
var _level_number: int = 1
var _locale_code: String = "zh_CN"
var _fade_tween: Tween


func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(ThemeTokens.DESIGN_WIDTH, ThemeTokens.DESIGN_HEIGHT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_locale_code = String(Bootstrap.locale.current_locale)
	_build()
	Bootstrap.locale.locale_changed.connect(retranslate)
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func open(level: LevelDefinition, number: int) -> void:
	_level = level
	_level_number = number
	retranslate(_locale_code)
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	modulate = Color(1, 1, 1, 0)
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = create_tween()
	_fade_tween.tween_property(self, "modulate:a", 1.0, 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_resume_button.grab_focus()


func close() -> void:
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	modulate = Color.WHITE


func retranslate(locale_code: String) -> void:
	_locale_code = locale_code
	if _sheet == null:
		return
	var heading := UiTheme.font_heading(locale_code)
	var display := UiTheme.font_display(locale_code)
	var body := UiTheme.font_body(locale_code)
	_kicker.text = Loc.text("PAUSE_KICKER")
	_kicker.add_theme_font_override("font", display if locale_code.begins_with("zh") else heading)
	_kicker.add_theme_font_size_override("font_size", 36 if locale_code.begins_with("zh") else 32)
	_kicker.add_theme_color_override("font_color", ThemeTokens.PAPER_INK)
	if _level != null:
		_case_label.text = Loc.text("PAUSE_CASE_FORMAT", [_level_number, _level.localized_title(locale_code)])
	_case_label.add_theme_font_override("font", body)
	_case_label.add_theme_font_size_override("font_size", 20)
	_case_label.add_theme_color_override("font_color", ThemeTokens.BRASS_DARK)
	_heading.text = Loc.text("PAUSE_HEADING")
	_heading.add_theme_font_override("font", heading)
	_heading.add_theme_font_size_override("font_size", 28 if locale_code.begins_with("zh") else 25)
	_heading.add_theme_color_override("font_color", ThemeTokens.PAPER_INK)
	_subtitle.text = Loc.text("PAUSE_SUBTITLE")
	_subtitle.add_theme_font_override("font", body)
	_subtitle.add_theme_font_size_override("font_size", 18)
	_subtitle.add_theme_color_override("font_color", Color(ThemeTokens.PAPER_INK, 0.80))
	_resume_button.text = Loc.text("PAUSE_RESUME")
	_restart_button.text = Loc.text("PAUSE_RESTART")
	_settings_button.text = Loc.text("PAUSE_SETTINGS")
	_menu_button.text = Loc.text("PAUSE_MAIN_MENU")
	for button in [_resume_button, _restart_button, _settings_button, _menu_button]:
		button.add_theme_font_size_override("font_size", 19 if locale_code.begins_with("zh") else 17)


func _build() -> void:
	_dim = ColorRect.new()
	_dim.color = Color(ThemeTokens.NIGHT_DEEP, 0.58)
	_dim.position = Vector2.ZERO
	_dim.size = size
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_dim)

	_sheet = NotebookSheet.new()
	_sheet.name = "PausedNotebookLeaf"
	_sheet.binding = NotebookSheet.Binding.LEFT
	_sheet.position = Vector2(315.0, 42.0)
	_sheet.size = Vector2(650.0, 640.0)
	add_child(_sheet)

	var magnifier := _icon(ThemeTokens.UI_MAGNIFIER, Rect2(104.0, 48.0, 78.0, 78.0))
	magnifier.rotation = -0.08
	_sheet.add_child(magnifier)
	_kicker = _label(Vector2(194.0, 60.0), Vector2(386.0, 56.0), HORIZONTAL_ALIGNMENT_LEFT)
	_case_label = _label(Vector2(104.0, 136.0), Vector2(480.0, 60.0), HORIZONTAL_ALIGNMENT_LEFT)
	_case_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_heading = _label(Vector2(104.0, 210.0), Vector2(480.0, 44.0), HORIZONTAL_ALIGNMENT_LEFT)
	_subtitle = _label(Vector2(104.0, 258.0), Vector2(480.0, 52.0), HORIZONTAL_ALIGNMENT_LEFT)
	_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	var rule := ColorRect.new()
	rule.color = Color(ThemeTokens.GOLD_OLD, 0.42)
	rule.position = Vector2(106.0, 306.0)
	rule.size = Vector2(466.0, 1.0)
	rule.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sheet.add_child(rule)

	var buttons := VBoxContainer.new()
	buttons.position = Vector2(104.0, 324.0)
	buttons.size = Vector2(500.0, 280.0)
	buttons.add_theme_constant_override("separation", ThemeTokens.SPACE_2)
	_sheet.add_child(buttons)
	_resume_button = _make_button(buttons)
	_resume_button.pressed.connect(func() -> void: resume_requested.emit())
	_restart_button = _make_button(buttons)
	_restart_button.pressed.connect(func() -> void: restart_requested.emit())
	_settings_button = _make_button(buttons)
	_settings_button.pressed.connect(func() -> void: settings_requested.emit())
	_menu_button = _make_button(buttons)
	_menu_button.pressed.connect(func() -> void: main_menu_requested.emit())


func _make_button(parent: VBoxContainer) -> Button:
	var button := Button.new()
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	button.custom_minimum_size = Vector2(0.0, 62.0)
	parent.add_child(button)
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
