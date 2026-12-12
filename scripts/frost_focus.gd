extends Sprite2D
## Restore the idle ice prism from Frost's approved master, not a projectile.
## Position follows her palm or guard on the two 256px atlas cells.
static func bind_fighter(sprite: AnimatedSprite2D, id: String) -> void:
	var prism := sprite.get_node_or_null("FrostFocus")
	if id != "frost":
		if prism:
			sprite.remove_child(prism)
			prism.queue_free()
		return
	if not prism:
		prism = load("res://scripts/frost_focus.gd").new()
		prism.name = "FrostFocus"
		sprite.add_child(prism)

func _ready() -> void:
	texture = preload("res://assets/characters/frost.png")
	region_enabled = true
	region_rect = Rect2(348,65,29,47)
	region_filter_clip_enabled = true
	scale = Vector2.ONE * 0.56
	_process(0.0)

func _process(_delta: float) -> void:
	var actor := get_parent() as AnimatedSprite2D
	visible = actor.animation == &"idle"
	if visible:
		var palm := Vector2(56,-55) if actor.frame == 0 else Vector2(46,-42)
		if actor.flip_h:
			palm.x *= -1
		position = actor.offset + palm
