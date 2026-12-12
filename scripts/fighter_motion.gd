extends Node
## Render-only posing. Never edit shared SpriteFrames, collision or network clocks.
const Graphics = preload("res://scripts/graphics_quality.gd")
# Beats per second, stance sway, attack follow-through, cloth lift. Heavy stances
# wind up slowly; light fighters change guard twice within each breath.
const STYLES := {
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

var art: AnimatedSprite2D
var style: Vector4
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
	ink = sprite.material.duplicate()
	art.material = ink
	reduce_motion = "--smashfrnds-reduced-motion" in OS.get_cmdline_user_args()

func _process(delta: float) -> void:
	if reduce_motion or Graphics.preset == Graphics.PERFORMANCE or art.animation == &"knockout":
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
			target = Vector4(-0.090, -0.035, -0.010, 0.018) * impulse
		&"light_attack", &"heavy_attack":
			var power := style.z * (1.0 if clip == &"heavy_attack" else 0.68)
			if step == 0:
				target = Vector4(-0.048, -0.046, -0.012, 0.010) * power
			elif step == 1:
				target = Vector4(0.055, 0.016, 0.024, -0.015) * power * (0.65 + impulse * 0.35)
			else:
				target = Vector4(0.020, -0.030, -0.009, 0.010) * power * impulse
	target.y -= landing * 0.060
	pose = pose.lerp(target, 1.0 - exp(-delta * (65.0 if step == 1 else 32.0)))
	ink.set_shader_parameter("pose", pose)
