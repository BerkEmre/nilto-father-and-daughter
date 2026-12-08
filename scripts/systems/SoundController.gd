class_name SoundController
extends Node

@export_group("Optional Custom Streams")
@export var father_step_stream: AudioStream
@export var daughter_step_stream: AudioStream
@export var mechanism_stream: AudioStream
@export var completion_stream: AudioStream

@export_group("Volume (dB)")
@export var step_volume_db: float = -10.0
@export var chime_volume_db: float = -6.0

const MIX_RATE: float = 22050.0

var _step_player: AudioStreamPlayer
var _chime_player: AudioStreamPlayer
var _whisper_player: AudioStreamPlayer
var _custom_player: AudioStreamPlayer


func _ready() -> void:
	_step_player = _create_gen_player(0.25, step_volume_db)
	_chime_player = _create_gen_player(1.8, chime_volume_db)
	_whisper_player = _create_gen_player(0.9, chime_volume_db - 4.0)
	_custom_player = AudioStreamPlayer.new()
	add_child(_custom_player)


func _is_sfx_enabled() -> bool:
	var am := get_node_or_null("/root/AudioManager")
	if am:
		return bool(am.sfx_enabled)
	return true


func play_footstep(is_heavy: bool) -> void:
	if not _is_sfx_enabled():
		return
	var custom: AudioStream = father_step_stream if is_heavy else daughter_step_stream
	if custom:
		_custom_player.stream = custom
		_custom_player.volume_db = step_volume_db
		_custom_player.play()
		return

	if not _step_player.playing:
		_step_player.play()
	var playback := _step_player.get_stream_playback() as AudioStreamGeneratorPlayback
	if not playback:
		return

	var duration: float = 0.095 if is_heavy else 0.045
	var start_freq: float = 74.0 if is_heavy else 245.0
	var end_freq: float = 34.0 if is_heavy else 145.0
	var gain: float = 0.35 if is_heavy else 0.2
	var frames: int = mini(int(MIX_RATE * duration), playback.get_frames_available())
	var phase: float = 0.0

	for i in frames:
		var t: float = float(i) / float(maxi(frames, 1))
		var freq: float = lerpf(start_freq, end_freq, t)
		var env: float = pow(1.0 - t, 2.2)
		phase += TAU * freq / MIX_RATE
		var sample: float = sin(phase) * env * gain
		playback.push_frame(Vector2(sample, sample))


func play_mechanism_chime(root_hz: float = 523.25) -> void:
	if not _is_sfx_enabled():
		return
	if mechanism_stream:
		_custom_player.stream = mechanism_stream
		_custom_player.volume_db = chime_volume_db
		_custom_player.play()
		return
	_play_kalimba_chord([root_hz, root_hz * 1.5], 0.75, 0.22)


func play_completion_note(root_hz: float = 523.25) -> void:
	if not _is_sfx_enabled():
		return
	if completion_stream:
		_custom_player.stream = completion_stream
		_custom_player.volume_db = chime_volume_db
		_custom_player.play()
		return
	_play_kalimba_chord([root_hz, root_hz * 1.25, root_hz * 1.5], 1.5, 0.28)


func play_echo_chime() -> void:
	if not _is_sfx_enabled():
		return
	_play_kalimba_chord([659.25, 880.0, 1318.51], 1.1, 0.24)


func play_dialogue_whisper(speaker: String) -> void:
	if not _is_sfx_enabled():
		return
	if not _whisper_player:
		return
	_whisper_player.stop()
	_whisper_player.play()
	var playback := _whisper_player.get_stream_playback() as AudioStreamGeneratorPlayback
	if not playback:
		return

	var is_father: bool = (speaker == "father")
	var freqs: Array = [220.0, 329.63] if is_father else [783.99, 1174.66]
	var duration: float = 0.55 if is_father else 0.65
	var gain: float = 0.16 if is_father else 0.12
	var frames: int = mini(int(MIX_RATE * duration), playback.get_frames_available())
	var phases: Array[float] = []
	phases.resize(freqs.size())
	phases.fill(0.0)

	for i in frames:
		var t: float = float(i) / float(maxi(frames, 1))
		var sample: float = 0.0
		for idx in freqs.size():
			var stagger: float = float(idx) * (0.04 if is_father else 0.06)
			if t < stagger:
				continue
			var local_t: float = (t - stagger) / maxf(1.0 - stagger, 0.01)
			var decay: float = 4.2 if is_father else 5.5
			var env: float = exp(-local_t * decay) * minf(local_t * 32.0, 1.0)
			phases[idx] += TAU * freqs[idx] / MIX_RATE
			var tone: float = sin(phases[idx]) * 0.8 + sin(phases[idx] * 2.0) * (0.15 if is_father else 0.22)
			sample += tone * env
		sample = (sample / maxf(float(freqs.size()), 1.0)) * gain
		playback.push_frame(Vector2(sample, sample))


func _play_kalimba_chord(freqs: Array, duration: float, gain: float) -> void:
	_chime_player.stop()
	_chime_player.play()
	var playback := _chime_player.get_stream_playback() as AudioStreamGeneratorPlayback
	if not playback:
		return

	var frames: int = mini(int(MIX_RATE * duration), playback.get_frames_available())
	var phases: Array[float] = []
	phases.resize(freqs.size())
	phases.fill(0.0)

	for i in frames:
		var t: float = float(i) / float(maxi(frames, 1))
		var sample: float = 0.0
		for idx in freqs.size():
			var stagger: float = float(idx) * 0.055
			if t < stagger:
				continue
			var local_t: float = (t - stagger) / maxf(1.0 - stagger, 0.01)
			var env: float = exp(-local_t * 3.8) * minf(local_t * 40.0, 1.0)
			phases[idx] += TAU * freqs[idx] / MIX_RATE
			var tone: float = sin(phases[idx]) * 0.75 + sin(phases[idx] * 2.0) * 0.25
			sample += tone * env
		sample = (sample / maxf(float(freqs.size()), 1.0)) * gain
		playback.push_frame(Vector2(sample, sample))


func _create_gen_player(buffer_len: float, volume_db: float) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = MIX_RATE
	gen.buffer_length = buffer_len
	player.stream = gen
	player.volume_db = volume_db
	add_child(player)
	return player
