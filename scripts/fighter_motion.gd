extends Node
## Render-only posing. Never edit shared SpriteFrames, collision or network clocks.
const Graphics = preload("res://scripts/graphics_quality.gd")
# Beats per second, stance sway, attack follow-through, cloth lift. Heavy stances
# wind up slowly; light fighters change guard twice within each breath.
const STYLES := {
	"ghum": Vector4(0.89, 0.88, 1.12, 0.94),
	"benu": Vector4(1.15, 1.32, 1.04, 1.26),
	"orrik": Vector4(0.86, 1.08, 0.94, 0.90),
	"nuri": Vector4(1.61, 0.96, 0.89, 1.68),
	"kiln": Vector4(0.79, 0.54, 1.23, 0.49),
	"jori": Vector4(1.14, 1.08, 1.02, 1.55),
	"pivvi": Vector4(1.84, 1.45, 1.05, 1.50),
	"kheya": Vector4(0.90, 1.10, 0.98, 1.08),
	"rivet": Vector4(1.28, 0.85, 1.24, 0.88),
	"blaze": Vector4(1.52, 1.05, 1.18, 1.20),
	"meilin": Vector4(1.32, 1.32, 0.98, 1.10),
	"aegis": Vector4(0.83, 0.58, 0.82, 0.58),
	"dune": Vector4(1.08, 0.75, 0.92, 1.32),
	"titan": Vector4(0.74, 0.64, 1.32, 0.48),
	"nyx": Vector4(1.68, 1.18, 1.10, 1.45),
	"volt": Vector4(1.92, 1.04, 1.12, 0.90),
	"frost": Vector4(0.92, 0.68, 0.84, 1.40),
	"thorn": Vector4(1.20, 0.95, 1.16, 0.98),
	"shade": Vector4(1.42, 0.82, 1.26, 1.54),
	"taal": Vector4(1.60, 1.14, 0.96, 1.05)
}

# Optical corrections to unusually compact drawings, not fighter stats.
# Compare heads, shoulders and torso widths, never a bow/hat or raised hand.
# Columns: heavy draw/release (cells 10/11), then prone (cell 15).
const CELL_FIT := {
	"aegis": Vector3(1.07,0.95,1.35),
	"dune": Vector3(1.14,1.0,1.0),
	"meilin": Vector3(1.07,1.0,1.0),
	"shade": Vector3(1.14,1.0,1.54),
	"taal": Vector3(1.0,1.0,1.20),
	"titan": Vector3(1.0,1.0,1.40),
	"volt": Vector3(1.0,1.0,1.14),
}

var cell_fit := Vector3.ONE
var art: AnimatedSprite2D
var style: Vector4
var base_scale := Vector2.ONE
var ink: ShaderMaterial
var beat := 0.0
var age := 0.0
var previous := &""
var step := -1
var landing := 0.0
var pose := Vector4.ZERO
var reduce_motion := false

func _init(sprite: AnimatedSprite2D, id: String) -> void:
	name = "FighterMotion"
	art = sprite
	style = STYLES.get(id, Vector4.ONE)
	base_scale = sprite.scale
	# Android GLES fallback: use the same atlas and animation clock without
	# the pose shader. Keep optical corrections relative to the foot anchor.
	if OS.get_name() == "Android" or "--smashfrnds-plain-sprites" in OS.get_cmdline_user_args():
		art.material = null
		set_process(false)
	else:
		ink = sprite.material.duplicate()
		art.material = ink
	if CELL_FIT.has(id):
		cell_fit = CELL_FIT[id]
		art.animation_changed.connect(_fit_cell)
		art.frame_changed.connect(_fit_cell)
		_fit_cell()
	reduce_motion = "--smashfrnds-reduced-motion" in OS.get_cmdline_user_args()

func _fit_cell() -> void:
	var fit := 1.0
	if art.animation == &"knockout":
		fit = cell_fit.z
	elif art.animation == &"heavy_attack":
		fit = cell_fit.y if art.frame == 1 else cell_fit.x
	if ink:
		ink.set_shader_parameter("cell_fit",fit)
	else:
		art.scale = base_scale * fit

func _process(delta: float) -> void:
	if not ink:
		return
	if reduce_motion or Graphics.preset == Graphics.PERFORMANCE or art.animation == &"knockout":
		previous = &""
		landing = 0.0
		if pose != Vector4.ZERO:
			pose = Vector4.ZERO
			ink.set_shader_parameter("pose", pose)
		return
	var clip := art.animation
	if clip != previous or step != art.frame:
		if previous == &"fall" and clip in [&"idle", &"run", &"block"]:
			landing = 1.0
		age = 0.0
		previous = clip
		step = art.frame
	beat = fmod(beat + delta * TAU * style.x, TAU * 2.0)
	age += delta
	landing = maxf(0.0, landing - delta * 7.0)
	var impulse := exp(-age * 15.0)
	var sway := style.y * (sin(beat) + 0.22 * sin(2.0 * beat))
	var cloth := style.w * sin(beat * 1.5 - 0.6)
	var target := Vector4(0.022 * sway, -0.015 * cos(beat), 0.009 * sway, 0.008 * cloth)
	match clip:
		&"run":
			target = Vector4(0.050, -0.037 if step % 2 == 0 else 0.014, 0.005 * sway, -0.014 * style.w)
		&"jump":
			target = Vector4(0.024, 0.043 * impulse, 0.0, 0.011 * cloth)
		&"fall":
			target = Vector4(-0.018, -0.025, -0.006, 0.016 * cloth)
		&"block":
			target = Vector4(-0.024 * impulse, -0.038 * impulse, -0.005, 0.005 * cloth)
		&"dodge":
			target = Vector4(0.042, -0.062, 0.0, -0.018)
		&"hit":
			# Hold the read for two frames, then settle past neutral, once.
			var kick := 1.0 - smoothstep(0.040,0.175,age)
			var settle := smoothstep(0.090,0.175,age) * (1.0 - smoothstep(0.175,0.29,age))
			target = Vector4(-0.118,-0.034,-0.015,0.022)*kick + Vector4(0.025,-0.032,0.0,-0.009)*settle
		&"light_attack", &"heavy_attack":
			# Sample only the displayed atlas index: works equally on the LAN
			# guest and never anticipates a strike from a local gameplay timer.
			var heavy := clip == &"heavy_attack"
			var power := style.z * (1.0 if heavy else 0.72)
			var phase := age / (0.15 if heavy else 0.10)
			if step == 0:
				var load_up := smoothstep(0.0,0.8,phase)
				target = Vector4(-0.084,-0.075,-0.014,0.016)*power*(0.25+0.75*load_up)
			elif step == 1:
				# Immediate extension rather than lerping from the windup
				# through the only frame at which a hit can be confirmed.
				var drive := 1.0 - smoothstep(0.28,1.05,phase)
				target = Vector4(0.064,0.025,0.018,-0.013)*power*(0.37+0.63*drive)
			else:
				var brake := smoothstep(0.0,0.35,phase)*(1.0-smoothstep(0.35,1.0,phase))
				target = Vector4(-0.026,-0.041,-0.010,0.012)*power*brake
	target.y -= landing * 0.060
	if (step == 1 and clip in [&"light_attack",&"heavy_attack"]) or clip == &"hit":
		pose = target
	else:
		pose = pose.lerp(target, 1.0 - exp(-delta * (65.0 if step == 1 else 32.0)))
	ink.set_shader_parameter("pose", pose)
