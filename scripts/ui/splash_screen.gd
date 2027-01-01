class_name SplashScreen
extends Control

signal finished

const DISPLAY_SECONDS := 1.0

var elapsed: float = 0.0
var _done: bool = false
var _sheet: NotebookSheet
var _kicker: Label
var _title: Label
var _brand_label: Label
var _subtitle: Label
var _chapter: Label
var _loading: Label
var _skip: Label


func _ready() -> void:
	size = Vector2(ThemeTokens.DESIGN_WIDTH, ThemeTokens.DESIGN_HEIGHT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_process(true)
	_build()
	Bootstrap.locale.locale_changed.connect(retranslate)
	retranslate(String(Bootstrap.locale.current_locale))


func _process(delta: float) -> void:
	if _done:
		return
	elapsed += delta
	_loading.modulate.a = 0.72 + 0.28 * sin(elapsed * 5.4)
	if elapsed >= DISPLAY_SECONDS:
		_complete()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		_complete()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		_complete()
	elif event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel"):
		_complete()
	elif event is InputEventMouseButton and event.pressed:
		_complete()


func _complete() -> void:
	if _done:
		return
	_done = true
	set_process(false)
	finished.emit()


func _build() -> void:
	_sheet = NotebookSheet.new()
	_sheet.name = "TitleLeaf"
	_sheet.binding = NotebookSheet.Binding.LEFT
	_sheet.position = Vector2(250.0, 54.0)
	_sheet.size = Vector2(780.0, 612.0)
	add_child(_sheet)

	var ornament := TextureRect.new()
	ornament.texture = load(ThemeTokens.UI_MAGNIFIER) as Texture2D
	ornament.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ornament.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ornament.position = Vector2(82.0, 136.0)
	ornament.size = Vector2(110.0, 110.0)
	ornament.rotation = -0.10
	ornament.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sheet.add_child(ornament)
	var wax := TextureRect.new()
	wax.texture = load(ThemeTokens.UI_WAX_SEAL) as Texture2D
	wax.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wax.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	wax.position = Vector2(568.0, 448.0)
	wax.size = Vector2(116.0, 116.0)
	wax.rotation = 0.08
	wax.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sheet.add_child(wax)
	var gear := TextureRect.new()
	gear.texture = load(ThemeTokens.UI_GEAR) as Texture2D
	gear.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gear.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	gear.position = Vector2(540.0, 78.0)
	gear.size = Vector2(86.0, 86.0)
	gear.rotation = 0.12
	gear.modulate = Color(1, 1, 1, 0.82)
	gear.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sheet.add_child(gear)

	_kicker = _label(Vector2(94.0, 78.0), Vector2(580.0, 28.0), HORIZONTAL_ALIGNMENT_CENTER)
	_title = _label(Vector2(104.0, 170.0), Vector2(560.0, 108.0), HORIZONTAL_ALIGNMENT_CENTER)
	_brand_label = _label(Vector2(126.0, 279.0), Vector2(516.0, 28.0), HORIZONTAL_ALIGNMENT_CENTER)
	_subtitle = _label(Vector2(116.0, 306.0), Vector2(536.0, 38.0), HORIZONTAL_ALIGNMENT_CENTER)
	_chapter = _label(Vector2(112.0, 366.0), Vector2(544.0, 38.0), HORIZONTAL_ALIGNMENT_CENTER)
	_loading = _label(Vector2(138.0, 508.0), Vector2(492.0, 30.0), HORIZONTAL_ALIGNMENT_CENTER)
	_skip = _label(Vector2(138.0, 554.0), Vector2(492.0, 24.0), HORIZONTAL_ALIGNMENT_CENTER)

	for line_y in [132.0, 352.0, 438.0]:
		var line := ColorRect.new()
		line.color = Color(ThemeTokens.GOLD_OLD, 0.45)
		line.position = Vector2(172.0, line_y)
		line.size = Vector2(424.0, 1.0)
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_sheet.add_child(line)


func retranslate(locale_code: String) -> void:
	if _title == null:
		return
	var heading := UiTheme.font_heading(locale_code)
	var display := UiTheme.font_display(locale_code)
	var body := UiTheme.font_body(locale_code)
	_kicker.text = Loc.text("SPLASH_KICKER")
	_kicker.add_theme_font_override("font", heading)
	_kicker.add_theme_font_size_override("font_size", 15)
	_kicker.add_theme_color_override("font_color", ThemeTokens.BRASS_DARK)
	_title.text = Loc.text("GAME_TITLE")
	_title.add_theme_font_override("font", display)
	_title.add_theme_font_size_override("font_size", 68 if locale_code.begins_with("zh") else 48)
	_title.add_theme_color_override("font_color", ThemeTokens.PAPER_INK)
	_brand_label.text = UiTheme.BRAND_WORDMARK
	_brand_label.visible = locale_code.begins_with("zh")
	_brand_label.add_theme_font_override("font", UiTheme.font_brand())
	_brand_label.add_theme_font_size_override("font_size", 22)
	_brand_label.add_theme_color_override("font_color", Color(ThemeTokens.BRASS_DARK, 0.92))
	_subtitle.text = Loc.text("GAME_SUBTITLE")
	_subtitle.add_theme_font_override("font", heading)
	_subtitle.add_theme_font_size_override("font_size", 20 if locale_code.begins_with("zh") else 18)
	_subtitle.add_theme_color_override("font_color", ThemeTokens.BRASS_DARK)
	_chapter.text = Loc.text("SPLASH_CHAPTER")
	_chapter.add_theme_font_override("font", display)
	_chapter.add_theme_font_size_override("font_size", 22 if locale_code.begins_with("zh") else 19)
	_chapter.add_theme_color_override("font_color", Color(ThemeTokens.PAPER_INK, 0.86))
	_loading.text = Loc.text("SPLASH_LOADING")
	_loading.add_theme_font_override("font", body)
	_loading.add_theme_font_size_override("font_size", 16)
	_loading.add_theme_color_override("font_color", ThemeTokens.BRASS_DARK)
	_skip.text = Loc.text("SPLASH_SKIP")
	_skip.add_theme_font_override("font", body)
	_skip.add_theme_font_size_override("font_size", 12)
	_skip.add_theme_color_override("font_color", ThemeTokens.PAPER_EDGE)


func _label(label_position: Vector2, label_size: Vector2, alignment: HorizontalAlignment) -> Label:
	var label := Label.new()
	label.position = label_position
	label.size = label_size
	label.horizontal_alignment = alignment
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sheet.add_child(label)
	return label
