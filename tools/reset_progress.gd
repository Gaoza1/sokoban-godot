extends SceneTree

# Explicit user-invoked maintenance command. It never runs automatically.
#   godot --headless --path . --script res://tools/reset_progress.gd
# Optional isolated root after `--`: --save-root=C:/temp/profile


func _init() -> void:
	var catalog := LevelCatalog.new()
	if not catalog.load_default():
		print("RESET_FAILED catalog=%s" % ", ".join(catalog.errors))
		quit(1)
		return
	var root_path := "user://"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--save-root="):
			root_path = argument.trim_prefix("--save-root=")
	var service := SaveService.new(root_path, catalog.ids())
	if not service.load_save():
		print("RESET_FAILED reason=%s notice=%s read_only=%s" % [service.last_error, String(service.startup_notice), str(service.read_only)])
		quit(1)
		return
	var before := service.completed_count()
	if not service.reset_progress():
		print("RESET_FAILED reason=%s" % service.last_error)
		quit(1)
		return
	print("RESET_OK root=%s completed_before=%d completed_after=%d settings_preserved=%s custom_preserved=%s" % [
		service.storage_root, before, service.completed_count(), str(service.get_setting("language") != null),
		str(service.data["progress"]["custom_best_steps"].size() >= 0 and service.data.get("custom_order", []).size() >= 0)
	])
	quit(0)
