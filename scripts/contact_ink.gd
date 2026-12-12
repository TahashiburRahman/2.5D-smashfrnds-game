extends Node2D
## Combat feedback only. No hitbox, global time scaling, or simulation state.
const Graphics = preload("res://scripts/graphics_quality.gd")
const CORE := Color("fff9e3")
const INK := Color("161226")
const GUARD := Color("65efea")
const ANGLES := [-0.28,2.73,1.18,-1.84,0.49,-0.95,2.04,-2.43,0.12,2.48]
const LENGTHS := [1.0,0.82,0.69,0.77,0.50,0.52,0.42,0.65,0.71,0.61]
var blocked := false
var heavy := false
var finishing := false
var quiet := false
var accent := Color.WHITE
var lifetime := 0.18
var elapsed := 0.0
var next_redraw := 0.0

func setup(strong: bool, guarded: bool, tint: Color, direction: int, final_hit: bool, reduced: bool) -> void:
	heavy = strong
	blocked = guarded
	finishing = final_hit
	quiet = reduced
	scale.x = -1.0 if direction < 0 else 1.0
	accent = GUARD if blocked else (tint if tint!=Color.WHITE else Color("ff9651" if strong else "ffcc67"))
	lifetime = 0.14 if quiet else (0.30 if finishing else (0.22 if heavy else 0.16))
	z_index = 20

func _process(delta: float) -> void:
	elapsed += delta
	if elapsed >= lifetime:
		queue_free()
		return
	# The effect is short. Low graphics presets keep only the contact silhouette.
	if elapsed>=next_redraw:
		next_redraw = elapsed+Graphics.fx_interval()
		queue_redraw()

func _draw() -> void:
	var t := clampf(elapsed/lifetime,0,1)
	var spread := 0.0 if quiet else 1.0-pow(1.0-t,3.0)
	var alpha := 1.0-smoothstep(0.20,1.0,t)
	var size := (36.0 if heavy else 24.0)*(1.24 if finishing else 1.0)
	var color := Color(accent,alpha)
	var white := Color(CORE,alpha)
	var edge := Color(INK,alpha*0.86)
	if blocked:
		# A convex guard edge with two distinct stops, rather than the same spark as a clean hit.
		var center := Vector2(18,0)
		var radius := 37.0+spread*12.0
		var start := PI-0.96
		var end := PI+0.96
		draw_arc(center,radius,start,end,19,edge,10.0,Graphics.antialias())
		draw_arc(center,radius,start,end,19,color,6.0,Graphics.antialias())
		draw_arc(center,radius-2.0,start+0.14,end-0.14,15,white,2.5,Graphics.antialias())
		for sign_y in [-1.0,1.0]:
			var corner := center+Vector2(-0.57,sign_y*0.82)*radius
			draw_line(corner,corner+Vector2(9,sign_y*3),white,4.0,Graphics.antialias())
		return
	var count := 4 if quiet else maxi(4,Graphics.detail_count(10 if heavy else 7))
	for i in range(count):
		var v := Vector2.from_angle(ANGLES[i])
		var n := v.orthogonal()
		var reach: float = size*LENGTHS[i]
		var base := v*(spread*reach*0.95)
		var tip := v*(reach*(0.86+spread*1.10))
		var shoulder := base.lerp(tip,0.30)
		var half := n*((4.5 if heavy else 3.25)*(1.0-t*0.7))
		var outer := PackedVector2Array([base-v*3.0,shoulder+half*1.45,tip+v*4.0,shoulder-half*1.45])
		draw_colored_polygon(outer,edge)
		draw_colored_polygon(PackedVector2Array([base,shoulder+half,tip,shoulder-half]),color)
		draw_line(base,shoulder.lerp(tip,0.36),white,2.0,Graphics.antialias())
	if t<0.45:
		draw_circle(Vector2.ZERO,size*0.22*(1.0-t*1.8),white)
