class_name VictoryOverlay
extends Control

signal replay_requested

const PAPER_POSITION := Vector2(300.0, 105.0)

var _dim: ColorRect
var _paper: NinePatchRect
var _magnifier: TextureRect
var _wax_seal: TextureRect
var _report_label: Label
var _title_label: Label
var _subtitle_label: Label
var _solved_note: Label
var _steps_value: Label
var _pushes_value: Label
var _steps_caption: Label
var _pushes_caption: Label
var _stamp_label: Label
var _replay_button: Button
var _steps_icon: TextureRect
var _pushes_icon: TextureRect
var _show_tween: Tween
var _locale_code: String = "en"
var _steps_text: String = "0"
var _pushes_text: String = "0"


func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(ThemeTokens.DESIGN_WIDTH, ThemeTokens.DESIGN_HEIGHT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build()


func setup(locale_code: String) -> void:
	_steps_text = "0"
	_pushes_text = "0"
	retranslate(locale_code)
	visible = false
	modulate = Color.WHITE


func show_result(steps: int, pushes: int) -> void:
	_steps_text = str(steps)
	_pushes_text = str(pushes)
	refresh_values()
	_kill_show_tween()
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	modulate = Color(1.0, 1.0, 1.0, 0.0)
	_paper.position = PAPER_POSITION + Vector2(0.0, 20.0)
	_show_tween = create_tween().set_parallel(true)
	_show_tween.tween_property(self, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_show_tween.tween_property(_paper, "position", PAPER_POSITION, 0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_replay_button.grab_focus()


func hide_result() -> void:
	_kill_show_tween()
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	modulate = Color.WHITE
	_paper.position = PAPER_POSITION


func refresh_values() -> void:
	if _steps_value != null:
		_steps_value.text = _steps_text
		_pushes_value.text = _pushes_text


func retranslate(locale_code: String) -> void:
	_locale_code = locale_code
	if _paper == null:
		return
	var loc := get_node("/root/Loc")
	var heading_font := UiTheme.heading_font_for(locale_code)
	var body_font := UiTheme.cjk_font()

	_report_label.text = loc.text("WIN_REPORT_LABEL")
	_report_label.add_theme_font_override("font", body_font)
	_report_label.add_theme_font_size_override("font_size", 15)
	_report_label.add_theme_color_override("font_color", ThemeTokens.GOLD_OLD)

	_title_label.text = loc.text("WIN_TITLE")
	_title_label.add_theme_font_override("font", heading_font)
	_title_label.add_theme_font_size_override("font_size", 47 if locale_code.begins_with("zh") else 42)
	_title_label.add_theme_color_override("font_color", ThemeTokens.PAPER_INK)

	_subtitle_label.text = loc.text("WIN_SUBTITLE")
	_subtitle_label.add_theme_font_override("font", body_font)
	_subtitle_label.add_theme_font_size_override("font_size", 19)
	_subtitle_label.add_theme_color_override("font_color", Color(ThemeTokens.PAPER_INK, 0.82))

	_solved_note.text = loc.text("WIN_SOLVED_NOTE")
	_solved_note.add_theme_font_override("font", body_font)
	_solved_note.add_theme_font_size_override("font_size", 17)
	_solved_note.add_theme_color_override("font_color", ThemeTokens.BRASS_DARK)

	_steps_caption.text = loc.text("WIN_MOVES")
	_pushes_caption.text = loc.text("WIN_PUSHES")
	for caption in [_steps_caption, _pushes_caption]:
		caption.add_theme_font_override("font", body_font)
		caption.add_theme_font_size_override("font_size", 13)
		caption.add_theme_color_override("font_color", ThemeTokens.PAPER_AGED)
	for value_label in [_steps_value, _pushes_value]:
		value_label.add_theme_font_override("font", UiTheme.heading_font())
		value_label.add_theme_font_size_override("font_size", 42)
		value_label.add_theme_color_override("font_color", ThemeTokens.GOLD_LIGHT)

	_stamp_label.text = loc.text("WIN_STAMP")
	_stamp_label.add_theme_font_override("font", heading_font)
	_stamp_label.add_theme_font_size_override("font_size", 29 if locale_code.begins_with("zh") else 15)
	_stamp_label.add_theme_color_override("font_color", Color("#FFD8C7"))
	_stamp_label.add_theme_color_override("font_shadow_color", Color("#4D1218"))
	_stamp_label.add_theme_constant_override("shadow_offset_x", 1)
	_stamp_label.add_theme_constant_override("shadow_offset_y", 2)

	_replay_button.text = loc.text("WIN_REPLAY")
	_replay_button.add_theme_font_override("font", heading_font)
	_replay_button.add_theme_font_size_override("font_size", 22)
	refresh_values()


func _build() -> void:
	_dim = ColorRect.new()
	_dim.color = Color(ThemeTokens.NIGHT_DEEP, 0.80)
	_dim.position = Vector2.ZERO
	_dim.size = size
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_dim)

	_paper = NinePatchRect.new()
	_paper.texture = load(ThemeTokens.UI_PARCHMENT_PANEL) as Texture2D
	_paper.patch_margin_left = 54
	_paper.patch_margin_right = 54
	_paper.patch_margin_top = 54
	_paper.patch_margin_bottom = 54
	_paper.position = PAPER_POSITION
	_paper.size = Vector2(680.0, 510.0)
	_paper.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_paper)

	var grain := ColorRect.new()
	grain.color = Color.WHITE
	grain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	grain.material = UiTheme.make_overlay_material(ThemeTokens.SHADER_PARCHMENT)
	grain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_paper.add_child(grain)

	_report_label = _label(_paper, Vector2(80.0, 43.0), Vector2(520.0, 24.0), HORIZONTAL_ALIGNMENT_CENTER)
	_title_label = _label(_paper, Vector2(46.0, 75.0), Vector2(588.0, 72.0), HORIZONTAL_ALIGNMENT_CENTER)
	_subtitle_label = _label(_paper, Vector2(72.0, 153.0), Vector2(536.0, 54.0), HORIZONTAL_ALIGNMENT_CENTER)
	_subtitle_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	var divider := ColorRect.new()
	divider.color = Color(ThemeTokens.GOLD_OLD, 0.65)
	divider.position = Vector2(120.0, 222.0)
	divider.size = Vector2(440.0, 2.0)
	divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_paper.add_child(divider)
	for side in [-1.0, 1.0]:
		var diamond := ColorRect.new()
		diamond.color = ThemeTokens.GOLD
		diamond.position = Vector2(340.0 + side * 226.0 - 5.0, 218.0)
		diamond.size = Vector2(10.0, 10.0)
		diamond.rotation = PI * 0.25
		diamond.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_paper.add_child(diamond)

	var steps_card := _make_stat_card(Vector2(86.0, 244.0))
	_steps_icon = _card_icon(steps_card, ThemeTokens.UI_POCKET_WATCH)
	_steps_value = _card_value(steps_card)
	_steps_caption = _card_caption(steps_card)
	var pushes_card := _make_stat_card(Vector2(364.0, 244.0))
	_pushes_icon = _card_icon(pushes_card, ThemeTokens.UI_GEAR)
	_pushes_value = _card_value(pushes_card)
	_pushes_caption = _card_caption(pushes_card)

	_solved_note = _label(_paper, Vector2(70.0, 380.0), Vector2(540.0, 38.0), HORIZONTAL_ALIGNMENT_CENTER)
	_replay_button = Button.new()
	_replay_button.position = Vector2(190.0, 420.0)
	_replay_button.size = Vector2(300.0, 68.0)
	_replay_button.focus_mode = Control.FOCUS_ALL
	_replay_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_replay_button.pressed.connect(func() -> void: replay_requested.emit())
	_paper.add_child(_replay_button)

	_magnifier = TextureRect.new()
	_magnifier.texture = load(ThemeTokens.UI_MAGNIFIER) as Texture2D
	_magnifier.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_magnifier.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_magnifier.position = Vector2(244.0, 55.0)
	_magnifier.size = Vector2(176.0, 176.0)
	_magnifier.pivot_offset = Vector2(88.0, 88.0)
	_magnifier.rotation = -0.08
	_magnifier.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_magnifier)

	_wax_seal = TextureRect.new()
	_wax_seal.texture = load(ThemeTokens.UI_WAX_SEAL) as Texture2D
	_wax_seal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_wax_seal.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_wax_seal.position = Vector2(872.0, 72.0)
	_wax_seal.size = Vector2(198.0, 198.0)
	_wax_seal.pivot_offset = Vector2(99.0, 99.0)
	_wax_seal.rotation = 0.10
	_wax_seal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_wax_seal)
	_stamp_label = Label.new()
	_stamp_label.position = Vector2(876.0, 147.0)
	_stamp_label.size = Vector2(190.0, 48.0)
	_stamp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stamp_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_stamp_label.rotation = 0.10
	_stamp_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stamp_label)


func _label(parent: Control, label_position: Vector2, label_size: Vector2, alignment: HorizontalAlignment) -> Label:
	var label := Label.new()
	label.position = label_position
	label.size = label_size
	label.horizontal_alignment = alignment
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label


func _make_stat_card(card_position: Vector2) -> Panel:
	var card := Panel.new()
	card.position = card_position
	card.size = Vector2(230.0, 122.0)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(ThemeTokens.NIGHT_DEEP, 0.94)
	style.border_color = ThemeTokens.BRASS
	style.set_border_width_all(2)
	style.set_corner_radius_all(14)
	style.shadow_color = Color(ThemeTokens.NIGHT_DEEP, 0.40)
	style.shadow_size = 4
	style.shadow_offset = Vector2(0.0, 3.0)
	card.add_theme_stylebox_override("panel", style)
	_paper.add_child(card)
	return card


func _card_icon(card: Panel, texture_path: String) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = load(texture_path) as Texture2D
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.position = Vector2(15.0, 27.0)
	icon.size = Vector2(62.0, 62.0)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(icon)
	return icon


func _card_value(card: Panel) -> Label:
	var label := _label(card, Vector2(82.0, 12.0), Vector2(136.0, 56.0), HORIZONTAL_ALIGNMENT_LEFT)
	return label


func _card_caption(card: Panel) -> Label:
	var label := _label(card, Vector2(82.0, 68.0), Vector2(140.0, 38.0), HORIZONTAL_ALIGNMENT_LEFT)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label


func _kill_show_tween() -> void:
	if _show_tween != null and _show_tween.is_valid():
		_show_tween.kill()
	_show_tween = null
