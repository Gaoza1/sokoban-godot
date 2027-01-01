class_name CaseNotesPanel
extends Control

signal undo_requested
signal restart_requested
signal ui_feedback_requested
signal language_toggle_requested

const ROOT_SIZE := Vector2(508.0, 480.0)
const PAPER_SIZE := Vector2(508.0, 376.0)

var _locale_code: String = "en"
var _section_label: Label
var _status_label: Label
var _level_title_label: Label
var _hint_heading_label: Label
var _hint_labels: Array[Label] = []
var _undo_button: Button
var _restart_button: Button
var _language_button: Button


func _ready() -> void:
	size = ROOT_SIZE
	custom_minimum_size = ROOT_SIZE
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()


func setup(level: LevelDefinition, locale_code: String) -> void:
	retranslate(locale_code)
	_level_title_label.text = level.localized_title(locale_code)


func retranslate(locale_code: String) -> void:
	_locale_code = locale_code
	if _section_label == null:
		return
	var loc := get_node("/root/Loc")
	var heading_font := UiTheme.font_heading(locale_code)
	var body_font := UiTheme.font_body(locale_code)

	_section_label.text = loc.text("CASE_NOTES_TITLE")
	_section_label.add_theme_font_override("font", heading_font)
	_section_label.add_theme_font_size_override("font_size", 28 if locale_code.begins_with("zh") else 25)
	_section_label.add_theme_color_override("font_color", ThemeTokens.PAPER_INK)

	_status_label.text = loc.text("CASE_STATUS")
	_status_label.add_theme_font_override("font", body_font)
	_status_label.add_theme_font_size_override("font_size", 13)
	_status_label.add_theme_color_override("font_color", ThemeTokens.WAX_RED)

	_level_title_label.add_theme_font_override("font", heading_font)
	_level_title_label.add_theme_font_size_override("font_size", 29 if locale_code.begins_with("zh") else 25)
	_level_title_label.add_theme_color_override("font_color", ThemeTokens.PAPER_INK)

	_hint_heading_label.text = loc.text("HINT_HEADING")
	_hint_heading_label.add_theme_font_override("font", heading_font)
	_hint_heading_label.add_theme_font_size_override("font_size", 23 if locale_code.begins_with("zh") else 21)
	_hint_heading_label.add_theme_color_override("font_color", ThemeTokens.BRASS_DARK)

	for index in range(_hint_labels.size()):
		var hint_keys := ["M1_HINT_MOVE", "M1_HINT_PUSH", "M1_HINT_UNDO"]
		var hint := _hint_labels[index]
		hint.text = loc.text(hint_keys[index])
		hint.add_theme_font_override("font", body_font)
		hint.add_theme_font_size_override("font_size", 16)
		hint.add_theme_color_override("font_color", ThemeTokens.PAPER_INK)

	_undo_button.text = loc.text("BUTTON_UNDO")
	_restart_button.text = loc.text("BUTTON_RESTART")
	for button in [_undo_button, _restart_button]:
		button.add_theme_font_size_override("font_size", 19 if locale_code.begins_with("zh") else 17)
	_language_button.text = loc.text("LANG_TOGGLE")
	_language_button.add_theme_font_override("font", UiTheme.font_button("zh_CN"))
	_language_button.add_theme_font_size_override("font_size", 18)
	_undo_button.size = _undo_button.get_combined_minimum_size()
	_restart_button.size = _restart_button.get_combined_minimum_size()
	_language_button.size = _language_button.get_combined_minimum_size()
	# Auto-width labels plus the enlarged 40px rivet clearance remain inside the 508px folio dock.
	_undo_button.position = Vector2(16.0, 402.0)
	_restart_button.position = Vector2(_undo_button.position.x + _undo_button.size.x + ThemeTokens.SPACE_1, 402.0)
	_language_button.position = Vector2(_restart_button.position.x + _restart_button.size.x + ThemeTokens.SPACE_1, 402.0)


func refresh_level_title(level: LevelDefinition, locale_code: String) -> void:
	_locale_code = locale_code
	if _level_title_label != null and level != null:
		_level_title_label.text = level.localized_title(locale_code)


func _build() -> void:
	var paper := NinePatchRect.new()
	paper.texture = load(ThemeTokens.UI_PARCHMENT_PANEL) as Texture2D
	paper.patch_margin_left = 54
	paper.patch_margin_right = 54
	paper.patch_margin_top = 54
	paper.patch_margin_bottom = 54
	paper.position = Vector2.ZERO
	paper.size = PAPER_SIZE
	paper.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(paper)

	var grain := ColorRect.new()
	grain.color = Color.WHITE
	grain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grain.material = UiTheme.make_overlay_material(ThemeTokens.SHADER_PARCHMENT)
	paper.add_child(grain)
	grain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_section_label = _label(paper, Vector2(50.0, 28.0), Vector2(300.0, 40.0))
	_status_label = _label(paper, Vector2(286.0, 36.0), Vector2(174.0, 28.0))
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	_add_divider(paper, 78.0)
	var filigree := TextureRect.new()
	filigree.texture = load(ThemeTokens.UI_GEAR) as Texture2D
	filigree.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	filigree.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	filigree.position = Vector2(233.0, 63.0)
	filigree.size = Vector2(34.0, 34.0)
	filigree.modulate = Color(1.0, 1.0, 1.0, 0.74)
	filigree.mouse_filter = Control.MOUSE_FILTER_IGNORE
	filigree.pivot_offset = Vector2(17.0, 17.0)
	paper.add_child(filigree)

	_level_title_label = _label(paper, Vector2(52.0, 85.0), Vector2(404.0, 69.0))
	_level_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_level_title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

	var magnifier := TextureRect.new()
	magnifier.texture = load(ThemeTokens.UI_MAGNIFIER) as Texture2D
	magnifier.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	magnifier.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	magnifier.position = Vector2(49.0, 159.0)
	magnifier.size = Vector2(52.0, 52.0)
	magnifier.mouse_filter = Control.MOUSE_FILTER_IGNORE
	paper.add_child(magnifier)
	_hint_heading_label = _label(paper, Vector2(108.0, 163.0), Vector2(320.0, 40.0))

	var hint_positions := [Vector2(82.0, 214.0), Vector2(82.0, 248.0), Vector2(82.0, 296.0)]
	for index in range(hint_positions.size()):
		var position_item: Vector2 = hint_positions[index]
		var bullet := ColorRect.new()
		bullet.color = ThemeTokens.BRASS_DARK
		bullet.position = position_item + Vector2(-20.0, 12.0)
		bullet.size = Vector2(8.0, 8.0)
		bullet.rotation = PI * 0.25
		bullet.mouse_filter = Control.MOUSE_FILTER_IGNORE
		paper.add_child(bullet)
		var hint := _label(paper, position_item, Vector2(370.0, 46.0 if index > 0 else 30.0))
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hint.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		_hint_labels.append(hint)

	_add_divider(paper, 348.0)

	_undo_button = Button.new()
	_undo_button.focus_mode = Control.FOCUS_ALL
	_undo_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_undo_button.pressed.connect(func() -> void:
		ui_feedback_requested.emit()
		undo_requested.emit()
	)
	add_child(_undo_button)

	_restart_button = Button.new()
	_restart_button.focus_mode = Control.FOCUS_ALL
	_restart_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_restart_button.pressed.connect(func() -> void:
		ui_feedback_requested.emit()
		restart_requested.emit()
	)
	add_child(_restart_button)

	_language_button = Button.new()
	_language_button.focus_mode = Control.FOCUS_ALL
	_language_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_language_button.pressed.connect(func() -> void:
		ui_feedback_requested.emit()
		language_toggle_requested.emit()
		Bootstrap.locale.toggle_locale()
	)
	add_child(_language_button)


func _label(parent: Control, label_position: Vector2, label_size: Vector2) -> Label:
	var label := Label.new()
	label.position = label_position
	label.size = label_size
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label


func _add_divider(parent: Control, y: float) -> void:
	var line := ColorRect.new()
	line.color = Color(ThemeTokens.GOLD_OLD, 0.62)
	line.position = Vector2(54.0, y)
	line.size = Vector2(400.0, 2.0)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(line)


func _draw() -> void:
	# A dark velvet control dock sits below the shorter folio page, keeping parchment to the approved area budget.
	var dock := StyleBoxFlat.new()
	dock.bg_color = Color(ThemeTokens.NIGHT_DEEP, 0.78)
	dock.border_color = Color(ThemeTokens.BRASS_DARK, 0.88)
	dock.set_border_width_all(2)
	dock.set_corner_radius_all(16)
	dock.shadow_color = Color(0.02, 0.01, 0.03, 0.55)
	dock.shadow_size = 5
	dock.shadow_offset = Vector2(0.0, 3.0)
	draw_style_box(dock, Rect2(6.0, 390.0, size.x - 12.0, 80.0))
	draw_line(Vector2(22.0, 394.0), Vector2(size.x - 22.0, 394.0), Color(ThemeTokens.GOLD, 0.50), 1.2)
	draw_circle(Vector2(16.0, 430.0), 2.5, ThemeTokens.GOLD)
	draw_circle(Vector2(size.x - 16.0, 430.0), 2.5, ThemeTokens.GOLD)
