extends "res://scripts/main.gd"
## Isolated entry point, never referenced by the normal game or export presets.
const Taal = preload("res://extras/taal/taal.gd")
const TaalVisuals = preload("res://extras/taal/taal_visuals.gd")
var taal: Taal
var beat_meter: ProgressBar
var beat_label: Label
var visual_bundle: Dictionary
var beat_click: AudioStreamPlayer
var last_beat_phase := -1.0

func add_beat_click() -> void:
	if "--taal-beat-audio" not in OS.get_cmdline_user_args():
		return
	var sample_rate := 22050
	var bytes := PackedByteArray()
	var sample_count := int(0.095*sample_rate)
	bytes.resize(2*sample_count)
	for i in range(sample_count):
		var t := float(i)/sample_rate
		var envelope := minf(t/0.002,1.0)*exp(-38.0*t)
		var wave := sin(TAU*(125.0*t-260.0*t*t))*0.62+sin(TAU*195.0*t)*0.18
		bytes.encode_s16(2*i,int(32767.0*envelope*wave))
	var sample := AudioStreamWAV.new()
	sample.format = AudioStreamWAV.FORMAT_16_BITS
	sample.mix_rate = sample_rate
	sample.data = bytes
	beat_click = AudioStreamPlayer.new()
	beat_click.stream = sample
	beat_click.volume_db = -16.0
	add_child(beat_click)

func _ready() -> void:
	super._ready()
	add_beat_click()
	if catalog.problems.is_empty():
		visual_bundle = TaalVisuals.load_bundle()
		start_match.call_deferred()

func show_menu() -> void:
	disable_lan()
	super.show_menu()
	button_at(menu,"TAAL LAB",Rect2(670,645,158,48),func(): request_match())

func disable_lan() -> void:
	# Never expose a LAN lobby with an experimental non-networked fighter.
	if lan:
		lan.clear_connection()
		lan = null

func start_match() -> void:
	# Existing selection constructs the lab stage and a normal sparring partner.
	disable_lan()
	if is_instance_valid(fighter_dialogue):
		fighter_dialogue.queue_free()
		fighter_dialogue = null
	selection[0] = 1
	super.start_match()
	var placeholder: Node2D = fighters[0]
	var partner: Node2D = fighters[1]
	taal = Taal.new()
	last_beat_phase = -1.0
	var frames: SpriteFrames = visual_bundle["frames"]
	var visual: Dictionary = visual_bundle["visual"]
	taal.setup(Taal.lab_data(),frames,1,false,placeholder.position,placeholder.floor_y,visual)
	taal.stage_floor = placeholder.stage_floor
	placeholder.free()
	stage_root.add_child(taal)
	fighters[0] = taal
	taal.opponent = partner
	partner.opponent = taal
	taal.strike.connect(resolve_strike)
	for child in stats[0].get_parent().get_children():
		if child is TextureRect:
			child.texture = visual_bundle["portrait"]
	update_hud()
	var card := panel(hud,Rect2(412,139,456,115),Color("182636"))
	text_at(card,"TAAL TRAINING · LOCAL ONLY" if visual_bundle["approved"] else "TAAL TRAINING · GREYBOX ONLY",Vector2(15,6),21)
	text_at(card,"G: Downbeat · Press in the gold window",Vector2(15,35),17)
	beat_meter = make_health_bar(card,Rect2(15,61,426,14))
	var window := 426.0*Taal.BEAT_WINDOW/Taal.BEAT_PERIOD
	rule(card,Rect2(15,61,window,14),Color(1.0,0.77,0.23,0.47))
	rule(card,Rect2(441-window,61,window,14),Color(1.0,0.77,0.23,0.47))
	beat_label = text_at(card,"",Vector2(15,79),18)

func _process(delta: float) -> void:
	super._process(delta)
	if not running or paused or ended or not is_instance_valid(taal):
		return
	# Cue the actual pulse using the same wrapped phase that controls attack timing.
	if is_instance_valid(beat_click) and last_beat_phase>Taal.BEAT_PERIOD-Taal.BEAT_WINDOW and taal.beat_phase<Taal.BEAT_WINDOW:
		beat_click.play()
	last_beat_phase = taal.beat_phase
	beat_meter.value = taal.beat_phase/Taal.BEAT_PERIOD*100.0
	var readout := "Wait for gold"
	if taal.attack_left>0 and taal.attack_heavy:
		readout = "On beat" if taal.last_heavy=="ON BEAT" else "Off beat: punish opening"
	elif not taal.is_on_floor():
		readout = "Airborne: weaker hit, extended recovery"
	elif taal.beat_open():
		readout = "DOWNBEAT OPEN"
	if readout!=beat_label.text:
		beat_label.text = readout
	beat_label.modulate = Color("ffd46a") if taal.beat_open() else Color.WHITE
