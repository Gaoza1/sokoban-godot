extends RefCounted

# Reusable window capture and headless smoke driver used by the main scene.
# Invoke through:
#   godot --headless --path . -- --smoke --locale=zh_CN
#   godot --path . --windowed -- --capture=artifacts/m1/screens --locale=zh_CN
#   godot --path . --windowed -- --style-frame=docs/art/style_frame.png --locale=zh_CN

const TELEMETRY := {"captures": []}

var _smoke_failures: int = 0


func run(main: Control, arguments: PackedStringArray) -> void:
	var style_path := _value(arguments, "--style-frame=")
	if not style_path.is_empty():
		await _run_style_frame(main, style_path)
		return
	if arguments.has("--smoke") and _value(arguments, "--capture=").is_empty():
		await _run_smoke(main, arguments)
		return
	var capture_dir := _value(arguments, "--capture=")
	if not capture_dir.is_empty():
		await _run_capture_suite(main, capture_dir, arguments.has("--smoke"))
		return


func _run_smoke(main: Control, arguments: PackedStringArray) -> void:
	var game: GameplayController = main._gameplay
	await _settle(main, 4)
	var initial: Dictionary = game.snapshot_state()
	_expect(initial.steps == 0 and initial.pushes == 0 and initial.goals == 2, "initial counters and goals")
	# Drive the real InputMap with physical key events (S then Z) to prove undo is wired.
	await _press_physical_key(main, KEY_S)
	_expect(game.session.state.steps == 1 and game.session.state.pushes == 1, "physical S performs one push")
	_expect(game.board_view.is_animating(), "movement Tween is still running immediately after logic update")
	await _press_physical_key(main, KEY_Z)
	_expect(game.session.state.steps == 0 and game.session.state.pushes == 0, "physical Z interrupts animation and restores counters")
	# WASD path: S S A W D = 5 steps, 2 pushes, one crate still waiting.
	for key_code in [KEY_S, KEY_S, KEY_A, KEY_W, KEY_D]:
		await _press_physical_key(main, key_code)
	var progress: Dictionary = game.snapshot_state()
	_expect(progress.steps == 5 and progress.pushes == 2 and progress.on_goals == 1, "progress snapshot is 5 steps / 2 pushes / 1 sealed")
	await _press_physical_key(main, KEY_R)
	_expect(game.session.state.steps == 0 and game.session.state.pushes == 0 and game.session.history_size() == 0, "physical R restarts and clears history")
	# Mix WASD and an arrow key for the full seven-step solution.
	for key_code in [KEY_S, KEY_S, KEY_A, KEY_W, KEY_D, KEY_S, KEY_DOWN]:
		await _press_physical_key(main, key_code)
	_expect(game.session.completed(), "scripted sequence wins")
	await main.get_tree().create_timer(ThemeTokens.PUSH_DURATION + 0.16).timeout
	_expect(game.victory.visible, "victory panel appears after push settles")
	var won: Dictionary = game.snapshot_state()
	_expect(won.steps == 7 and won.pushes == 3 and won.on_goals == 2, "won snapshot is 7 steps / 3 pushes / 2 sealed")
	_expect(game.audio.has_all_streams(), "all generated SFX and BGM resources are loaded")
	if arguments.has("--smoke-locale-toggle"):
		var before_locale := String(Bootstrap.locale.current_locale)
		game.hud._language_button.pressed.emit()
		await _settle(main, 3)
		var after_locale := String(Bootstrap.locale.current_locale)
		var preference_path := ProjectSettings.globalize_path("user://preferences.cfg")
		var persisted := FileAccess.file_exists(preference_path)
		_expect(after_locale != before_locale, "language button switches locale immediately")
		_expect(persisted, "manual language choice writes user preference")
		print("LOCALE_TOGGLE_PERSIST before=%s after=%s persisted=%s path=%s" % [before_locale, after_locale, str(persisted), preference_path])
	print("SMOKE_OK scene=main locale=%s steps=%d pushes=%d goals=%d/%d victory_panel=%s audio_streams=%s animation_running=%s" % [
		Bootstrap.locale.current_locale, won.steps, won.pushes, won.on_goals, won.goals,
		str(game.victory.visible), str(game.audio.has_all_streams()), str(game.board_view.is_animating())
	])
	await _quit(main, 1 if _smoke_failures > 0 else 0)


func _run_capture_suite(main: Control, requested_dir: String, also_smoke: bool) -> void:
	var output_dir := _resolve_path(requested_dir)
	var mkdir_error := DirAccess.make_dir_recursive_absolute(output_dir)
	if mkdir_error != OK and mkdir_error != ERR_ALREADY_EXISTS:
		push_error("Cannot create capture directory %s: %s" % [output_dir, error_string(mkdir_error)])
		await _quit(main, 1)
		return
	var game: GameplayController = main._gameplay
	var loc := main.get_node("/root/Loc")
	var records: Array[Dictionary] = []
	await _settle(main, 8)
	await _append_capture(main, output_dir, "01_initial_zh.png", records)
	await _settle(main, 2)

	loc.set_locale("en", false)
	await _settle(main, 4)
	await _append_capture(main, output_dir, "02_initial_en.png", records)
	loc.set_locale("zh_CN", false)
	await _settle(main, 4)

	# Fixed operation: push twice, take a short walking detour, then return above the final crate.
	for direction in [Vector2i.DOWN, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP, Vector2i.RIGHT]:
		game.perform_direction(direction)
	await main.get_tree().create_timer(0.18).timeout
	await _settle(main, 3)
	var progress: Dictionary = game.snapshot_state()
	if progress.steps != 5 or progress.pushes != 2 or progress.on_goals != 1:
		push_error("Capture progress snapshot mismatch: %s" % str(progress))
		await _quit(main, 1)
		return
	await _append_capture(main, output_dir, "03_progress_zh.png", records)

	game.perform_direction(Vector2i.DOWN)
	game.perform_direction(Vector2i.DOWN)
	await main.get_tree().create_timer(ThemeTokens.PUSH_DURATION + 0.26).timeout
	await _settle(main, 4)
	if not game.victory.visible or not game.session.completed():
		push_error("Victory panel did not become visible during capture")
		await _quit(main, 1)
		return
	await _append_capture(main, output_dir, "04_victory_zh.png", records)

	loc.set_locale("en", false)
	await _settle(main, 5)
	await _append_capture(main, output_dir, "05_victory_en.png", records)

	var manifest := {
		"suite": "m1_gaslamp_vertical_slice",
		"engine": String(Engine.get_version_info().get("string", "")),
		"renderer": RenderingServer.get_current_rendering_method(),
		"window_size": [DisplayServer.window_get_size().x, DisplayServer.window_get_size().y],
		"captures": records
	}
	var manifest_path := output_dir.path_join("manifest.json")
	var file := FileAccess.open(manifest_path, FileAccess.WRITE)
	if file == null:
		push_error("Could not write capture manifest")
		await _quit(main, 1)
		return
	file.store_string(JSON.stringify(manifest, "  "))
	file.close()
	print("CAPTURE_SUITE_OK dir=%s captures=%d manifest=%s" % [output_dir, records.size(), manifest_path])
	if also_smoke:
		print("CAPTURE_SMOKE_STATE steps=%d pushes=%d on_goals=%d won=%s" % [game.session.state.steps, game.session.state.pushes, game.session.state.boxes_on_goals(), str(game.session.completed())])
	await _quit(main, 0)


func _run_style_frame(main: Control, requested_path: String) -> void:
	var output_path := _resolve_path(requested_path)
	var parent_dir := output_path.get_base_dir()
	var mkdir_error := DirAccess.make_dir_recursive_absolute(parent_dir)
	if mkdir_error != OK and mkdir_error != ERR_ALREADY_EXISTS:
		push_error("Cannot create style frame directory: %s" % error_string(mkdir_error))
		await _quit(main, 1)
		return
	await _settle(main, 12)
	var image := main.get_viewport().get_texture().get_image()
	var save_error := image.save_png(output_path)
	if save_error != OK or image.is_empty():
		push_error("Style frame capture failed: %s" % error_string(save_error))
		await _quit(main, 1)
		return
	var sha := FileAccess.get_sha256(output_path)
	var bytes := FileAccess.get_file_as_bytes(output_path).size()
	print("STYLE_FRAME_CAPTURED path=%s width=%d height=%d bytes=%d sha256=%s empty=%s save_error=%s" % [output_path, image.get_width(), image.get_height(), bytes, sha, str(image.is_empty()), str(save_error)])
	await _quit(main, 0)


func _append_capture(main: Control, output_dir: String, filename: String, records: Array[Dictionary]) -> void:
	await RenderingServer.frame_post_draw
	var image := main.get_viewport().get_texture().get_image()
	if image.is_empty():
		push_error("Captured an empty viewport for %s" % filename)
		return
	var path := output_dir.path_join(filename)
	var save_error := image.save_png(path)
	if save_error != OK:
		push_error("save_png failed for %s: %s" % [path, error_string(save_error)])
		return
	var bytes := FileAccess.get_file_as_bytes(path).size()
	var sha := FileAccess.get_sha256(path)
	records.append({"file": filename, "width": image.get_width(), "height": image.get_height(), "bytes": bytes, "sha256": sha})
	print("CAPTURE_OK file=%s size=%dx%d bytes=%d sha256=%s save_error=%s" % [filename, image.get_width(), image.get_height(), bytes, sha, str(save_error)])


func _settle(main: Control, frames: int) -> void:
	for index in range(frames):
		await main.get_tree().process_frame
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw


func _quit(main: Control, exit_code: int) -> void:
	if main._gameplay != null and main._gameplay.audio != null:
		main._gameplay.audio.shutdown()
	# Give the audio server's mixing thread time to release stopped playback voices.
	await main.get_tree().create_timer(0.30).timeout
	await main.get_tree().process_frame
	main.get_tree().quit(exit_code)


func _expect(condition: bool, label: String) -> void:
	if not condition:
		_smoke_failures += 1
		push_error("SMOKE_ASSERTION_FAILED %s" % label)
		print("SMOKE_ASSERTION_FAILED %s" % label)


func _press_physical_key(main: Control, key_code: Key) -> void:
	var press := InputEventKey.new()
	press.physical_keycode = key_code
	press.pressed = true
	Input.parse_input_event(press)
	await main.get_tree().process_frame
	var release := InputEventKey.new()
	release.physical_keycode = key_code
	release.pressed = false
	Input.parse_input_event(release)
	await main.get_tree().process_frame


func _value(arguments: PackedStringArray, prefix: String) -> String:
	for argument in arguments:
		if argument.begins_with(prefix):
			return argument.trim_prefix(prefix)
	return ""


func _resolve_path(path_text: String) -> String:
	if path_text.is_absolute_path():
		return path_text.simplify_path()
	return ProjectSettings.globalize_path("res://" + path_text).simplify_path()
