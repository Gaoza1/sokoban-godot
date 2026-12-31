class_name LevelCatalog
extends RefCounted

const MANIFEST_PATH := "res://data/levels/campaign.json"

var manifest: Dictionary = {}
var entries: Array[Dictionary] = []
var errors: Array[String] = []


func load_default() -> bool:
	errors.clear()
	entries.clear()
	var manifest_file := FileAccess.open(MANIFEST_PATH, FileAccess.READ)
	if manifest_file == null:
		errors.append("ERR_CATALOG_MANIFEST_OPEN")
		return false
	var parser := JSON.new()
	if parser.parse(manifest_file.get_as_text()) != OK or typeof(parser.data) != TYPE_DICTIONARY:
		errors.append("ERR_CATALOG_MANIFEST_JSON")
		return false
	manifest = (parser.data as Dictionary).duplicate(true)
	var level_files: Variant = manifest.get("levels", null)
	if typeof(level_files) != TYPE_ARRAY:
		errors.append("ERR_CATALOG_LEVELS")
		return false
	for index in range((level_files as Array).size()):
		var filename := String(level_files[index])
		var parsed := LevelDefinition.load_from_file("res://data/levels/%s" % filename)
		if not parsed.ok:
			errors.append("ERR_CATALOG_LEVEL:%s:%s" % [filename, ",".join(parsed.errors)])
			continue
		var level: LevelDefinition = parsed.level
		entries.append({
			"id": level.id,
			"number": index + 1,
			"filename": filename,
			"definition": level
		})
	if not errors.is_empty():
		return false
	return true


func ids() -> Array[String]:
	var result: Array[String] = []
	for entry in entries:
		result.append(String(entry["id"]))
	return result


func count() -> int:
	return entries.size()


func entry_at(index: int) -> Dictionary:
	if index < 0 or index >= entries.size():
		return {}
	return entries[index]


func entry_for_id(level_id: String) -> Dictionary:
	for entry in entries:
		if String(entry["id"]) == level_id:
			return entry
	return {}


func next_id(level_id: String) -> String:
	var index := ids().find(level_id)
	if index < 0 or index + 1 >= entries.size():
		return ""
	return String(entries[index + 1]["id"])


func is_fixture_catalog() -> bool:
	return bool(manifest.get("fixture", false))
