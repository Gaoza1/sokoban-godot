extends Node

var catalog: LevelCatalog
var saves: SaveService
var audio: AudioDirector
var initialized: bool = false
var save_root_override: String = ""
var ephemeral_storage: bool = false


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
	audio.start_music()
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
		if argument in ["--smoke", "--smoke-locale-toggle"] or argument.begins_with("--capture=") or argument.begins_with("--style-frame="):
			return true
	return false


func cleanup_ephemeral_storage() -> void:
	if not ephemeral_storage or saves == null:
		return
	var directory := DirAccess.open(saves.storage_root)
	if directory != null:
		for filename in DirAccess.get_files_at(saves.storage_root):
			DirAccess.remove_absolute(saves.storage_root.path_join(filename))
	DirAccess.remove_absolute(saves.storage_root)
	ephemeral_storage = false
