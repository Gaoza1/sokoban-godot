class_name UiTheme
extends RefCounted

# Central typography tokens for every screen:
# display/logo, heading, button, body, note and numeric. No screen loads a raw
# font file or names a typeface.
static var _font_cache: Dictionary = {}
const BRAND_WORDMARK := "The Gaslamp Ledger"


static func font_display(locale_code: String) -> Font:
	var key := "display_%s" % ("zh" if locale_code.begins_with("zh") else "en")
	if _font_cache.has(key):
		return _font_cache[key]
	var result: FontVariation
	if locale_code.begins_with("zh"):
		# ZCOOL XiaoWei for Chinese logo/page titles, with Noto Serif SC Black as glyph fallback.
		result = _variation(_base(ThemeTokens.DISPLAY_FONT_ZH_PATH), -1, 3, [_noto_weight(900)])
	else:
		# Grenze Gotisch Bold chosen after UnifrakturMaguntia Book failed the 48px weight/clarity check.
		result = _variation(_base(ThemeTokens.DISPLAY_FONT_EN_PATH), 700, 1)
	_font_cache[key] = result
	return result


static func font_brand() -> Font:
	if _font_cache.has("brand_blackletter"):
		return _font_cache["brand_blackletter"]
	var result := _variation(_base(ThemeTokens.DISPLAY_FONT_EN_PATH), 700, 1)
	_font_cache["brand_blackletter"] = result
	return result


static func font_heading(locale_code: String) -> Font:
	var key := "heading_%s" % ("zh" if locale_code.begins_with("zh") else "en")
	if _font_cache.has(key):
		return _font_cache[key]
	var result: FontVariation
	if locale_code.begins_with("zh"):
		result = _variation(_base(ThemeTokens.CJK_FONT_PATH), 600, 1, [])
	else:
		result = _variation(_base(ThemeTokens.HEADING_FONT_EN_PATH), -1, 1, [_noto_weight(500)])
	_font_cache[key] = result
	return result


static func font_button(locale_code: String) -> Font:
	var key := "button_%s" % ("zh" if locale_code.begins_with("zh") else "en")
	if _font_cache.has(key):
		return _font_cache[key]
	var result: FontVariation
	if locale_code.begins_with("zh"):
		result = _variation(_base(ThemeTokens.CJK_FONT_PATH), 600, 1, [])
	else:
		result = _variation(_base(ThemeTokens.HEADING_FONT_EN_PATH), -1, 1, [_noto_weight(500)])
	_font_cache[key] = result
	return result


static func font_body(locale_code: String) -> Font:
	var key := "body_%s" % ("zh" if locale_code.begins_with("zh") else "en")
	if _font_cache.has(key):
		return _font_cache[key]
	var result: FontVariation
	if locale_code.begins_with("zh"):
		result = _variation(_base(ThemeTokens.CJK_FONT_PATH), 500, 0, [])
	else:
		result = _variation(_base(ThemeTokens.BODY_FONT_EN_PATH), -1, 0, [_noto_weight(500)])
	_font_cache[key] = result
	return result


static func font_note(locale_code: String) -> Font:
	var key := "note_%s" % ("zh" if locale_code.begins_with("zh") else "en")
	if _font_cache.has(key):
		return _font_cache[key]
	var result: FontVariation
	if locale_code.begins_with("zh"):
		result = _variation(_base(ThemeTokens.CJK_FONT_PATH), 500, 0, [])
	else:
		result = _variation(_base(ThemeTokens.BODY_FONT_EN_PATH), -1, 0, [_noto_weight(500)])
	_font_cache[key] = result
	return result


static func font_numeric() -> Font:
	if _font_cache.has("numeric"):
		return _font_cache["numeric"]
	var result := _variation(_base(ThemeTokens.CJK_FONT_PATH), 600, 1, [])
	_font_cache["numeric"] = result
	return result


static func build(locale_code: String) -> Theme:
	var result := Theme.new()
	var button_font := font_button(locale_code)
	var body := font_body(locale_code)
	result.default_font = body
	result.default_font_size = 18

	var normal := _texture_box(ThemeTokens.UI_BRASS_NORMAL, 34, 17)
	var hover := _texture_box(ThemeTokens.UI_BRASS_HOVER, 34, 17)
	var pressed := _texture_box(ThemeTokens.UI_BRASS_PRESSED, 34, 17)
	var disabled := _texture_box(ThemeTokens.UI_BRASS_DISABLED, 34, 17)
	for box in [normal, hover, pressed, disabled]:
		box.content_margin_left = float(ThemeTokens.BUTTON_PAD_X)
		box.content_margin_right = float(ThemeTokens.BUTTON_PAD_X)
		box.content_margin_top = float(ThemeTokens.BUTTON_PAD_Y)
		box.content_margin_bottom = float(ThemeTokens.BUTTON_PAD_Y)
	var focus := StyleBoxFlat.new()
	focus.bg_color = Color(1.0, 0.95, 0.76, 0.06)
	focus.border_color = ThemeTokens.GOLD_LIGHT
	focus.set_border_width_all(2)
	focus.set_corner_radius_all(18)
	focus.expand_margin_left = 3.0
	focus.expand_margin_right = 3.0
	focus.expand_margin_top = 3.0
	focus.expand_margin_bottom = 3.0
	focus.shadow_color = Color(0, 0, 0, 0)
	focus.shadow_size = 0

	for style_name in ["normal", "hover", "pressed", "disabled", "focus"]:
		var box: StyleBox = normal
		match style_name:
			"hover":
				box = hover
			"pressed":
				box = pressed
			"disabled":
				box = disabled
			"focus":
				box = focus
		result.set_stylebox(style_name, "Button", box)
	result.set_font("font", "Button", button_font)
	result.set_font_size("font_size", "Button", 20)
	result.set_color("font_color", "Button", ThemeTokens.PAPER_INK)
	result.set_color("font_hover_color", "Button", ThemeTokens.PAPER_INK)
	result.set_color("font_pressed_color", "Button", ThemeTokens.PAPER_INK)
	result.set_color("font_focus_color", "Button", ThemeTokens.PAPER_INK)
	result.set_color("font_disabled_color", "Button", ThemeTokens.STEEL_LIGHT)
	result.set_color("font_outline_color", "Button", Color(1, 1, 1, 0.18))
	result.set_constant("outline_size", "Button", 1)
	result.set_constant("h_separation", "Button", 10)

	result.set_font("font", "Label", body)
	result.set_font_size("font_size", "Label", 18)
	result.set_color("font_color", "Label", ThemeTokens.PAPER)
	result.set_color("font_shadow_color", "Label", Color(0.07, 0.05, 0.10, 0.35))
	result.set_constant("shadow_offset_x", "Label", 1)
	result.set_constant("shadow_offset_y", "Label", 2)
	result.set_stylebox("panel", "PanelContainer", _paper_stylebox())
	result.set_stylebox("panel", "Panel", _paper_stylebox())
	return result


static func _base(path: String) -> FontFile:
	return load(path) as FontFile


static func _noto_weight(weight: int) -> FontVariation:
	var key := "noto_raw_%d" % weight
	if _font_cache.has(key):
		return _font_cache[key]
	var variation := _variation(_base(ThemeTokens.CJK_FONT_PATH), weight, 0, [])
	_font_cache[key] = variation
	return variation


static func _variation(base: Font, weight: int, spacing_glyph: int, fallbacks: Array = []) -> FontVariation:
	var variation := FontVariation.new()
	variation.base_font = base
	if weight >= 0:
		var axes: Dictionary = {}
		axes[TextServerManager.get_primary_interface().name_to_tag("wght")] = weight
		variation.variation_opentype = axes
	variation.spacing_glyph = spacing_glyph
	if not fallbacks.is_empty():
		var font_fallbacks: Array[Font] = []
		for fallback in fallbacks:
			font_fallbacks.append(fallback)
		variation.fallbacks = font_fallbacks
	return variation


static func _paper_stylebox() -> StyleBoxTexture:
	var paper := _texture_box(ThemeTokens.UI_PARCHMENT_PANEL, 54, 54)
	paper.content_margin_left = 42.0
	paper.content_margin_right = 42.0
	paper.content_margin_top = 36.0
	paper.content_margin_bottom = 36.0
	return paper


static func _texture_box(path: String, horizontal_margin: int, vertical_margin: int) -> StyleBoxTexture:
	var box := StyleBoxTexture.new()
	box.texture = load(path) as Texture2D
	box.texture_margin_left = float(horizontal_margin)
	box.texture_margin_right = float(horizontal_margin)
	box.texture_margin_top = float(vertical_margin)
	box.texture_margin_bottom = float(vertical_margin)
	box.content_margin_left = float(horizontal_margin)
	box.content_margin_right = float(horizontal_margin)
	box.content_margin_top = float(vertical_margin)
	box.content_margin_bottom = float(vertical_margin)
	return box


static func make_overlay_material(shader_path: String) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = load(shader_path) as Shader
	return material
