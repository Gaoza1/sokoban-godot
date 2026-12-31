extends Control

var _gameplay: GameplayController
var _desk: DeskBackdrop
var _gaslamp: ColorRect
var _rain: ColorRect
var _style_frame: Control
var _capture_driver: RefCounted


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var locale_code := String(Bootstrap.locale.current_locale)
	theme = UiTheme.build(locale_code)
	_build_atmosphere()
	var user_args := OS.get_cmdline_user_args()
	if _argument_value(user_args, "--style-frame=") != "":
		_show_style_frame()
	else:
		_gameplay = preload("res://scenes/game/gameplay.tscn").instantiate()
		_gameplay.name = "Gameplay"
		add_child(_gameplay)
	Bootstrap.locale.locale_changed.connect(_on_locale_changed)
	print("MAIN_READY locale=%s viewport=%dx%d args=%s" % [locale_code, int(size.x), int(size.y), str(user_args)])
	if _has_cli_work(user_args):
		call_deferred("_run_cli", user_args)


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
		if argument == "--smoke" or argument.begins_with("--capture=") or argument.begins_with("--style-frame="):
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
