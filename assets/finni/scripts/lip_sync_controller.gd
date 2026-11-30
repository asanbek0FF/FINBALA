extends Node

signal speech_started(text: String)
signal speech_finished

const ALPHABET := {
	&"viseme_A": "ааяa", &"viseme_E": "эеёe", &"viseme_I": "иыйi",
	&"viseme_O": "оo", &"viseme_U": "уюuw", &"viseme_MBP": "мбпmbp",
	&"viseme_FV": "фвfv", &"viseme_L": "лльl",
}

var audio: AudioStreamPlayer3D
var active := false
var weights: Dictionary = {}
var uses_system_voice := false
var _elapsed := 0.0
var _duration := 0.0
var _segments: Array[Dictionary] = []
var _segment := 0
var _tts_id := 0
var _transcript := ""
var _timed_cues := false
var _pcm := PackedByteArray()
var _pcm_channels := 1
var _pcm_rate := 0
var _pcm_format := AudioStreamWAV.FORMAT_16_BITS
var _energy := 0.0
var _has_stream := false


func configure(player: AudioStreamPlayer3D) -> void:
	audio = player


func speak(message: String, recording: AudioStream = null, cues: Array[Dictionary] = []) -> bool:
	if message.strip_edges().is_empty() and recording == null:
		return false
	stop()
	_transcript = message
	_duration = 0.0
	_elapsed = 0.0
	_segment = 0
	_segments.clear()
	weights.clear()
	_pcm.clear()
	_pcm_rate = 0
	_energy = 0
	_timed_cues = not cues.is_empty()
	_has_stream = recording != null
	if _timed_cues:
		for cue in cues:
			var start := maxf(0, float(cue.get("time", 0.0)))
			var length := maxf(.02, float(cue.get("duration", .10)))
			var name := StringName(cue.get("viseme", &"viseme_REST"))
			if ALPHABET.has(name) or name == &"viseme_REST":
				_segments.append({"time": start, "duration": length, "viseme": name})
				_duration = maxf(_duration, start + length)
		_segments.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.time < b.time)
	elif not message.is_empty():
		for letter in message.to_lower():
			var viseme := _viseme(letter)
			var length := .115
			if letter in [".", "!", "?", "…"]:
				length = .23
			elif letter in [" ", ",", "-", ":"]:
				length = .075
			_segments.append({"time": _duration, "duration": length, "viseme": viseme})
			_duration += length
	if recording != null:
		var length := recording.get_length()
		if length > 0.0:
			if not _timed_cues and _duration > 0:
				var stretch := length / _duration
				for cue in _segments:
					cue.time *= stretch
					cue.duration *= stretch
			_duration = length
		if recording is AudioStreamWAV:
			var wav := recording as AudioStreamWAV
			if wav.format == AudioStreamWAV.FORMAT_8_BITS or wav.format == AudioStreamWAV.FORMAT_16_BITS:
				_pcm = wav.data
				_pcm_channels = 2 if wav.stereo else 1
				_pcm_rate = wav.mix_rate
				_pcm_format = wav.format
		audio.stream = recording
		audio.play()
	elif DisplayServer.get_name() != "headless":
		var preferred := "en"
		for i in message.length():
			var point := message.unicode_at(i)
			if 0x0400 <= point and point <= 0x04ff:
				preferred = "ru"
				break
		var voices := DisplayServer.tts_get_voices_for_language(preferred)
		if not voices.is_empty():
			_tts_id = int(get_instance_id() % 2147483646) + 1
			DisplayServer.tts_speak(message, voices[0], 85, 1.06, .98, _tts_id, false)
			uses_system_voice = true
	active = true
	speech_started.emit(_transcript)
	return true


func _viseme(letter: String) -> StringName:
	for name in ALPHABET:
		if String(ALPHABET[name]).contains(letter):
			return name
	if letter in [" ", ".", ",", "-", "!", "?", "…", ":"]:
		return &"viseme_REST"
	return &"viseme_E"


func _rms(at: float) -> float:
	var frame := int(at * _pcm_rate)
	var width := 2 if _pcm_format == AudioStreamWAV.FORMAT_16_BITS else 1
	var end := mini(frame + int(_pcm_rate * .022), _pcm.size() / (width * _pcm_channels))
	var sum := 0.0
	var count := 0
	for i in range(frame, end, 5):
		for c in _pcm_channels:
			var offset := (i * _pcm_channels + c) * width
			var sample := float(_pcm.decode_s16(offset)) / 32768.0 if width == 2 else float(_pcm.decode_s8(offset)) / 128.0
			sum += sample * sample
			count += 1
	return sqrt(sum / float(maxi(1, count)))


func advance(delta: float) -> void:
	if not active:
		return
	_elapsed += delta
	var time := _elapsed
	if _has_stream and audio.playing and DisplayServer.get_name() != "headless":
		time = audio.get_playback_position()
	if time >= _duration + .06 or (_has_stream and not audio.playing and _elapsed > .14 and DisplayServer.get_name() != "headless"):
		if not uses_system_voice or not DisplayServer.tts_is_speaking() or _elapsed > _duration + 8.0:
			_finish()
			return
	var amplitude := 1.0
	if _pcm_rate > 0:
		var goal := clampf(_rms(time) * 5.4, 0.0, 1.0)
		_energy = lerpf(_energy, goal, 1.0 - exp(-delta * 24.0))
		amplitude = _energy
	while _segment + 1 < _segments.size() and time >= float(_segments[_segment + 1].time):
		_segment += 1
	weights.clear()
	if not _segments.is_empty():
		var cue := _segments[_segment]
		var age := time - float(cue.time)
		var length := float(cue.duration)
		if age >= 0 and age < length:
			var envelope := smoothstep(0.0, length * .22, age) * (1.0 - smoothstep(length * .69, length, age))
			var shape: StringName = cue.viseme
			var power := envelope * (1.0 if shape in [&"viseme_MBP", &"viseme_REST"] else lerpf(.32, 1.0, amplitude))
			weights[shape] = power
	elif _pcm_rate > 0:
		weights[&"mouth_open"] = amplitude * .88
	# Reserve ownership of the jaw during pauses, including punctuation.
	if weights.is_empty():
		weights[&"viseme_REST"] = .22


func _finish() -> void:
	active = false
	uses_system_voice = false
	weights.clear()
	speech_finished.emit()


func stop() -> void:
	if not active:
		return
	if _has_stream:
		audio.stop()
	# DisplayServer TTS uses a process-wide queue. Do not cancel other actors.
	_finish()

