extends RefCounted

static var _counter: int = 0


static func create(label: String) -> String:
	_counter += 1
	var base := OS.get_temp_dir().path_join("sokoban_m2_tests")
	var unique := "%s_%d_%d_%d" % [label, int(Time.get_unix_time_from_system() * 1000.0), OS.get_process_id(), _counter]
	var path := base.path_join(unique).simplify_path()
	DirAccess.make_dir_recursive_absolute(path)
	return path


static func cleanup(path: String) -> void:
	var safe_base := OS.get_temp_dir().path_join("sokoban_m2_tests").simplify_path()
	var normalized := path.simplify_path()
	if not normalized.begins_with(safe_base) or normalized == safe_base:
		return
	var directory := DirAccess.open(normalized)
	if directory == null:
		return
	directory.list_dir_begin()
	var entry := directory.get_next()
	while not entry.is_empty():
		var full := normalized.path_join(entry)
		if directory.current_is_dir():
			cleanup(full)
		else:
			DirAccess.remove_absolute(full)
		entry = directory.get_next()
	directory.list_dir_end()
	DirAccess.remove_absolute(normalized)


static func matching_files(root: String, prefix: String) -> Array[String]:
	var result: Array[String] = []
	for filename in DirAccess.get_files_at(root):
		if filename.begins_with(prefix):
			result.append(filename)
	result.sort()
	return result


static func write_text(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()
