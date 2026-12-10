extends RefCounted
## Opt-in local hit feedback. Never changes damage, hitboxes, or network state.
const FLAG := "--smashfrnds-contact-preview"
const STYLES := {
	"blaze": [preload("res://assets/sprites/contact/blaze.svg"), Vector2(5,-8), -9.0],
	"meilin": [preload("res://assets/sprites/contact/meilin.svg"), Vector2(10,-3), 8.0],
	"aegis": [preload("res://assets/sprites/contact/aegis.svg"), Vector2(2,-4), 0.0],
	"dune": [preload("res://assets/sprites/contact/dune.svg"), Vector2(8,-8), 12.0],
	"titan": [preload("res://assets/sprites/contact/titan.svg"), Vector2(3,5), 0.0],
	"nyx": [preload("res://assets/sprites/contact/nyx.svg"), Vector2(4,-6), -12.0],
	"volt": [preload("res://assets/sprites/contact/volt.svg"), Vector2(8,-2), 5.0],
	"frost": [preload("res://assets/sprites/contact/frost.svg"), Vector2(4,-5), -8.0],
	"thorn": [preload("res://assets/sprites/contact/thorn.svg"), Vector2(6,-6), -8.0],
	"shade": [preload("res://assets/sprites/contact/shade.svg"), Vector2(8,3), 12.0],
}

static func play(stage: Node2D, point: Vector2, fighter_id: String, heavy: bool, direction: int) -> bool:
	if not (FLAG in OS.get_cmdline_user_args()) or not STYLES.has(fighter_id):
		return false
	var style: Array = STYLES[fighter_id]
	var sign_x := -1.0 if direction < 0 else 1.0
	var drift: Vector2 = style[1]
	var sprite := Sprite2D.new()
	sprite.texture = style[0]
	sprite.flip_h = sign_x < 0.0
	sprite.position = point
	sprite.z_index = 20
	sprite.scale = Vector2.ONE * (0.95 if heavy else 0.70)
	sprite.modulate.a = 0.85
	stage.add_child(sprite)
	var tween := sprite.create_tween().set_parallel(true)
	tween.tween_property(sprite,"scale",Vector2.ONE * (1.25 if heavy else 0.95),0.14)
	tween.tween_property(sprite,"position",point+Vector2(drift.x*sign_x,drift.y),0.14)
	tween.tween_property(sprite,"rotation",deg_to_rad(float(style[2]))*sign_x,0.14)
	tween.tween_property(sprite,"modulate:a",0.0,0.14)
	tween.chain().tween_callback(sprite.queue_free)
	return true
