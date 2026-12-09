extends Node
## Модуль: Центр аудио: озвучка, звуковые эффекты и синхронизация речи с мимикой.

## Сигнал `speech_started`: часть поведения модуля; подробнее см. реализацию ниже.
signal speech_started(duration: float)
## Сигнал `speech_ended`: часть поведения модуля; подробнее см. реализацию ниже.
signal speech_ended

## Константа `BASE_PATH`: часть поведения модуля; подробнее см. реализацию ниже.
const BASE_PATH := "res://assets/audio/"
## Константа `ROOM_TRACKS`: часть поведения модуля; подробнее см. реализацию ниже.
const ROOM_TRACKS := ["lobby", "quiz", "room-night", "room-wardrobe", "room-kitchen", "room-care", "room-bank"]
## Константа `MODES`: часть поведения модуля; подробнее см. реализацию ниже.
const MODES := {"quiz": 1, "study": 1, "night": 2, "wardrobe": 3, "kitchen": 4, "care": 5, "bank": 6}
## Константа `EFFECTS`: часть поведения модуля; подробнее см. реализацию ниже.
const EFFECTS := {
	"click": ["click.wav", -8.0], "tab": ["tab.wav", -9.0], "hello": ["tab.wav", -10.0],
	"start": ["start.wav", -8.0], "correct": ["correct.wav", -8.0], "wrong": ["wrong.wav", -11.0],
	"near_miss": ["wonder.wav", -10.0], "reward": ["reward.wav", -8.0],
	"level": ["level.wav", -9.0], "finish": ["finish.wav", -8.0],
	"buy": ["buy.wav", -7.0], "save": ["save.wav", -7.0], "care": ["care.wav", -8.0],
	"eat": ["eat.wav", -6.0], "sleep": ["sleep.wav", -7.0], "wake": ["wake.wav", -7.0],
	"wardrobe": ["wardrobe.wav", -8.0], "dress": ["dress.wav", -7.0],
	"mentor_scale": ["mentor_scale.ogg", -8.0], "mentor_coin": ["mentor_coin.ogg", -10.0],
	"mentor_prop": ["mentor_prop.ogg", -8.0], "room_open": ["room_open.ogg", -7.0],
}
## Константа `VOICE_COUNTS`: часть поведения модуля; подробнее см. реализацию ниже.
const VOICE_COUNTS := {
	"hello": 2, "correct": 3, "wrong": 2, "near_miss": 2, "reward": 1, "level": 1,
	"finish": 1, "eat": 2, "sleep": 1, "wake": 1, "dress": 2, "care": 1,
}

## Состояние `_enabled`: часть поведения модуля; подробнее см. реализацию ниже.
var _enabled := true
## Состояние `_music_enabled`: часть поведения модуля; подробнее см. реализацию ниже.
var _music_enabled := true
## Состояние `_voice_enabled`: часть поведения модуля; подробнее см. реализацию ниже.
var _voice_enabled := true
## Состояние `_effects_enabled`: часть поведения модуля; подробнее см. реализацию ниже.
var _effects_enabled := true
## Состояние `_track_index`: часть поведения модуля; подробнее см. реализацию ниже.
var _track_index := 0
## Состояние `_track_gains`: часть поведения модуля; подробнее см. реализацию ниже.
var _track_gains := PackedFloat32Array()
## Состояние `_duck_db`: часть поведения модуля; подробнее см. реализацию ниже.
var _duck_db := 0.0
## Состояние `_music`: часть поведения модуля; подробнее см. реализацию ниже.
var _music: Array[AudioStreamPlayer] = []
## Состояние `_effects`: часть поведения модуля; подробнее см. реализацию ниже.
var _effects: Array[AudioStreamPlayer] = []
## Состояние `_effect_streams`: часть поведения модуля; подробнее см. реализацию ниже.
var _effect_streams := {}
## Состояние `_voice_streams`: часть поведения модуля; подробнее см. реализацию ниже.
var _voice_streams := {}
## Состояние `_last_voice_index`: часть поведения модуля; подробнее см. реализацию ниже.
var _last_voice_index := {}
## Состояние `_voice`: часть поведения модуля; подробнее см. реализацию ниже.
var _voice: AudioStreamPlayer
## Состояние `_narrating`: часть поведения модуля; подробнее см. реализацию ниже.
var _narrating := false
## Состояние `_next_effect`: часть поведения модуля; подробнее см. реализацию ниже.
var _next_effect := 0
## Состояние `_last_voice_at`: часть поведения модуля; подробнее см. реализацию ниже.
var _last_voice_at := -10000
## Состояние `_mix_tween`: часть поведения модуля; подробнее см. реализацию ниже.
var _mix_tween: Tween
## Состояние `_duck_tween`: часть поведения модуля; подробнее см. реализацию ниже.
var _duck_tween: Tween
## Состояние `_voice_tween`: часть поведения модуля; подробнее см. реализацию ниже.
var _voice_tween: Tween


## Функция `_ready`: часть поведения модуля; подробнее см. реализацию ниже.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for kind in EFFECTS:
		_effect_streams[kind] = _load_clip(BASE_PATH + "fx_" + EFFECTS[kind][0])
	for kind in VOICE_COUNTS:
		var variants: Array[AudioStream] = []
		for index in VOICE_COUNTS[kind]:
			var clip := _load_clip(BASE_PATH + "emotes/%s_%d.ogg" % [kind, index + 1])
			if clip:
				variants.append(clip)
		_voice_streams[kind] = variants
	_track_gains.resize(ROOM_TRACKS.size())
	_track_gains[_track_index] = 1.0
	for file in ROOM_TRACKS:
		var player := _new_player()
		var track := _load_clip(BASE_PATH + file + ".ogg") as AudioStreamOggVorbis
		if track:
			track.loop = true
			player.stream = track
		_music.append(player)
	for index in 4:
		_effects.append(_new_player())
	_voice = _new_player()
	_voice.finished.connect(_voice_finished)
	_update_music_gain()
	_refresh_enabled()
	_start_on_visible_frame()


## Функция `_start_on_visible_frame`: часть поведения модуля; подробнее см. реализацию ниже.
func _start_on_visible_frame() -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	if is_inside_tree() and _enabled:
		_start_track(_track_index)


## Функция `_exit_tree`: часть поведения модуля; подробнее см. реализацию ниже.
func _exit_tree() -> void:
	stop_all()


## Функция `stop_all`: часть поведения модуля; подробнее см. реализацию ниже.
func stop_all() -> void:
	_enabled = false
	for animation in [_mix_tween, _duck_tween, _voice_tween]:
		if animation and animation.is_valid():
			animation.kill()
	for player in _music + _effects:
		player.stop()
		player.stream = null
	if _voice:
		_voice.stop()
		_voice.stream = null


## Функция `play`: часть поведения модуля; подробнее см. реализацию ниже.
func play(kind: String) -> void:
	if not _enabled or not is_node_ready():
		return
	var effect := _effect_streams.get(kind) as AudioStream
	if _effects_enabled and effect:
		var player := _effects[_next_effect]
		_next_effect = (_next_effect + 1) % _effects.size()
		player.stream = effect
		player.volume_db = float(EFFECTS[kind][1])
		player.pitch_scale = randf_range(0.955, 1.05) if kind in ["click", "tab"] else 1.0
		player.play()
	_play_emote(kind)


## Функция `_play_emote`: часть поведения модуля; подробнее см. реализацию ниже.
func _play_emote(kind: String) -> void:
	var variants: Array = _voice_streams.get(kind, [])
	if not _voice_enabled or _narrating or variants.is_empty():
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
	var volume := -6.0 if kind in ["wrong", "near_miss", "sleep"] else -3.0
	_voice_tween.tween_callback(_speak.bind(variants[index], volume, false))


## Функция `narrate`: часть поведения модуля; подробнее см. реализацию ниже.
func narrate(text: String) -> float:
	if not _enabled or not _voice_enabled or not is_node_ready():
		return 0.0
	var line := text.strip_edges()
	if line.is_empty():
		return 0.0
	var clip := _load_clip(BASE_PATH + "mentor/" + line.sha256_text().left(16) + ".ogg")
	if clip:
		stop_voice()
		_speak(clip, -1.0, true)
		return clip.get_length()
	return 0.0


## Функция `set_narration_paused`: часть поведения модуля; подробнее см. реализацию ниже.
func set_narration_paused(paused: bool) -> void:
	if _narrating and is_instance_valid(_voice):
		_voice.stream_paused = paused
		_animate_duck(0.0 if paused else -12.0, 0.18)


## Функция `is_narrating`: часть поведения модуля; подробнее см. реализацию ниже.
func is_narrating() -> bool:
	return _narrating and _voice.playing


## Функция `stop_voice`: часть поведения модуля; подробнее см. реализацию ниже.
func stop_voice() -> void:
	if _voice_tween and _voice_tween.is_running():
		_voice_tween.kill()
	if _voice:
		var was_playing := _voice.playing
		_voice.stop()
		_voice.stream_paused = false
		_animate_duck(0.0, 0.25)
		if was_playing and not _narrating:
			speech_ended.emit()
		_narrating = false


## Функция `set_mode`: часть поведения модуля; подробнее см. реализацию ниже.
func set_mode(mode: String) -> void:
	var index: int = MODES.get(mode, 0)
	if index == _track_index:
		return
	_track_index = index
	if _mix_tween and _mix_tween.is_running():
		_mix_tween.kill()
	if not is_node_ready():
		return
	_start_track(index)
	_mix_tween = create_tween()
	_mix_tween.tween_method(_mix_tracks.bind(_track_gains.duplicate(), index), 0.0, 1.0, 0.75).set_trans(Tween.TRANS_SINE)
	_mix_tween.tween_callback(_stop_inactive_tracks)


## Функция `_start_track`: часть поведения модуля; подробнее см. реализацию ниже.
func _start_track(index: int) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var player := _music[index]
	if player.stream and not player.playing:
		player.play()
		player.stream_paused = not _music_enabled


## Функция `_stop_inactive_tracks`: часть поведения модуля; подробнее см. реализацию ниже.
func _stop_inactive_tracks() -> void:
	for index in _music.size():
		if index != _track_index:
			_music[index].stop()


## Функция `set_enabled`: часть поведения модуля; подробнее см. реализацию ниже.
func set_enabled(enabled: bool) -> void:
	_enabled = enabled
	_refresh_enabled()


## Функция `set_music_enabled`: часть поведения модуля; подробнее см. реализацию ниже.
func set_music_enabled(enabled: bool) -> void:
	_music_enabled = enabled
	_refresh_enabled()


## Функция `set_voice_enabled`: часть поведения модуля; подробнее см. реализацию ниже.
func set_voice_enabled(enabled: bool) -> void:
	_voice_enabled = enabled
	_refresh_enabled()


## Функция `set_effects_enabled`: часть поведения модуля; подробнее см. реализацию ниже.
func set_effects_enabled(enabled: bool) -> void:
	_effects_enabled = enabled
	_refresh_enabled()


## Функция `_new_player`: часть поведения модуля; подробнее см. реализацию ниже.
func _new_player() -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	add_child(player)
	return player


## Функция `_load_clip`: часть поведения модуля; подробнее см. реализацию ниже.
func _load_clip(path: String) -> AudioStream:
	if ResourceLoader.exists(path):
		return load(path) as AudioStream
	return null


## Функция `_refresh_enabled`: часть поведения модуля; подробнее см. реализацию ниже.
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


## Функция `_speak`: часть поведения модуля; подробнее см. реализацию ниже.
func _speak(spoken: AudioStream, volume: float, narration: bool) -> void:
	_narrating = narration
	_voice.stream = spoken
	_voice.volume_db = volume
	_voice.play()
	_animate_duck(-12.0 if narration else -8.0, 0.11)
	if not narration:
		speech_started.emit(spoken.get_length())


## Функция `_voice_finished`: часть поведения модуля; подробнее см. реализацию ниже.
func _voice_finished() -> void:
	_animate_duck(0.0, 0.28)
	if not _narrating:
		speech_ended.emit()
	_narrating = false


## Функция `_animate_duck`: часть поведения модуля; подробнее см. реализацию ниже.
func _animate_duck(target: float, duration: float) -> void:
	if _duck_tween and _duck_tween.is_running():
		_duck_tween.kill()
	_duck_tween = create_tween()
	_duck_tween.tween_method(_set_music_duck, _duck_db, target, duration)


## Функция `_set_music_duck`: часть поведения модуля; подробнее см. реализацию ниже.
func _set_music_duck(value: float) -> void:
	_duck_db = value
	_update_music_gain()


## Функция `_mix_tracks`: часть поведения модуля; подробнее см. реализацию ниже.
func _mix_tracks(progress: float, from: PackedFloat32Array, to: int) -> void:
	for index in _track_gains.size():
		_track_gains[index] = lerpf(from[index], 1.0 if index == to else 0.0, progress)
	_update_music_gain()


## Функция `_update_music_gain`: часть поведения модуля; подробнее см. реализацию ниже.
func _update_music_gain() -> void:
	for index in _music.size():
		var scene_db := -26.0 if index == MODES["night"] else -17.0
		_music[index].volume_db = scene_db + _duck_db + linear_to_db(maxf(0.0001, sqrt(_track_gains[index])))
