class_name LevelSelectCard
extends Button

signal level_chosen(level_id: String)
signal locked_requested(level_id: String)

var _entry: Dictionary = {}
var _unlocked: bool = false
var _completed: bool = false
var _best: int = 0
var _locale_code: String = "zh_CN"
var _kicker_label: Label
var _title_label: Label
var _status_label: Label
var _badge: CardBadge


class CardBadge:
	extends Control
	var state: int = 0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		queue_redraw()

	func _draw() -> void:
		var center := Vector2(28.0, 28.0)
		match state:
			1:
				draw_circle(center, 26.0, ThemeTokens.WAX_RED)
				draw_arc(center, 24.0, 0.0, TAU, 36, ThemeTokens.WAX_RED_LIGHT, 2.2, true)
				draw_polyline(PackedVector2Array([Vector2(17,29), Vector2(25,37), Vector2(40,20)]), ThemeTokens.PAPER, 4.0, true)
			2:
				draw_circle(center, 26.0, Color(ThemeTokens.STEEL, 0.16))
				draw_arc(center, 25.0, 0.0, TAU, 36, ThemeTokens.STEEL, 2.2, true)
				var lock_color := ThemeTokens.STEEL_DARK
				draw_arc(Vector2(28, 24), 8.0, PI, TAU, 18, lock_color, 3.0, true)
				draw_line(Vector2(20, 24), Vector2(20, 29), lock_color, 3.0, true)
				draw_line(Vector2(36, 24), Vector2(36, 29), lock_color, 3.0, true)
				draw_rect(Rect2(17, 28, 22, 17), lock_color)
				draw_circle(Vector2(28, 36), 2.6, ThemeTokens.PAPER_AGED)
				draw_line(Vector2(28, 37), Vector2(28, 41), ThemeTokens.PAPER_AGED, 2.0, true)
			_:
				draw_circle(center, 26.0, Color(ThemeTokens.BRASS_DARK, 0.13))
				draw_arc(center, 25.0, 0.0, TAU, 36, ThemeTokens.BRASS_DARK, 2.2, true)
				draw_arc(Vector2(25, 25), 10.5, 0.0, TAU, 24, ThemeTokens.PAPER_INK, 3.2, true)
				draw_line(Vector2(33, 33), Vector2(42, 42), ThemeTokens.PAPER_INK, 4.0, true)


func configure(entry: Dictionary, unlocked: bool, completed: bool, best: int) -> void:
	_entry = entry.duplicate()
	_unlocked = unlocked
	_completed = completed
	_best = best


func _ready() -> void:
	focus_mode = Control.FOCUS_ALL
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	text = ""
	custom_minimum_size = Vector2(0.0, 154.0)
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_kicker_label = _make_label()
	_title_label = _make_label()
	_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_label = _make_label()
	_badge = CardBadge.new()
	_badge.position = Vector2(26.0, 46.0)
	_badge.size = Vector2(56.0, 56.0)
	add_child(_badge)
	resized.connect(_layout_children)
	pressed.connect(_on_pressed)
	_layout_children()
	_apply_styles()
	retranslate(String(Bootstrap.locale.current_locale))


func retranslate(locale_code: String) -> void:
	_locale_code = locale_code
	if _kicker_label == null or _entry.is_empty():
		return
	var heading := UiTheme.font_heading(locale_code)
	var body := UiTheme.font_body(locale_code)
	var level: LevelDefinition = _entry["definition"]
	var number := int(_entry["number"])
	_kicker_label.text = Loc.text("CARD_CASE_NUMBER", [number])
	_kicker_label.add_theme_font_override("font", heading)
	_kicker_label.add_theme_font_size_override("font_size", 14)
	_kicker_label.add_theme_color_override("font_color", Color(ThemeTokens.BRASS_DARK, 0.70 if not _unlocked else 1.0))
	_title_label.text = level.localized_title(locale_code)
	_title_label.add_theme_font_override("font", heading)
	_title_label.add_theme_font_size_override("font_size", 24 if locale_code.begins_with("zh") else 22)
	_title_label.add_theme_color_override("font_color", Color(ThemeTokens.PAPER_INK, 0.52 if not _unlocked else 1.0))
	var status_key := "CARD_STATUS_LOCKED"
	if _completed:
		status_key = "CARD_STATUS_SEALED"
	elif _unlocked:
		status_key = "CARD_STATUS_OPEN"
	var detail_key := "CARD_NO_BEST"
	var detail_values: Array = []
	if _completed and _best > 0:
		detail_key = "CARD_BEST"
		detail_values = [_best]
	_status_label.text = "%s  ·  %s" % [Loc.text(status_key), Loc.text(detail_key, detail_values)]
	_status_label.add_theme_font_override("font", body)
	_status_label.add_theme_font_size_override("font_size", 15)
	_status_label.add_theme_color_override("font_color", Color(ThemeTokens.PAPER_INK, 0.58 if not _unlocked else 0.86))
	_badge.state = 1 if _completed else (0 if _unlocked else 2)
	_badge.queue_redraw()
	tooltip_text = Loc.text("SELECT_LOCKED_HINT") if not _unlocked else ""
	_layout_children()


func _layout_children() -> void:
	if _kicker_label == null:
		return
	var width := maxf(140.0, size.x - 126.0)
	_kicker_label.position = Vector2(100.0, 24.0)
	_kicker_label.size = Vector2(width, 20.0)
	_title_label.position = Vector2(100.0, 48.0)
	_title_label.size = Vector2(width, 54.0)
	# IM Fell English SC has generous ascenders/descenders. Measure wrapped text
	# and grow the index card instead of shrinking the type or overlapping status.
	var measured_title_height := maxf(54.0, _title_label.get_minimum_size().y)
	_title_label.size = Vector2(width, measured_title_height)
	var status_y := 48.0 + measured_title_height + 6.0
	_status_label.position = Vector2(100.0, status_y)
	_status_label.size = Vector2(width, 22.0)
	var required_height := ceilf(status_y + 22.0 + 24.0)
	if absf(custom_minimum_size.y - required_height) > 0.1:
		custom_minimum_size.y = required_height
	_badge.position.y = (required_height - 56.0) * 0.5


func _apply_styles() -> void:
	var normal := _card_box(Color(ThemeTokens.PAPER_AGED, 0.64), Color(ThemeTokens.BRASS_DARK, 0.68), 1)
	var hover := _card_box(Color(ThemeTokens.PAPER, 0.72), ThemeTokens.GOLD_OLD, 1)
	var pressed := _card_box(Color(ThemeTokens.PAPER_EDGE, 0.62), ThemeTokens.BRASS_DARK, 2)
	var focus := StyleBoxFlat.new()
	focus.bg_color = Color(0, 0, 0, 0)
	focus.border_color = ThemeTokens.GOLD_OLD
	focus.set_border_width_all(2)
	focus.set_corner_radius_all(13)
	for pair in [["normal", normal], ["hover", hover], ["pressed", pressed], ["disabled", normal], ["focus", focus]]:
		add_theme_stylebox_override(pair[0], pair[1])


func _card_box(background: Color, border: Color, border_width: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(12)
	style.shadow_color = Color(ThemeTokens.NIGHT_DEEP, 0.24 if not _unlocked else 0.34)
	style.shadow_size = 4
	style.shadow_offset = Vector2(0.0, 3.0)
	style.content_margin_left = 24.0
	style.content_margin_right = 24.0
	style.content_margin_top = 16.0
	style.content_margin_bottom = 16.0
	return style


func _make_label() -> Label:
	var label := Label.new()
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)
	return label


func _on_pressed() -> void:
	if _entry.is_empty():
		return
	var level_id := String(_entry["id"])
	if _unlocked:
		level_chosen.emit(level_id)
	else:
		locked_requested.emit(level_id)
