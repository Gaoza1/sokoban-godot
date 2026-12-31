class_name HudCounter
extends Control

var kind: String = "steps"
var _icon: TextureRect
var _value_label: Label
var _caption_label: Label
var _value_text: String = "0"
var _locale_code: String = "en"


func setup(counter_kind: String, locale_code: String, counter_width: float = 168.0) -> void:
	kind = counter_kind
	_locale_code = locale_code
	custom_minimum_size = Vector2(counter_width, 78.0)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	_icon = TextureRect.new()
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.position = Vector2(10.0, 12.0)
	_icon.size = Vector2(56.0, 56.0)
	_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icon.pivot_offset = _icon.size * 0.5
	match kind:
		"steps":
			_icon.texture = load(ThemeTokens.UI_POCKET_WATCH) as Texture2D
		"pushes":
			_icon.texture = load(ThemeTokens.UI_GEAR) as Texture2D
		_:
			_icon.texture = load(ThemeTokens.UI_SILVER_MIRROR) as Texture2D
			_icon.material = UiTheme.make_overlay_material(ThemeTokens.SHADER_SILVER)
	add_child(_icon)

	_value_label = Label.new()
	_value_label.position = Vector2(72.0, 8.0)
	_value_label.size = Vector2(counter_width - 80.0, 38.0)
	_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_value_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_value_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_value_label)

	_caption_label = Label.new()
	_caption_label.position = Vector2(72.0, 43.0)
	_caption_label.size = Vector2(counter_width - 78.0, 24.0)
	_caption_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_caption_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_caption_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_caption_label)
	retranslate(locale_code)
	refresh_value()


func set_value(value_text: String) -> void:
	_value_text = value_text
	refresh_value()


func refresh_value() -> void:
	if _value_label != null:
		_value_label.text = _value_text


func retranslate(locale_code: String) -> void:
	_locale_code = locale_code
	if _caption_label == null:
		return
	var key := "HUD_STEPS"
	match kind:
		"pushes":
			key = "HUD_PUSHES"
		"targets":
			key = "HUD_TARGETS"
	_caption_label.text = Loc.text(key)
	_caption_label.add_theme_font_override("font", UiTheme.cjk_font())
	_caption_label.add_theme_font_size_override("font_size", 13)
	_caption_label.add_theme_color_override("font_color", ThemeTokens.PAPER_AGED)
	_caption_label.add_theme_color_override("font_shadow_color", Color(ThemeTokens.NIGHT_DEEP, 0.8))
	_value_label.add_theme_font_override("font", UiTheme.heading_font_for(locale_code))
	_value_label.add_theme_font_size_override("font_size", 30)
	_value_label.add_theme_color_override("font_color", ThemeTokens.GOLD_LIGHT if kind == "steps" else ThemeTokens.PAPER)
	_value_label.add_theme_color_override("font_shadow_color", Color(ThemeTokens.NIGHT_DEEP, 0.85))
	_value_label.add_theme_constant_override("shadow_offset_x", 1)
	_value_label.add_theme_constant_override("shadow_offset_y", 2)
	queue_redraw()


func _process(delta: float) -> void:
	if _icon == null:
		return
	if kind == "steps":
		# The pocket-watch second hand is part of the icon art; a near-imperceptible sway keeps it alive.
		_icon.rotation = sin(Time.get_ticks_msec() / 1900.0) * 0.018
	elif kind == "pushes":
		_icon.rotation += delta * 0.08


func _draw() -> void:
	var plate := StyleBoxFlat.new()
	plate.bg_color = Color(ThemeTokens.NIGHT_DEEP, 0.88)
	plate.border_color = ThemeTokens.BRASS_DARK
	plate.set_border_width_all(2)
	plate.set_corner_radius_all(15)
	plate.shadow_color = Color(0.02, 0.01, 0.03, 0.62)
	plate.shadow_size = 4
	plate.shadow_offset = Vector2(0.0, 3.0)
	draw_style_box(plate, Rect2(0.0, 0.0, size.x, 74.0))
	var inner := StyleBoxFlat.new()
	inner.bg_color = Color(0, 0, 0, 0)
	inner.border_color = Color(ThemeTokens.GOLD, 0.55)
	inner.set_border_width_all(1)
	inner.set_corner_radius_all(12)
	draw_style_box(inner, Rect2(4.0, 4.0, size.x - 8.0, 66.0))
	draw_line(Vector2(16.0, 7.0), Vector2(size.x - 16.0, 7.0), Color(ThemeTokens.GOLD_LIGHT, 0.55), 1.2)
	draw_circle(Vector2(9.0, 37.0), 2.1, ThemeTokens.GOLD)
	draw_circle(Vector2(size.x - 9.0, 37.0), 2.1, ThemeTokens.GOLD)
