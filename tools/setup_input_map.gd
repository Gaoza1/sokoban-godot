extends SceneTree

# Deterministic writer for keyboard + gamepad InputMap settings.
# Runtime gameplay reads action names only and never inspects raw key codes.
const KEYBOARD_ACTIONS := {
	"move_up": [KEY_UP, KEY_W],
	"move_down": [KEY_DOWN, KEY_S],
	"move_left": [KEY_LEFT, KEY_A],
	"move_right": [KEY_RIGHT, KEY_D],
	"undo_move": [KEY_Z],
	"restart_level": [KEY_R],
	"pause_game": [KEY_ESCAPE]
}


func _init() -> void:
	for action_name: String in KEYBOARD_ACTIONS:
		var events: Array[InputEvent] = []
		for key_code: Key in KEYBOARD_ACTIONS[action_name]:
			var key_event := InputEventKey.new()
			key_event.physical_keycode = key_code
			events.append(key_event)
		_append_gameplay_gamepad(events, action_name)
		ProjectSettings.set_setting("input/%s" % action_name, {
			"deadzone": 0.5,
			"events": events
		})

	_write_ui_action("ui_up", [_joy_button(JOY_BUTTON_DPAD_UP), _joy_axis(JOY_AXIS_LEFT_Y, -1.0)])
	_write_ui_action("ui_down", [_joy_button(JOY_BUTTON_DPAD_DOWN), _joy_axis(JOY_AXIS_LEFT_Y, 1.0)])
	_write_ui_action("ui_left", [_joy_button(JOY_BUTTON_DPAD_LEFT), _joy_axis(JOY_AXIS_LEFT_X, -1.0)])
	_write_ui_action("ui_right", [_joy_button(JOY_BUTTON_DPAD_RIGHT), _joy_axis(JOY_AXIS_LEFT_X, 1.0)])
	_write_ui_action("ui_accept", [_joy_button(JOY_BUTTON_A)])
	_write_ui_action("ui_cancel", [_joy_button(JOY_BUTTON_B)])

	var save_error := ProjectSettings.save()
	print("INPUT_MAP_WRITTEN keyboard_actions=%d ui_gamepad_actions=6 save_error=%s path=%s" % [
		KEYBOARD_ACTIONS.size(), error_string(save_error), ProjectSettings.get_setting("application/config/name")
	])
	quit(0 if save_error == OK else 1)


func _append_gameplay_gamepad(events: Array[InputEvent], action_name: String) -> void:
	match action_name:
		"move_up":
			events.append(_joy_button(JOY_BUTTON_DPAD_UP))
			events.append(_joy_axis(JOY_AXIS_LEFT_Y, -1.0))
		"move_down":
			events.append(_joy_button(JOY_BUTTON_DPAD_DOWN))
			events.append(_joy_axis(JOY_AXIS_LEFT_Y, 1.0))
		"move_left":
			events.append(_joy_button(JOY_BUTTON_DPAD_LEFT))
			events.append(_joy_axis(JOY_AXIS_LEFT_X, -1.0))
		"move_right":
			events.append(_joy_button(JOY_BUTTON_DPAD_RIGHT))
			events.append(_joy_axis(JOY_AXIS_LEFT_X, 1.0))
		"undo_move":
			events.append(_joy_button(JOY_BUTTON_Y))
		"restart_level":
			events.append(_joy_button(JOY_BUTTON_X))
		"pause_game":
			events.append(_joy_button(JOY_BUTTON_START))


func _write_ui_action(action_name: String, gamepad_events: Array[InputEvent]) -> void:
	var combined: Array[InputEvent] = []
	for existing in InputMap.action_get_events(action_name):
		if not _contains_equivalent(combined, existing):
			combined.append(existing.duplicate())
	for gamepad_event in gamepad_events:
		if not _contains_equivalent(combined, gamepad_event):
			combined.append(gamepad_event)
	ProjectSettings.set_setting("input/%s" % action_name, {
		"deadzone": 0.5,
		"events": combined
	})


func _joy_button(button: JoyButton) -> InputEventJoypadButton:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = false
	return event


func _joy_axis(axis: JoyAxis, value: float) -> InputEventJoypadMotion:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	return event


func _contains_equivalent(events: Array[InputEvent], candidate: InputEvent) -> bool:
	for existing in events:
		if existing.get_class() != candidate.get_class():
			continue
		if existing is InputEventKey and candidate is InputEventKey and existing.physical_keycode == candidate.physical_keycode:
			return true
		if existing is InputEventJoypadButton and candidate is InputEventJoypadButton and existing.button_index == candidate.button_index:
			return true
		if existing is InputEventJoypadMotion and candidate is InputEventJoypadMotion and existing.axis == candidate.axis and is_equal_approx(existing.axis_value, candidate.axis_value):
			return true
	return false
