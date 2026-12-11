extends Node
## Purely local presentation. Not part of combat timing or LAN protocol.
const BATTLE_MUSIC := preload("res://assets/audio/battle/round-current.ogg")
const RATE := 22050
const UiAudio = preload("res://scripts/ui_audio.gd")
var ui_audio: UiAudio
# Gameplay/layout probes do not play sounds into Godot's dummy driver.
var playback_enabled := DisplayServer.get_name() != "headless" or "--smashfrnds-audio-probe" in OS.get_cmdline_user_args()
var music: AudioStreamPlayer
var light: AudioStreamPlayer
var heavy: AudioStreamPlayer
var knockout: AudioStreamPlayer
var block: AudioStreamPlayer
var jump: AudioStreamPlayer
var dash: AudioStreamPlayer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	music = AudioStreamPlayer.new()
	music.bus = &"Music"
	music.volume_db = -5.0
	var loop := BATTLE_MUSIC.duplicate() as AudioStreamOggVorbis
	loop.loop = true
	music.stream = loop
	add_child(music)
	light = _make_effect(&"light",0.13)
	heavy = _make_effect(&"heavy",0.21)
	knockout = _make_effect(&"ko",0.48)
	block = _make_effect(&"block",0.19)
	jump = _make_effect(&"jump",0.11)
	dash = _make_effect(&"dash",0.16)
	ui_audio = UiAudio.new()
	add_child(ui_audio)

func _make_effect(kind: StringName, duration: float) -> AudioStreamPlayer:
	var samples := PackedByteArray()
	var count := roundi(duration * RATE)
	samples.resize(count*2)
	var noise := RandomNumberGenerator.new()
	noise.seed = {"light":25991,"heavy":39287,"ko":80077,"block":61703,"jump":61781,"dash":71899}[String(kind)]
	var thick := kind!=&"light"
	var rng_weight := 0.21 if thick else 0.29
	var previous_noise := 0.0
	for i in range(count):
		var t := float(i)/RATE
		var attack := minf(t/0.004,1.0)
		var end_taper := minf((duration-t)/0.012,1.0)
		var noise_sample := noise.randf_range(-1.0,1.0)
		var rough := (noise_sample-previous_noise)*0.5
		previous_noise = noise_sample
		var wave: float
		if kind == &"ko":
			var phase := 96.0*t + 4.0*(1.0-exp(-11.0*t))
			var stab := sin(TAU*phase)*exp(-8.0*t)
			var ring := (sin(TAU*196.0*t)+0.45*sin(TAU*147.0*t))*exp(-5.0*t)
			wave = 0.31*stab + 0.22*ring + 0.15*rough*exp(-60.0*t)
		elif kind == &"block":
			var ring := 0.36*sin(TAU*460.0*t)+0.24*sin(TAU*749.0*t)+0.11*sin(TAU*1267.0*t)
			wave = ring*exp(-30.0*t)+0.24*rough*exp(-100.0*t)
		elif kind == &"jump":
			var phase := 205.0*t+1800.0*t*t
			wave = 0.32*(sin(TAU*phase)+0.16*sin(TAU*2.0*phase))*exp(-21.0*t)
		elif kind == &"dash":
			var phase := 165.0*t+3.3*(1.0-exp(-29.0*t))
			wave = 0.30*rough*exp(-18.0*t)+0.22*sin(TAU*phase)*exp(-28.0*t)
		else:
			var frequency := 68.0 if thick else 115.0
			var phase := frequency*t + 1.2*(1.0-exp(-35.0*t))
			wave = (0.48*sin(TAU*phase)+0.18*sin(TAU*phase*2.1))*exp(-t*(22.0 if thick else 38.0))
			wave += rng_weight*rough*exp(-t*95.0)
		samples.encode_s16(i*2,roundi(clampf(wave*attack*end_taper,-1,1)*32767))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = samples
	var player := AudioStreamPlayer.new()
	player.bus = &"SFX"
	player.volume_db = -4.0
	player.max_polyphony = 4
	player.stream = stream
	add_child(player)
	return player

func start_round() -> void:
	music.stream_paused = false
	if playback_enabled:
		music.play()

func pause_round(value: bool) -> void:
	music.stream_paused = value

func stop_round() -> void:
	music.stop()
	music.stream_paused = false
	light.stop()
	heavy.stop()
	knockout.stop()
	block.stop()
	jump.stop()
	dash.stop()

func play_hit(is_heavy: bool, was_blocked: bool = false) -> void:
	if playback_enabled:
		(block if was_blocked else (heavy if is_heavy else light)).play()

func play_movement(action_name: StringName) -> void:
	if not playback_enabled:
		return
	match action_name:
		&"jump":
			jump.play()
		&"dash":
			dash.play()

func play_ui(cue: StringName) -> void:
	ui_audio.playback_enabled = playback_enabled
	ui_audio.play_cue(cue)

func finish_round(is_knockout: bool) -> void:
	stop_round()
	if is_knockout and playback_enabled:
		knockout.play()
