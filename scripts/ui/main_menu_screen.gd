class_name MainMenuScreen
extends Control

signal continue_requested
signal select_requested
signal settings_requested
signal quit_requested

var _sheet: NotebookSheet
var _kicker: Label
var _title: Label
var _brand_label: Label
var _subtitle: Label
var _tagline: Label
var _volume_label: Label
var _progress_label: Label
var _disabled_hint: Label
var _notice_label: Label
var _continue_button: Button
var _select_button: Button
var _settings_button: Button
var _editor_button: Button
var _exit_button: Button
var _menu_box: VBoxContainer
var _save: SaveService
var _locale_code: String = "zh_CN"
var _notice: StringName = &""


func _ready() -> void:
	size = Vector2(ThemeTokens.DESIGN_WIDTH, ThemeTokens.DESIGN_HEIGHT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var app := get_node("/root/AppContext")
	_save = app.saves
	_notice = _save.startup_notice
	_locale_code = String(Bootstrap.locale.current_locale)
	_build()
	Bootstrap.locale.locale_changed.connect(retranslate)
	retranslate(_locale_code)
	call_deferred("_focus_primary")


func _build() -> void:
	_sheet = NotebookSheet.new()
	_sheet.name = "OpenInvestigationNotebook"
	_sheet.binding = NotebookSheet.Binding.CENTER
	_sheet.position = Vector2(70.0, 52.0)
	_sheet.size = Vector2(1140.0, 620.0)
	add_child(_sheet)

	_kicker = _sheet_label(Vector2(78.0, 78.0), Vector2(432.0, 26.0), HORIZONTAL_ALIGNMENT_LEFT)
	_title = _sheet_label(Vector2(76.0, 108.0), Vector2(438.0, 126.0), HORIZONTAL_ALIGNMENT_LEFT)
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_brand_label = _sheet_label(Vector2(80.0, 230.0), Vector2(430.0, 30.0), HORIZONTAL_ALIGNMENT_LEFT)
	_subtitle = _sheet_label(Vector2(78.0, 266.0), Vector2(430.0, 36.0), HORIZONTAL_ALIGNMENT_LEFT)
	_tagline = _sheet_label(Vector2(78.0, 320.0), Vector2(430.0, 82.0), HORIZONTAL_ALIGNMENT_LEFT)
	_tagline.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tagline.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_volume_label = _sheet_label(Vector2(190.0, 436.0), Vector2(294.0, 26.0), HORIZONTAL_ALIGNMENT_LEFT)
	_progress_label = _sheet_label(Vector2(190.0, 468.0), Vector2(294.0, 44.0), HORIZONTAL_ALIGNMENT_LEFT)

	var magnifier := _icon(ThemeTokens.UI_MAGNIFIER, Rect2(84.0, 422.0, 94.0, 94.0))
	magnifier.rotation = -0.07
	_sheet.add_child(magnifier)
	var wax := _icon(ThemeTokens.UI_WAX_SEAL, Rect2(438.0, 486.0, 92.0, 92.0))
	wax.rotation = 0.08
	_sheet.add_child(wax)
	for line_y in [424.0]:
		var line := ColorRect.new()
		line.color = Color(ThemeTokens.GOLD_OLD, 0.42)
		line.position = Vector2(88.0, line_y)
		line.size = Vector2(392.0, 1.0)
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_sheet.add_child(line)

	_menu_box = VBoxContainer.new()
	_menu_box.position = Vector2(626.0, 104.0)
	_menu_box.size = Vector2(458.0, 404.0)
	_menu_box.add_theme_constant_override("separation", ThemeTokens.SPACE_2 + 2)
	_sheet.add_child(_menu_box)

	_continue_button = _make_menu_button()
	_continue_button.name = "ContinueButton"
	_continue_button.pressed.connect(func() -> void: continue_requested.emit())
	_select_button = _make_menu_button()
	_select_button.name = "SelectButton"
	_select_button.pressed.connect(func() -> void: select_requested.emit())
	_settings_button = _make_menu_button()
	_settings_button.name = "SettingsButton"
	_settings_button.pressed.connect(func() -> void: settings_requested.emit())
	_editor_button = _make_menu_button()
	_editor_button.name = "EditorButton"
	_editor_button.disabled = true
	_exit_button = _make_menu_button()
	_exit_button.name = "ExitButton"
	_exit_button.pressed.connect(func() -> void: quit_requested.emit())

	_disabled_hint = _sheet_label(Vector2(626.0, 474.0), Vector2(458.0, 24.0), HORIZONTAL_ALIGNMENT_LEFT)
	_notice_label = _sheet_label(Vector2(626.0, 520.0), Vector2(440.0, 62.0), HORIZONTAL_ALIGNMENT_LEFT)
	_notice_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_notice_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP


func retranslate(locale_code: String) -> void:
	_locale_code = locale_code
	if _sheet == null:
		return
	var heading := UiTheme.font_heading(locale_code)
	var display := UiTheme.font_display(locale_code)
	var body := UiTheme.font_body(locale_code)
	var numeric := UiTheme.font_numeric()
	_kicker.text = Loc.text("MENU_NOTEBOOK_VOLUME")
	_kicker.add_theme_font_override("font", heading)
	_kicker.add_theme_font_size_override("font_size", 15)
	_kicker.add_theme_color_override("font_color", ThemeTokens.BRASS_DARK)
	_title.text = Loc.text("GAME_TITLE")
	_title.add_theme_font_override("font", display)
	_title.add_theme_font_size_override("font_size", 64 if locale_code.begins_with("zh") else 44)
	_title.add_theme_color_override("font_color", ThemeTokens.PAPER_INK)
	_brand_label.text = UiTheme.BRAND_WORDMARK
	_brand_label.visible = locale_code.begins_with("zh")
	_brand_label.add_theme_font_override("font", UiTheme.font_brand())
	_brand_label.add_theme_font_size_override("font_size", 22)
	_brand_label.add_theme_color_override("font_color", Color(ThemeTokens.BRASS_DARK, 0.92))
	_subtitle.text = Loc.text("GAME_SUBTITLE")
	_subtitle.add_theme_font_override("font", heading)
	_subtitle.add_theme_font_size_override("font_size", 20 if locale_code.begins_with("zh") else 17)
	_subtitle.add_theme_color_override("font_color", ThemeTokens.BRASS_DARK)
	_tagline.text = Loc.text("MENU_TAGLINE")
	_tagline.add_theme_font_override("font", body)
	_tagline.add_theme_font_size_override("font_size", 19)
	_tagline.add_theme_color_override("font_color", Color(ThemeTokens.PAPER_INK, 0.84))
	_volume_label.text = Loc.text("MENU_NOTEBOOK_VOLUME")
	_volume_label.add_theme_font_override("font", heading)
	_volume_label.add_theme_font_size_override("font_size", 13)
	_volume_label.add_theme_color_override("font_color", ThemeTokens.BRASS_DARK)
	_progress_label.text = Loc.text("MENU_PROGRESS_FORMAT", [_save.completed_count(), _save.level_ids.size()])
	_progress_label.add_theme_font_override("font", numeric)
	_progress_label.add_theme_font_size_override("font_size", 22 if locale_code.begins_with("zh") else 19)
	_progress_label.add_theme_color_override("font_color", ThemeTokens.PAPER_INK)

	var no_progress := _save.completed_count() == 0
	var all_complete := _save.next_playable_level().is_empty()
	_continue_button.text = Loc.text("MENU_CONTINUE_START" if no_progress else ("MENU_REVISIT" if all_complete else "MENU_CONTINUE"))
	_select_button.text = Loc.text("MENU_SELECT")
	_settings_button.text = Loc.text("MENU_SETTINGS_ACTIVE")
	_editor_button.text = Loc.text("MENU_EDITOR_DISABLED")
	_exit_button.text = Loc.text("MENU_EXIT")
	_editor_button.tooltip_text = Loc.text("MENU_EDITOR_HINT")
	_disabled_hint.text = Loc.text("MENU_EDITOR_HINT")
	_disabled_hint.add_theme_font_override("font", body)
	_disabled_hint.add_theme_font_size_override("font_size", 13)
	_disabled_hint.add_theme_color_override("font_color", ThemeTokens.BRASS_DARK)
	_notice_label.text = _notice_text(_notice)
	_notice_label.visible = not _notice_label.text.is_empty()
	_notice_label.add_theme_font_override("font", body)
	_notice_label.add_theme_font_size_override("font_size", 14)
	_notice_label.add_theme_color_override("font_color", ThemeTokens.WAX_RED if _notice == &"future_version" else ThemeTokens.BRASS_DARK)


func _notice_text(notice: StringName) -> String:
	match notice:
		&"future_version":
			return Loc.text("NOTICE_FUTURE_VERSION")
		&"backup_recovered":
			return Loc.text("NOTICE_BACKUP_RECOVERED")
		&"corrupt_default":
			return Loc.text("NOTICE_CORRUPT_DEFAULT")
		&"locale_migrated":
			return Loc.text("NOTICE_LOCALE_MIGRATED")
		&"storage_unavailable":
			return Loc.text("NOTICE_STORAGE_UNAVAILABLE")
		_:
			return ""


func _make_menu_button() -> Button:
	var button := Button.new()
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	button.custom_minimum_size = Vector2(0.0, 64.0)
	_menu_box.add_child(button)
	return button


func _sheet_label(label_position: Vector2, label_size: Vector2, alignment: HorizontalAlignment) -> Label:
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


func _focus_primary() -> void:
	if is_instance_valid(_continue_button):
		_continue_button.grab_focus()
