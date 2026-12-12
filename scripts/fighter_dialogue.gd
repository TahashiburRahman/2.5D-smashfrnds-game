extends Node
## Optional preview-only captions. No combat or network state is owned here.

const VOICE_PREFIX := "res://assets/audio/fighter_dialogue/"
const GAP_MS := {"select":650,"intro":0,"signature":2800,"victory":0}
const SHOW_MS := {"select":2500,"intro":2200,"signature":1650,"victory":2300}
const PRIORITY := {"select":1,"intro":2,"signature":1,"victory":3}

var lines: Dictionary = {}
var next_index: Dictionary = {}
var available_at: Dictionary = {}
var active_kind := ""
var until_ms := 0
var generation := 0
var audio_armed := false
var panel: Panel
var label: Label
var voice: AudioStreamPlayer
var hide_timer: Timer

static func lines_from_roster(roster: Array) -> Dictionary:
	var result := {}
	for fighter in roster:
		if fighter is Dictionary:
			var data: Variant = fighter.get("dialogue")
			if data is Dictionary:
				result[str(fighter.get("id",""))] = data
	return result

func setup(layer: CanvasLayer, data: Dictionary) -> void:
	lines = data
	panel = Panel.new()
	panel.name = &"FighterDialogue"
	panel.z_index = 12 # Behind the mobile action buttons.
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.size = Vector2(750,44)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.038,0.064,0.087,0.94)
	style.border_color = Color("9cbaaf")
	style.set_border_width_all(1)
	style.set_corner_radius_all(5)
	panel.add_theme_stylebox_override("panel",style)
	layer.add_child(panel)
	label = Label.new()
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.position = Vector2(12,0)
	label.size = Vector2(726,44)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	label.add_theme_font_size_override("font_size",19)
	label.add_theme_color_override("font_color",Color("fff6e7"))
	panel.add_child(label)
	voice = AudioStreamPlayer.new()
	voice.volume_db = -8.0
	if AudioServer.get_bus_index(&"SFX") >= 0:
		voice.bus = &"SFX"
	add_child(voice)
	hide_timer = Timer.new()
	hide_timer.one_shot = true
	hide_timer.process_mode = Node.PROCESS_MODE_ALWAYS
	hide_timer.timeout.connect(clear_caption)
	add_child(hide_timer)
	panel.hide()

func arm_audio() -> void:
	audio_armed = true

func clear_caption() -> void:
	generation += 1
	active_kind = ""
	until_ms = 0
	if is_instance_valid(hide_timer):
		hide_timer.stop()
	if is_instance_valid(panel):
		panel.hide()
	if is_instance_valid(voice):
		voice.stop()
		voice.stream = null

func clear_context() -> void:
	clear_caption()
	available_at.clear()

static func read_voice(path: String) -> AudioStream:
	if path.is_empty() or not path.simplify_path().begins_with(VOICE_PREFIX):
		return null
	if not ResourceLoader.exists(path,"AudioStream"):
		return null
	return load(path) as AudioStream

func present(kind: String, fighter_id: String, fighter_name: String, now_ms: int = -1) -> bool:
	if not is_instance_valid(panel) or not GAP_MS.has(kind):
		return false
	if now_ms < 0:
		now_ms = Time.get_ticks_msec()
	if now_ms < int(available_at.get(kind,0)):
		return false
	if now_ms < until_ms and int(PRIORITY.get(active_kind,0)) > int(PRIORITY[kind]):
		return false
	var fighter: Variant = lines.get(fighter_id)
	if not fighter is Dictionary:
		return false
	var choices: Variant = fighter.get(kind,[])
	if not choices is Array or choices.is_empty():
		return false
	var key := fighter_id + "/" + kind
	var cursor: int = int(next_index.get(key,0)) % choices.size()
	for step in range(choices.size()):
		var index: int = (cursor+step)%choices.size()
		var entry: Variant = choices[index]
		var caption := ""
		var path := ""
		if entry is String:
			caption = entry.strip_edges()
		elif entry is Dictionary:
			var raw: Variant = entry.get("text","")
			var clip: Variant = entry.get("audio","")
			caption = raw.strip_edges() if raw is String else ""
			path = clip if clip is String else ""
		if caption.is_empty():
			continue
		clear_caption()
		active_kind = kind
		var duration_ms := int(SHOW_MS[kind])
		available_at[kind] = now_ms+int(GAP_MS[kind])
		next_index[key] = index+1
		panel.position = Vector2(111,306) if kind == "select" else Vector2(265,129)
		label.text = fighter_name.to_upper() + "  ·  " + caption.replace("\n"," ").left(112)
		panel.show()
		if audio_armed:
			var stream := read_voice(path)
			if stream != null:
				voice.stream = stream
				voice.play()
				duration_ms = maxi(duration_ms,ceili(stream.get_length()*1000.0)+120)
		until_ms = now_ms+duration_ms
		hide_timer.start(float(duration_ms)/1000.0)
		return true
	return false
