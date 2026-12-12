extends Node2D
## Read only the displayed atlas frame, including on the LAN guest and low preset.
var body: AnimatedSprite2D
var cue := 0

func _init(sprite: AnimatedSprite2D) -> void:
	body = sprite
	name = &"RivetTrail"
	z_index = 2

func _process(_delta: float) -> void:
	var next := 0
	if not get_parent().command_fx.visible:
		if body.animation==&"heavy_attack" and body.frame==1:
			next = 2
		elif body.animation==&"light_attack" and body.frame==0:
			next = 1
	if body.flip_h:
		next *= -1
	if next!=cue:
		cue = next
		queue_redraw()

func _draw() -> void:
	var d := signf(cue)
	if absi(cue)==1:
		for i in range(2):
			draw_line(Vector2((48+i*6)*d,-91),Vector2((52+i*6)*d,-101),Color("ffde75"),2,true)
	elif absi(cue)==2:
		var path := PackedVector2Array([Vector2(d*17,-70),Vector2(d*33,-88),Vector2(d*43,-115),Vector2(d*37,-136),Vector2(d*9,-158)])
		draw_polyline(path,Color("053d52"),7,true)
		draw_polyline(path,Color("5bfff1"),3,true)
