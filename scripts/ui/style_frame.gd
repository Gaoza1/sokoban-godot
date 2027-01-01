extends Control

# The style frame is a live composition of production controls and assets. It is
# rendered by the real game window, never drawn by an offline mock-up tool.

const PALETTE_SWATCHES := [
	[ThemeTokens.NIGHT_VELVET, "STYLE_COLOR_NIGHT"],
	[ThemeTokens.GOLD, "STYLE_COLOR_GOLD"],
	[ThemeTokens.PAPER, "STYLE_COLOR_PAPER"],
	[ThemeTokens.BRASS, "STYLE_COLOR_BRASS"],
	[ThemeTokens.STEEL, "STYLE_COLOR_STEEL"],
	[ThemeTokens.SILVER, "STYLE_COLOR_SILVER"],
	[ThemeTokens.GASLIGHT, "STYLE_COLOR_GAS"],
	[ThemeTokens.WAX_RED, "STYLE_COLOR_WAX"]
]

var _locale_code: String = "zh_CN"
var _title_label: Label
var _subtitle_label: Label
var _palette_heading: Label
var _type_heading: Label
var _english_title_sample: Label
var _chinese_sample: Label
var _latin_sample: Label
var _buttons_heading: Label
var _board_heading: Label
var _board_caption: Label
var _settlement_heading: Label
var _settlement_title: Label
var _settlement_stats: Label
var _stamp_label: Label
var _swatch_labels: Array[Label] = []
var _state_buttons: Array[Button] = []
var _hud: GameHud
var _board: BoardView
var _level: LevelDefinition


func setup(locale_code: String) -> void:
	position = Vector2.ZERO
	size = Vector2(ThemeTokens.DESIGN_WIDTH, ThemeTokens.DESIGN_HEIGHT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_parse_level()
	_build()
	retranslate(locale_code)
	var state := BoardState.new(_level)
	_hud.update_state(state)


func retranslate(locale_code: String) -> void:
	_locale_code = locale_code
	if _title_label == null:
		return
	var loc := get_node("/root/Loc")
	var heading := UiTheme.font_heading(locale_code)
	var display := UiTheme.font_display(locale_code)
	var body := UiTheme.font_body(locale_code)
	var button_font := UiTheme.font_button(locale_code)
	var numeric := UiTheme.font_numeric()
	_title_label.text = loc.text("STYLE_FRAME_TITLE")
	_title_label.add_theme_font_override("font", heading)
	_title_label.add_theme_font_size_override("font_size", 36 if locale_code.begins_with("zh") else 31)
	_title_label.add_theme_color_override("font_color", ThemeTokens.GOLD_LIGHT)
	_title_label.add_theme_color_override("font_shadow_color", Color(ThemeTokens.NIGHT_DEEP, 0.96))
	_title_label.add_theme_constant_override("shadow_offset_x", 2)
	_title_label.add_theme_constant_override("shadow_offset_y", 3)
	_subtitle_label.text = loc.text("STYLE_FRAME_SUBTITLE")
	_subtitle_label.add_theme_font_override("font", body)
	_subtitle_label.add_theme_font_size_override("font_size", 14)
	_subtitle_label.add_theme_color_override("font_color", ThemeTokens.GOLD)

	_style_paper_heading(_palette_heading, loc.text("STYLE_CORE_PALETTE"), heading, locale_code)
	for index in range(_swatch_labels.size()):
		var label := _swatch_labels[index]
		var key: String = PALETTE_SWATCHES[index][1]
		label.text = loc.text(key)
		label.add_theme_font_override("font", body)
		label.add_theme_font_size_override("font_size", 12)
		label.add_theme_color_override("font_color", ThemeTokens.PAPER_INK)
		label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0))

	_style_paper_heading(_type_heading, loc.text("STYLE_TYPOGRAPHY"), heading, locale_code)
	_english_title_sample.text = UiTheme.BRAND_WORDMARK
	_english_title_sample.add_theme_font_override("font", UiTheme.font_display("en"))
	_english_title_sample.add_theme_font_size_override("font_size", 31)
	_english_title_sample.add_theme_color_override("font_color", ThemeTokens.PAPER_INK)
	_chinese_sample.text = loc.text_in("zh_CN", "STYLE_SAMPLE_CN")
	_chinese_sample.add_theme_font_override("font", UiTheme.font_display("zh_CN"))
	_chinese_sample.add_theme_font_size_override("font_size", 22)
	_chinese_sample.add_theme_color_override("font_color", ThemeTokens.BRASS_DARK)
	_latin_sample.text = loc.text_in("en", "STYLE_SAMPLE_EN")
	_latin_sample.add_theme_font_override("font", UiTheme.font_body("en"))
	_latin_sample.add_theme_font_size_override("font_size", 14)
	_latin_sample.add_theme_color_override("font_color", ThemeTokens.STEEL)

	_style_dark_heading(_buttons_heading, loc.text("STYLE_BUTTON_STATES"), heading, locale_code)
	var button_keys := ["STYLE_BTN_NORMAL", "STYLE_BTN_HOVER", "STYLE_BTN_PRESSED", "STYLE_BTN_DISABLED"]
	for index in range(_state_buttons.size()):
		var button := _state_buttons[index]
		button.text = loc.text(button_keys[index])
		button.add_theme_font_override("font", button_font)
		button.add_theme_font_size_override("font_size", 17 if locale_code.begins_with("zh") else 14)

	_style_paper_heading(_board_heading, loc.text("STYLE_BOARD_STATES"), heading, locale_code)
	_board_caption.text = loc.text("STYLE_BOARD_CAPTION")
	_board_caption.add_theme_font_override("font", body)
	_board_caption.add_theme_font_size_override("font_size", 14)
	_board_caption.add_theme_color_override("font_color", ThemeTokens.BRASS_DARK)

	_settlement_heading.text = loc.text("STYLE_SETTLEMENT")
	_settlement_heading.add_theme_font_override("font", heading)
	_settlement_heading.add_theme_font_size_override("font_size", 13)
	_settlement_heading.add_theme_color_override("font_color", ThemeTokens.BRASS_DARK)
	_settlement_title.text = loc.text("WIN_TITLE")
	_settlement_title.add_theme_font_override("font", display)
	_settlement_title.add_theme_font_size_override("font_size", 24 if locale_code.begins_with("zh") else 21)
	_settlement_title.add_theme_color_override("font_color", ThemeTokens.PAPER_INK)
	_settlement_stats.text = "%s  7    %s  3" % [loc.text("WIN_MOVES"), loc.text("WIN_PUSHES")]
	_settlement_stats.add_theme_font_override("font", numeric)
	_settlement_stats.add_theme_font_size_override("font_size", 13)
	_settlement_stats.add_theme_color_override("font_color", Color(ThemeTokens.PAPER_INK, 0.82))

	_stamp_label.text = loc.text("WIN_STAMP")
	_stamp_label.add_theme_font_override("font", heading)
	_stamp_label.add_theme_font_size_override("font_size", 21 if locale_code.begins_with("zh") else 11)
	_stamp_label.add_theme_color_override("font_color", Color("#FFD8C7"))
	_stamp_label.add_theme_color_override("font_shadow_color", Color("#4D1218"))
	_stamp_label.add_theme_constant_override("shadow_offset_x", 1)
	_stamp_label.add_theme_constant_override("shadow_offset_y", 1)
	if _hud != null:
		_hud.retranslate(locale_code)


func _parse_level() -> void:
	var parsed := LevelDefinition.load_from_file("res://data/levels/builtin_001.json")
	if parsed.ok:
		_level = parsed.level
	else:
		push_error("Style frame could not load production level")


func _build() -> void:
	_title_label = _free_label(Vector2(34.0, 10.0), Vector2(1080.0, 48.0))
	add_child(_title_label)
	_subtitle_label = _free_label(Vector2(38.0, 58.0), Vector2(1080.0, 24.0))
	add_child(_subtitle_label)
	var lens := _icon(ThemeTokens.UI_MAGNIFIER, Rect2(1168.0, 4.0, 82.0, 82.0))
	add_child(lens)
	var gear := _icon(ThemeTokens.UI_GEAR, Rect2(1120.0, 18.0, 52.0, 52.0))
	gear.modulate = Color(1.0, 1.0, 1.0, 0.88)
	add_child(gear)

	_hud = preload("res://scenes/ui/hud.tscn").instantiate()
	_hud.position = Vector2(28.0, 88.0)
	_hud.z_index = 3
	add_child(_hud)

	var palette_paper := _paper(Rect2(28.0, 184.0, 584.0, 162.0))
	_palette_heading = _free_label(Vector2(52.0, 15.0), Vector2(350.0, 32.0))
	palette_paper.add_child(_palette_heading)
	for index in range(PALETTE_SWATCHES.size()):
		var swatch := Panel.new()
		var swatch_color: Color = PALETTE_SWATCHES[index][0]
		var style := StyleBoxFlat.new()
		style.bg_color = swatch_color
		style.border_color = ThemeTokens.GOLD_OLD if swatch_color != ThemeTokens.NIGHT_VELVET else ThemeTokens.GOLD
		style.set_border_width_all(2)
		style.set_corner_radius_all(11)
		style.shadow_color = Color(ThemeTokens.NIGHT_DEEP, 0.38)
		style.shadow_size = 3
		style.shadow_offset = Vector2(0.0, 2.0)
		swatch.add_theme_stylebox_override("panel", style)
		swatch.position = Vector2(52.0 + index * 61.0, 58.0)
		swatch.size = Vector2(52.0, 44.0)
		swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		palette_paper.add_child(swatch)
		var gloss := ColorRect.new()
		gloss.color = Color(1, 1, 1, 0.13)
		gloss.position = Vector2(5.0, 4.0)
		gloss.size = Vector2(42.0, 7.0)
		gloss.mouse_filter = Control.MOUSE_FILTER_IGNORE
		swatch.add_child(gloss)
		var caption := _free_label(Vector2(44.0 + index * 61.0, 110.0), Vector2(68.0, 30.0))
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		palette_paper.add_child(caption)
		_swatch_labels.append(caption)

	var typography_paper := _paper(Rect2(28.0, 354.0, 470.0, 158.0))
	_type_heading = _free_label(Vector2(52.0, 10.0), Vector2(398.0, 28.0))
	typography_paper.add_child(_type_heading)
	_english_title_sample = _free_label(Vector2(52.0, 40.0), Vector2(398.0, 38.0))
	typography_paper.add_child(_english_title_sample)
	_chinese_sample = _free_label(Vector2(52.0, 81.0), Vector2(398.0, 30.0))
	typography_paper.add_child(_chinese_sample)
	_latin_sample = _free_label(Vector2(52.0, 114.0), Vector2(398.0, 23.0))
	typography_paper.add_child(_latin_sample)
	var type_gear := _icon(ThemeTokens.UI_GEAR, Rect2(530.0, 384.0, 76.0, 76.0))
	type_gear.modulate = Color(1.0, 1.0, 1.0, 0.82)
	type_gear.rotation = 0.08
	add_child(type_gear)

	var buttons_paper := _dark_tray(Rect2(28.0, 520.0, 584.0, 184.0))
	_buttons_heading = _free_label(Vector2(52.0, 15.0), Vector2(350.0, 32.0))
	buttons_paper.add_child(_buttons_heading)
	var button_states := ["normal", "hover", "pressed", "disabled"]
	for index in range(button_states.size()):
		var button := Button.new()
		button.position = Vector2(10.0 + index * 142.0, 80.0)
		button.size = Vector2(140.0, 76.0)
		button.focus_mode = Control.FOCUS_NONE
		button.mouse_filter = Control.MOUSE_FILTER_IGNORE
		button.disabled = button_states[index] == "disabled"
		_apply_button_visual(button, button_states[index])
		buttons_paper.add_child(button)
		_state_buttons.append(button)

	var board_paper := _paper(Rect2(624.0, 184.0, 628.0, 520.0))
	_board_heading = _free_label(Vector2(46.0, 12.0), Vector2(400.0, 32.0))
	board_paper.add_child(_board_heading)
	_board_caption = _free_label(Vector2(46.0, 43.0), Vector2(538.0, 24.0))
	board_paper.add_child(_board_caption)

	_board = preload("res://scenes/components/board_view.tscn").instantiate()
	_board.position = Vector2(728.0, 258.0)
	add_child(_board)
	_board.setup(_level, 42)
	_board.z_index = 2

	# A compact production settlement card shares the same fonts, metals and wax seal.
	var report_plate := Panel.new()
	report_plate.position = Vector2(682.0, 604.0)
	report_plate.size = Vector2(420.0, 92.0)
	report_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var plate_style := StyleBoxFlat.new()
	plate_style.bg_color = Color(ThemeTokens.PAPER_AGED, 0.95)
	plate_style.border_color = Color(ThemeTokens.BRASS_DARK, 0.72)
	plate_style.set_border_width_all(1)
	plate_style.set_corner_radius_all(13)
	plate_style.shadow_color = Color(ThemeTokens.NIGHT_DEEP, 0.30)
	plate_style.shadow_size = 3
	plate_style.shadow_offset = Vector2(0.0, 2.0)
	report_plate.add_theme_stylebox_override("panel", plate_style)
	report_plate.z_index = 3
	add_child(report_plate)
	_settlement_heading = _free_label(Vector2(24.0, 10.0), Vector2(300.0, 18.0))
	report_plate.add_child(_settlement_heading)
	_settlement_title = _free_label(Vector2(24.0, 29.0), Vector2(360.0, 28.0))
	report_plate.add_child(_settlement_title)
	_settlement_stats = _free_label(Vector2(24.0, 60.0), Vector2(350.0, 20.0))
	_settlement_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	report_plate.add_child(_settlement_stats)

	var wax := _icon(ThemeTokens.UI_WAX_SEAL, Rect2(1115.0, 580.0, 116.0, 116.0))
	wax.z_index = 4
	wax.pivot_offset = Vector2(58.0, 58.0)
	wax.rotation = 0.09
	add_child(wax)
	_stamp_label = _free_label(Vector2(1118.0, 621.0), Vector2(110.0, 32.0))
	_stamp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stamp_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_stamp_label.rotation = 0.09
	_stamp_label.z_index = 5
	add_child(_stamp_label)


func _style_paper_heading(label: Label, text_value: String, font: Font, locale_code: String) -> void:
	label.text = text_value
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", 21 if locale_code.begins_with("zh") else 18)
	label.add_theme_color_override("font_color", ThemeTokens.PAPER_INK)


func _style_dark_heading(label: Label, text_value: String, font: Font, locale_code: String) -> void:
	label.text = text_value
	label.add_theme_font_override("font", font)
	label.add_theme_font_size_override("font_size", 21 if locale_code.begins_with("zh") else 18)
	label.add_theme_color_override("font_color", ThemeTokens.GOLD_LIGHT)
	label.add_theme_color_override("font_shadow_color", Color(ThemeTokens.NIGHT_DEEP, 0.92))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 2)


func _apply_button_visual(button: Button, state: String) -> void:
	var path := ThemeTokens.UI_BRASS_NORMAL
	match state:
		"hover":
			path = ThemeTokens.UI_BRASS_HOVER
		"pressed":
			path = ThemeTokens.UI_BRASS_PRESSED
		"disabled":
			path = ThemeTokens.UI_BRASS_DISABLED
	var background := UiTheme._texture_box(path, 34, 17)
	var disabled_background := UiTheme._texture_box(ThemeTokens.UI_BRASS_DISABLED, 34, 17)
	for box in [background, disabled_background]:
		box.content_margin_left = float(ThemeTokens.BUTTON_PAD_X)
		box.content_margin_right = float(ThemeTokens.BUTTON_PAD_X)
		box.content_margin_top = float(ThemeTokens.BUTTON_PAD_Y)
		box.content_margin_bottom = float(ThemeTokens.BUTTON_PAD_Y)
	button.add_theme_stylebox_override("normal", background)
	button.add_theme_stylebox_override("hover", background)
	button.add_theme_stylebox_override("pressed", background)
	button.add_theme_stylebox_override("disabled", disabled_background)
	button.add_theme_color_override("font_color", ThemeTokens.STEEL_LIGHT if state == "disabled" else ThemeTokens.PAPER_INK)
	button.add_theme_color_override("font_hover_color", ThemeTokens.PAPER_INK)
	button.add_theme_color_override("font_pressed_color", ThemeTokens.PAPER_INK)
	button.add_theme_color_override("font_disabled_color", ThemeTokens.STEEL_LIGHT)


func _paper(rect: Rect2) -> NinePatchRect:
	var paper := NinePatchRect.new()
	paper.texture = load(ThemeTokens.UI_PARCHMENT_PANEL) as Texture2D
	paper.patch_margin_left = 54
	paper.patch_margin_right = 54
	paper.patch_margin_top = 54
	paper.patch_margin_bottom = 54
	paper.position = rect.position
	paper.size = rect.size
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(paper)
	var grain := ColorRect.new()
	grain.color = Color.WHITE
	grain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grain.material = UiTheme.make_overlay_material(ThemeTokens.SHADER_PARCHMENT)
	paper.add_child(grain)
	grain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return paper


func _dark_tray(rect: Rect2) -> Panel:
	var tray := Panel.new()
	tray.position = rect.position
	tray.size = rect.size
	tray.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(ThemeTokens.NIGHT_DEEP, 0.86)
	style.border_color = ThemeTokens.BRASS_DARK
	style.set_border_width_all(2)
	style.set_corner_radius_all(18)
	style.shadow_color = Color(0.02, 0.01, 0.03, 0.58)
	style.shadow_size = 5
	style.shadow_offset = Vector2(0.0, 4.0)
	tray.add_theme_stylebox_override("panel", style)
	add_child(tray)
	var inlay := ColorRect.new()
	inlay.color = Color(ThemeTokens.GOLD, 0.36)
	inlay.position = Vector2(24.0, 8.0)
	inlay.size = Vector2(rect.size.x - 48.0, 1.0)
	inlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tray.add_child(inlay)
	return tray


func _free_label(label_position: Vector2, label_size: Vector2) -> Label:
	var label := Label.new()
	label.position = label_position
	label.size = label_size
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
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
