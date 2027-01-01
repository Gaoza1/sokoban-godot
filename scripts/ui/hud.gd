class_name GameHud
extends Control

signal pause_requested
signal undo_requested
signal restart_requested

const HUD_WIDTH := 1224.0
const HUD_HEIGHT := 92.0

var _kicker_label: Label
var _level_title_label: Label
var _steps_counter: HudCounter
var _pushes_counter: HudCounter
var _targets_counter: HudCounter
var _best_panel: Panel
var _best_value_label: Label
var _best_caption_label: Label
var _pause_button: LedgerActionButton
var _undo_button: LedgerActionButton
var _restart_button: LedgerActionButton
var _emblem: TextureRect
var _locale_code: String = "en"
var _level: LevelDefinition
var _level_number: int = 1
var _best_steps: int = 0


func _ready() -> void:
	custom_minimum_size = Vector2(HUD_WIDTH, HUD_HEIGHT)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_PASS
	_locale_code = String(Bootstrap.locale.current_locale)

	_emblem = TextureRect.new()
	_emblem.texture = load(ThemeTokens.UI_GEAR) as Texture2D
	_emblem.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_emblem.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_emblem.position = Vector2(8.0, 17.0)
	_emblem.size = Vector2(52.0, 52.0)
	_emblem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_emblem)

	_kicker_label = _make_label(Vector2(68.0, 6.0), Vector2(338.0, 20.0))
	add_child(_kicker_label)
	_level_title_label = _make_label(Vector2(68.0, 24.0), Vector2(338.0, 58.0))
	_level_title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_level_title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_level_title_label)

	_steps_counter = HudCounter.new()
	add_child(_steps_counter)
	_steps_counter.position = Vector2(414.0, 6.0)
	_steps_counter.setup("steps", _locale_code, 146.0)

	_pushes_counter = HudCounter.new()
	add_child(_pushes_counter)
	_pushes_counter.position = Vector2(566.0, 6.0)
	_pushes_counter.setup("pushes", _locale_code, 146.0)

	_targets_counter = HudCounter.new()
	add_child(_targets_counter)
	_targets_counter.position = Vector2(718.0, 6.0)
	_targets_counter.setup("targets", _locale_code, 146.0)

	_best_panel = Panel.new()
	_best_panel.position = Vector2(870.0, 10.0)
	_best_panel.size = Vector2(104.0, 72.0)
	_best_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var best_style := StyleBoxFlat.new()
	best_style.bg_color = Color(ThemeTokens.PAPER_AGED, 0.97)
	best_style.border_color = ThemeTokens.BRASS_DARK
	best_style.set_border_width_all(1)
	best_style.set_corner_radius_all(12)
	best_style.shadow_color = Color(ThemeTokens.NIGHT_DEEP, 0.36)
	best_style.shadow_size = 3
	best_style.shadow_offset = Vector2(0.0, 2.0)
	_best_panel.add_theme_stylebox_override("panel", best_style)
	add_child(_best_panel)
	_best_value_label = _make_label(Vector2(12.0, 12.0), Vector2(80.0, 30.0))
	_best_value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_best_panel.add_child(_best_value_label)
	_best_caption_label = _make_label(Vector2(12.0, 42.0), Vector2(80.0, 18.0))
	_best_caption_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_best_panel.add_child(_best_caption_label)

	_pause_button = LedgerActionButton.new()
	add_child(_pause_button)
	_pause_button.position = Vector2(984.0, 13.0)
	_pause_button.setup(&"pause", "")
	_pause_button.pressed.connect(func() -> void: pause_requested.emit())

	_undo_button = LedgerActionButton.new()
	add_child(_undo_button)
	_undo_button.position = Vector2(1056.0, 13.0)
	_undo_button.setup(&"undo", "")
	_undo_button.pressed.connect(func() -> void: undo_requested.emit())

	_restart_button = LedgerActionButton.new()
	add_child(_restart_button)
	_restart_button.position = Vector2(1128.0, 13.0)
	_restart_button.setup(&"restart", "")
	_restart_button.pressed.connect(func() -> void: restart_requested.emit())

	Bootstrap.locale.locale_changed.connect(retranslate)
	if _level == null:
		var parsed := LevelDefinition.load_from_file("res://data/levels/builtin_001.json")
		if parsed.ok:
			_level = parsed.level
	retranslate(_locale_code)


func set_context(level: LevelDefinition, number: int, best_steps: int) -> void:
	_level = level
	_level_number = number
	_best_steps = best_steps
	retranslate(_locale_code)


func set_best_steps(best_steps: int) -> void:
	_best_steps = best_steps
	_refresh_best()


func update_state(state: BoardState) -> void:
	_steps_counter.set_value(str(state.steps))
	_pushes_counter.set_value(str(state.pushes))
	_targets_counter.set_value("%d / %d" % [state.boxes_on_goals(), state.definition.goals.size()])


func retranslate(locale_code: String) -> void:
	_locale_code = locale_code
	if _kicker_label == null:
		return
	_kicker_label.text = "%s  ·  %s" % [Loc.text("GAME_TITLE"), Loc.text("HUD_LEVEL_FORMAT", [int(_level_number)])]
	_kicker_label.add_theme_font_override("font", UiTheme.font_heading(locale_code))
	_kicker_label.add_theme_font_size_override("font_size", 12)
	_kicker_label.add_theme_color_override("font_color", ThemeTokens.GOLD)
	_kicker_label.add_theme_color_override("font_shadow_color", Color(ThemeTokens.NIGHT_DEEP, 0.9))

	_level_title_label.text = _level.localized_title(locale_code) if _level != null else ""
	_level_title_label.add_theme_font_override("font", UiTheme.font_heading(locale_code))
	_level_title_label.add_theme_font_size_override("font_size", 23 if locale_code.begins_with("zh") else 20)
	_level_title_label.add_theme_color_override("font_color", ThemeTokens.PAPER)
	_level_title_label.add_theme_color_override("font_shadow_color", Color(ThemeTokens.NIGHT_DEEP, 0.95))
	_level_title_label.add_theme_constant_override("shadow_offset_x", 1)
	_level_title_label.add_theme_constant_override("shadow_offset_y", 2)

	_best_caption_label.text = Loc.text("HUD_BEST")
	_best_caption_label.add_theme_font_override("font", UiTheme.font_heading(locale_code))
	_best_caption_label.add_theme_font_size_override("font_size", 12)
	_best_caption_label.add_theme_color_override("font_color", ThemeTokens.BRASS_DARK)
	_best_value_label.add_theme_font_override("font", UiTheme.font_numeric())
	_best_value_label.add_theme_font_size_override("font_size", 25)
	_best_value_label.add_theme_color_override("font_color", ThemeTokens.PAPER_INK)
	_refresh_best()
	_pause_button.tooltip_text = Loc.text("TOOLTIP_PAUSE")
	_undo_button.tooltip_text = Loc.text("TOOLTIP_UNDO")
	_restart_button.tooltip_text = Loc.text("TOOLTIP_RESTART")
	_steps_counter.retranslate(locale_code)
	_pushes_counter.retranslate(locale_code)
	_targets_counter.retranslate(locale_code)
	queue_redraw()


func _refresh_best() -> void:
	if _best_value_label != null:
		_best_value_label.text = str(_best_steps) if _best_steps > 0 else Loc.text("HUD_BEST_NONE")


func _make_label(label_position: Vector2, label_size: Vector2) -> Label:
	var label := Label.new()
	label.position = label_position
	label.size = label_size
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _draw() -> void:
	var ribbon := StyleBoxFlat.new()
	ribbon.bg_color = Color(ThemeTokens.NIGHT_DEEP, 0.74)
	ribbon.border_color = Color(ThemeTokens.BRASS_DARK, 0.72)
	ribbon.set_border_width_all(1)
	ribbon.set_corner_radius_all(17)
	draw_style_box(ribbon, Rect2(0.0, 0.0, size.x, size.y - 2.0))
	draw_line(Vector2(22.0, size.y - 5.0), Vector2(size.x - 22.0, size.y - 5.0), Color(ThemeTokens.GOLD, 0.44), 1.0)
