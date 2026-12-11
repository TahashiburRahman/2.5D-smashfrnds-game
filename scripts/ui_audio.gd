extends Node
## Deterministic UI signals; no external waveforms, samples, or assets.
const RATE := 22050
const FOCUS_COOLDOWN_MS := 95
const CUES := {
	&"focus":[0.055,[[0.0,0.055,520.0,610.0,0.19]]],
	&"confirm":[0.15,[[0.0,0.10,523.251,535.0,0.18],[0.045,0.105,783.991,783.991,0.18]]],
	&"cancel":[0.125,[[0.0,0.075,523.251,506.0,0.18],[0.047,0.078,392.0,349.228,0.15]]],
	&"winner":[0.49,[[0.0,0.19,261.626,261.626,0.17],[0.095,0.19,391.995,391.995,0.17],
		[0.19,0.30,523.251,523.251,0.16],[0.24,0.25,659.255,659.255,0.13]]]
}
var playback_enabled := DisplayServer.get_name()!="headless" or "--smashfrnds-audio-probe" in OS.get_cmdline_user_args()
var players: Dictionary = {}
var last_focus := -1000

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if AudioServer.get_bus_index(&"SFX") < 0:
		# The caller must initialize the saved mix first; never bypass its SFX level.
		return
	for cue: StringName in CUES:
		var player := AudioStreamPlayer.new()
		player.bus = &"SFX"
		player.volume_db = -9.0 if cue==&"winner" else -12.0
		player.stream = render(cue)
		add_child(player)
		players[cue] = player

func play_cue(cue: StringName) -> void:
	if not playback_enabled or not players.has(cue):
		return
	if cue == &"focus":
		var now := Time.get_ticks_msec()
		if now-last_focus < FOCUS_COOLDOWN_MS:
			return
		last_focus = now
	elif cue in [&"confirm",&"cancel"]:
		players[&"focus"].stop()
		players[&"confirm" if cue==&"cancel" else &"cancel"].stop()
	players[cue].play()

func bind_button(button: BaseButton, cue: StringName = &"confirm", with_focus: bool = false) -> void:
	# Connect before the button's action if it will immediately free this scene.
	button.pressed.connect(play_cue.bind(cue))
	if with_focus:
		button.focus_entered.connect(play_cue.bind(&"focus"))

static func render(cue: StringName) -> AudioStreamWAV:
	if not CUES.has(cue):
		return null
	var duration: float = CUES[cue][0]
	var notes: Array = CUES[cue][1]
	var count := roundi(duration*RATE)
	var samples := PackedByteArray()
	samples.resize(count*2)
	for i in range(count):
		var time := float(i)/RATE
		var wave := 0.0
		for note: Array in notes:
			var t: float = time-float(note[0])
			var length: float = note[1]
			if t < 0.0 or t >= length:
				continue
			var bend: float = (float(note[3])-float(note[2]))/length
			var phase := TAU*(float(note[2])*t+0.5*bend*t*t)
			var window := minf(t/0.005,1.0)*pow(maxf(1.0-t/length,0.0),2.0)
			wave += float(note[4])*(sin(phase)+0.15*sin(phase*2.0))*window
		samples.encode_s16(i*2,roundi(clampf(wave,-1,1)*32767))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = samples
	return stream
