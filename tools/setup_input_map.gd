extends SceneTree

# One-time deterministic writer for the InputMap section of project.godot.
# Runtime gameplay reads action names only and never inspects key codes.
const ACTION_KEYS := {
	"move_up": [KEY_UP, KEY_W],
	"move_down": [KEY_DOWN, KEY_S],
	"move_left": [KEY_LEFT, KEY_A],
	"move_right": [KEY_RIGHT, KEY_D],
	"undo_move": [KEY_Z],
	"restart_level": [KEY_R],
	"pause_game": [KEY_ESCAPE]
}


func _init() -> void:
	for action_name: String in ACTION_KEYS:
		var events: Array[InputEvent] = []
		for key_code: Key in ACTION_KEYS[action_name]:
			var event := InputEventKey.new()
			event.physical_keycode = key_code
			events.append(event)
		ProjectSettings.set_setting("input/%s" % action_name, {
			"deadzone": 0.5,
			"events": events
		})
	var save_error := ProjectSettings.save()
	print("INPUT_MAP_WRITTEN actions=%d save_error=%s path=%s" % [ACTION_KEYS.size(), error_string(save_error), ProjectSettings.get_setting("application/config/name")])
	quit(0 if save_error == OK else 1)
