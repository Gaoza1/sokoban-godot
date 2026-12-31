class_name UiTheme
extends RefCounted


static func heading_font() -> Font:
	return load(ThemeTokens.HEADING_FONT_PATH) as Font


static func cjk_font() -> Font:
	return load(ThemeTokens.CJK_FONT_PATH) as Font


static func heading_font_for(locale_code: String) -> Font:
	return cjk_font() if locale_code.begins_with("zh") else heading_font()


static func body_font_for(locale_code: String) -> Font:
	return cjk_font()


static func build(locale_code: String) -> Theme:
	var result := Theme.new()
	var heading := heading_font_for(locale_code)
	var body := cjk_font()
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
	result.set_font("font", "Button", heading)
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
