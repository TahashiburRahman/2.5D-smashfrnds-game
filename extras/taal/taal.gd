extends "res://scripts/fighter.gd"
## Experimental rhythm fighter, available offline and in Wi-Fi 1v1.
const BEAT_PERIOD := 1.2
const BEAT_WINDOW := 0.12
const MISTIMED_RECOVERY := 0.34
const TIMED_DAMAGE := 15.0
const MISTIMED_DAMAGE := 6.0
var beat_phase := BEAT_PERIOD*0.5
var last_heavy := ""
var heavy_uses := 0

func setup(data: Dictionary, frames: SpriteFrames, number: int, is_cpu: bool, point: Vector2, ground: float, visual: Dictionary) -> void:
	# Each mirror slot must own the committed damage of its own attack.
	super.setup(data.duplicate(true),frames,number,is_cpu,point,ground,visual)

static func in_beat_window(phase: float, grounded: bool) -> bool:
	var normalized := fposmod(phase,BEAT_PERIOD)
	return grounded and (normalized<=BEAT_WINDOW or normalized>=BEAT_PERIOD-BEAT_WINDOW)

func beat_open() -> bool:
	return in_beat_window(beat_phase,is_on_floor())

func cpu_heavy_ready() -> bool:
	return beat_open()

func _physics_process(delta: float) -> void:
	if active and health()>0.0:
		beat_phase = fposmod(beat_phase+delta,BEAT_PERIOD)
	super._physics_process(delta)

# Fighter calls this once on commitment, not on input while blocked/stunned.
func attack_duration(heavy: bool) -> float:
	var duration := super.attack_duration(heavy)
	if not heavy:
		return duration
	var timed := beat_open()
	heavy_uses += 1
	last_heavy = "ON BEAT" if timed else "OFF BEAT"
	profile["heavy"]["damage"] = TIMED_DAMAGE if timed else MISTIMED_DAMAGE
	# Hold the original recovery pose longer, without granting armor or invulnerability.
	return duration if timed else duration+MISTIMED_RECOVERY

func reset_after_fall(cross_arena: bool = false) -> void:
	super.reset_after_fall(cross_arena)
	beat_phase = BEAT_PERIOD*0.5
	last_heavy = ""

# Uses the same aptly named cues and cadence as the standard fighter roster.
static func character_dialogue() -> Dictionary:
	var lines := {
		"select":["Hear that? That's my count.", "Let the drum lead.", "I know this rhythm.", "One beat at a time.", "Ready on the downbeat.", "Keep your feet light.", "The festival can wait.", "I'll take the next beat.", "Listen before you strike.", "Let's find our tempo."],
		"intro":["Follow the beat, if you can."],
		"signature":["Downbeat!"],
		"victory":["The drum comes home with me."],
	}
	for kind in lines:
		var cues: Array = lines[kind]
		for index in range(cues.size()):
			cues[index] = {
				"text":cues[index],
				"audio":"res://assets/audio/fighter_dialogue/taal/%s-%02d.ogg" % [kind,index+1],
			}
	return lines

static func lab_data() -> Dictionary:
	return {
		"id":"taal","name":"Taal","dialogue":character_dialogue(),
		"combat":{
			"speed":290.0,"weight":1.06,"guard":0.25,"jump":720.0,
			"dodge_speed":420.0,"dodge_cd":1.05,"tint":"eab057","damage_taken":1.0,
			"ground_resist":1.0,"recovery":0.13,"preferred_range":0,
			"light":{"name":"Tap Cut","kind":"melee","damage":8.0,"reach":89.0,"vertical":75.0,"knockback":1.0},
			"heavy":{"name":"Downbeat","kind":"melee","damage":6.0,"reach":109.0,"vertical":76.0,"knockback":1.12}
		}
	}

# Shapes only, drawn once at spawn. These are not a production atlas or new art.
static func greybox_frames() -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for clip_name in [&"idle",&"run",&"jump",&"fall",&"light_attack",&"heavy_attack",&"block",&"dodge",&"hit",&"knockout"]:
		var attack: bool = clip_name in [&"light_attack",&"heavy_attack"]
		frames.add_animation(clip_name)
		frames.set_animation_speed(clip_name,9.0 if attack else 3.0)
		frames.set_animation_loop(clip_name,clip_name in [&"idle",&"run"])
		for pose in range(3 if attack else 1):
			var shape := Image.create(112,112,false,Image.FORMAT_RGBA8)
			shape.fill(Color.TRANSPARENT)
			var accent := Color("f2aa57") if clip_name!=&"hit" else Color("f07b76")
			shape.fill_rect(Rect2i(46,12,20,22),Color("ebd2ac"))
			shape.fill_rect(Rect2i(40,35,32,49),Color("546478"))
			shape.fill_rect(Rect2i(41,84,12,26),Color("71829a"))
			shape.fill_rect(Rect2i(60,84,12,26),Color("71829a"))
			shape.fill_rect(Rect2i(33,48,40,12),accent)
			var arm := 34 if attack and pose==1 else 14
			shape.fill_rect(Rect2i(66,59 if attack and pose==2 else 43,arm,12),accent)
			frames.add_frame(clip_name,ImageTexture.create_from_image(shape))
	return frames
