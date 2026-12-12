extends Node2D
## Presentation only; no input, timing, hit or position authority.
const Specials = preload("res://scripts/command_specials.gd")
var move: Dictionary
var phase := 0.0
var facing := 1

func present(profile: Dictionary, progress: float, direction: int) -> void:
	if progress <= 0.0:
		hide()
		return
	move = profile
	phase = progress
	facing = direction
	show()
	queue_redraw()

func _draw() -> void:
	if move.is_empty():
		return
	var elapsed := phase*Specials.total(move)
	var active := clampf((elapsed-float(move.windup))/float(move.active),0.0,1.0)
	var priming := elapsed < float(move.windup)
	var recovering := elapsed > float(move.windup)+float(move.active)
	if recovering:
		return
	var tint := Color(str(move.tint))
	var soft := Color(tint,0.18 if priming else 0.34)
	var bright := Color(tint,0.72 if priming else 1.0)
	var reach := float(move.reach)
	var d := float(facing)
	if move.get("finisher",false) and priming:
		# The broken gold circle closes on contact, even on the guest projection.
		var progress := clampf(elapsed/float(move.windup),0.0,1.0)
		var center := Vector2(0,-63)
		draw_arc(center,77,-PI/2,TAU-PI/2,48,Color("321329"),7,true)
		draw_arc(center,77,-PI/2,TAU*progress-PI/2,48,Color("ffe074"),4,true)
		for side in [-1,1]:
			var x := float(side)*(100.0-22.0*progress)
			draw_polyline(PackedVector2Array([center+Vector2(x+side*12,-12),center+Vector2(x,0),center+Vector2(x+side*12,12)]),Color("fff2bd"),4,true)
	match move.kind:
		"bobbin":
			if priming:
				draw_arc(Vector2(d*48,-96),13,0,TAU*elapsed/float(move.windup),20,bright,3,true)
			else:
				preload("res://scripts/silk_tip.gd").paint(self,d,78,reach,bright)
		"kiln_seal":
			var center := Vector2(d*51,-63)
			var radius := 13.0 if priming else 27.0
			draw_circle(center,radius,soft)
			draw_arc(center,radius,0,TAU,22,bright,4,true)
			draw_polyline(PackedVector2Array([center+Vector2(-10,-10),center,center+Vector2(10,-10),center+Vector2(0,15),center+Vector2(-10,-10)]),bright,3,true)
		"wingflash":
			for side in [-1,1]:
				var extent := 18.0 if priming else reach
				var petals := PackedVector2Array([Vector2(0,-65),Vector2(side*extent,-115),Vector2(side*extent,-75),Vector2(0,-53)])
				draw_colored_polygon(petals,soft)
				draw_polyline(petals,bright,3,true)
		"porter":
			for offset in [0,16]:
				var x: float = ((40 if priming else reach)-offset)*d
				draw_polyline(PackedVector2Array([Vector2(x-13*d,-92),Vector2(x,-71),Vector2(x-13*d,-50)]),bright,4,true)
		"encore":
			var heel := Vector2(d*(36 if priming else reach),-88)
			for j in range(-2,3):
				draw_line(heel-Vector2(d*35,j*12),heel,bright,3,true)
		"tail":
			for i in range(3):
				var tip: float = d*((36 if priming else reach)-i*18)
				draw_line(Vector2(tip,-10),Vector2(tip-9*d,-39),bright,5,true)
		"spring":
			if priming:
				for x in [28,44,60]:
					draw_line(Vector2(x*d,-6),Vector2((x+8)*d,-18),bright,3,true)
			else:
				var foot := Vector2(reach*d,-36)
				var shoe := PackedVector2Array([Vector2(22*d,-27),Vector2(71*d,-33),foot])
				if active>=0.5:
					shoe = PackedVector2Array([foot,Vector2(63*d,-58),Vector2(55*d,-93)])
				draw_polyline(shoe,soft,14,true)
				draw_polyline(shoe,bright,4,true)
		"jack":
			if priming:
				draw_arc(Vector2(37*d,-68),15,0,TAU*elapsed/float(move.windup),18,bright,3,true)
			else:
				var sweep := PackedVector2Array([Vector2(22*d,-59),Vector2(56*d,-79),Vector2(reach*d,-118),Vector2(60*d,-149),Vector2(18*d,-165)])
				draw_polyline(sweep,soft,15,true)
				draw_polyline(sweep,bright,5,true)
		"lifeline":
			var hub := Vector2(d*(43 if priming else reach-30),-59)
			if priming:
				draw_arc(hub,25,-PI/2,TAU*elapsed/float(move.windup)-PI/2,32,bright,3,true)
			else:
				draw_line(Vector2(d*17,-56),hub-Vector2(d*30,0),bright,3,true)
				preload("res://scripts/rescue_ring.gd").paint(self,hub,30,bright,active*PI/2)
		"lunge":
			for i in range(4):
				draw_line(Vector2(d*(14+float(i)*11),-12-float(i)*5),Vector2(d*(reach-float(i)*8),-25-float(i)*5),bright,3)
		"palm":
			draw_arc(Vector2(d*26,-64),49,-0.94 if facing==1 else 2.23,0.94 if facing==1 else 4.09,17,bright,5,true)
			draw_circle(Vector2(d*54,-67),19,soft)
		"shield":
			var shield := PackedVector2Array([Vector2(d*48,-107),Vector2(d*81,-92),Vector2(d*75,-54),Vector2(d*48,-29),Vector2(d*29,-54),Vector2(d*25,-92),Vector2(d*48,-107)])
			draw_colored_polygon(shield.slice(0,6),soft)
			draw_polyline(shield,bright,4,true)
		"sand":
			var head := 15.0 if priming else reach*active
			for i in range(4):
				var x := d*(head-float(i)*9)
				var h := float(17-i*3)
				draw_colored_polygon(PackedVector2Array([Vector2(x-d*12,-5),Vector2(x+d*3,-h-5),Vector2(x+d*11,-5)]),bright)
		"ring":
			draw_ellipse_ring(0.0,reach*(0.48 if priming else 1.0),18,bright)
			draw_ellipse_ring(0.0,reach*0.57,10,soft)
			draw_line(Vector2(0,-4),Vector2(0,-32),bright,5,true)
		"slice":
			for i in range(3):
				var y := -85.0+float(i)*14
				draw_line(Vector2(d*17,y),Vector2(d*(reach-float(i)*14),y-14),bright,3,true)
		"pillar":
			var x := reach*d
			draw_rect(Rect2(Vector2(x-24,-145),Vector2(48,140)),soft)
			var bolts := PackedVector2Array([Vector2(x-10,-131),Vector2(x+9,-106),Vector2(x-12,-80),Vector2(x+14,-48),Vector2(x,-7)])
			draw_polyline(bolts,bright,4,true)
		"shard":
			var p := Vector2(d*(17.0 if priming else reach*active),-65)
			var points := PackedVector2Array([p+Vector2(d*17,0),p+Vector2(-d*6,-10),p+Vector2(-d*14,0),p+Vector2(-d*6,10)])
			draw_colored_polygon(points,bright)
			draw_line(points[0],points[2],Color.WHITE,2,true)
		"fan":
			for i in range(3):
				var x := d*(22+26*float(i))
				draw_colored_polygon(PackedVector2Array([Vector2(x,-47),Vector2(x+d*25,-112-float(i%2)*29),Vector2(x+d*20,-60)]),bright)
		"feint":
			var x := d*(-31.0 if priming else 38.0)
			draw_circle(Vector2(x,-66),32,soft)
			draw_arc(Vector2(x,-66),31,-1.6,1.6,20,bright,4,true)
		"pulse":
			draw_ellipse_ring(0.0,reach*0.63,25,bright)
			draw_ellipse_ring(0.0,reach*(0.83 if priming else 1.0),39,soft)
			draw_circle(Vector2(0,-44),7,bright)
	if priming:
		var title := str(move.name).to_upper()
		var font := ThemeDB.fallback_font
		var x := -font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x*0.5
		var origin := Vector2(x,-132)
		draw_string_outline(font,origin,title,HORIZONTAL_ALIGNMENT_LEFT,-1,15,4,Color("#101624"))
		draw_string(font,origin,title,HORIZONTAL_ALIGNMENT_LEFT,-1,15,tint)

func draw_ellipse_ring(x: float, w: float, h: float, tint: Color) -> void:
	var points := PackedVector2Array()
	for i in range(29):
		var angle := TAU*float(i)/28.0
		points.append(Vector2(x+cos(angle)*w,-18+sin(angle)*h))
	draw_polyline(points,tint,4,true)
