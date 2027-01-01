extends Control

const GAMEPLAY_SCENE := preload("res://scenes/game/gameplay.tscn")
const TRANSITION_OUT := 0.11
const TRANSITION_IN := 0.13

var _gameplay: GameplayController
var _desk: DeskBackdrop
var _gaslamp: ColorRect
var _rain: ColorRect
var _fade: ColorRect
var _style_frame: Control
var _settings_dialog: SettingsDialog
var _settings_return_focus: Control
var _capture_driver: RefCounted
var _current_screen: Control
var _current_route: StringName = &""
var _transitioning: bool = false
var _route_count: int = 0
var _rejected_transition_requests: int = 0
var _fade_tween: Tween
var _app: Node


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var locale_code := String(Bootstrap.locale.current_locale)
	theme = UiTheme.build(locale_code)
	_app = get_node("/root/AppContext")
	_build_atmosphere()
	_build_fade()
	Bootstrap.locale.locale_changed.connect(_on_locale_changed)
	var user_args := OS.get_cmdline_user_args()
	if not _argument_value(user_args, "--style-frame=").is_empty():
		_show_style_frame()
	else:
		_build_settings_dialog()
		_install_screen(&"splash", {})
	print("MAIN_READY locale=%s viewport=%dx%d route=%s args=%s" % [locale_code, int(size.x), int(size.y), String(_current_route), str(user_args)])
	if _has_cli_work(user_args):
		call_deferred("_run_cli", user_args)


func navigate(route: StringName, payload: Dictionary = {}) -> bool:
	if _transitioning:
		_rejected_transition_requests += 1
		return false
	_transitioning = true
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	if _fade_tween != null and _fade_tween.is_valid():
		_fade_tween.kill()
	var old_screen := _current_screen
	if old_screen != null and is_instance_valid(old_screen):
		old_screen.process_mode = Node.PROCESS_MODE_DISABLED
		old_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade_tween = create_tween()
	_fade_tween.tween_property(_fade, "color:a", 1.0, TRANSITION_OUT).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await _fade_tween.finished
	if not is_inside_tree():
		return false
	_install_screen(route, payload)
	await get_tree().process_frame
	_fade_tween = create_tween()
	_fade_tween.tween_property(_fade, "color:a", 0.0, TRANSITION_IN).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await _fade_tween.finished
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_transitioning = false
	return true


func is_transitioning() -> bool:
	return _transitioning


func current_route() -> StringName:
	return _current_route


func current_screen() -> Control:
	return _current_screen


func route_count() -> int:
	return _route_count


func rejected_transition_requests() -> int:
	return _rejected_transition_requests


func current_gameplay() -> GameplayController:
	return _gameplay


func settings_dialog() -> SettingsDialog:
	return _settings_dialog


func is_settings_open() -> bool:
	return _settings_dialog != null and _settings_dialog.visible


func _install_screen(route: StringName, payload: Dictionary) -> void:
	if _current_screen != null and is_instance_valid(_current_screen):
		_current_screen.visible = false
		_current_screen.process_mode = Node.PROCESS_MODE_DISABLED
		_current_screen.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_current_screen.queue_free()
	_current_screen = null
	_gameplay = null
	var screen: Control
	match route:
		&"splash":
			var splash := SplashScreen.new()
			splash.finished.connect(_on_splash_finished)
			screen = splash
		&"main_menu":
			var menu := MainMenuScreen.new()
			menu.continue_requested.connect(_on_menu_continue)
			menu.select_requested.connect(func() -> void: navigate(&"level_select", {}))
			menu.settings_requested.connect(_open_settings)
			menu.quit_requested.connect(_quit_application)
			screen = menu
		&"level_select":
			var select_screen := LevelSelectScreen.new()
			select_screen.back_requested.connect(func() -> void: navigate(&"main_menu", {}))
			select_screen.level_chosen.connect(func(level_id: String) -> void: navigate(&"gameplay", {"level_id": level_id}))
			screen = select_screen
		&"gameplay":
			var requested := String(payload.get("level_id", _app.get("saves").next_playable_level()))
			if requested.is_empty():
				requested = String(_app.get("catalog").ids()[0])
			var game: GameplayController = GAMEPLAY_SCENE.instantiate()
			game.configure(requested, _app)
			game.navigate_requested.connect(_on_game_navigate)
			game.settings_requested.connect(_open_settings)
			_gameplay = game
			screen = game
		_:
			push_error("Unknown route: %s" % String(route))
			return
	screen.name = "Screen_%s" % String(route)
	screen.z_index = 4
	_current_screen = screen
	_current_route = route
	_route_count += 1
	add_child(screen)


func _on_splash_finished() -> void:
	if _current_route == &"splash":
		navigate(&"main_menu", {})


func _on_menu_continue() -> void:
	var next_level := String(_app.get("saves").next_playable_level())
	if next_level.is_empty():
		navigate(&"level_select", {})
	else:
		navigate(&"gameplay", {"level_id": next_level})


func _on_game_navigate(route: StringName, payload: Dictionary) -> void:
	navigate(route, payload)


func _build_settings_dialog() -> void:
	_settings_dialog = preload("res://scenes/ui/settings_dialog.tscn").instantiate()
	_settings_dialog.name = "SettingsDialog"
	_settings_dialog.z_index = 90
	add_child(_settings_dialog)
	_settings_dialog.closed.connect(_on_settings_closed)


func _open_settings() -> void:
	if _settings_dialog == null or _settings_dialog.visible or _transitioning:
		return
	var focus_owner := get_viewport().gui_get_focus_owner()
	if focus_owner is Control:
		_settings_return_focus = focus_owner as Control
	else:
		_settings_return_focus = null
	if _current_screen != null:
		_current_screen.process_mode = Node.PROCESS_MODE_DISABLED
	_settings_dialog.open(String(Bootstrap.locale.current_locale))


func _on_settings_closed() -> void:
	if _settings_dialog != null:
		_settings_dialog.close()
	if _current_screen != null and is_instance_valid(_current_screen):
		_current_screen.process_mode = Node.PROCESS_MODE_INHERIT
	call_deferred("_restore_settings_focus")


func _restore_settings_focus() -> void:
	if _settings_return_focus != null and is_instance_valid(_settings_return_focus) and _settings_return_focus.is_visible_in_tree():
		_settings_return_focus.grab_focus()
	elif _current_screen is MainMenuScreen:
		(_current_screen as MainMenuScreen)._focus_primary()
	elif _current_screen is GameplayController and (_current_screen as GameplayController).pause_overlay.visible:
		(_current_screen as GameplayController).pause_overlay._resume_button.grab_focus()
	_settings_return_focus = null


func _quit_application() -> void:
	if _app != null and _app.get("audio") != null:
		_app.get("audio").shutdown()
	get_tree().quit(0)


func _build_atmosphere() -> void:
	_desk = DeskBackdrop.new()
	_desk.name = "GaslampDeskBackdrop"
	add_child(_desk)

	_gaslamp = ColorRect.new()
	_gaslamp.name = "GaslampRadialGlow"
	_gaslamp.color = Color.WHITE
	_gaslamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gaslamp.material = UiTheme.make_overlay_material(ThemeTokens.SHADER_GASLAMP)
	add_child(_gaslamp)
	_gaslamp.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_rain = ColorRect.new()
	_rain.name = "RainVeil"
	_rain.color = Color.WHITE
	_rain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rain_material := UiTheme.make_overlay_material(ThemeTokens.SHADER_RAIN)
	rain_material.set_shader_parameter("intensity", ThemeTokens.RAIN_ALPHA)
	_rain.material = rain_material
	add_child(_rain)
	_rain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _build_fade() -> void:
	_fade = ColorRect.new()
	_fade.name = "RouteTransitionFade"
	_fade.color = Color(ThemeTokens.NIGHT_DEEP, 0.0)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.z_index = 100
	add_child(_fade)
	_fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _on_locale_changed(locale_code: String) -> void:
	theme = UiTheme.build(locale_code)
	if _style_frame != null:
		_style_frame.retranslate(locale_code)


func _show_style_frame() -> void:
	var script: Script = load("res://scripts/ui/style_frame.gd")
	_style_frame = Control.new()
	_style_frame.set_script(script)
	_style_frame.name = "StyleFrame"
	add_child(_style_frame)
	_style_frame.setup(String(Bootstrap.locale.current_locale))


func _has_cli_work(arguments: PackedStringArray) -> bool:
	for argument in arguments:
		if argument in ["--smoke", "--smoke-locale-toggle", "--smoke-m3", "--verify-fullscreen"] or argument.begins_with("--capture=") or argument.begins_with("--capture-m3=") or argument.begins_with("--style-frame="):
			return true
	return false


func _run_cli(arguments: PackedStringArray) -> void:
	_capture_driver = load("res://tools/capture_screenshots.gd").new()
	_capture_driver.run(self, arguments)


static func _argument_value(arguments: PackedStringArray, prefix: String) -> String:
	for argument in arguments:
		if argument.begins_with(prefix):
			return argument.trim_prefix(prefix)
	return ""
