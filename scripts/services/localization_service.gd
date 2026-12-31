extends Node

signal locale_changed(locale_code: String)

const SUPPORTED_LOCALES: Array[String] = ["zh_CN", "en"]
const PREFERENCES_PATH := "user://preferences.cfg"
const AUTO_SYSTEM := "auto"

var current_locale: String = "en"
var _runtime_override: String = ""


func _ready() -> void:
	_register_translations()
	_runtime_override = _read_runtime_locale_override()
	if not _runtime_override.is_empty():
		_apply_locale(_runtime_override)
		return
	var saved := _read_saved_locale()
	if saved in SUPPORTED_LOCALES:
		_apply_locale(saved)
	else:
		_apply_locale(_system_locale())


func text(key: String, values: Array = []) -> String:
	var translated: String = String(TranslationServer.translate(StringName(key)))
	if translated.is_empty() or translated == key:
		translated = key
	if not values.is_empty():
		return translated % values
	return translated


func set_locale(locale_code: String, persist: bool = true) -> void:
	if locale_code not in SUPPORTED_LOCALES:
		push_warning("Unsupported locale requested: %s" % locale_code)
		return
	_apply_locale(locale_code)
	if persist and _runtime_override.is_empty():
		_write_saved_locale(locale_code)


func toggle_locale() -> void:
	set_locale("en" if current_locale.begins_with("zh") else "zh_CN")


func text_in(locale_code: String, key: String) -> String:
	var translations := _load_translations()
	for translation in translations:
		if String(translation.locale).begins_with(locale_code):
			var found: String = String(translation.get_message(StringName(key)))
			if not found.is_empty():
				return found
	return key


func _apply_locale(locale_code: String) -> void:
	current_locale = locale_code
	TranslationServer.set_locale(locale_code)
	locale_changed.emit(locale_code)


func _register_translations() -> void:
	for translation in _load_translations():
		TranslationServer.add_translation(translation)


func _load_translations() -> Array[Translation]:
	var loaded: Array[Translation] = []
	for locale_code in SUPPORTED_LOCALES:
		var path := "res://locale/translations.%s.translation" % locale_code
		if ResourceLoader.exists(path):
			var resource: Resource = load(path)
			if resource is Translation:
				loaded.append(resource)
	return loaded


func _system_locale() -> String:
	var language := OS.get_locale_language().to_lower()
	return "zh_CN" if language.begins_with("zh") else "en"


func _read_runtime_locale_override() -> String:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--locale="):
			var requested := argument.trim_prefix("--locale=")
			if requested in SUPPORTED_LOCALES:
				return requested
	return ""


func _read_saved_locale() -> String:
	var config := ConfigFile.new()
	if config.load(PREFERENCES_PATH) != OK:
		return ""
	return String(config.get_value("locale", "selected", ""))


func _write_saved_locale(locale_code: String) -> void:
	var config := ConfigFile.new()
	config.load(PREFERENCES_PATH)
	config.set_value("locale", "selected", locale_code)
	var save_error := config.save(PREFERENCES_PATH)
	if save_error != OK:
		push_warning("Could not save locale preference: %s" % error_string(save_error))
