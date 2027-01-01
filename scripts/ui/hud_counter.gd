class_name HudCounter
extends Control

var kind: String = "steps"
var _icon: TextureRect
var _value_label: Label
var _caption_label: Label
var _value_text: String = "0"
var _locale_code: String = "en"


func setup(counter_kind: String, locale_code: String, counter_width: float = 146.0) -> void:
	kind = counter_kind
	_locale_code = locale_code
	custom_minimum_size = Vector2(counter_width, 80.0)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	_icon = TextureRect.new()
	_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icon.position = Vector2(ThemeTokens.COMPACT_PADDING, 17.0)
	_icon.size = Vector2(46.0, 46.0)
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
	_value_label.position = Vector2(66.0, 12.0)
	_value_label.size = Vector2(counter_width - 78.0, 32.0)
	_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_value_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_value_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_value_label)

	_caption_label = Label.new()
	_caption_label.position = Vector2(66.0, 46.0)
	_caption_label.size = Vector2(counter_width - 76.0, 20.0)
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
	_caption_label.add_theme_font_override("font", UiTheme.font_heading(locale_code))
	_caption_label.add_theme_font_size_override("font_size", 13)
	_caption_label.add_theme_color_override("font_color", ThemeTokens.BRASS_DARK)
	_caption_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	_value_label.add_theme_font_override("font", UiTheme.font_numeric())
	_value_label.add_theme_font_size_override("font_size", 28)
	_value_label.add_theme_color_override("font_color", ThemeTokens.PAPER_INK)
	_value_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))
	queue_redraw()


func _process(delta: float) -> void:
	if _icon == null:
		return
	if kind == "steps":
		_icon.rotation = sin(Time.get_ticks_msec() / 1900.0) * 0.018
	elif kind == "pushes":
		_icon.rotation += delta * 0.08


func _draw() -> void:
	var slip := StyleBoxFlat.new()
	slip.bg_color = Color(ThemeTokens.PAPER, 0.97)
	slip.border_color = ThemeTokens.GOLD_OLD
	slip.set_border_width_all(1)
	slip.set_corner_radius_all(12)
	slip.shadow_color = Color(ThemeTokens.NIGHT_DEEP, 0.38)
	slip.shadow_size = 3
	slip.shadow_offset = Vector2(0.0, 2.0)
	draw_style_box(slip, Rect2(0.0, 0.0, size.x, size.y - 2.0))
	var inlay := StyleBoxFlat.new()
	inlay.bg_color = Color(0, 0, 0, 0)
	inlay.border_color = Color(ThemeTokens.BRASS_DARK, 0.34)
	inlay.set_border_width_all(1)
	inlay.set_corner_radius_all(9)
	draw_style_box(inlay, Rect2(4.0, 4.0, size.x - 8.0, size.y - 10.0))
