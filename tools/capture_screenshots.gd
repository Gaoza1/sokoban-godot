extends RefCounted

# M2 headless flow smoke and real-window capture driver for the main scene.

var _smoke_failures: int = 0


func run(main: Control, arguments: PackedStringArray) -> void:
	var style_path := _value(arguments, "--style-frame=")
	if not style_path.is_empty():
		await _run_style_frame(main, style_path)
		return
	if arguments.has("--smoke-m3"):
		await _run_m3_smoke(main)
		return
	if arguments.has("--verify-fullscreen"):
		await _run_fullscreen_verification(main)
		return
	if (arguments.has("--smoke") or arguments.has("--smoke-locale-toggle")) and _value(arguments, "--capture=").is_empty():
		await _run_smoke(main, arguments)
		return
	var m3_capture_dir := _value(arguments, "--capture-m3=")
	if not m3_capture_dir.is_empty():
		await _run_m3_capture(main, m3_capture_dir)
		return
	var capture_dir := _value(arguments, "--capture=")
	if not capture_dir.is_empty():
		await _run_capture_suite(main, capture_dir, arguments)


func _run_m3_smoke(main: Control) -> void:
	var started := Time.get_ticks_msec()
	_expect(await _wait_route(main, &"main_menu", 420), "M3 smoke reaches main menu")
	var menu := main.current_screen() as MainMenuScreen
	_expect(menu != null, "M3 menu installed")
	_expect(not menu._settings_button.disabled and menu._editor_button.disabled, "settings enabled, editor still disabled")
	_expect(menu._continue_button.has_focus(), "primary button keeps initial focus")
	await _press_joy_button(main, JOY_BUTTON_DPAD_DOWN)
	_expect(_view_focus(main) == menu._select_button, "D-pad down navigates menu focus")
	await _press_joy_button(main, JOY_BUTTON_DPAD_UP)
	_expect(_view_focus(main) == menu._continue_button, "D-pad up returns focus")

	var app: Node = main._app
	var saves: SaveService = app.get("saves")
	var audio: AudioDirector = app.get("audio")
	var audio_id := audio.get_instance_id()
	_expect(main.get_tree().get_nodes_in_group("audio_directors").size() == 1, "exactly one persistent AudioDirector")
	_expect(audio.has_all_streams(), "all generated streams loaded")
	_expect(absf(audio.get_bus_linear_volume("Master") - 0.8) < 0.012, "startup applies saved Master 0.8")
	_expect(absf(audio.get_bus_linear_volume("Music") - 0.55) < 0.012, "startup applies saved Music 0.55")
	_expect(absf(audio.get_bus_linear_volume("SFX") - 0.75) < 0.012, "startup applies saved SFX 0.75")

	menu._settings_button.grab_focus()
	await _press_joy_button(main, JOY_BUTTON_A)
	await _settle(main, 4)
	var dialog: SettingsDialog = main.settings_dialog()
	_expect(main.is_settings_open() and dialog != null, "settings dialog opens from main menu")
	_expect(menu.process_mode == Node.PROCESS_MODE_DISABLED, "settings modal disables screen behind it")
	_expect(_view_focus(main) == dialog.slider_for("master_volume"), "settings opens with Master slider focused")

	var master: HSlider = dialog.slider_for("master_volume")
	var before_step := master.value
	await _press_joy_button(main, JOY_BUTTON_DPAD_RIGHT)
	_expect(master.value > before_step, "D-pad right increases focused volume slider")
	_expect(absf(float(saves.get_setting("master_volume")) - master.value) < 0.0001, "slider change persisted immediately")
	_expect(absf(audio.get_bus_linear_volume("Master") - master.value) < 0.012, "Master bus applied immediately")

	await _set_slider_value(main, dialog, "master_volume", 0.0)
	_expect(AudioServer.is_bus_mute(AudioServer.get_bus_index("Master")), "Master 0.0 mutes bus")
	_expect(audio.get_bus_linear_volume("Master") == 0.0, "Master linear volume reports zero when muted")
	await _set_slider_value(main, dialog, "master_volume", 0.42)
	await _set_slider_value(main, dialog, "music_volume", 0.21)
	await _set_slider_value(main, dialog, "sfx_volume", 0.63)
	_expect(not AudioServer.is_bus_mute(AudioServer.get_bus_index("Master")), "nonzero Master unmutes")
	_expect(absf(audio.get_bus_linear_volume("Master") - 0.42) < 0.012, "Master 0.42 applied")
	_expect(absf(audio.get_bus_linear_volume("Music") - 0.21) < 0.012, "Music 0.21 applied")
	_expect(absf(audio.get_bus_linear_volume("SFX") - 0.63) < 0.012, "SFX 0.63 applied")
	_expect(absf(float(saves.get_setting("master_volume")) - 0.42) < 0.0001 and absf(float(saves.get_setting("music_volume")) - 0.21) < 0.0001 and absf(float(saves.get_setting("sfx_volume")) - 0.63) < 0.0001, "three volumes persisted")

	dialog._fullscreen_button.button_pressed = true
	await _settle(main, 3)
	_expect(saves.get_setting("fullscreen") == true and app.get("fullscreen_active") == true, "fullscreen ON persisted and requested")
	dialog._fullscreen_button.button_pressed = false
	await _settle(main, 3)
	_expect(saves.get_setting("fullscreen") == false and app.get("fullscreen_active") == false, "fullscreen OFF persisted and restored")

	var english_button: Button = dialog._language_buttons["en"]
	english_button.grab_focus()
	await _press_joy_button(main, JOY_BUTTON_A)
	await _settle(main, 5)
	_expect(String(Bootstrap.locale.current_locale) == "en", "settings language switches immediately to English")
	_expect(String(saves.get_setting("language")) == "en", "language preference stored in save.json")
	_expect(dialog._title.text == Loc.text("SETTINGS_TITLE"), "open dialog retranslated without restart")
	_expect(_view_focus(main) == english_button, "focus remains on language control after live retheme")

	saves.record_completion("builtin_001", 7)
	_expect(saves.completed_count() == 1 and saves.best_steps("builtin_001") == 7, "seeded built-in progress for reset test")
	await _press_joy_button(main, JOY_BUTTON_Y)
	dialog._reset_button.pressed.emit()
	await _settle(main, 2)
	_expect(dialog.is_confirm_open() and _view_focus(main) == dialog._confirm_no, "reset opens confirmation with cancel focused")
	dialog._confirm_no.pressed.emit()
	await _settle(main, 2)
	_expect(not dialog.is_confirm_open() and saves.completed_count() == 1 and saves.best_steps("builtin_001") == 7, "cancel reset preserves progress")
	_expect(_view_focus(main) == dialog._reset_button, "cancel returns focus to reset opener")
	dialog._reset_button.pressed.emit()
	await _settle(main, 2)
	dialog._confirm_yes.pressed.emit()
	await _settle(main, 3)
	_expect(not dialog.is_confirm_open() and saves.completed_count() == 0 and saves.best_steps("builtin_001") == 0, "confirm reset clears built-in progress")
	_expect(String(saves.get_setting("language")) == "en" and absf(float(saves.get_setting("master_volume")) - 0.42) < 0.0001 and absf(float(saves.get_setting("sfx_volume")) - 0.63) < 0.0001 and saves.get_setting("fullscreen") == false, "reset preserves settings")
	_expect(dialog._status_label.text == Loc.text("SETTINGS_RESET_DONE"), "reset completion feedback localized")

	await _press_joy_button(main, JOY_BUTTON_B)
	await _settle(main, 4)
	_expect(not main.is_settings_open() and menu.process_mode == Node.PROCESS_MODE_INHERIT, "settings closes and re-enables menu")
	_expect(_view_focus(main) == menu._settings_button, "focus returns to main-menu settings opener")

	var reloaded := SaveService.new(saves.storage_root, (app.get("catalog") as LevelCatalog).ids())
	_expect(reloaded.load_save(), "new service loads saved M3 settings")
	_expect(reloaded.get_setting("language") == "en" and absf(float(reloaded.get_setting("master_volume")) - 0.42) < 0.0001 and absf(float(reloaded.get_setting("music_volume")) - 0.21) < 0.0001 and absf(float(reloaded.get_setting("sfx_volume")) - 0.63) < 0.0001 and reloaded.get_setting("fullscreen") == false, "settings survive restart")

	menu._continue_button.pressed.emit()
	_expect(await _wait_route(main, &"gameplay", 180), "M3 smoke enters gameplay")
	var game: GameplayController = main.current_gameplay()
	var dock_right: float = game.notes._language_button.position.x + game.notes._language_button.size.x
	_expect(dock_right <= game.notes.size.x - 12.0, "auto-width Undo/Restart/Language buttons fit inside 508px dock (right=%.1f)" % dock_right)
	await _press_joy_axis(main, JOY_AXIS_LEFT_X, 1.0)
	_expect(game.session.state.steps == 1 and game.session.state.player == Vector2i(6, 1), "left stick right moves one tile")
	await _press_joy_button(main, JOY_BUTTON_Y)
	_expect(game.session.state.steps == 0 and game.session.state.player == Vector2i(5, 1), "gamepad Y undoes move")
	await _press_joy_button(main, JOY_BUTTON_DPAD_DOWN)
	_expect(game.session.state.steps == 1 and game.session.state.pushes == 1, "D-pad down performs push")
	await _press_joy_button(main, JOY_BUTTON_X)
	_expect(game.session.state.steps == 0 and game.session.state.pushes == 0 and game.session.history_size() == 0, "gamepad X restarts")
	await _press_joy_button(main, JOY_BUTTON_DPAD_DOWN)
	await _press_joy_button(main, JOY_BUTTON_START)
	await _settle(main, 3)
	_expect(game.is_paused() and game.pause_overlay.visible, "gamepad Start pauses")
	var paused_before: Dictionary = game.snapshot_state()
	for blocked_button in [JOY_BUTTON_DPAD_DOWN, JOY_BUTTON_Y, JOY_BUTTON_X]:
		await _press_joy_button(main, blocked_button)
	_expect(_same_state(paused_before, game.snapshot_state()), "paused state blocks gamepad move/undo/restart")

	game.pause_overlay._settings_button.grab_focus()
	await _press_joy_button(main, JOY_BUTTON_A)
	await _settle(main, 4)
	dialog = main.settings_dialog()
	_expect(main.is_settings_open() and game.process_mode == Node.PROCESS_MODE_DISABLED, "pause settings opens as modal over frozen gameplay")
	await _press_joy_button(main, JOY_BUTTON_DPAD_DOWN)
	_expect(_same_state(paused_before, game.snapshot_state()), "settings modal blocks gamepad board input")
	await _press_joy_button(main, JOY_BUTTON_B)
	await _settle(main, 4)
	_expect(not main.is_settings_open() and game.process_mode == Node.PROCESS_MODE_INHERIT and game.is_paused(), "B closes settings back to paused game")
	_expect(_view_focus(main) == game.pause_overlay._settings_button, "focus returns to pause settings opener")
	_expect(_same_state(paused_before, game.snapshot_state()), "closing settings preserves paused board state")
	await _press_joy_button(main, JOY_BUTTON_B)
	await _settle(main, 3)
	_expect(not game.is_paused() and not game.pause_overlay.visible, "B resumes pause")
	_expect(_same_state(paused_before, game.snapshot_state(), false), "resume returns same board")

	_expect(main.get_tree().get_nodes_in_group("audio_directors").size() == 1 and audio.get_instance_id() == audio_id, "single AudioDirector survives all routes/modals")
	var playback := audio.playback_snapshot()
	_expect(playback["music_player_instances"] == 1 and playback["sfx_voice_instances"] == 8 and playback["music_playing"] == true, "fixed music/SFX voice pool, BGM playing, no page-local players")
	_expect(playback["music_bus"] == "Music" and (playback["sfx_buses"] as Array).all(func(bus: String) -> bool: return bus == "SFX"), "BGM Music and all SFX routed to SFX")
	if _smoke_failures == 0:
		print("M3_SMOKE_OK audio_directors=1 music_players=1 sfx_voices=8 master=%.2f music=%.2f sfx=%.2f language=%s elapsed_ms=%d" % [
			audio.get_bus_linear_volume("Master"), audio.get_bus_linear_volume("Music"), audio.get_bus_linear_volume("SFX"),
			String(Bootstrap.locale.current_locale), Time.get_ticks_msec() - started
		])
	await _quit(main, 1 if _smoke_failures > 0 else 0)


func _run_fullscreen_verification(main: Control) -> void:
	var app: Node = main._app
	var before_size := DisplayServer.window_get_size()
	var before_pos := DisplayServer.window_get_position()
	var enabled: bool = app.call("set_fullscreen_setting", true)
	await _settle(main, 12)
	var mode_on := DisplayServer.window_get_mode()
	var fullscreen_ok := mode_on == DisplayServer.WINDOW_MODE_FULLSCREEN or mode_on == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	_expect(enabled and fullscreen_ok, "real window enters fullscreen mode")
	var disabled: bool = app.call("set_fullscreen_setting", false)
	await _settle(main, 12)
	var mode_off := DisplayServer.window_get_mode()
	var after_size := DisplayServer.window_get_size()
	var windowed_ok := mode_off == DisplayServer.WINDOW_MODE_WINDOWED
	_expect(disabled and windowed_ok, "real window restores windowed mode")
	_expect(after_size == before_size, "real window restores pre-fullscreen size %s -> %s" % [before_size, after_size])
	print("M3_FULLSCREEN_OK windowed=%s fullscreen=%s restored=%s size=%s position_before=%s" % [
		str(windowed_ok), str(fullscreen_ok), str(after_size == before_size), str(after_size), str(before_pos)
	])
	await _quit(main, 1 if _smoke_failures > 0 else 0)


func _run_smoke(main: Control, arguments: PackedStringArray) -> void:
	var started_ms := Time.get_ticks_msec()
	_expect(main.current_route() == &"splash", "main starts on splash")
	var splash := main.current_screen() as SplashScreen
	_expect(splash != null and not splash._done, "splash is active")
	var arrived := await _wait_route(main, &"main_menu", 420)
	_expect(arrived, "splash auto-routes to main menu")
	var splash_elapsed := Time.get_ticks_msec() - started_ms
	print("M2_SMOKE_SPLASH_AUTO elapsed_ms=%d" % splash_elapsed)
	_expect(splash_elapsed >= 850, "splash stays visible for about one second")

	var menu := main.current_screen() as MainMenuScreen
	_expect(menu != null, "main menu installed")
	_expect(menu._continue_button.text == Loc.text("MENU_CONTINUE_START"), "fresh save shows start label")
	_expect(not menu._settings_button.disabled and menu._editor_button.disabled, "settings enabled in M3; editor remains explicitly disabled until M5")
	_expect(menu._continue_button.has_focus(), "primary menu button receives keyboard focus")
	menu._continue_button.pressed.emit()
	_expect(await _wait_route(main, &"gameplay", 180), "continue opens gameplay")
	var game: GameplayController = main.current_gameplay()
	_expect(game != null and game.level_id == "builtin_001", "fresh continue opens level 1")
	_expect(game.current_best_steps() == 0, "fresh best is empty")

	# Pause modal must block movement, undo and restart and preserve exact state.
	await _press_key(main, KEY_S)
	_expect(game.session.state.steps == 1 and game.session.state.pushes == 1, "S performs first push")
	await _press_key(main, KEY_ESCAPE)
	_expect(game.is_paused() and game.pause_overlay.visible, "Esc opens pause modal")
	var paused_before: Dictionary = game.snapshot_state()
	for blocked_key in [KEY_A, KEY_Z, KEY_R, KEY_S]:
		await _press_key(main, blocked_key)
	_expect(_same_state(paused_before, game.snapshot_state()), "paused modal blocks move/undo/restart keys")
	await _press_key(main, KEY_ESCAPE)
	_expect(not game.is_paused() and not game.pause_overlay.visible, "second Esc resumes")
	_expect(_same_state(paused_before, game.snapshot_state(), false), "resume returns same state")

	# Pause restart and pause main-menu actions are real UI buttons.
	await _press_key(main, KEY_ESCAPE)
	_expect(game.is_paused(), "pause reopened for button actions")
	game.pause_overlay._restart_button.pressed.emit()
	await _settle(main, 3)
	_expect(not game.is_paused() and game.session.state.steps == 0 and game.session.history_size() == 0, "pause restart closes modal and clears state")
	await _press_key(main, KEY_ESCAPE)
	game.pause_overlay._menu_button.pressed.emit()
	_expect(await _wait_route(main, &"main_menu", 180), "pause return-to-menu routes")
	menu = main.current_screen() as MainMenuScreen
	menu._continue_button.pressed.emit()
	_expect(await _wait_route(main, &"gameplay", 180), "continue reopens current case from menu")
	game = main.current_gameplay()
	_expect(game.level_id == "builtin_001" and game.session.state.steps == 0 and not game.is_paused(), "pause modal is gone and fresh case state restored")

	await _press_key(main, KEY_R)
	_expect(game.session.state.steps == 0 and game.session.history_size() == 0, "R restarts after resume")
	await _play_keys(main, [KEY_S, KEY_S, KEY_A, KEY_W, KEY_D, KEY_S, KEY_DOWN])
	await _wait_victory(main, game)
	_expect(game.victory.visible and game.victory._new_record, "first clear shows new-record victory report")
	_expect(game.victory._record_label.text == Loc.text("WIN_NEW_RECORD"), "new-record text is localized")
	_expect(game.app.get("saves").best_steps("builtin_001") == 7, "7-step best persisted")
	_expect(game.app.get("saves").completed_count() == 1, "only real completion recorded")
	_expect(game.pending_next_level_id() == "builtin_002", "next fixture unlocked")

	# Replay uses the modal button, keeps best=7 equal, and reports that no new record was set.
	game.victory._replay_button.pressed.emit()
	await _settle(main, 3)
	_expect(not game.victory.visible and game.session.state.steps == 0, "victory replay restarts same case")
	await _play_keys(main, [KEY_S, KEY_S, KEY_A, KEY_W, KEY_D, KEY_S, KEY_DOWN])
	await _wait_victory(main, game)
	_expect(game.victory.visible and not game.victory._new_record and game.app.get("saves").best_steps("builtin_001") == 7, "equal replay keeps record")
	_expect(game.victory._record_label.text == Loc.text("WIN_RECORD_KEPT"), "record-stands text is localized")
	game.victory._select_button.pressed.emit()
	_expect(await _wait_route(main, &"level_select", 180), "victory return-to-archive routes")
	var victory_select := main.current_screen() as LevelSelectScreen
	_expect(victory_select != null and victory_select._cards[0]._completed and victory_select._cards[0]._best == 7 and victory_select._cards[1]._unlocked and not victory_select._cards[2]._unlocked, "archive reflects sealed / open / locked states")
	victory_select._cards[1].pressed.emit()
	_expect(await _wait_route(main, &"gameplay", 180), "unlocked second card routes")
	var game2: GameplayController = main.current_gameplay()
	_expect(game2 != null and game2.level_id == "builtin_002", "level 2 opens from archive")
	_expect(game2.session.state.steps == 0 and game2.session.state.pushes == 0, "level 2 starts at zero")
	await _play_keys(main, [KEY_W, KEY_D, KEY_D])
	await _wait_victory(main, game2)
	_expect(game2.victory.visible and game2.app.get("saves").best_steps("builtin_002") == 3, "level 2 best 3")
	game2.victory._menu_button.pressed.emit()
	_expect(await _wait_route(main, &"main_menu", 180), "victory return-to-menu routes")
	menu = main.current_screen() as MainMenuScreen
	_expect(menu._continue_button.text == Loc.text("MENU_CONTINUE"), "partial progress uses continue label")
	menu._continue_button.pressed.emit()
	_expect(await _wait_route(main, &"gameplay", 180), "continue after two clears routes")
	var game3: GameplayController = main.current_gameplay()
	_expect(game3 != null and game3.level_id == "builtin_003", "continue loads final fixture")
	await _play_keys(main, [KEY_D, KEY_D])
	await _wait_victory(main, game3)
	_expect(game3.victory.visible and not game3.victory._has_next, "final fixture shows volume completion")
	_expect(game3.victory._title_label.text == Loc.text("WIN_FINAL_TITLE"), "final summary title")
	_expect(game3.pending_next_level_id().is_empty(), "final has no next level")
	_expect(game3.app.get("saves").best_steps("builtin_003") == 2, "level 3 best 2")
	_expect(game3.app.get("saves").next_playable_level().is_empty(), "campaign complete")
	game3.victory._next_button.pressed.emit()
	_expect(await _wait_route(main, &"level_select", 180), "final primary action returns to archive")
	var select := main.current_screen() as LevelSelectScreen
	_expect(select != null and select._cards.size() == 3, "three fixture cards shown")
	select._back_button.pressed.emit()
	_expect(await _wait_route(main, &"main_menu", 180), "archive back returns to menu")
	menu = main.current_screen() as MainMenuScreen
	_expect(menu._continue_button.text == Loc.text("MENU_REVISIT"), "all-complete primary action revisits archive")

	# A second navigation requested during fade-out is rejected synchronously.
	var routes_before: int = main.route_count()
	var rejected_before: int = main.rejected_transition_requests()
	main.call_deferred("navigate", &"level_select", {})
	for index in range(10):
		if main.is_transitioning():
			break
		await main.get_tree().process_frame
	main.navigate(&"main_menu", {})
	_expect(main.is_transitioning() and main.rejected_transition_requests() == rejected_before + 1, "duplicate transition request rejected")
	_expect(await _wait_route(main, &"level_select", 180), "first navigation wins")
	_expect(main.current_route() == &"level_select", "first navigation wins")
	_expect(main.route_count() == routes_before + 1, "duplicate did not create a second screen")

	# Persistence after "restart": a brand-new service reads the same isolated disk.
	var saves: SaveService = main._app.get("saves")
	var reloaded := SaveService.new(saves.storage_root, (main._app.get("catalog") as LevelCatalog).ids())
	_expect(reloaded.load_save(), "new SaveService instance loads persisted disk")
	_expect(reloaded.completed_count() == 3 and reloaded.best_steps("builtin_001") == 7 and reloaded.best_steps("builtin_002") == 3 and reloaded.best_steps("builtin_003") == 2, "all progress restored after reload")
	_expect(reloaded.next_playable_level().is_empty(), "reloaded campaign remains complete")
	if arguments.has("--smoke-locale-toggle"):
		var before_locale := String(Bootstrap.locale.current_locale)
		await main.navigate(&"gameplay", {"level_id": "builtin_001"})
		await _settle(main, 3)
		var locale_game: GameplayController = main.current_gameplay()
		locale_game.notes._language_button.pressed.emit()
		await _settle(main, 4)
		var changed_locale := String(Bootstrap.locale.current_locale)
		_expect(changed_locale != before_locale, "visible gameplay language button switches locale immediately")
		var locale_reloaded := SaveService.new(saves.storage_root, (main._app.get("catalog") as LevelCatalog).ids())
		_locale_expect(locale_reloaded.load_save(), "reloaded locale save")
		_expect(String(locale_reloaded.get_setting("language")) == changed_locale, "language preference persisted in save.json")
		print("M2_LOCALE_PERSIST before=%s after=%s path=%s" % [before_locale, changed_locale, saves.storage_root.path_join("save.json")])
	if _smoke_failures == 0:
		print("M2_SMOKE_OK route=%s completed=%d best=[%d,%d,%d] transitions=%d" % [
			String(main.current_route()), reloaded.completed_count(), reloaded.best_steps("builtin_001"),
			reloaded.best_steps("builtin_002"), reloaded.best_steps("builtin_003"), main.route_count()
		])
	await _quit(main, 1 if _smoke_failures > 0 else 0)


func _run_m3_capture(main: Control, requested_dir: String) -> void:
	var output_dir := _resolve_path(requested_dir)
	var mkdir_error := DirAccess.make_dir_recursive_absolute(output_dir)
	if mkdir_error != OK and mkdir_error != ERR_ALREADY_EXISTS:
		push_error("Cannot create M3 capture directory: %s" % error_string(mkdir_error))
		await _quit(main, 1)
		return
	var records: Array[Dictionary] = []
	var loc := main.get_node("/root/Loc")
	_expect(await _wait_route(main, &"main_menu", 420), "M3 capture reaches menu")
	var menu := main.current_screen() as MainMenuScreen

	# Seed one genuine completion so every matrix screenshot uses the same real save data.
	menu._continue_button.pressed.emit()
	_expect(await _wait_route(main, &"gameplay", 180), "M3 seed gameplay opens")
	var seed_game: GameplayController = main.current_gameplay()
	await _play_keys(main, [KEY_S, KEY_S, KEY_A, KEY_W, KEY_D, KEY_S, KEY_DOWN])
	await _wait_victory(main, seed_game)
	_expect(seed_game.victory.visible and seed_game.app.get("saves").completed_count() == 1 and seed_game.app.get("saves").best_steps("builtin_001") == 7, "M3 capture seed completed level 1 with best 7")
	await main.navigate(&"main_menu", {})
	_expect(not main.is_transitioning() and main.current_route() == &"main_menu", "M3 capture returns to menu before matrix")

	var resolutions: Array[Vector2i] = [Vector2i(960, 540), Vector2i(1280, 720), Vector2i(1920, 1080)]
	var locales: Array[String] = ["zh_CN", "en"]
	for resolution in resolutions:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_position(Vector2i(10, 10) if resolution.x < 1900 else Vector2i.ZERO)
		DisplayServer.window_set_size(resolution)
		await main.get_tree().create_timer(0.28).timeout
		await _settle(main, 8)
		_expect(DisplayServer.window_get_size() == resolution, "actual window reached %s (got %s)" % [str(resolution), str(DisplayServer.window_get_size())])
		for locale_code in locales:
			loc.set_locale(locale_code, false)
			await _settle(main, 7)
			if main.current_route() != &"main_menu":
				await main.navigate(&"main_menu", {})
				await _settle(main, 5)
			var prefix := "%dx%d_%s" % [resolution.x, resolution.y, locale_code]
			menu = main.current_screen() as MainMenuScreen
			await _append_capture(main, output_dir, "%s_main_menu.png" % prefix, records)

			# Settings over main menu: real focused control, modal and language re-theme.
			menu._settings_button.grab_focus()
			menu._settings_button.pressed.emit()
			await _settle(main, 8)
			var dialog: SettingsDialog = main.settings_dialog()
			_expect(main.is_settings_open() and _view_focus(main) == dialog.slider_for("master_volume"), "%s settings open with Master focus" % prefix)
			await _append_capture(main, output_dir, "%s_settings.png" % prefix, records)
			dialog._close_button.pressed.emit()
			await _settle(main, 6)
			_expect(not main.is_settings_open() and _view_focus(main) == menu._settings_button, "%s settings closes and restores opener focus" % prefix)

			menu._select_button.pressed.emit()
			_expect(await _wait_route(main, &"level_select", 180), "%s archive opens" % prefix)
			await _settle(main, 8)
			await _append_capture(main, output_dir, "%s_level_select.png" % prefix, records)
			var select := main.current_screen() as LevelSelectScreen
			select._cards[0].pressed.emit()
			_expect(await _wait_route(main, &"gameplay", 180), "%s level 1 opens from card" % prefix)
			await _settle(main, 8)
			var game: GameplayController = main.current_gameplay()
			await _play_keys(main, [KEY_S, KEY_S])
			await main.get_tree().create_timer(0.18).timeout
			await _settle(main, 6)
			await _append_capture(main, output_dir, "%s_gameplay_hud.png" % prefix, records)
			await _press_key(main, KEY_ESCAPE)
			await main.get_tree().create_timer(0.22).timeout
			await _settle(main, 8)
			_expect(game.is_paused(), "%s pause opens for capture" % prefix)
			await _append_capture(main, output_dir, "%s_pause.png" % prefix, records)
			await _press_key(main, KEY_ESCAPE)
			await _settle(main, 4)
			await _play_keys(main, [KEY_A, KEY_W, KEY_D, KEY_S, KEY_DOWN])
			await _wait_victory(main, game)
			await _settle(main, 8)
			_expect(game.victory.visible and game.session.completed(), "%s victory report visible" % prefix)
			await _append_capture(main, output_dir, "%s_victory.png" % prefix, records)
			game.victory._next_button.pressed.emit()
			_expect(await _wait_route(main, &"gameplay", 180), "%s next level opens" % prefix)
			await _settle(main, 8)
			var next_game: GameplayController = main.current_gameplay()
			_expect(next_game != null and next_game.level_id == "builtin_002", "%s next is fixture level 2" % prefix)
			await _append_capture(main, output_dir, "%s_next_level.png" % prefix, records)
			await main.navigate(&"main_menu", {})
			await _settle(main, 4)

	# Close-up confirmation modal at the design resolution, both languages.
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_position(Vector2i(20, 20))
	DisplayServer.window_set_size(Vector2i(1280, 720))
	await main.get_tree().create_timer(0.28).timeout
	await _settle(main, 6)
	for locale_code in locales:
		loc.set_locale(locale_code, false)
		await _settle(main, 5)
		if main.current_route() != &"main_menu":
			await main.navigate(&"main_menu", {})
			await _settle(main, 4)
		menu = main.current_screen() as MainMenuScreen
		menu._settings_button.grab_focus()
		menu._settings_button.pressed.emit()
		await _settle(main, 5)
		var confirm_dialog: SettingsDialog = main.settings_dialog()
		confirm_dialog._reset_button.pressed.emit()
		await _settle(main, 5)
		_expect(confirm_dialog.is_confirm_open(), "1280x720_%s reset confirmation visible" % locale_code)
		await _append_capture(main, output_dir, "1280x720_%s_settings_reset_confirm.png" % locale_code, records)
		confirm_dialog._confirm_no.pressed.emit()
		await _settle(main, 3)
		confirm_dialog._close_button.pressed.emit()
		await _settle(main, 4)

	var manifest := {
		"suite": "m3_settings_input_responsive_matrix",
		"engine": String(Engine.get_version_info().get("string", "")),
		"renderer": RenderingServer.get_current_rendering_method(),
		"resolutions": [[960, 540], [1280, 720], [1920, 1080]],
		"locales": ["zh_CN", "en"],
		"pages": ["main_menu", "settings", "settings_reset_confirm", "level_select", "gameplay_hud", "pause", "victory", "next_level"],
		"captures": records
	}
	var manifest_path := output_dir.path_join("manifest.json")
	var file := FileAccess.open(manifest_path, FileAccess.WRITE)
	if file == null:
		push_error("Could not write M3 manifest")
		await _quit(main, 1)
		return
	file.store_string(JSON.stringify(manifest, "  "))
	file.close()
	print("M3_CAPTURE_OK dir=%s captures=%d expected=44 manifest=%s" % [output_dir, records.size(), manifest_path])
	await _quit(main, 1 if _smoke_failures > 0 else 0)


func _run_capture_suite(main: Control, requested_dir: String, _arguments: PackedStringArray) -> void:
	var output_dir := _resolve_path(requested_dir)
	var mkdir_error := DirAccess.make_dir_recursive_absolute(output_dir)
	if mkdir_error != OK and mkdir_error != ERR_ALREADY_EXISTS:
		push_error("Cannot create capture directory %s: %s" % [output_dir, error_string(mkdir_error)])
		await _quit(main, 1)
		return
	var records: Array[Dictionary] = []
	var loc := main.get_node("/root/Loc")
	loc.set_locale("zh_CN", false)
	var splash := main.current_screen() as SplashScreen
	if splash != null:
		splash.set_process(false)
	await _settle(main, 6)
	await _append_capture(main, output_dir, "01_splash_zh.png", records)
	if splash != null:
		splash._complete()
	_expect(await _wait_route(main, &"main_menu", 180), "capture reaches menu")
	await _settle(main, 8)
	await _append_capture(main, output_dir, "02_main_menu_zh.png", records)
	loc.set_locale("en", false)
	await _settle(main, 6)
	await _append_capture(main, output_dir, "03_main_menu_en.png", records)
	loc.set_locale("zh_CN", false)
	await _settle(main, 5)

	var menu := main.current_screen() as MainMenuScreen
	menu._select_button.pressed.emit()
	_expect(await _wait_route(main, &"level_select", 180), "capture menu opens archive")
	await _settle(main, 8)
	await _append_capture(main, output_dir, "04_select_initial_zh.png", records)
	var select := main.current_screen() as LevelSelectScreen
	select._cards[1].pressed.emit()
	await _settle(main, 5)
	_expect(main.current_route() == &"level_select" and select.is_locked_feedback_visible(), "locked card gives non-blocking feedback and stays on archive")
	await _append_capture(main, output_dir, "05_select_locked_feedback_zh.png", records)
	select._cards[0].pressed.emit()
	_expect(await _wait_route(main, &"gameplay", 180), "unlocked card opens level 1")
	await _settle(main, 8)
	var game: GameplayController = main.current_gameplay()
	await _press_key(main, KEY_S)
	await _press_key(main, KEY_S)
	await main.get_tree().create_timer(0.16).timeout
	await _press_key(main, KEY_ESCAPE)
	await main.get_tree().create_timer(0.20).timeout
	await _settle(main, 8)
	_expect(game.is_paused() and game.pause_overlay.visible, "capture pause modal visible")
	await _append_capture(main, output_dir, "06_pause_zh.png", records)
	await _press_key(main, KEY_ESCAPE)
	await _settle(main, 4)
	await _play_keys(main, [KEY_A, KEY_W, KEY_D, KEY_S, KEY_DOWN])
	await _wait_victory(main, game)
	await _settle(main, 8)
	_expect(game.victory.visible and game.victory._new_record, "capture victory shows new record")
	await _append_capture(main, output_dir, "07_victory_record_zh.png", records)
	loc.set_locale("en", false)
	await _settle(main, 6)
	await _append_capture(main, output_dir, "08_victory_record_en.png", records)
	loc.set_locale("zh_CN", false)
	await _settle(main, 5)
	game.victory._next_button.pressed.emit()
	_expect(await _wait_route(main, &"gameplay", 180), "capture next routes to level 2")
	await _settle(main, 8)
	var next_game: GameplayController = main.current_gameplay()
	_expect(next_game != null and next_game.level_id == "builtin_002" and next_game.session.state.steps == 0, "next fixture starts clean")
	await _append_capture(main, output_dir, "09_next_level_zh.png", records)
	loc.set_locale("en", false)
	await _settle(main, 6)
	await _append_capture(main, output_dir, "10_next_level_en.png", records)
	# Visual-only longest-title check; opening from the archive remains gated by SaveService.
	await main.navigate(&"gameplay", {"level_id": "builtin_003"})
	await _settle(main, 8)
	await _append_capture(main, output_dir, "11_level3_hud_en.png", records)
	loc.set_locale("zh_CN", false)
	await _settle(main, 6)
	await main.navigate(&"level_select", {})
	await _settle(main, 8)
	await _append_capture(main, output_dir, "12_select_progress_zh.png", records)
	loc.set_locale("en", false)
	await _settle(main, 6)
	await _append_capture(main, output_dir, "13_select_progress_en.png", records)
	loc.set_locale("zh_CN", false)
	await _settle(main, 4)

	var manifest := {
		"suite": "m2_full_flow",
		"engine": String(Engine.get_version_info().get("string", "")),
		"renderer": RenderingServer.get_current_rendering_method(),
		"window_size": [DisplayServer.window_get_size().x, DisplayServer.window_get_size().y],
		"captures": records
	}
	var manifest_path := output_dir.path_join("manifest.json")
	var file := FileAccess.open(manifest_path, FileAccess.WRITE)
	if file == null:
		push_error("Could not write M2 manifest")
		await _quit(main, 1)
		return
	file.store_string(JSON.stringify(manifest, "  "))
	file.close()
	print("M2_CAPTURE_SUITE_OK dir=%s captures=%d manifest=%s" % [output_dir, records.size(), manifest_path])
	await _quit(main, 1 if _smoke_failures > 0 else 0)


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
		_expect(false, "empty capture %s" % filename)
		return
	var path := output_dir.path_join(filename)
	var save_error := image.save_png(path)
	if save_error != OK:
		_expect(false, "save_png failed for %s" % filename)
		return
	var bytes := FileAccess.get_file_as_bytes(path).size()
	var sha := FileAccess.get_sha256(path)
	records.append({"file": filename, "width": image.get_width(), "height": image.get_height(), "bytes": bytes, "sha256": sha})
	print("CAPTURE_OK file=%s size=%dx%d bytes=%d sha256=%s save_error=%s" % [filename, image.get_width(), image.get_height(), bytes, sha, str(save_error)])


func _play_keys(main: Control, keys: Array) -> void:
	for key_code: Key in keys:
		await _press_key(main, key_code)


func _press_joy_button(main: Control, button: JoyButton) -> void:
	var press := InputEventJoypadButton.new()
	press.device = 0
	press.button_index = button
	press.pressed = true
	Input.parse_input_event(press)
	await main.get_tree().process_frame
	var release := InputEventJoypadButton.new()
	release.device = 0
	release.button_index = button
	release.pressed = false
	Input.parse_input_event(release)
	await main.get_tree().process_frame


func _press_joy_axis(main: Control, axis: JoyAxis, value: float) -> void:
	var press := InputEventJoypadMotion.new()
	press.device = 0
	press.axis = axis
	press.axis_value = value
	Input.parse_input_event(press)
	await main.get_tree().process_frame
	var release := InputEventJoypadMotion.new()
	release.device = 0
	release.axis = axis
	release.axis_value = 0.0
	Input.parse_input_event(release)
	await main.get_tree().process_frame


func _set_slider_value(main: Control, dialog: SettingsDialog, key: String, value: float) -> void:
	var slider := dialog.slider_for(key)
	slider.value = value
	await _settle(main, 2)


func _view_focus(main: Control) -> Control:
	return main.get_viewport().gui_get_focus_owner()


func _press_key(main: Control, key_code: Key) -> void:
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


func _wait_route(main: Control, route: StringName, max_frames: int = 240) -> bool:
	for index in range(max_frames):
		if main.current_route() == route and not main.is_transitioning():
			return true
		await main.get_tree().process_frame
	return main.current_route() == route and not main.is_transitioning()


func _wait_victory(main: Control, game: GameplayController) -> void:
	await main.get_tree().create_timer(ThemeTokens.PUSH_DURATION + 0.20).timeout
	for index in range(30):
		if game.victory.visible:
			return
		await main.get_tree().process_frame


func _same_state(before: Dictionary, after: Dictionary, include_paused: bool = true) -> bool:
	var keys := ["level_id", "steps", "pushes", "player", "boxes", "on_goals", "goals", "won", "history", "best_saved"]
	if include_paused:
		keys.append("paused")
	for key in keys:
		if before.get(key) != after.get(key):
			return false
	return true


func _settle(main: Control, frames: int) -> void:
	for index in range(frames):
		await main.get_tree().process_frame
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw


func _quit(main: Control, exit_code: int) -> void:
	var app: Node = main._app
	if app != null and app.get("audio") != null:
		app.get("audio").shutdown()
	await main.get_tree().create_timer(0.30).timeout
	await main.get_tree().process_frame
	if app != null and app.has_method("cleanup_ephemeral_storage"):
		app.cleanup_ephemeral_storage()
	main.get_tree().quit(exit_code)


func _expect(condition: bool, label: String) -> void:
	if not condition:
		_smoke_failures += 1
		push_error("M2_ASSERTION_FAILED %s" % label)
		print("M2_ASSERTION_FAILED %s" % label)


func _locale_expect(condition: bool, label: String) -> void:
	_expect(condition, label)


func _value(arguments: PackedStringArray, prefix: String) -> String:
	for argument in arguments:
		if argument.begins_with(prefix):
			return argument.trim_prefix(prefix)
	return ""


func _resolve_path(path_text: String) -> String:
	if path_text.is_absolute_path():
		return path_text.simplify_path()
	return ProjectSettings.globalize_path("res://" + path_text).simplify_path()
