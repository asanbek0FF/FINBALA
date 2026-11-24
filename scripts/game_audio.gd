extends Node

signal speech_started(duration: float)
signal speech_ended

const BASE_PATH := "res://assets/audio/"
const EMOTE_PATH := BASE_PATH + "emotes/"
const EFFECTS := {
	"click": ["click", -17.0], "tab": ["tab", -17.0], "hello": ["tab", -19.0],
	"start": ["start", -12.0], "correct": ["correct", -12.0], "wrong": ["wrong", -15.0],
	"near_miss": ["wonder", -13.0], "reward": ["reward", -11.0],
	"level": ["level", -10.0], "finish": ["finish", -10.0],
	"buy": ["buy", -12.0], "save": ["save", -13.0], "care": ["care", -12.0],
	"eat": ["eat", -11.0], "sleep": ["sleep", -10.0], "wake": ["wake", -11.0],
	"wardrobe": ["wardrobe", -11.0], "dress": ["dress", -11.0],
}
const VOICE_COUNTS := {
	"hello": 2, "correct": 3, "wrong": 2, "near_miss": 2, "reward": 1,
	"level": 1, "finish": 1, "eat": 2, "sleep": 1, "wake": 1, "dress": 2, "care": 1,
}

var _enabled := true
var _music_enabled := true
var _voice_enabled := true
var _effects_enabled := true
var _music_mix := 0.0
var _target_music_mix := 0.0
var _duck_db := 0.0
var _bedtime_db := 0.0
var _music: Array[AudioStreamPlayer] = []
var _effects: Array[AudioStreamPlayer] = []
var _effect_streams := {}
var _voice_streams := {}
var _last_voice_index := {}
var _voice: AudioStreamPlayer
var _next_effect := 0
var _last_voice_at := -10000
var _mix_tween: Tween
var _duck_tween: Tween
var _bedtime_tween: Tween
var _voice_tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for kind in EFFECTS:
		_effect_streams[kind] = _load_clip(BASE_PATH + "fx_" + EFFECTS[kind][0] + ".wav")
	for kind in VOICE_COUNTS:
		var variants: Array[AudioStream] = []
		for index in VOICE_COUNTS[kind]:
			var clip := _load_clip(EMOTE_PATH + "%s_%d.wav" % [kind, index + 1])
			if clip:
				variants.append(clip)
		_voice_streams[kind] = variants
	for file in ["lobby.ogg", "quiz.ogg"]:
		var player := _new_player()
		var track := _load_clip(BASE_PATH + file) as AudioStreamOggVorbis
		if track:
			track.loop = true
			player.stream = track
		_music.append(player)
	for index in 4:
		_effects.append(_new_player())
	_voice = _new_player()
	_voice.finished.connect(_voice_finished)
	_update_music_gain()
	if DisplayServer.get_name() != "headless":
		for player in _music:
			if player.stream:
				player.play()
	_refresh_enabled()


func _exit_tree() -> void:
	stop_all()


func stop_all() -> void:
	_enabled = false
	for animation in [_mix_tween, _duck_tween, _bedtime_tween, _voice_tween]:
		if animation and animation.is_valid():
			animation.kill()
	for player in _music + _effects:
		player.stop()
		player.stream = null
	if _voice:
		_voice.stop()
		_voice.stream = null


func play(kind: String) -> void:
	if kind == "start":
		set_mode("quiz")
	elif kind == "finish":
		set_mode("menu")
	if not _enabled or not is_node_ready():
		return
	if kind == "sleep" or kind == "wake":
		_change_bedtime_mix(kind == "sleep")
	var effect := _effect_streams.get(kind) as AudioStream
	if _effects_enabled and effect:
		var player := _effects[_next_effect]
		_next_effect = (_next_effect + 1) % _effects.size()
		player.stream = effect
		player.volume_db = float(EFFECTS[kind][1])
		player.pitch_scale = randf_range(0.955, 1.05) if kind in ["click", "tab"] else 1.0
		player.play()
	_play_emote(kind)


func _play_emote(kind: String) -> void:
	var variants: Array = _voice_streams.get(kind, [])
	if not _voice_enabled or variants.is_empty():
		return
	var now := Time.get_ticks_msec()
	var priority := kind in ["correct", "reward", "level", "finish", "sleep", "wake", "eat", "dress"]
	if not priority and (_voice.playing or now - _last_voice_at < 550):
		return
	if _voice_tween and _voice_tween.is_running():
		_voice_tween.kill()
	var previous := int(_last_voice_index.get(kind, -1))
	var index := randi_range(0, variants.size() - 1)
	if index == previous and variants.size() > 1:
		index = (index + randi_range(1, variants.size() - 1)) % variants.size()
	_last_voice_index[kind] = index
	_last_voice_at = now
	_voice_tween = create_tween()
	_voice_tween.tween_interval(0.07)
	var volume := -8.0 if kind in ["wrong", "near_miss", "sleep"] else -4.5
	_voice_tween.tween_callback(_speak.bind(variants[index], volume))


func stop_voice() -> void:
	if _voice_tween and _voice_tween.is_running():
		_voice_tween.kill()
	if _voice:
		var was_playing := _voice.playing
		_voice.stop()
		_animate_duck(0.0, 0.25)
		if was_playing:
			speech_ended.emit()


func set_mode(mode: String) -> void:
	var target := 1.0 if mode in ["quiz", "exam", "play", "battle"] else 0.0
	if target == _target_music_mix:
		return
	_target_music_mix = target
	if _mix_tween and _mix_tween.is_running():
		_mix_tween.kill()
	if not is_node_ready():
		_music_mix = target
		return
	_mix_tween = create_tween()
	_mix_tween.tween_method(_set_music_mix, _music_mix, target, 0.7).set_trans(Tween.TRANS_SINE)


func set_enabled(enabled: bool) -> void:
	_enabled = enabled
	_refresh_enabled()


func set_music_enabled(enabled: bool) -> void:
	_music_enabled = enabled
	_refresh_enabled()


func set_voice_enabled(enabled: bool) -> void:
	_voice_enabled = enabled
	_refresh_enabled()


func set_effects_enabled(enabled: bool) -> void:
	_effects_enabled = enabled
	_refresh_enabled()


func _new_player() -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	add_child(player)
	return player


func _load_clip(path: String) -> AudioStream:
	if ResourceLoader.exists(path):
		return load(path) as AudioStream
	return null


func _refresh_enabled() -> void:
	if not _voice:
		return
	for player in _music:
		player.stream_paused = not (_enabled and _music_enabled)
	if not (_enabled and _effects_enabled):
		for player in _effects:
			player.stop()
	if not (_enabled and _voice_enabled):
		stop_voice()


func _speak(spoken: AudioStream, volume: float) -> void:
	_voice.stream = spoken
	_voice.volume_db = volume
	_voice.play()
	_animate_duck(-6.0, 0.11)
	speech_started.emit(spoken.get_length())


func _voice_finished() -> void:
	_animate_duck(0.0, 0.28)
	speech_ended.emit()


func _animate_duck(target: float, duration: float) -> void:
	if _duck_tween and _duck_tween.is_running():
		_duck_tween.kill()
	_duck_tween = create_tween()
	_duck_tween.tween_method(_set_music_duck, _duck_db, target, duration)


func _change_bedtime_mix(asleep: bool) -> void:
	if _bedtime_tween and _bedtime_tween.is_running():
		_bedtime_tween.kill()
	_bedtime_tween = create_tween()
	if asleep:
		_bedtime_tween.tween_method(_set_bedtime, _bedtime_db, -11.0, 0.65)
		_bedtime_tween.tween_interval(2.0)
		_bedtime_tween.tween_method(_set_bedtime, -11.0, 0.0, 0.8)
	else:
		_bedtime_tween.tween_method(_set_bedtime, _bedtime_db, 0.0, 0.6)


func _set_bedtime(value: float) -> void:
	_bedtime_db = value
	_update_music_gain()


func _set_music_duck(value: float) -> void:
	_duck_db = value
	_update_music_gain()


func _set_music_mix(value: float) -> void:
	_music_mix = value
	_update_music_gain()


func _update_music_gain() -> void:
	var gains := [sqrt(1.0 - _music_mix), sqrt(_music_mix)]
	for index in range(_music.size()):
		var scene_db := -18.0 if index == 0 else -20.0
		_music[index].volume_db = scene_db + _duck_db + _bedtime_db + linear_to_db(maxf(0.0001, gains[index]))
