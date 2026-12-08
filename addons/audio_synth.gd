class_name AudioSynth
extends Node

const SAMPLE_RATE: int = 22050

var _sounds: Dictionary = {}
var _music_stream: AudioStreamWAV
var _players: Array[AudioStreamPlayer] = []
var _music_player: AudioStreamPlayer
var _pool_index: int = 0

var sfx_volume: float = 0.8
var music_volume: float = 0.5
var music_enabled: bool = true

func _init() -> void:
	_generate_all_sounds()
	_generate_music()
	for i in range(8):
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		_players.append(p)
	_music_player = AudioStreamPlayer.new()

func _ready() -> void:
	for p in _players:
		if p.get_parent() == null:
			add_child(p)
	if _music_player.get_parent() == null:
		add_child(_music_player)
	_music_player.stream = _music_stream
	_music_player.volume_db = linear_to_db(music_volume)
	if music_enabled and _music_stream != null:
		_music_player.play()

func play(sfx_name: String, pitch: float = 1.0, vol_mult: float = 1.0) -> void:
	if not _sounds.has(sfx_name) or sfx_volume <= 0.01 or _players.is_empty():
		return
	
	var p: AudioStreamPlayer = _players[_pool_index]
	_pool_index = (_pool_index + 1) % _players.size()
	
	if not p.is_inside_tree():
		return
	
	p.stream = _sounds[sfx_name]
	p.pitch_scale = pitch
	p.volume_db = linear_to_db(sfx_volume * vol_mult)
	p.play()

func set_sfx_volume(val: float) -> void:
	sfx_volume = clampf(val, 0.0, 1.0)

func set_music_volume(val: float) -> void:
	music_volume = clampf(val, 0.0, 1.0)
	if _music_player != null:
		_music_player.volume_db = linear_to_db(music_volume)

func toggle_music(enabled: bool) -> void:
	music_enabled = enabled
	if _music_player != null:
		if music_enabled:
			if not _music_player.playing:
				_music_player.play()
		else:
			_music_player.stop()

# ─────────────────────────────────────────────────────────────────────────────
# Audio Synthesis Engines
# ─────────────────────────────────────────────────────────────────────────────

func _create_wav(data: PackedByteArray, loop: bool = false, loop_begin: int = 0, loop_end: int = 0) -> AudioStreamWAV:
	var wav: AudioStreamWAV = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = data
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = loop_begin
		wav.loop_end = loop_end
	return wav

func _pack_samples(samples: Array[float]) -> PackedByteArray:
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in range(samples.size()):
		var clamped: float = clampf(samples[i], -1.0, 1.0)
		var val16: int = int(clamped * 32767.0)
		var idx: int = i * 2
		bytes[idx] = val16 & 0xFF
		bytes[idx + 1] = (val16 >> 8) & 0xFF
	return bytes

func _generate_all_sounds() -> void:
	_sounds["jump"] = _gen_jump()
	_sounds["double_jump"] = _gen_double_jump()
	_sounds["land"] = _gen_land()
	_sounds["footstep"] = _gen_footstep()
	_sounds["slide"] = _gen_slide()
	_sounds["wall_run"] = _gen_wall_run()
	_sounds["vault"] = _gen_vault()
	_sounds["checkpoint"] = _gen_checkpoint()
	_sounds["finish"] = _gen_finish()
	_sounds["bounce"] = _gen_bounce()
	_sounds["fall"] = _gen_fall()
	_sounds["hover"] = _gen_hover()
	_sounds["click"] = _gen_click()
	_sounds["thunder"] = _gen_thunder()

func _gen_jump() -> AudioStreamWAV:
	var duration: float = 0.16
	var total_samples: int = int(SAMPLE_RATE * duration)
	var samples: Array[float] = []
	samples.resize(total_samples)
	var phase: float = 0.0
	for i in range(total_samples):
		var t: float = float(i) / float(total_samples)
		var freq: float = lerpf(180.0, 460.0, sqrt(t))
		phase += freq * (TAU / float(SAMPLE_RATE))
		var env: float = (1.0 - t) * (1.0 - t)
		samples[i] = sin(phase) * env * 0.75
	return _create_wav(_pack_samples(samples))

func _gen_double_jump() -> AudioStreamWAV:
	var duration: float = 0.22
	var total_samples: int = int(SAMPLE_RATE * duration)
	var samples: Array[float] = []
	samples.resize(total_samples)
	var phase1: float = 0.0
	var phase2: float = 0.0
	for i in range(total_samples):
		var t: float = float(i) / float(total_samples)
		var freq1: float = lerpf(380.0, 850.0, t)
		var freq2: float = lerpf(570.0, 1275.0, t)
		phase1 += freq1 * (TAU / float(SAMPLE_RATE))
		phase2 += freq2 * (TAU / float(SAMPLE_RATE))
		var noise: float = (randf() * 2.0 - 1.0) * 0.15
		var env: float = sin(t * PI) * (1.0 - t * 0.5)
		samples[i] = (sin(phase1) * 0.5 + sin(phase2) * 0.35 + noise) * env * 0.8
	return _create_wav(_pack_samples(samples))

func _gen_land() -> AudioStreamWAV:
	var duration: float = 0.15
	var total_samples: int = int(SAMPLE_RATE * duration)
	var samples: Array[float] = []
	samples.resize(total_samples)
	var phase: float = 0.0
	for i in range(total_samples):
		var t: float = float(i) / float(total_samples)
		var freq: float = lerpf(140.0, 40.0, t)
		phase += freq * (TAU / float(SAMPLE_RATE))
		var noise: float = (randf() * 2.0 - 1.0) * (1.0 - t) * 0.45
		var env: float = pow(1.0 - t, 2.5)
		samples[i] = (sin(phase) * 0.65 + noise) * env * 0.85
	return _create_wav(_pack_samples(samples))

func _gen_footstep() -> AudioStreamWAV:
	var duration: float = 0.06
	var total_samples: int = int(SAMPLE_RATE * duration)
	var samples: Array[float] = []
	samples.resize(total_samples)
	var phase: float = 0.0
	for i in range(total_samples):
		var t: float = float(i) / float(total_samples)
		var freq: float = lerpf(120.0, 60.0, t)
		phase += freq * (TAU / float(SAMPLE_RATE))
		var noise: float = (randf() * 2.0 - 1.0) * 0.35
		var env: float = (1.0 - t) * (1.0 - t)
		samples[i] = (sin(phase) * 0.4 + noise) * env * 0.35
	return _create_wav(_pack_samples(samples))

func _gen_slide() -> AudioStreamWAV:
	var duration: float = 0.38
	var total_samples: int = int(SAMPLE_RATE * duration)
	var samples: Array[float] = []
	samples.resize(total_samples)
	var filter_val: float = 0.0
	for i in range(total_samples):
		var t: float = float(i) / float(total_samples)
		var raw_noise: float = randf() * 2.0 - 1.0
		filter_val = lerpf(filter_val, raw_noise, 0.12)
		var env: float = sin(t * PI)
		samples[i] = filter_val * env * 0.7
	return _create_wav(_pack_samples(samples))

func _gen_wall_run() -> AudioStreamWAV:
	var duration: float = 0.09
	var total_samples: int = int(SAMPLE_RATE * duration)
	var samples: Array[float] = []
	samples.resize(total_samples)
	for i in range(total_samples):
		var t: float = float(i) / float(total_samples)
		var noise: float = randf() * 2.0 - 1.0
		var env: float = pow(1.0 - t, 1.8)
		samples[i] = noise * env * 0.4
	return _create_wav(_pack_samples(samples))

func _gen_vault() -> AudioStreamWAV:
	var duration: float = 0.18
	var total_samples: int = int(SAMPLE_RATE * duration)
	var samples: Array[float] = []
	samples.resize(total_samples)
	var phase: float = 0.0
	for i in range(total_samples):
		var t: float = float(i) / float(total_samples)
		var freq: float = lerpf(180.0, 480.0, t * t)
		phase += freq * (TAU / float(SAMPLE_RATE))
		var noise: float = (randf() * 2.0 - 1.0) * 0.25
		var env: float = sin(t * PI)
		samples[i] = (sin(phase) * 0.6 + noise) * env * 0.75
	return _create_wav(_pack_samples(samples))

func _gen_checkpoint() -> AudioStreamWAV:
	var duration: float = 0.42
	var total_samples: int = int(SAMPLE_RATE * duration)
	var samples: Array[float] = []
	samples.resize(total_samples)
	var p1: float = 0.0
	var p2: float = 0.0
	for i in range(total_samples):
		var t: float = float(i) / float(total_samples)
		# Note 1: E5 (659Hz) -> Note 2: B5 (987Hz)
		var freq: float = 659.25 if t < 0.35 else 987.77
		p1 += freq * (TAU / float(SAMPLE_RATE))
		p2 += (freq * 2.0) * (TAU / float(SAMPLE_RATE))
		var env: float = 1.0 - (t if t < 0.35 else (t - 0.35) / 0.65)
		samples[i] = (sin(p1) * 0.6 + sin(p2) * 0.25) * env * 0.8
	return _create_wav(_pack_samples(samples))

func _gen_finish() -> AudioStreamWAV:
	var duration: float = 0.85
	var total_samples: int = int(SAMPLE_RATE * duration)
	var samples: Array[float] = []
	samples.resize(total_samples)
	var notes: Array[float] = [523.25, 659.25, 783.99, 1046.50] # C5, E5, G5, C6
	var p: float = 0.0
	for i in range(total_samples):
		var t: float = float(i) / float(total_samples)
		var note_idx: int = clampi(int(t * 4.0), 0, 3)
		var freq: float = notes[note_idx]
		p += freq * (TAU / float(SAMPLE_RATE))
		var local_t: float = fmod(t * 4.0, 1.0)
		var env: float = (1.0 - local_t * 0.85) * (1.0 - t * 0.3)
		samples[i] = (sin(p) * 0.6 + sin(p * 2.0) * 0.2) * env * 0.85
	return _create_wav(_pack_samples(samples))

func _gen_bounce() -> AudioStreamWAV:
	var duration: float = 0.26
	var total_samples: int = int(SAMPLE_RATE * duration)
	var samples: Array[float] = []
	samples.resize(total_samples)
	var phase: float = 0.0
	for i in range(total_samples):
		var t: float = float(i) / float(total_samples)
		var mod: float = sin(t * 60.0) * 120.0
		var freq: float = lerpf(220.0, 780.0, t) + mod
		phase += freq * (TAU / float(SAMPLE_RATE))
		var env: float = pow(1.0 - t, 1.3)
		samples[i] = sin(phase) * env * 0.75
	return _create_wav(_pack_samples(samples))

func _gen_fall() -> AudioStreamWAV:
	var duration: float = 0.35
	var total_samples: int = int(SAMPLE_RATE * duration)
	var samples: Array[float] = []
	samples.resize(total_samples)
	var phase: float = 0.0
	for i in range(total_samples):
		var t: float = float(i) / float(total_samples)
		var freq: float = lerpf(450.0, 90.0, t * t)
		phase += freq * (TAU / float(SAMPLE_RATE))
		var env: float = (1.0 - t)
		samples[i] = sin(phase) * env * 0.65
	return _create_wav(_pack_samples(samples))

func _gen_hover() -> AudioStreamWAV:
	var duration: float = 0.04
	var total_samples: int = int(SAMPLE_RATE * duration)
	var samples: Array[float] = []
	samples.resize(total_samples)
	var phase: float = 0.0
	for i in range(total_samples):
		var t: float = float(i) / float(total_samples)
		phase += 880.0 * (TAU / float(SAMPLE_RATE))
		var env: float = (1.0 - t) * (1.0 - t)
		samples[i] = sin(phase) * env * 0.35
	return _create_wav(_pack_samples(samples))

func _gen_click() -> AudioStreamWAV:
	var duration: float = 0.05
	var total_samples: int = int(SAMPLE_RATE * duration)
	var samples: Array[float] = []
	samples.resize(total_samples)
	var phase: float = 0.0
	for i in range(total_samples):
		var t: float = float(i) / float(total_samples)
		phase += 1400.0 * (TAU / float(SAMPLE_RATE))
		var noise: float = (randf() * 2.0 - 1.0) * 0.3
		var env: float = pow(1.0 - t, 3.0)
		samples[i] = (sin(phase) * 0.5 + noise) * env * 0.55
	return _create_wav(_pack_samples(samples))

func _gen_thunder() -> AudioStreamWAV:
	var duration: float = 2.4
	var total_samples: int = int(SAMPLE_RATE * duration)
	var samples: Array[float] = []
	samples.resize(total_samples)
	var low_state: float = 0.0
	for i in range(total_samples):
		var t: float = float(i) / float(total_samples)
		var white: float = randf_range(-1.0, 1.0)
		low_state += 0.06 * (white - low_state)
		var env: float = exp(-t * 2.2) * (0.8 + 0.3 * sin(t * 18.0) * exp(-t * 3.0))
		samples[i] = low_state * env * 0.95
	return _create_wav(_pack_samples(samples))

# Looping Cyber-Synthwave Music (8 seconds at 120 BPM)
func _generate_music() -> void:
	var bpm: float = 120.0
	var beat_duration: float = 60.0 / bpm # 0.5 sec
	var total_beats: int = 16 # 8.0 sec
	var total_samples: int = int(SAMPLE_RATE * beat_duration * float(total_beats))
	var samples: Array[float] = []
	samples.resize(total_samples)
	
	# Bassline notes (Am, F, C, G) -> A1 (55Hz), F1 (43.65Hz), C2 (65.4Hz), G1 (49Hz)
	var bass_notes: Array[float] = [55.0, 55.0, 43.65, 43.65, 65.4, 65.4, 49.0, 49.0]
	var arpeggio_notes: Array[float] = [440.0, 523.25, 659.25, 880.0, 349.23, 440.0, 523.25, 698.46]
	
	var bass_phase: float = 0.0
	var arp_phase: float = 0.0
	
	for i in range(total_samples):
		var t_sec: float = float(i) / float(SAMPLE_RATE)
		var beat: float = t_sec / beat_duration
		var beat_int: int = int(beat)
		var beat_fract: float = beat - float(beat_int)
		
		# Kick drum on every beat (0.0, 1.0, 2.0...)
		var kick: float = 0.0
		if beat_fract < 0.25:
			var kt: float = beat_fract / 0.25
			var k_freq: float = lerpf(120.0, 40.0, kt * kt)
			kick = sin(kt * k_freq * TAU * 0.25) * (1.0 - kt) * 0.65
		
		# Snare / Clap on beats 1, 3, 5, 7, 9, 11, 13, 15
		var snare: float = 0.0
		if (beat_int % 2 == 1) and beat_fract < 0.28:
			var st: float = beat_fract / 0.28
			var s_noise: float = randf() * 2.0 - 1.0
			var s_body: float = sin(st * 180.0 * TAU * 0.1) * 0.3
			snare = (s_noise * 0.7 + s_body) * pow(1.0 - st, 1.8) * 0.45
		
		# Hi-hat on 16th notes (beat * 4)
		var sixteenth: float = beat * 4.0
		var h_fract: float = sixteenth - float(int(sixteenth))
		var hihat: float = 0.0
		if h_fract < 0.15:
			var ht: float = h_fract / 0.15
			hihat = (randf() * 2.0 - 1.0) * pow(1.0 - ht, 3.5) * 0.18
		
		# Rolling Bassline (8th notes)
		var eighth: float = beat * 2.0
		var b_fract: float = eighth - float(int(eighth))
		var b_idx: int = (int(eighth) / 2) % bass_notes.size()
		var b_freq: float = bass_notes[b_idx]
		bass_phase += b_freq * (TAU / float(SAMPLE_RATE))
		var b_env: float = pow(1.0 - b_fract, 1.5)
		var bass: float = (sin(bass_phase) + sin(bass_phase * 2.0) * 0.35) * b_env * 0.4
		
		# Arpeggio (16th notes)
		var a_idx: int = int(sixteenth) % arpeggio_notes.size()
		var a_freq: float = arpeggio_notes[a_idx]
		arp_phase += a_freq * (TAU / float(SAMPLE_RATE))
		var a_env: float = pow(1.0 - h_fract, 2.0)
		var arp: float = sin(arp_phase) * a_env * 0.18
		
		samples[i] = (kick + snare + hihat + bass + arp) * 0.75
	
	_music_stream = _create_wav(_pack_samples(samples), true, 0, total_samples)
