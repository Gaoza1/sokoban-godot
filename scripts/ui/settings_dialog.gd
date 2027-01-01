class_name SettingsDialog
extends Control

signal closed
signal settings_changed
signal progress_reset

const VOLUME_ROWS := [
	["master_volume", "Master", "SETTINGS_MASTER"],
	["music_volume", "Music", "SETTINGS_MUSIC"],
	["sfx_volume", "SFX", "SETTINGS_SFX"]
]

var _app: Node
var _dim: ColorRect
var _sheet: NotebookSheet
var _title: Label
var _subtitle: Label
var _audio_heading: Label
var _volume_labels: Array[Label] = []
var _sliders: Dictionary = {}
var _percent_labels: Dictionary = {}
var _fullscreen_label: Label
var _fullscreen_button: Button
var _language_label: Label
var _language_buttons: Dictionary = {}
var _hint_label: Label
var _status_label: Label
var _reset_button: Button
var _close_button: Button
var _confirm_layer: Control
var _confirm_sheet: NotebookSheet
var _confirm_title: Label
var _confirm_body: Label
var _confirm_no: Button
var _confirm_yes: Button
var _confirm_open: bool = false
var _syncing: bool = false
var _locale_code: String = "zh_CN"
var _language_preference: String = "auto"
var _fullscreen_value: bool = false
var _status_key: String = ""


func _ready() -> void:
	position = Vector2.ZERO
	size = Vector2(ThemeTokens.DESIGN_WIDTH, ThemeTokens.DESIGN_HEIGHT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_app = get_node("/root/AppContext")
	_locale_code = String(Bootstrap.locale.current_locale)
	_build()
	_build_confirmation()
	Bootstrap.locale.locale_changed.connect(retranslate)
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func open(locale_code: String = "") -> void:
	if not locale_code.is_empty():
		_locale_code = locale_code
	_confirm_open = false
	_confirm_layer.visible = false
	_status_key = "SETTINGS_READ_ONLY" if _app.get("saves").read_only else ""
	_sync_controls_from_save()
	retranslate(String(Bootstrap.locale.current_locale))
	visible = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	_master_slider().grab_focus()


func close() -> void:
	_confirm_open = false
	_confirm_layer.visible = false
	visible = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func is_confirm_open() -> bool:
	return _confirm_open


func slider_for(setting_key: String) -> HSlider:
	return _sliders[setting_key] as HSlider


func retranslate(locale_code: String) -> void:
	_locale_code = locale_code
	if _sheet == null:
		return
	var heading := UiTheme.font_heading(locale_code)
	var display := UiTheme.font_display(locale_code)
	var body := UiTheme.font_body(locale_code)
	var numeric := UiTheme.font_numeric()
	_title.text = Loc.text("SETTINGS_TITLE")
	_title.add_theme_font_override("font", display if locale_code.begins_with("zh") else heading)
	_title.add_theme_font_size_override("font_size", 42 if locale_code.begins_with("zh") else 38)
	_title.add_theme_color_override("font_color", ThemeTokens.PAPER_INK)
	_subtitle.text = Loc.text("SETTINGS_SUBTITLE")
	_subtitle.add_theme_font_override("font", body)
	_subtitle.add_theme_font_size_override("font_size", 18)
	_subtitle.add_theme_color_override("font_color", Color(ThemeTokens.PAPER_INK, 0.80))
	_audio_heading.text = Loc.text("SETTINGS_AUDIO_HEADING")
	_audio_heading.add_theme_font_override("font", heading)
	_audio_heading.add_theme_font_size_override("font_size", 22 if locale_code.begins_with("zh") else 19)
	_audio_heading.add_theme_color_override("font_color", ThemeTokens.BRASS_DARK)
	for index in range(VOLUME_ROWS.size()):
		var row: Array = VOLUME_ROWS[index]
		var label := _volume_labels[index]
		label.text = Loc.text(String(row[2]))
		label.add_theme_font_override("font", body)
		label.add_theme_font_size_override("font_size", 18)
		label.add_theme_color_override("font_color", ThemeTokens.PAPER_INK)
		var percent := _percent_labels[String(row[0])] as Label
		percent.add_theme_font_override("font", numeric)
		percent.add_theme_font_size_override("font_size", 18)
		percent.add_theme_color_override("font_color", ThemeTokens.PAPER_INK)
	_fullscreen_label.text = Loc.text("SETTINGS_FULLSCREEN")
	_fullscreen_label.add_theme_font_override("font", body)
	_fullscreen_label.add_theme_font_size_override("font_size", 18)
	_fullscreen_label.add_theme_color_override("font_color", ThemeTokens.PAPER_INK)
	_language_label.text = Loc.text("SETTINGS_LANGUAGE")
	_language_label.add_theme_font_override("font", body)
	_language_label.add_theme_font_size_override("font_size", 18)
	_language_label.add_theme_color_override("font_color", ThemeTokens.PAPER_INK)
	_language_buttons["auto"].text = Loc.text("SETTINGS_LANG_AUTO")
	_language_buttons["zh_CN"].text = Loc.text("SETTINGS_LANG_ZH")
	_language_buttons["en"].text = Loc.text("SETTINGS_LANG_EN")
	for language_button in _language_buttons.values():
		(language_button as Button).add_theme_font_size_override("font_size", 16)
	_hint_label.text = Loc.text("SETTINGS_HINT")
	_hint_label.add_theme_font_override("font", UiTheme.font_note(locale_code))
	_hint_label.add_theme_font_size_override("font_size", 13)
	_hint_label.add_theme_color_override("font_color", ThemeTokens.BRASS_DARK)
	_reset_button.text = Loc.text("SETTINGS_RESET")
	_close_button.text = Loc.text("SETTINGS_CLOSE")
	_close_button.add_theme_font_size_override("font_size", 19 if locale_code.begins_with("zh") else 17)
	_refresh_dynamic_labels()

	_confirm_title.text = Loc.text("SETTINGS_RESET_TITLE")
	_confirm_title.add_theme_font_override("font", display if locale_code.begins_with("zh") else heading)
	_confirm_title.add_theme_font_size_override("font_size", 34 if locale_code.begins_with("zh") else 29)
	_confirm_title.add_theme_color_override("font_color", ThemeTokens.PAPER_INK)
	_confirm_body.text = Loc.text("SETTINGS_RESET_BODY")
	_confirm_body.add_theme_font_override("font", body)
	_confirm_body.add_theme_font_size_override("font_size", 18)
	_confirm_body.add_theme_color_override("font_color", Color(ThemeTokens.PAPER_INK, 0.84))
	_confirm_no.text = Loc.text("SETTINGS_RESET_CANCEL")
	_confirm_yes.text = Loc.text("SETTINGS_RESET_CONFIRM")
	_confirm_yes.add_theme_color_override("font_color", ThemeTokens.WAX_RED)
	_confirm_yes.add_theme_color_override("font_hover_color", ThemeTokens.WAX_RED)
	_confirm_yes.add_theme_color_override("font_pressed_color", ThemeTokens.WAX_RED)
	_confirm_yes.add_theme_font_size_override("font_size", 18 if locale_code.begins_with("zh") else 16)
	_confirm_no.add_theme_font_size_override("font_size", 18 if locale_code.begins_with("zh") else 16)


func _build() -> void:
	_dim = ColorRect.new()
	_dim.color = Color(ThemeTokens.NIGHT_DEEP, 0.64)
	_dim.position = Vector2.ZERO
	_dim.size = size
	_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_dim)

	_sheet = NotebookSheet.new()
	_sheet.name = "SettingsNotebookLeaf"
	_sheet.binding = NotebookSheet.Binding.LEFT
	_sheet.position = Vector2(200.0, 30.0)
	_sheet.size = Vector2(880.0, 660.0)
	add_child(_sheet)

	var wax := TextureRect.new()
	wax.texture = load(ThemeTokens.UI_WAX_SEAL) as Texture2D
	wax.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wax.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	wax.position = Vector2(746.0, 52.0)
	wax.size = Vector2(86.0, 86.0)
	wax.rotation = 0.08
	wax.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_sheet.add_child(wax)
	_title = _label(_sheet, Vector2(104.0, 52.0), Vector2(610.0, 58.0))
	_subtitle = _label(_sheet, Vector2(106.0, 110.0), Vector2(604.0, 34.0))
	var line_a := _rule(_sheet, 154.0)
	_audio_heading = _label(_sheet, Vector2(104.0, 166.0), Vector2(360.0, 34.0))

	var row_y := [214.0, 270.0, 326.0]
	for index in range(VOLUME_ROWS.size()):
		var row: Array = VOLUME_ROWS[index]
		var key := String(row[0])
		var label := _label(_sheet, Vector2(104.0, row_y[index]), Vector2(230.0, 44.0))
		_volume_labels.append(label)
		var slider := HSlider.new()
		slider.name = "Slider_%s" % key
		slider.min_value = 0.0
		slider.max_value = 1.0
		slider.step = 0.01
		slider.position = Vector2(350.0, row_y[index] + 5.0)
		slider.size = Vector2(360.0, 34.0)
		slider.focus_mode = Control.FOCUS_ALL
		slider.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_style_slider(slider)
		slider.value_changed.connect(func(value: float) -> void: _on_volume_changed(key, value))
		_sheet.add_child(slider)
		_sliders[key] = slider
		var percent := _label(_sheet, Vector2(728.0, row_y[index]), Vector2(78.0, 44.0))
		percent.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_percent_labels[key] = percent

	_rule(_sheet, 388.0)
	_fullscreen_label = _label(_sheet, Vector2(104.0, 406.0), Vector2(230.0, 52.0))
	_fullscreen_button = Button.new()
	_fullscreen_button.name = "FullscreenToggle"
	_fullscreen_button.toggle_mode = true
	_fullscreen_button.position = Vector2(350.0, 402.0)
	_fullscreen_button.custom_minimum_size = Vector2(0.0, 58.0)
	_fullscreen_button.focus_mode = Control.FOCUS_ALL
	_fullscreen_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_fullscreen_button.toggled.connect(_on_fullscreen_toggled)
	_sheet.add_child(_fullscreen_button)

	_language_label = _label(_sheet, Vector2(104.0, 480.0), Vector2(230.0, 52.0))
	var language_box := HBoxContainer.new()
	language_box.position = Vector2(350.0, 478.0)
	language_box.size = Vector2(480.0, 60.0)
	language_box.add_theme_constant_override("separation", ThemeTokens.SPACE_2)
	_sheet.add_child(language_box)
	for preference in ["auto", "zh_CN", "en"]:
		var button := Button.new()
		button.name = "Language_%s" % preference
		button.toggle_mode = true
		button.focus_mode = Control.FOCUS_ALL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.custom_minimum_size = Vector2(0.0, 56.0)
		button.pressed.connect(func() -> void: _select_language(preference))
		language_box.add_child(button)
		_language_buttons[preference] = button

	_rule(_sheet, 548.0)
	_hint_label = _label(_sheet, Vector2(104.0, 550.0), Vector2(520.0, 24.0))
	_status_label = _label(_sheet, Vector2(104.0, 548.0), Vector2(670.0, 28.0))
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var actions := HBoxContainer.new()
	actions.position = Vector2(104.0, 580.0)
	actions.size = Vector2(708.0, 66.0)
	actions.alignment = BoxContainer.ALIGNMENT_END
	actions.add_theme_constant_override("separation", ThemeTokens.SPACE_3)
	_sheet.add_child(actions)
	_reset_button = Button.new()
	_reset_button.name = "ResetProgressButton"
	_reset_button.focus_mode = Control.FOCUS_ALL
	_reset_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_reset_button.custom_minimum_size = Vector2(0.0, 64.0)
	_reset_button.pressed.connect(_open_confirmation)
	actions.add_child(_reset_button)
	_close_button = Button.new()
	_close_button.name = "CloseSettingsButton"
	_close_button.focus_mode = Control.FOCUS_ALL
	_close_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_close_button.custom_minimum_size = Vector2(0.0, 64.0)
	_close_button.pressed.connect(_request_close)
	actions.add_child(_close_button)


func _build_confirmation() -> void:
	_confirm_layer = Control.new()
	_confirm_layer.name = "ResetConfirmationLayer"
	_confirm_layer.position = Vector2.ZERO
	_confirm_layer.size = size
	_confirm_layer.mouse_filter = Control.MOUSE_FILTER_STOP
	_confirm_layer.z_index = 40
	add_child(_confirm_layer)
	var dim := ColorRect.new()
	dim.color = Color(ThemeTokens.NIGHT_DEEP, 0.68)
	dim.position = Vector2.ZERO
	dim.size = size
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_confirm_layer.add_child(dim)
	_confirm_sheet = NotebookSheet.new()
	_confirm_sheet.binding = NotebookSheet.Binding.NONE
	_confirm_sheet.position = Vector2(300.0, 170.0)
	_confirm_sheet.size = Vector2(680.0, 370.0)
	_confirm_layer.add_child(_confirm_sheet)
	var wax := TextureRect.new()
	wax.texture = load(ThemeTokens.UI_WAX_SEAL) as Texture2D
	wax.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wax.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	wax.position = Vector2(564.0, 44.0)
	wax.size = Vector2(76.0, 76.0)
	wax.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_confirm_sheet.add_child(wax)
	_confirm_title = _label(_confirm_sheet, Vector2(56.0, 54.0), Vector2(520.0, 58.0))
	_confirm_body = _label(_confirm_sheet, Vector2(58.0, 126.0), Vector2(564.0, 100.0))
	_confirm_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_confirm_body.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	var actions := HBoxContainer.new()
	actions.position = Vector2(58.0, 254.0)
	actions.size = Vector2(564.0, 66.0)
	actions.alignment = BoxContainer.ALIGNMENT_END
	actions.add_theme_constant_override("separation", ThemeTokens.SPACE_3)
	_confirm_sheet.add_child(actions)
	_confirm_no = Button.new()
	_confirm_no.name = "KeepProgressButton"
	_confirm_no.focus_mode = Control.FOCUS_ALL
	_confirm_no.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_confirm_no.custom_minimum_size = Vector2(0.0, 64.0)
	_confirm_no.pressed.connect(_cancel_confirmation)
	actions.add_child(_confirm_no)
	_confirm_yes = Button.new()
	_confirm_yes.name = "ConfirmResetButton"
	_confirm_yes.focus_mode = Control.FOCUS_ALL
	_confirm_yes.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	_confirm_yes.custom_minimum_size = Vector2(0.0, 64.0)
	_confirm_yes.pressed.connect(_confirm_reset)
	actions.add_child(_confirm_yes)
	_confirm_layer.visible = false


func _sync_controls_from_save() -> void:
	_syncing = true
	var settings: Dictionary = _app.get("saves").data["settings"]
	for row: Array in VOLUME_ROWS:
		var key := String(row[0])
		var value := clampf(float(settings[key]), 0.0, 1.0)
		(sliders_value(key)).set_value_no_signal(value)
	_fullscreen_value = bool(settings["fullscreen"])
	_fullscreen_button.set_pressed_no_signal(_fullscreen_value)
	_language_preference = String(settings["language"])
	_set_language_button_states()
	_syncing = false
	_refresh_dynamic_labels()


func sliders_value(key: String) -> HSlider:
	return _sliders[key] as HSlider


func _refresh_dynamic_labels() -> void:
	for row: Array in VOLUME_ROWS:
		var key := String(row[0])
		var percent := _percent_labels.get(key) as Label
		if percent != null:
			percent.text = "%d%%" % int(round(sliders_value(key).value * 100.0))
	if _fullscreen_button != null:
		_fullscreen_button.text = Loc.text("SETTINGS_ON" if _fullscreen_value else "SETTINGS_OFF")
		_fullscreen_button.size = _fullscreen_button.get_combined_minimum_size()
	if _status_label != null:
		_status_label.text = Loc.text(_status_key) if not _status_key.is_empty() else ""
		_status_label.add_theme_font_override("font", UiTheme.font_note(_locale_code))
		_status_label.add_theme_font_size_override("font_size", 13)
		_status_label.add_theme_color_override("font_color", ThemeTokens.WAX_RED if _status_key == "SETTINGS_READ_ONLY" else ThemeTokens.BRASS_DARK)
		_status_label.visible = not _status_key.is_empty()
		_hint_label.visible = _status_key.is_empty()


func _set_language_button_states() -> void:
	for preference: String in _language_buttons:
		(_language_buttons[preference] as Button).set_pressed_no_signal(preference == _language_preference)


func _on_volume_changed(setting_key: String, value: float) -> void:
	if _syncing:
		return
	if not _app.set_volume_setting(setting_key, value):
		_status_key = "SETTINGS_READ_ONLY"
	_refresh_dynamic_labels()
	settings_changed.emit()


func _on_fullscreen_toggled(enabled: bool) -> void:
	if _syncing:
		return
	if _app.set_fullscreen_setting(enabled):
		_fullscreen_value = enabled
	else:
		_fullscreen_value = not enabled
		_syncing = true
		_fullscreen_button.set_pressed_no_signal(_fullscreen_value)
		_syncing = false
		_status_key = "SETTINGS_READ_ONLY"
	_refresh_dynamic_labels()
	settings_changed.emit()


func _select_language(preference: String) -> void:
	if _syncing:
		return
	_language_preference = preference
	_set_language_button_states()
	Bootstrap.locale.set_preference(preference, true)
	settings_changed.emit()


func _open_confirmation() -> void:
	_confirm_open = true
	_confirm_layer.visible = true
	_confirm_no.grab_focus()


func _cancel_confirmation() -> void:
	_confirm_open = false
	_confirm_layer.visible = false
	_reset_button.grab_focus()


func _confirm_reset() -> void:
	if _app.get("saves").reset_progress():
		_status_key = "SETTINGS_RESET_DONE"
		progress_reset.emit()
	else:
		_status_key = "SETTINGS_READ_ONLY"
	_confirm_open = false
	_confirm_layer.visible = false
	_refresh_dynamic_labels()
	_reset_button.grab_focus()


func _request_close() -> void:
	visited_close()
	closed.emit()


func visited_close() -> void:
	# Main owns visibility/focus restoration; this hook keeps child widgets from
	# leaking focus while the dialog is hidden.
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("pause_game"):
		get_viewport().set_input_as_handled()
		if _confirm_open:
			_cancel_confirmation()
		else:
			_request_close()


func _master_slider() -> HSlider:
	return _sliders["master_volume"] as HSlider


func _rule(parent: Control, y: float) -> ColorRect:
	var line := ColorRect.new()
	line.color = Color(ThemeTokens.GOLD_OLD, 0.42)
	line.position = Vector2(108.0, y)
	line.size = Vector2(620.0, 1.0)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(line)
	return line


func _label(parent: Control, label_position: Vector2, label_size: Vector2) -> Label:
	var label := Label.new()
	label.position = label_position
	label.size = label_size
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(label)
	return label


func _style_slider(slider: HSlider) -> void:
	var track := StyleBoxFlat.new()
	track.bg_color = Color(ThemeTokens.STEEL_DARK, 0.34)
	track.border_color = Color(ThemeTokens.BRASS_DARK, 0.42)
	track.set_border_width_all(1)
	track.set_corner_radius_all(4)
	track.content_margin_top = 8.0
	track.content_margin_bottom = 8.0
	var filled := StyleBoxFlat.new()
	filled.bg_color = Color(ThemeTokens.BRASS, 0.88)
	filled.set_corner_radius_all(4)
	filled.content_margin_top = 8.0
	filled.content_margin_bottom = 8.0
	var focus := StyleBoxFlat.new()
	focus.bg_color = Color(0, 0, 0, 0)
	focus.border_color = ThemeTokens.GOLD_OLD
	focus.set_border_width_all(2)
	focus.set_corner_radius_all(9)
	focus.expand_margin_left = 5.0
	focus.expand_margin_right = 5.0
	focus.expand_margin_top = 4.0
	focus.expand_margin_bottom = 4.0
	slider.add_theme_stylebox_override("slider", track)
	slider.add_theme_stylebox_override("grabber_area", filled)
	slider.add_theme_stylebox_override("grabber_area_highlight", filled)
	slider.add_theme_stylebox_override("focus", focus)
	slider.add_theme_icon_override("grabber", _grabber_texture(false))
	slider.add_theme_icon_override("grabber_highlight", _grabber_texture(true))
	slider.add_theme_icon_override("grabber_disabled", _grabber_texture(false))


func _grabber_texture(highlight: bool) -> Texture2D:
	var gradient := Gradient.new()
	if highlight:
		gradient.colors = PackedColorArray([ThemeTokens.GOLD_LIGHT, ThemeTokens.GOLD, ThemeTokens.BRASS_DARK, Color(ThemeTokens.BRASS_DARK, 0.0)])
	else:
		gradient.colors = PackedColorArray([ThemeTokens.GOLD, ThemeTokens.BRASS, ThemeTokens.BRASS_DARK, Color(ThemeTokens.BRASS_DARK, 0.0)])
	gradient.offsets = PackedFloat32Array([0.0, 0.40, 0.82, 1.0])
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.width = 22
	texture.height = 22
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.42, 0.36)
	texture.fill_to = Vector2(1.0, 1.0)
	return texture
