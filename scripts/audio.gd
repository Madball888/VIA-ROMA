class_name GameAudio
extends Node

const RATE = 22050

var streams: Dictionary = {}
var players: Array[AudioStreamPlayer] = []
var music: AudioStreamPlayer
var muted = false
var next_player = 0

func _ready() -> void:
	for i in range(10):
		var player = AudioStreamPlayer.new()
		player.volume_db = -8.0
		add_child(player)
		players.append(player)
	music = AudioStreamPlayer.new()
	music.volume_db = -20.0
	add_child(music)
	_add_sound("select", 0.09, 520.0, 0.0, 160.0)
	_add_sound("light", 0.13, 240.0, 0.35, -120.0)
	_add_sound("heavy", 0.24, 150.0, 0.5, -70.0)
	_add_sound("hit", 0.12, 95.0, 0.65, -40.0)
	_add_sound("kick", 0.16, 120.0, 0.45, -60.0)
	_add_sound("jump", 0.18, 280.0, 0.05, 260.0)
	_add_sound("dash", 0.2, 180.0, 0.55, 240.0)
	_add_sound("parry", 0.28, 880.0, 0.15, 440.0)
	_add_sound("fury", 0.65, 82.0, 0.35, 160.0)
	_add_sound("execute", 0.5, 70.0, 0.7, -35.0)
	_add_sound("pickup", 0.25, 660.0, 0.0, 330.0)
	_add_sound("break", 0.3, 130.0, 0.8, -80.0)
	_add_sound("clear", 0.8, 440.0, 0.0, 440.0)
	_add_sound("over", 0.9, 130.0, 0.2, -80.0)
	music.stream = _make_stream(8.0, 55.0, 0.0, 0.0, 41, true)

func _add_sound(sound_name: String, duration: float, frequency: float, noise_amount: float, slide: float) -> void:
	streams[sound_name] = _make_stream(duration, frequency, noise_amount, slide, absi(hash(sound_name)), false)

func _make_stream(duration: float, frequency: float, noise_amount: float, slide: float, noise_seed: int, is_music: bool) -> AudioStreamWAV:
	var count = int(duration * RATE)
	var data = PackedByteArray()
	data.resize(count * 2)
	var rng = RandomNumberGenerator.new()
	rng.seed = noise_seed
	var bass = [55.0, 55.0, 65.4, 55.0, 49.0, 49.0, 58.3, 49.0]
	var lead = [220.0, 261.6, 329.6, 261.6, 196.0, 233.1, 293.7, 233.1]
	for i in range(count):
		var t = float(i) / RATE
		var sample = 0.0
		if is_music:
			var step = int(t * 4.0) % 8
			var phase = fmod(t * 4.0, 1.0)
			var envelope = minf(phase * 12.0, 1.0) * exp(-phase * 2.8)
			sample = sin(TAU * bass[step] * t) * 0.32
			sample += sin(TAU * lead[step] * t) * 0.2 * envelope
			sample += sin(TAU * lead[step] * 0.5 * t) * 0.12
			sample *= 0.72
		else:
			var progress = t / duration
			var envelope = exp(-progress * 4.5) * minf(t * 180.0, 1.0)
			var hz = maxf(20.0, frequency + slide * progress)
			sample = sin(TAU * hz * t) * (1.0 - noise_amount) * envelope
			sample += rng.randf_range(-1.0, 1.0) * noise_amount * envelope
		data.encode_s16(i * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
	var stream = AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.stereo = false
	stream.data = data
	if is_music:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = count
	return stream

func play_sfx(sound_name: String) -> void:
	if muted or not streams.has(sound_name) or players.is_empty():
		return
	var player = players[next_player]
	next_player = (next_player + 1) % players.size()
	player.stream = streams[sound_name]
	player.play()

func start_music() -> void:
	if not muted and not music.playing:
		music.play()

func stop_music() -> void:
	music.stop()

func set_muted(value: bool) -> void:
	muted = value
	AudioServer.set_bus_mute(0, muted)
	if muted:
		stop_music()

func _exit_tree() -> void:
	for player in players:
		player.stop()
		player.stream = null
	if is_instance_valid(music):
		music.stop()
		music.stream = null
	streams.clear()
