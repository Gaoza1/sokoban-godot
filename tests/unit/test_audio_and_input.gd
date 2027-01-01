extends RefCounted


func run(t: RefCounted) -> void:
	t.begin_suite("AudioAndInput")

	t.test("three audio buses apply linear volumes, zero mute and route the fixed voice pool", func() -> void:
		var audio := AudioDirector.new()
		# Ready is called manually because the synchronous runner has no live audio frame.
		audio._ready()
		t.check(AudioServer.get_bus_index("Master") == 0, "Master bus exists at index 0")
		t.check(AudioServer.get_bus_index("Music") > 0, "Music bus exists")
		t.check(AudioServer.get_bus_index("SFX") > 0, "SFX bus exists")
		audio.apply_settings({"master_volume": 0.5, "music_volume": 0.25, "sfx_volume": 0.0})
		t.check(not AudioServer.is_bus_mute(AudioServer.get_bus_index("Master")), "nonzero Master unmuted")
		t.check(not AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")), "nonzero Music unmuted")
		t.check(absf(audio.get_bus_linear_volume("Master") - 0.5) < 0.011, "Master 0.5 linear applied")
		t.check(absf(audio.get_bus_linear_volume("Music") - 0.25) < 0.011, "Music 0.25 linear applied")
		t.check(AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")), "SFX 0.0 muted")
		t.equal(audio.get_bus_linear_volume("SFX"), 0.0, "muted SFX reports linear zero")
		t.check(absf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Master")) - linear_to_db(0.5)) < 0.05, "Master dB conversion")
		t.check(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("SFX")) <= -79.0, "muted bus kept at -80 dB")
		audio.apply_settings({"master_volume": 0.0, "music_volume": 0.0, "sfx_volume": 1.0})
		t.check(AudioServer.is_bus_mute(AudioServer.get_bus_index("Master")), "Master zero muted")
		t.check(AudioServer.is_bus_mute(AudioServer.get_bus_index("Music")), "Music zero muted")
		t.check(not AudioServer.is_bus_mute(AudioServer.get_bus_index("SFX")) and absf(audio.get_bus_linear_volume("SFX") - 1.0) < 0.011, "SFX 1.0 full scale")
		var snapshot: Dictionary = audio.playback_snapshot()
		t.check(audio.has_all_streams(), "six SFX and loop BGM streams loaded")
		t.equal(snapshot["music_player_instances"], 1, "one BGM player in director")
		t.equal(snapshot["sfx_voice_instances"], 8, "fixed eight-voice SFX pool")
		t.equal(snapshot["music_bus"], "Music", "BGM routed to Music")
		var all_sfx := true
		for bus_name: String in snapshot["sfx_buses"]:
			all_sfx = all_sfx and bus_name == "SFX"
		t.check(all_sfx, "all SFX voices routed to SFX")
		audio.shutdown()
		audio.free()
	)

	t.test("keyboard and gamepad events map to gameplay and UI actions", func() -> void:
		for pair in [["move_up", JOY_BUTTON_DPAD_UP], ["move_down", JOY_BUTTON_DPAD_DOWN], ["move_left", JOY_BUTTON_DPAD_LEFT], ["move_right", JOY_BUTTON_DPAD_RIGHT], ["undo_move", JOY_BUTTON_Y], ["restart_level", JOY_BUTTON_X], ["pause_game", JOY_BUTTON_START]]:
			t.check(_has_button(pair[0], pair[1]), "%s includes expected joypad button" % pair[0])
		for pair in [["move_up", JOY_AXIS_LEFT_Y, -1.0], ["move_down", JOY_AXIS_LEFT_Y, 1.0], ["move_left", JOY_AXIS_LEFT_X, -1.0], ["move_right", JOY_AXIS_LEFT_X, 1.0]]:
			t.check(_has_axis(pair[0], pair[1], pair[2]), "%s includes left-stick axis %.0f" % [pair[0], pair[2]])
		for pair in [["ui_up", JOY_BUTTON_DPAD_UP], ["ui_down", JOY_BUTTON_DPAD_DOWN], ["ui_left", JOY_BUTTON_DPAD_LEFT], ["ui_right", JOY_BUTTON_DPAD_RIGHT], ["ui_accept", JOY_BUTTON_A], ["ui_cancel", JOY_BUTTON_B]]:
			t.check(_has_button(pair[0], pair[1]), "%s supports focused gamepad navigation" % pair[0])
		for action_name in ["ui_up", "ui_down", "ui_left", "ui_right"]:
			var axis_y := -1.0 if action_name == "ui_up" else (1.0 if action_name == "ui_down" else 0.0)
			var axis_x := -1.0 if action_name == "ui_left" else (1.0 if action_name == "ui_right" else 0.0)
			var expected_axis := JOY_AXIS_LEFT_Y if axis_y != 0.0 else JOY_AXIS_LEFT_X
			t.check(_has_axis(action_name, expected_axis, axis_y if axis_y != 0.0 else axis_x), "%s supports left-stick navigation" % action_name)
		# Event matching confirms the stored descriptors are actionable, not inert data.
		var dpad := InputEventJoypadButton.new()
		dpad.button_index = JOY_BUTTON_DPAD_DOWN
		dpad.pressed = true
		t.check(InputMap.event_is_action(dpad, "move_down") and InputMap.event_is_action(dpad, "ui_down"), "D-pad down matches gameplay move and UI navigation")
		var stick := InputEventJoypadMotion.new()
		stick.axis = JOY_AXIS_LEFT_X
		stick.axis_value = 1.0
		t.check(InputMap.event_is_action(stick, "move_right") and InputMap.event_is_action(stick, "ui_right"), "left stick right matches move and UI right")
		var y_button := InputEventJoypadButton.new()
		y_button.button_index = JOY_BUTTON_Y
		y_button.pressed = true
		t.check(InputMap.event_is_action(y_button, "undo_move"), "Y maps to undo")
		var controller_source := FileAccess.get_file_as_string("res://scripts/presentation/gameplay_controller.gd")
		t.check(not controller_source.contains("JOY_BUTTON") and not controller_source.contains("JOY_AXIS"), "gameplay controller uses actions, not raw gamepad constants")
	)


func _has_button(action_name: String, button: JoyButton) -> bool:
	for event in InputMap.action_get_events(action_name):
		if event is InputEventJoypadButton and event.button_index == button:
			return true
	return false


func _has_axis(action_name: String, axis: JoyAxis, value: float) -> bool:
	for event in InputMap.action_get_events(action_name):
		if event is InputEventJoypadMotion and event.axis == axis and is_equal_approx(event.axis_value, value):
			return true
	return false
