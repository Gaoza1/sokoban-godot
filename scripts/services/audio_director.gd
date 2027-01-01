class_name AudioDirector
extends Node

const SFX_FILES := {
	"move": "res://assets/audio/generated/move.wav",
	"push": "res://assets/audio/generated/push.wav",
	"goal": "res://assets/audio/generated/goal.wav",
	"win": "res://assets/audio/generated/win.wav",
	"ui": "res://assets/audio/generated/ui.wav",
	"error": "res://assets/audio/generated/error.wav"
}
const BGM_PATH := "res://assets/audio/generated/bgm_rain_waltz.wav"
const SFX_VOICES := 8

var _sfx_streams: Dictionary = {}
var _sfx_players: Array[AudioStreamPlayer] = []
var _music_player: AudioStreamPlayer
var _next_voice: int = 0


func _ready() -> void:
	add_to_group("audio_directors")
	_ensure_bus("Music")
	_ensure_bus("SFX")
	for key: String in SFX_FILES:
		var stream := load(SFX_FILES[key]) as AudioStream
		if stream != null:
			_sfx_streams[key] = stream
	for index in range(SFX_VOICES):
		var player := AudioStreamPlayer.new()
		player.name = "SfxVoice%02d" % index
		player.bus = &"SFX"
		add_child(player)
		_sfx_players.append(player)

	_music_player = AudioStreamPlayer.new()
	_music_player.name = "RainWaltz"
	_music_player.bus = &"Music"
	add_child(_music_player)
	var bgm := load(BGM_PATH) as AudioStreamWAV
	if bgm != null:
		bgm.loop_mode = AudioStreamWAV.LOOP_FORWARD
		bgm.loop_begin = 0
		bgm.loop_end = int(round(bgm.get_length() * float(bgm.mix_rate)))
		_music_player.stream = bgm


func start_music() -> void:
	if _music_player != null and _music_player.stream != null and not _music_player.playing:
		_music_player.volume_db = -8.0
		_music_player.play()


func stop_music() -> void:
	if _music_player != null:
		_music_player.stop()


func play_sfx(sound_name: String) -> void:
	if not _sfx_streams.has(sound_name) or _sfx_players.is_empty():
		return
	var player := _sfx_players[_next_voice]
	_next_voice = (_next_voice + 1) % _sfx_players.size()
	player.stop()
	player.stream = _sfx_streams[sound_name]
	player.volume_db = -2.0
	player.play()


func play_outcome(outcome: MoveOutcome) -> void:
	match outcome.kind:
		MoveOutcome.Kind.WALK:
			play_sfx("move")
		MoveOutcome.Kind.PUSH:
			play_sfx("push")
			if outcome.arrived_on_goal:
				play_sfx("goal")
			if outcome.won:
				play_sfx("win")
		MoveOutcome.Kind.BLOCKED:
			play_sfx("error")


func has_all_streams() -> bool:
	return _sfx_streams.size() == SFX_FILES.size() and _music_player != null and _music_player.stream != null


func apply_settings(settings: Dictionary) -> void:
	set_bus_linear_volume("Master", float(settings.get("master_volume", 0.8)))
	set_bus_linear_volume("Music", float(settings.get("music_volume", 0.55)))
	set_bus_linear_volume("SFX", float(settings.get("sfx_volume", 0.75)))


func set_bus_linear_volume(bus_name: String, linear_value: float) -> void:
	var index := AudioServer.get_bus_index(bus_name)
	if index < 0:
		return
	var clamped := clampf(linear_value, 0.0, 1.0)
	if clamped <= 0.0001:
		AudioServer.set_bus_mute(index, true)
		AudioServer.set_bus_volume_db(index, -80.0)
	else:
		AudioServer.set_bus_mute(index, false)
		AudioServer.set_bus_volume_db(index, linear_to_db(clamped))


func get_bus_linear_volume(bus_name: String) -> float:
	var index := AudioServer.get_bus_index(bus_name)
	if index < 0 or AudioServer.is_bus_mute(index):
		return 0.0
	return db_to_linear(AudioServer.get_bus_volume_db(index))


func playback_snapshot() -> Dictionary:
	return {
		"music_playing": _music_player != null and _music_player.playing,
		"music_player_instances": 1 if _music_player != null else 0,
		"sfx_voice_instances": _sfx_players.size(),
		"music_bus": String(_music_player.bus) if _music_player != null else "",
		"sfx_buses": _sfx_players.map(func(player: AudioStreamPlayer) -> String: return String(player.bus)),
		"master_db": AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Master")),
		"music_db": AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music")),
		"sfx_db": AudioServer.get_bus_volume_db(AudioServer.get_bus_index("SFX"))
	}


func shutdown() -> void:
	if _music_player != null:
		_music_player.stop()
		_music_player.stream = null
	for player in _sfx_players:
		player.stop()
		player.stream = null
	_sfx_streams.clear()


func _ensure_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) >= 0:
		return
	AudioServer.add_bus()
	var index := AudioServer.bus_count - 1
	AudioServer.set_bus_name(index, bus_name)
	AudioServer.set_bus_send(index, &"Master")
