class_name SaveService
extends RefCounted

const SAVE_FILENAME := "save.json"
const TEMP_FILENAME := "save.json.tmp"
const BACKUP_FILENAME := "save.json.bak"
const LEGACY_PREFERENCES := "preferences.cfg"
const DEFAULT_FIXTURE_IDS: Array[String] = ["builtin_001", "builtin_002", "builtin_003"]

var storage_root: String
var level_ids: Array[String] = []
var data: Dictionary = {}
var read_only: bool = false
var startup_notice: StringName = &""
var last_error: String = ""
var migrated_legacy_locale: bool = false
var legacy_archive_path: String = ""
var corrupt_archive_path: String = ""
var restored_from_backup: bool = false
var normalized_on_load: bool = false


func _init(root_path: String = "user://", ordered_level_ids: Array[String] = []) -> void:
	storage_root = ProjectSettings.globalize_path(root_path).simplify_path()
	level_ids = ordered_level_ids.duplicate()
	if level_ids.is_empty():
		level_ids = DEFAULT_FIXTURE_IDS.duplicate()


func load_save() -> bool:
	read_only = false
	last_error = ""
	startup_notice = &""
	migrated_legacy_locale = false
	legacy_archive_path = ""
	corrupt_archive_path = ""
	restored_from_backup = false
	normalized_on_load = false
	data = SaveSchema.default_data()
	var mkdir_error := DirAccess.make_dir_recursive_absolute(storage_root)
	if mkdir_error != OK and mkdir_error != ERR_ALREADY_EXISTS:
		last_error = "ERR_CREATE_STORAGE:%s" % error_string(mkdir_error)
		read_only = true
		startup_notice = &"storage_unavailable"
		return false

	var official_path := _official_path()
	var official_exists := FileAccess.file_exists(official_path)
	if official_exists:
		var official_result := _inspect_file(official_path)
		if bool(official_result.get("future", false)):
			# Future saves are never renamed, overwritten, or normalized.
			read_only = true
			startup_notice = &"future_version"
			data = SaveSchema.default_data()
			return false
		if bool(official_result.get("ok", false)):
			data = _normalize_loaded(official_result["data"])
			_archive_legacy_if_present()
			if normalized_on_load:
				_persist()
			return true
		_archive_corrupt(official_path)
	else:
		# A complete stale .tmp is intentionally not applied automatically. The
		# last committed save (or its .bak) is the authoritative recovery source.
		pass

	var backup_result := _inspect_file(_backup_path())
	if bool(backup_result.get("ok", false)):
		data = _normalize_loaded(backup_result["data"])
		restored_from_backup = true
		startup_notice = &"backup_recovered"
		_direct_write(official_path, _serialize(data))
		_archive_legacy_if_present()
		return true

	var legacy_locale := _read_legacy_locale()
	data = SaveSchema.default_data()
	if not legacy_locale.is_empty():
		data["settings"]["language"] = legacy_locale
		migrated_legacy_locale = true
		_archive_legacy_if_present()
	var persisted := _persist()
	if not persisted:
		read_only = true
		return false
	if official_exists:
		startup_notice = &"corrupt_default"
	elif migrated_legacy_locale:
		startup_notice = &"locale_migrated"
	return true


func get_setting(key: String) -> Variant:
	if data.is_empty():
		return null
	return (data["settings"] as Dictionary).get(key)


func set_setting(key: String, value: Variant) -> bool:
	if read_only or data.is_empty():
		last_error = "ERR_READ_ONLY"
		return false
	var candidate := data.duplicate(true)
	if not (candidate["settings"] as Dictionary).has(key):
		last_error = "ERR_UNKNOWN_SETTING:%s" % key
		return false
	candidate["settings"][key] = value
	var validation := SaveSchema.validate(candidate, level_ids)
	if not bool(validation["ok"]):
		last_error = ",".join(validation["errors"])
		return false
	return _commit(candidate)


func set_language(locale_code: String) -> bool:
	return set_setting("language", locale_code)


func is_unlocked(level_id: String) -> bool:
	var index := level_ids.find(level_id)
	return index >= 0 and index < int((data["progress"] as Dictionary)["unlocked_level"])


func is_completed(level_id: String) -> bool:
	return level_id in (data["progress"]["completed"] as Array)


func best_steps(level_id: String) -> int:
	var best: Dictionary = data["progress"]["best_steps"]
	return int(best.get(level_id, 0))


func next_playable_level() -> String:
	if data.is_empty():
		return ""
	for level_id in level_ids:
		if is_unlocked(level_id) and not is_completed(level_id):
			return level_id
	return ""


func completed_count() -> int:
	return (data["progress"]["completed"] as Array).size()


func record_completion(level_id: String, steps: int) -> Dictionary:
	if read_only or data.is_empty():
		last_error = "ERR_READ_ONLY"
		return _record_failure(level_id, steps, "read_only")
	var index := level_ids.find(level_id)
	if index < 0 or steps <= 0:
		last_error = "ERR_INVALID_COMPLETION"
		return _record_failure(level_id, steps, "invalid")
	var progress: Dictionary = data["progress"]
	var completed: Array = progress["completed"]
	var previous_best := best_steps(level_id)
	if level_id in completed:
		if steps >= previous_best:
			return {
				"accepted": true, "new_best": false, "best_steps": previous_best,
				"next_level_id": next_playable_level(), "unlocked_next": false, "read_only": false
			}
		var candidate_replay := data.duplicate(true)
		candidate_replay["progress"]["best_steps"][level_id] = steps
		if not _commit(candidate_replay):
			return _record_failure(level_id, steps, "write_failed")
		var next_after_replay := level_ids[index + 1] if index + 1 < level_ids.size() else ""
		var replay_next_unlocked := not next_after_replay.is_empty() and is_unlocked(next_after_replay)
		return {
			"accepted": true, "new_best": true, "best_steps": steps,
			"next_level_id": next_after_replay if replay_next_unlocked else "",
			"unlocked_next": replay_next_unlocked, "read_only": false
		}
	if index != completed.size():
		last_error = "ERR_LEVEL_LOCKED_OR_OUT_OF_ORDER"
		return _record_failure(level_id, steps, "locked")

	var candidate := data.duplicate(true)
	var candidate_progress: Dictionary = candidate["progress"]
	candidate_progress["completed"].append(level_id)
	candidate_progress["best_steps"][level_id] = steps
	candidate_progress["unlocked_level"] = clampi(maxi(int(candidate_progress["unlocked_level"]), index + 2), 1, level_ids.size())
	if not _commit(candidate):
		return _record_failure(level_id, steps, "write_failed")
	var next_level_id := level_ids[index + 1] if index + 1 < level_ids.size() else ""
	return {
		"accepted": true, "new_best": true, "best_steps": steps,
		"next_level_id": next_level_id, "unlocked_next": not next_level_id.is_empty(),
		"read_only": false
	}


func reset_progress() -> bool:
	if read_only or data.is_empty():
		last_error = "ERR_READ_ONLY"
		return false
	var candidate := data.duplicate(true)
	candidate["progress"]["unlocked_level"] = 1
	candidate["progress"]["completed"] = []
	candidate["progress"]["best_steps"] = {}
	# Settings, custom_best_steps and custom_order are deliberately preserved.
	return _commit(candidate)


func snapshot() -> Dictionary:
	return data.duplicate(true)


func _commit(candidate: Dictionary) -> bool:
	var validation := SaveSchema.validate(candidate, level_ids)
	if not bool(validation.get("ok", false)):
		last_error = ",".join(validation.get("errors", []))
		return false
	var previous := data
	data = candidate
	if _persist():
		return true
	data = previous
	return false


func _record_failure(level_id: String, steps: int, reason: String) -> Dictionary:
	return {
		"accepted": false, "new_best": false, "best_steps": best_steps(level_id),
		"next_level_id": "", "unlocked_next": false, "read_only": read_only,
		"reason": reason, "attempted_steps": steps
	}


func _normalize_loaded(loaded: Dictionary) -> Dictionary:
	var normalized := loaded.duplicate(true)
	var completed_size: int = (normalized["progress"]["completed"] as Array).size()
	var minimum_unlocked := clampi(completed_size + 1, 1, level_ids.size())
	if int(normalized["progress"]["unlocked_level"]) < minimum_unlocked:
		normalized["progress"]["unlocked_level"] = minimum_unlocked
		normalized_on_load = true
	return normalized


func _inspect_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok": false, "future": false, "errors": ["ERR_FILE_NOT_FOUND"]}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {"ok": false, "future": false, "errors": ["ERR_FILE_OPEN"]}
	var text := file.get_as_text()
	file.close()
	return _inspect_text(text)


func _inspect_text(text: String) -> Dictionary:
	var parser := JSON.new()
	if parser.parse(text) != OK or typeof(parser.data) != TYPE_DICTIONARY:
		return {"ok": false, "future": false, "errors": ["ERR_JSON"]}
	var parsed: Dictionary = parser.data
	var validation := SaveSchema.validate(parsed, level_ids)
	validation["data"] = parsed
	return validation


func _persist() -> bool:
	if read_only:
		last_error = "ERR_READ_ONLY"
		return false
	var text := _serialize(data)
	var tmp_path := _path(TEMP_FILENAME)
	if not _direct_write(tmp_path, text):
		return false
	var official_path := _official_path()
	var backup_path := _backup_path()
	var had_official := FileAccess.file_exists(official_path)
	if had_official:
		if FileAccess.file_exists(backup_path):
			DirAccess.remove_absolute(backup_path)
		var backup_error := DirAccess.rename_absolute(official_path, backup_path)
		if backup_error != OK:
			last_error = "ERR_BACKUP_RENAME:%s" % error_string(backup_error)
			DirAccess.remove_absolute(tmp_path)
			return false
	var replace_error := DirAccess.rename_absolute(tmp_path, official_path)
	if replace_error != OK:
		last_error = "ERR_REPLACE:%s" % error_string(replace_error)
		if had_official and FileAccess.file_exists(backup_path):
			DirAccess.rename_absolute(backup_path, official_path)
		return false
	return true


func _direct_write(path: String, text: String) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		last_error = "ERR_WRITE_OPEN:%s" % error_string(FileAccess.get_open_error())
		return false
	file.store_string(text)
	file.flush()
	var write_error := file.get_error()
	file.close()
	if write_error != OK:
		last_error = "ERR_WRITE:%s" % error_string(write_error)
		return false
	return true


func _serialize(value: Dictionary) -> String:
	return JSON.stringify(value, "  ") + "\n"


func _archive_corrupt(official_path: String) -> void:
	var stamp := str(int(Time.get_unix_time_from_system() * 1000.0))
	var target := _path("save.json.corrupt-%s" % stamp)
	var suffix := 1
	while FileAccess.file_exists(target):
		target = _path("save.json.corrupt-%s-%d" % [stamp, suffix])
		suffix += 1
	if DirAccess.rename_absolute(official_path, target) == OK:
		corrupt_archive_path = target
	else:
		# Keep a recoverable byte-for-byte copy if rename is unavailable.
		var bytes := FileAccess.get_file_as_bytes(official_path)
		var file := FileAccess.open(target, FileAccess.WRITE)
		if file != null:
			file.store_buffer(bytes)
			file.close()
			corrupt_archive_path = target
			DirAccess.remove_absolute(official_path)


func _read_legacy_locale() -> String:
	var legacy_path := _path(LEGACY_PREFERENCES)
	if not FileAccess.file_exists(legacy_path):
		return ""
	var config := ConfigFile.new()
	if config.load(legacy_path) != OK:
		return ""
	var selected := String(config.get_value("locale", "selected", ""))
	return selected if selected in ["zh_CN", "en"] else ""


func _archive_legacy_if_present() -> void:
	var legacy_path := _path(LEGACY_PREFERENCES)
	if not FileAccess.file_exists(legacy_path):
		return
	var target := _path("preferences.cfg.migrated")
	var suffix := 1
	while FileAccess.file_exists(target):
		target = _path("preferences.cfg.migrated-%d" % suffix)
		suffix += 1
	if DirAccess.rename_absolute(legacy_path, target) == OK:
		legacy_archive_path = target


func _official_path() -> String:
	return _path(SAVE_FILENAME)


func _backup_path() -> String:
	return _path(BACKUP_FILENAME)


func _path(filename: String) -> String:
	return storage_root.path_join(filename).simplify_path()
