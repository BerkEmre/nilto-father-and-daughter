extends Node

signal music_enabled_changed(enabled: bool)
signal sfx_enabled_changed(enabled: bool)

const AUDIO_CFG_PATH := "user://audio_settings.cfg"
const MIX_RATE: float = 22050.0
const BUFFER_LENGTH: float = 0.6

var music_enabled: bool = true
var sfx_enabled: bool = true

var _player: AudioStreamPlayer
var _playback: AudioStreamGeneratorPlayback

var _current_track: String = ""
var _pending_track: String = ""
var _fade_gain: float = 0.0
var _target_gain: float = 0.0

# Synthesis state
var _time: float = 0.0
var _step_timer: float = 0.0
var _step_index: int = 0
var _pad_phases: Array[float] = [0.0, 0.0, 0.0]
var _note_phase: float = 0.0
var _note_overtone_phase: float = 0.0
var _note_freq: float = 261.63
var _note_env: float = 0.0
var _note_decay: float = 1.8

# Track definitions: scale frequencies (Hz), pad chord (Hz), step interval (sec), base gain, timbre
const TRACKS: Dictionary = {
	"menu": {
		"scale": [261.63, 293.66, 329.63, 392.00, 440.00, 523.25], # C major pentatonic
		"pattern": [0, 2, 4, 3, 5, 4, 2, 1],
		"chords": [
			[130.81, 196.00, 261.63], # C
			[110.00, 164.81, 220.00], # Am
			[87.31, 130.81, 174.61],  # F
			[98.00, 146.83, 196.00],  # G
		],
		"step_sec": 0.95,
		"decay": 1.6,
		"pad_gain": 0.055,
		"note_gain": 0.065,
		"overtone": 0.18,
	},
	"pack_01": {
		# İlk Işığın İzinde: Warm morning/golden F major pentatonic
		"scale": [349.23, 392.00, 440.00, 523.25, 587.33, 698.46], # F4, G4, A4, C5, D5, F5
		"pattern": [0, 2, 3, 4, 3, 2, 1, 3],
		"chords": [
			[174.61, 261.63, 349.23], # F
			[146.83, 220.00, 293.66], # Dm
			[116.54, 174.61, 233.08], # Bb
			[130.81, 196.00, 261.63], # C
		],
		"step_sec": 0.85,
		"decay": 1.9,
		"pad_gain": 0.05,
		"note_gain": 0.07,
		"overtone": 0.22,
	},
	"pack_02": {
		# Unutulmuş Fenerler: Mysterious glowing E Dorian
		"scale": [329.63, 369.99, 392.00, 493.88, 554.37, 587.33, 659.25], # E4, F#4, G4, B4, C#5, D5, E5
		"pattern": [0, 3, 2, 4, 3, 1, 5, 3],
		"chords": [
			[164.81, 246.94, 329.63], # Em
			[146.83, 220.00, 293.66], # D
			[130.81, 196.00, 246.94], # Cmaj7
			[123.47, 185.00, 246.94], # Bm
		],
		"step_sec": 1.05,
		"decay": 1.5,
		"pad_gain": 0.06,
		"note_gain": 0.06,
		"overtone": 0.28,
	},
	"pack_03": {
		# Rüzgarın Masalı: Airy uplifting G Lydian / G major
		"scale": [392.00, 440.00, 493.88, 554.37, 587.33, 739.99, 783.99], # G4, A4, B4, C#5, D5, F#5, G5
		"pattern": [0, 2, 4, 6, 4, 3, 2, 1],
		"chords": [
			[196.00, 293.66, 392.00], # G
			[164.81, 246.94, 329.63], # Em
			[146.83, 220.00, 293.66], # D
			[130.81, 196.00, 293.66], # Csus2
		],
		"step_sec": 0.78,
		"decay": 2.1,
		"pad_gain": 0.05,
		"note_gain": 0.068,
		"overtone": 0.20,
	},
}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_load_settings()

	_player = AudioStreamPlayer.new()
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = MIX_RATE
	gen.buffer_length = BUFFER_LENGTH
	_player.stream = gen
	_player.volume_db = -6.0
	_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_player)

	if music_enabled:
		_player.play()
		_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback


func play_track(track_id: String) -> void:
	if not TRACKS.has(track_id):
		track_id = "pack_01"
	if _current_track == track_id and _pending_track == "":
		return
	if _current_track == "":
		_current_track = track_id
		_reset_melody_state()
		_target_gain = 1.0 if music_enabled else 0.0
	else:
		_pending_track = track_id
		_target_gain = 0.0


func play_music_for_pack(pack_id: String) -> void:
	if TRACKS.has(pack_id):
		play_track(pack_id)
	else:
		play_track("pack_01")


func set_music_enabled(enabled: bool) -> void:
	if music_enabled == enabled:
		return
	music_enabled = enabled
	_save_settings()
	if music_enabled:
		if not _player.playing:
			_player.play()
			_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback
		_target_gain = 1.0
	else:
		_target_gain = 0.0
	music_enabled_changed.emit(music_enabled)


func toggle_music() -> void:
	set_music_enabled(not music_enabled)


func set_sfx_enabled(enabled: bool) -> void:
	if sfx_enabled == enabled:
		return
	sfx_enabled = enabled
	_save_settings()
	sfx_enabled_changed.emit(sfx_enabled)


func toggle_sfx() -> void:
	set_sfx_enabled(not sfx_enabled)


func _reset_melody_state() -> void:
	_step_timer = 0.0
	_step_index = 0
	_note_env = 0.0


func _process(delta: float) -> void:
	if _current_track == "":
		return

	# Handle smooth fade in / out / crossfade
	var fade_speed: float = 2.2 if _pending_track != "" else 1.8
	_fade_gain = move_toward(_fade_gain, _target_gain, delta * fade_speed)

	if _pending_track != "" and _fade_gain <= 0.01:
		_current_track = _pending_track
		_pending_track = ""
		_reset_melody_state()
		_target_gain = 1.0 if music_enabled else 0.0

	if not music_enabled and _fade_gain <= 0.001:
		if _player.playing:
			_player.stop()
			_playback = null
		return

	if not _player.playing:
		_player.play()
		_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback

	if not _playback:
		return

	_fill_audio_buffer()


func _fill_audio_buffer() -> void:
	var available: int = _playback.get_frames_available()
	if available <= 0:
		return

	var track: Dictionary = TRACKS.get(_current_track, TRACKS["pack_01"])
	var scale_freqs: Array = track["scale"]
	var pattern: Array = track["pattern"]
	var chords: Array = track["chords"]
	var step_sec: float = float(track["step_sec"])
	var decay: float = float(track["decay"])
	var pad_gain: float = float(track["pad_gain"])
	var note_gain: float = float(track["note_gain"])
	var overtone: float = float(track["overtone"])

	var dt: float = 1.0 / MIX_RATE

	for _i in available:
		_time += dt
		_step_timer -= dt
		if _step_timer <= 0.0:
			_step_timer = step_sec
			var pat_idx: int = int(pattern[_step_index % pattern.size()])
			_note_freq = float(scale_freqs[pat_idx % scale_freqs.size()])
			_note_env = 1.0
			_note_decay = decay
			_step_index += 1

		# Determine current pad chord (changes every 4 melody notes)
		var chord_idx: int = ((_step_index - 1) / 4) % chords.size()
		if chord_idx < 0:
			chord_idx = 0
		var chord: Array = chords[chord_idx]

		# Soft breathing pad
		var pad_sample: float = 0.0
		for c_idx in mini(chord.size(), 3):
			var c_freq: float = float(chord[c_idx])
			_pad_phases[c_idx] = fmod(_pad_phases[c_idx] + TAU * c_freq * dt, TAU)
			pad_sample += sin(_pad_phases[c_idx])
		pad_sample /= 3.0

		# Gentle LFO breathing on pad
		var lfo: float = 0.78 + 0.22 * sin(_time * 0.45)
		pad_sample *= pad_gain * lfo

		# Soft plucked kalimba/harp note
		var note_sample: float = 0.0
		if _note_env > 0.0005:
			_note_phase = fmod(_note_phase + TAU * _note_freq * dt, TAU)
			_note_overtone_phase = fmod(_note_overtone_phase + TAU * (_note_freq * 2.0) * dt, TAU)
			var attack: float = minf((1.0 - _note_env) * 35.0 + 0.15, 1.0)
			note_sample = (sin(_note_phase) * (1.0 - overtone) + sin(_note_overtone_phase) * overtone) * _note_env * attack * note_gain
			_note_env *= exp(-_note_decay * dt)

		var total: float = (pad_sample + note_sample) * _fade_gain
		# Subtle stereo width
		var left: float = total * 0.96 + pad_sample * 0.04 * _fade_gain
		var right: float = total * 0.96 - pad_sample * 0.04 * _fade_gain
		_playback.push_frame(Vector2(left, right))


func _load_settings() -> void:
	var cfg := ConfigFile.new()
	var err: Error = cfg.load(AUDIO_CFG_PATH)
	if err != OK:
		music_enabled = true
		sfx_enabled = true
		return
	music_enabled = bool(cfg.get_value("audio", "music_enabled", true))
	sfx_enabled = bool(cfg.get_value("audio", "sfx_enabled", true))


func _save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "music_enabled", music_enabled)
	cfg.set_value("audio", "sfx_enabled", sfx_enabled)
	cfg.save(AUDIO_CFG_PATH)
