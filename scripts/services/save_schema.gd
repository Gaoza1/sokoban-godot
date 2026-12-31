class_name SaveSchema
extends RefCounted

const CURRENT_VERSION := 1
const VALID_LANGUAGES: Array[String] = ["auto", "zh_CN", "en"]
const VOLUME_DEFAULTS := {
	"master_volume": 0.8,
	"music_volume": 0.55,
	"sfx_volume": 0.75
}


static func default_data() -> Dictionary:
	return {
		"schema_version": CURRENT_VERSION,
		"settings": {
			"language": "auto",
			"master_volume": 0.8,
			"music_volume": 0.55,
			"sfx_volume": 0.75,
			"fullscreen": false
		},
		"progress": {
			"unlocked_level": 1,
			"completed": [],
			"best_steps": {},
			"custom_best_steps": {}
		},
		"custom_order": []
	}


static func validate(data: Dictionary, level_ids: Array[String]) -> Dictionary:
	var errors: Array[String] = []
	var version: Variant = data.get("schema_version", null)
	if not is_integral(version):
		errors.append("ERR_SCHEMA_VERSION")
	elif int(version) > CURRENT_VERSION:
		return {"ok": false, "future": true, "errors": ["ERR_FUTURE_VERSION"]}
	elif int(version) != CURRENT_VERSION:
		errors.append("ERR_SCHEMA_VERSION")

	var settings: Variant = data.get("settings", null)
	if typeof(settings) != TYPE_DICTIONARY:
		errors.append("ERR_SETTINGS_TYPE")
	else:
		_validate_settings(settings, errors)

	var progress: Variant = data.get("progress", null)
	if typeof(progress) != TYPE_DICTIONARY:
		errors.append("ERR_PROGRESS_TYPE")
	else:
		_validate_progress(progress, level_ids, errors)

	var custom_order: Variant = data.get("custom_order", null)
	if typeof(custom_order) != TYPE_ARRAY:
		errors.append("ERR_CUSTOM_ORDER_TYPE")
	else:
		var seen_custom: Dictionary = {}
		for value: Variant in custom_order:
			if typeof(value) != TYPE_STRING or String(value).is_empty() or seen_custom.has(value):
				errors.append("ERR_CUSTOM_ORDER_ENTRY")
				break
			seen_custom[value] = true

	return {"ok": errors.is_empty(), "future": false, "errors": errors}


static func _validate_settings(settings_value: Variant, errors: Array[String]) -> void:
	var settings: Dictionary = settings_value
	var language: Variant = settings.get("language", null)
	if typeof(language) != TYPE_STRING or String(language) not in VALID_LANGUAGES:
		errors.append("ERR_SETTING_LANGUAGE")
	for key in VOLUME_DEFAULTS:
		var volume: Variant = settings.get(key, null)
		if not is_number(volume) or float(volume) < 0.0 or float(volume) > 1.0:
			errors.append("ERR_SETTING_VOLUME:%s" % key)
	if typeof(settings.get("fullscreen", null)) != TYPE_BOOL:
		errors.append("ERR_SETTING_FULLSCREEN")


static func _validate_progress(progress_value: Variant, level_ids: Array[String], errors: Array[String]) -> void:
	var progress: Dictionary = progress_value
	var level_count := level_ids.size()
	var unlocked: Variant = progress.get("unlocked_level", null)
	if not is_integral(unlocked) or int(unlocked) < 1 or int(unlocked) > maxi(level_count, 1):
		errors.append("ERR_UNLOCKED_LEVEL")

	var completed_value: Variant = progress.get("completed", null)
	var completed: Array = []
	if typeof(completed_value) != TYPE_ARRAY:
		errors.append("ERR_COMPLETED_TYPE")
	else:
		completed = completed_value
		for index in range(completed.size()):
			var value: Variant = completed[index]
			if typeof(value) != TYPE_STRING or String(value) not in level_ids:
				errors.append("ERR_COMPLETED_ENTRY")
				break
			if index >= level_ids.size() or String(value) != level_ids[index]:
				errors.append("ERR_COMPLETED_SEQUENCE")
				break

	var best_value: Variant = progress.get("best_steps", null)
	if typeof(best_value) != TYPE_DICTIONARY:
		errors.append("ERR_BEST_STEPS_TYPE")
	else:
		var best: Dictionary = best_value
		if best.size() != completed.size():
			errors.append("ERR_COMPLETED_BEST_MISMATCH")
		for completed_id: Variant in completed:
			var key := String(completed_id)
			if not best.has(key) or not is_integral(best.get(key)) or int(best.get(key)) <= 0:
				errors.append("ERR_BEST_STEPS_ENTRY:%s" % key)
		for key_variant: Variant in best:
			if String(key_variant) not in completed:
				errors.append("ERR_BEST_STEPS_ORPHAN:%s" % String(key_variant))
		if best.size() == completed.size() and not errors.has("ERR_COMPLETED_BEST_MISMATCH"):
			for key_variant: Variant in best:
				if not is_integral(best[key_variant]) or int(best[key_variant]) <= 0:
					errors.append("ERR_BEST_STEPS_VALUE")
					break

	var custom_best: Variant = progress.get("custom_best_steps", null)
	if typeof(custom_best) != TYPE_DICTIONARY:
		errors.append("ERR_CUSTOM_BEST_TYPE")
	else:
		for key_variant: Variant in custom_best:
			if typeof(key_variant) != TYPE_STRING or String(key_variant).is_empty() or not is_integral(custom_best[key_variant]) or int(custom_best[key_variant]) <= 0:
				errors.append("ERR_CUSTOM_BEST_ENTRY")
				break


static func is_integral(value: Variant) -> bool:
	match typeof(value):
		TYPE_INT:
			return true
		TYPE_FLOAT:
			var number: float = value
			return is_finite(number) and is_equal_approx(number, floor(number))
		_:
			return false


static func is_number(value: Variant) -> bool:
	return typeof(value) == TYPE_INT or (typeof(value) == TYPE_FLOAT and is_finite(float(value)))
