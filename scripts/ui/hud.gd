class_name GameHud
extends Control

signal language_toggle_requested

const HUD_WIDTH := 1224.0
const HUD_HEIGHT := 88.0

var _title_label: Label
var _subtitle_label: Label
var _case_label: Label
var _language_button: Button
var _steps_counter: HudCounter
var _pushes_counter: HudCounter
var _targets_counter: HudCounter
var _locale_code: String = "en"


func _ready() -> void:
	custom_minimum_size = Vector2(HUD_WIDTH, HUD_HEIGHT)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_PASS

	var emblem := TextureRect.new()
	emblem.texture = load(ThemeTokens.UI_GEAR) as Texture2D
	emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emblem.position = Vector2(8.0, 13.0)
	emblem.size = Vector2(60.0, 60.0)
	emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	emblem.pivot_offset = Vector2(30.0, 30.0)
	add_child(emblem)

	_title_label = _make_label(Vector2(76.0, 0.0), Vector2(396.0, 43.0), HORIZONTAL_ALIGNMENT_LEFT)
	add_child(_title_label)

	_subtitle_label = _make_label(Vector2(78.0, 41.0), Vector2(390.0, 20.0), HORIZONTAL_ALIGNMENT_LEFT)
	add_child(_subtitle_label)

	_case_label = _make_label(Vector2(79.0, 60.0), Vector2(210.0, 18.0), HORIZONTAL_ALIGNMENT_LEFT)
	add_child(_case_label)

	_steps_counter = HudCounter.new()
	add_child(_steps_counter)
	_steps_counter.position = Vector2(466.0, 5.0)
	_steps_counter.setup("steps", _locale_code, 164.0)

	_pushes_counter = HudCounter.new()
	add_child(_pushes_counter)
	_pushes_counter.position = Vector2(640.0, 5.0)
	_pushes_counter.setup("pushes", _locale_code, 164.0)

	_targets_counter = HudCounter.new()
	add_child(_targets_counter)
	_targets_counter.position = Vector2(814.0, 5.0)
	_targets_counter.setup("targets", _locale_code, 164.0)

	_language_button = Button.new()
	_language_button.position = Vector2(1102.0, 16.0)
	_language_button.size = Vector2(108.0, 54.0)
	_language_button.focus_mode = Control.FOCUS_ALL
	_language_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_language_button.pressed.connect(_on_language_pressed)
	add_child(_language_button)

	Bootstrap.locale.locale_changed.connect(retranslate)
	retranslate(Bootstrap.locale.current_locale)


func update_state(state: BoardState) -> void:
	_steps_counter.set_value(str(state.steps))
	_pushes_counter.set_value(str(state.pushes))
	_targets_counter.set_value("%d / %d" % [state.boxes_on_goals(), state.definition.goals.size()])


func retranslate(locale_code: String) -> void:
	_locale_code = locale_code
	if _title_label == null:
		return
	_title_label.text = Bootstrap.locale.text("GAME_TITLE")
	_title_label.add_theme_font_override("font", UiTheme.heading_font_for(locale_code))
	_title_label.add_theme_font_size_override("font_size", 36 if locale_code.begins_with("zh") else 31)
	_title_label.add_theme_color_override("font_color", ThemeTokens.GOLD_LIGHT)
	_title_label.add_theme_color_override("font_shadow_color", Color(ThemeTokens.NIGHT_DEEP, 0.95))
	_title_label.add_theme_constant_override("shadow_offset_x", 2)
	_title_label.add_theme_constant_override("shadow_offset_y", 3)
	_title_label.add_theme_color_override("font_outline_color", Color(ThemeTokens.NIGHT_DEEP, 0.75))
	_title_label.add_theme_constant_override("outline_size", 3)

	_subtitle_label.text = Bootstrap.locale.text("GAME_SUBTITLE")
	_subtitle_label.add_theme_font_override("font", UiTheme.cjk_font())
	_subtitle_label.add_theme_font_size_override("font_size", 13)
	_subtitle_label.add_theme_color_override("font_color", ThemeTokens.PAPER_AGED)
	_case_label.text = "%s  ·  %s" % [Bootstrap.locale.text("CASE_FILE_LABEL"), Bootstrap.locale.text("CASE_NUMBER")]
	_case_label.add_theme_font_override("font", UiTheme.cjk_font())
	_case_label.add_theme_font_size_override("font_size", 12)
	_case_label.add_theme_color_override("font_color", ThemeTokens.GOLD)

	_language_button.text = Bootstrap.locale.text("LANG_TOGGLE")
	_language_button.add_theme_font_override("font", UiTheme.cjk_font() if locale_code.begins_with("zh") else UiTheme.heading_font())
	_language_button.add_theme_font_size_override("font_size", 19)
	_steps_counter.retranslate(locale_code)
	_pushes_counter.retranslate(locale_code)
	_targets_counter.retranslate(locale_code)
	queue_redraw()


func _make_label(label_position: Vector2, label_size: Vector2, alignment: HorizontalAlignment) -> Label:
	var label := Label.new()
	label.position = label_position
	label.size = label_size
	label.horizontal_alignment = alignment
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _on_language_pressed() -> void:
	language_toggle_requested.emit()
	Bootstrap.locale.toggle_locale()


func _draw() -> void:
	var plate := StyleBoxFlat.new()
	plate.bg_color = Color(ThemeTokens.NIGHT_DEEP, 0.66)
	plate.border_color = Color(ThemeTokens.GOLD_OLD, 0.72)
	plate.set_border_width_all(1)
	plate.set_corner_radius_all(18)
	draw_style_box(plate, Rect2(0.0, 0.0, size.x, size.y - 2.0))
	draw_line(Vector2(20.0, 84.0), Vector2(size.x - 20.0, 84.0), Color(ThemeTokens.GOLD, 0.58), 1.5)
	draw_line(Vector2(20.0, 80.0), Vector2(size.x - 20.0, 80.0), Color(ThemeTokens.NIGHT_DEEP, 0.9), 2.0)
	draw_circle(Vector2(18.0, 44.0), 3.0, ThemeTokens.GOLD)
	draw_circle(Vector2(size.x - 18.0, 44.0), 3.0, ThemeTokens.GOLD)
