extends Node2D
## Render the extension only with the contact cell, even on Performance and LAN.
const Geometry = preload("res://scripts/combat_geometry.gd")
var body: AnimatedSprite2D
var far: float
var near: float
var direction := 0

func _init(sprite: AnimatedSprite2D,heavy: Dictionary) -> void:
	name = &"SilkTip"
	body = sprite
	near = float(heavy.silk_tip)
	far = Geometry.melee_box(Vector2.ZERO,1,heavy).end.x
	z_index = 2

func _process(_delta: float) -> void:
	var next := 0
	if body.animation==&"heavy_attack" and body.frame==1 and not get_parent().command_fx.visible:
		next = -1 if body.flip_h else 1
	if direction!=next:
		direction = next
		queue_redraw()

func _draw() -> void:
	if direction!=0:
		paint(self,direction,near,far,Color("fc267e"))

static func paint(canvas: Node2D,d: float,start: float,finish: float,tint: Color) -> void:
	var a := Vector2(d*start,-75)
	var b := Vector2(d*finish,-75)
	canvas.draw_line(a,b,Color("4b102c"),11,true)
	canvas.draw_line(a,b,Color("ffdf6b"),8,true)
	canvas.draw_line(a,b,tint,5,true)
	for k in [0.10,0.85,0.94]:
		var p := a.lerp(b,k)
		canvas.draw_line(p+Vector2(-2,-4),p+Vector2(2,4),Color("fff3bc"),2,true)
