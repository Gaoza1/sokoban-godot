extends Node

var catalog: LevelCatalog
var saves: SaveService
var audio: AudioDirector
var initialized: bool = false
var save_root_override: String = ""
var ephemeral_storage: bool = false
var fullscreen_active: bool = false
var _windowed_size: Vector2i = Vector2i(1280, 720)
var _windowed_position: Vector2i = Vector2i.ZERO
var _has_windowed_geometry: bool = false


func _ready() -> void:
	if "--script" in OS.get_cmdline_args():
		# Unit/integration scripts own their temporary storage explicitly.
		return
	catalog = LevelCatalog.new()
	var catalog_ok := catalog.load_default()
	if not catalog_ok:
		push_error("Level catalog failed: %s" % ", ".join(catalog.errors))
	save_root_override = _argument_value("--save-root=")
	var root_path := save_root_override if not save_root_override.is_empty() else "user://"
	if save_root_override.is_empty() and _uses_isolated_cli_storage():
		ephemeral_storage = true
		root_path = OS.get_temp_dir().path_join("sokoban_cli_runtime_%d" % OS.get_process_id())
	saves = SaveService.new(root_path, catalog.ids())
	saves.load_save()
	audio = AudioDirector.new()
	audio.name = "AudioDirector"
	add_child(audio)
	audio.apply_settings(saves.data.get("settings", {}))
	audio.start_music()
	apply_fullscreen(bool(saves.get_setting("fullscreen")))
	initialized = true
	print("APP_CONTEXT_READY levels=%d save_root=%s save_notice=%s read_only=%s language=%s" % [
		catalog.count(), saves.storage_root, String(saves.startup_notice), str(saves.read_only), String(saves.get_setting("language"))
	])


func _argument_value(prefix: String) -> String:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with(prefix):
			return argument.trim_prefix(prefix)
	return ""


func _uses_isolated_cli_storage() -> bool:
	for argument in OS.get_cmdline_user_args():
		if argument in ["--smoke", "--smoke-locale-toggle", "--smoke-m3", "--verify-fullscreen"] or argument.begins_with("--capture=") or argument.begins_with("--capture-m3=") or argument.begins_with("--style-frame="):
			return true
	return false


func apply_fullscreen(enabled: bool) -> bool:
	if DisplayServer.get_name() == "headless":
		fullscreen_active = enabled
		return true
	var mode := DisplayServer.window_get_mode()
	var currently_fullscreen := mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	if enabled == currently_fullscreen:
		fullscreen_active = enabled
		return true
	if enabled:
		if not _has_windowed_geometry:
			_windowed_size = DisplayServer.window_get_size()
			_windowed_position = DisplayServer.window_get_position()
			_has_windowed_geometry = true
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		if _has_windowed_geometry:
			DisplayServer.window_set_size(_windowed_size)
			DisplayServer.window_set_position(_windowed_position)
	fullscreen_active = enabled
	return true


func set_fullscreen_setting(enabled: bool) -> bool:
	if not saves.set_setting("fullscreen", enabled):
		return false
	apply_fullscreen(enabled)
	return true


func set_volume_setting(setting_key: String, linear_value: float) -> bool:
	if setting_key not in ["master_volume", "music_volume", "sfx_volume"]:
		return false
	if not saves.set_setting(setting_key, clampf(linear_value, 0.0, 1.0)):
		return false
	audio.apply_settings(saves.data["settings"])
	return true


func cleanup_ephemeral_storage() -> void:
	if not ephemeral_storage or saves == null:
		return
	var directory := DirAccess.open(saves.storage_root)
	if directory != null:
		for filename in DirAccess.get_files_at(saves.storage_root):
			DirAccess.remove_absolute(saves.storage_root.path_join(filename))
	DirAccess.remove_absolute(saves.storage_root)
	ephemeral_storage = false
