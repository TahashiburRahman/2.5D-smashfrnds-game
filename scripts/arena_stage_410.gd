extends Node2D
## Arcade stage scenery. The floor and ledge art read the exact collision lines.
## This layer is purely scenic: no new bodies, no viewport-dependent gameplay.
const ROOT = "res://assets/maps/v410/"
const PALETTES = {
	"neon":["181831","36324f","6c526b","cc8192","ffe2a4","62ffea","fa5772"],
	"forest":["14292a","224236","436149","909765","f6e3aa","b4eb90","ffc466"],
	"bazaar":["351d31","663342","9b5e49","d68d55","fff0ba","4ec7be","f6ba4f"],
	"ferry_ghat":["131f37","2e344b","555053","a56a50","ffdf9c","67e1ca","ff924b"],
	"storm_observatory":["141b33","2b3855","4e6189","849ac0","e6fcff","8fdfff","f6a35e"]
}
var stage: Dictionary
var colors: Array[Color] = []
var dice := RandomNumberGenerator.new()

static func art_path(stage_id: String) -> String:
	return ROOT+stage_id+".webp"

static func install(parent: Node2D, arena: Dictionary) -> void:
	var deck = load("res://scripts/arena_stage_410.gd").new()
	deck.stage = arena
	deck.name = "ArenaSurface"
	deck.z_index = -8
	parent.add_child(deck)

func _ready() -> void:
	for value in PALETTES[stage.id]:
		colors.append(Color(value))

	get_viewport().size_changed.connect(_fit_scenery)
	_fit_scenery()

# Only crop the distant painting if a square tablet or ultrawide screen
# exceeds its native overscan. The decks, chains and collisions never move.
func _fit_scenery() -> void:
	var background := get_parent().get_child(0) as Sprite2D
	var painted: Rect2 = stage.image_rect
	var view := get_viewport()
	var visible := view.canvas_transform.affine_inverse() * view.get_visible_rect()
	var zoom := maxf(1.0,maxf(visible.size.x/painted.size.x,visible.size.y/painted.size.y))
	var extent := painted.size*zoom
	background.position = painted.position.max(visible.end-extent).min(visible.position)
	background.scale = extent/background.texture.get_size()

func _box(x: float, y: float, w: float, h: float, tint: Color) -> void:
	draw_rect(Rect2(x,y,w,h),tint)

func _band(x: float, y: float, w: float, h: float, shear: float, tint: Color) -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(x,y),Vector2(x+w,y),
		Vector2(x+w+shear,y+h),Vector2(x+shear,y+h)]),tint)

func _light(at: Vector2, width: float, tint: Color) -> void:
	for dilation in [9.0,4.0,2.0]:
		draw_line(at,at+Vector2(width,0),Color(tint,.08),dilation*2.0,true)
	draw_line(at,at+Vector2(width,0),tint,3,true)
	draw_line(at,at+Vector2(width,0),tint.lightened(.68),1,true)

func _draw() -> void:
	if colors.is_empty(): return
	dice.seed = 410
	var floor_line: Vector3 = stage.floor
	# Short viewing depths show only the deck. A tablet reveals its lower structure.
	_foundation(floor_line)
	_landing(floor_line, true)
	for i in range(2):
		if stage.id == "forest" or (stage.id == "storm_observatory" and i==0):
			continue # The chain-hung / motorized surfaces own their body art.
		_landing(stage.ledges[i], false)

func _foundation(line: Vector3) -> void:
	var x := line.x+17
	var w := line.y-line.x-34
	var y := line.z+35
	var arch: bool = stage.id in ["forest","bazaar"]
	var water: bool = stage.id=="ferry_ghat"
	var bay_count := 7 if arch else (8 if water else 6)
	var step := w/float(bay_count)
	if not water and not arch:
		_box(x,y,w,500,colors[0])
	for i in range(bay_count):
		var origin := x+i*step
		var center := origin+step*.5
		if arch:
			# Negative space under the arches keeps the river and the market visible.
			var span := step*.385
			var keystone := Vector2(center,y+107)
			_box(origin,y,step+1,107-span,colors[1])
			for a in range(18):
				var t := PI+PI*a/18.0
				var start := keystone+Vector2.from_angle(t)*span
				var end := keystone+Vector2.from_angle(t+PI/18)*span
				draw_colored_polygon(PackedVector2Array([Vector2(start.x,y),Vector2(end.x,y),end,start]),colors[1])
				draw_arc(keystone,span,t,t+PI/18,4,colors[0],step*.11,true)
				draw_arc(keystone,span,t,t+PI/18-.014,4,colors[2].lightened(dice.randf_range(0,.12)),step*.075,true)
				draw_arc(keystone,span+6,t,t+PI/18-.01,4,colors[3],1.8,true)
			for side in [-1,1]:
				var stem: float = center+side*step*.445
				_box(stem-step*.055,y,step*.11,470,colors[1])
				for row in range(11):
					_box(stem-step*.055,y+row*43,step*.105,41,colors[2].darkened(dice.randf_range(.16,.50)))
				_box(stem-6,y+96,9,440,colors[2])
				_box(stem-13,y+91,26,9,colors[3])
				_box(stem-13,y+100,26,4,colors[0])
			if stage.id=="bazaar" and i%2:
				_band(center-38,y+21,76,117,6,Color("912c41") if i%2 else Color("185860"))
				for j in range(4):
					draw_arc(Vector2(center+4,y+89),8+j*5,0,TAU,9,colors[6],1.3,true)
				_box(center-32,y+128,76,3,colors[6])
			elif stage.id=="bazaar":
				_lantern(Vector2(center,y+80))
			else:
				for vine in range(9):
					var anchor := Vector2(origin+dice.randf_range(5,step-5),y+14)
					for leaf in range(dice.randi_range(3,18)):
						var prev := anchor
						anchor += Vector2(dice.randf_range(-4,4),8)
						draw_line(prev,anchor,colors[1],2)
						_band(anchor.x,anchor.y,7,10,(-11 if leaf%2 else 11),colors[2].lightened(dice.randf_range(.02,.19)))
		elif water:
			for side in [-1,1]:
				var post: float = center+side*19.0
				_band(post-12,y,25,450,side*20,colors[0])
				_band(post-10,y,7,450,side*20,colors[2])
				for j in range(5):
					_band(post-13,y+33+j*4,27,3,1,colors[3].darkened(.38))
			_band(origin,y+15,19,119,step-18,colors[1])
			_band(origin,y+15,13,119,step-18,colors[0].lightened(.02))
			if i%2==0:
				_lantern(Vector2(origin,y+58))
		else:
			_box(origin+4,y+2,step-8,450,colors[1])
			_box(origin+12,y+29,step-24,420,colors[0])
			for j in range(4):
				var panel := origin+18+(step-36)*float(j)/4
				var pane := (step-36)/4-3
				_box(panel,y+37,pane,278,colors[1].darkened(.35))
				var lamp := colors[6] if (i+j)%3==1 else colors[5]
				for row in range(7):
					var top := y+41+row*30
					if dice.randf()<.165:
						_box(panel+1,top,pane-2,25,lamp.darkened(dice.randf_range(.61,.80)))
						for strip in range(4):
							_box(panel+1,top+5+strip*4,pane-2,2,colors[0].darkened(.15))
					else:
						_box(panel+1,top,pane-2,25,colors[2].darkened(dice.randf_range(.5,.8)))
			for side in [-1,1]:
				_band(center+side*(step/2-23),y+12,11,100,-side*(step/2-24),colors[0])
				_band(center+side*(step/2-23),y+12,2,100,-side*(step/2-24),colors[2])
			if i%2==1:
				var cable := PackedVector2Array()
				for k in range(17):
					var t := float(k)/16
					cable.append(Vector2(origin+t*step,y+8+74*t*(1.0-t)))
				draw_polyline(cable,colors[0],3,true)
			_light(Vector2(center-21,y+24),42,colors[5] if i%2 else colors[6])

func _lantern(at: Vector2) -> void:
	draw_line(at-Vector2(0,54),at,colors[0],2)
	for size in [32,23,15]:
		draw_circle(at,size,Color(colors[6],.09))
	draw_circle(at,11,colors[6])
	_box(at.x-7,at.y-12,14,4,colors[0])
	_box(at.x-6,at.y+10,12,4,colors[0])
	_box(at.x-5,at.y-7,4,13,colors[4])

func _landing(line: Vector3, main: bool) -> void:
	var x := line.x
	var w := line.y-line.x
	var y := line.z
	var depth := 20.0 if main else 8.0
	var lip := 30.0 if main else 20.0
	var tech: bool = stage.id in ["neon","storm_observatory"]
	var wood: bool = stage.id=="ferry_ghat"
	var step := w/float(roundi(w/(111.0 if main else 73.0)))
	# A shallow top plane straddles the foot anchor. The front trim stays below it.
	_box(x,y-depth*.55,w,depth,colors[3])
	_box(x,y-depth*.55,w,2,colors[4])
	for i in range(roundi(w/step)):
		var px := x+step*i
		var shear := (px-640.0)/50 if main else (px-(x+w/2))/29
		_band(px+4,y-depth*.55+2,step-8,depth-2,shear,colors[3].darkened(dice.randf_range(.09,.26)))
		_band(px+5,y-depth*.55+2,1.4,depth-2,shear,colors[2])
		for scratch in range(6):
			var pos := Vector2(px+dice.randf_range(10,step-30),y+dice.randf_range(-depth*.3,depth*.38))
			draw_line(pos,pos+Vector2(dice.randf_range(3,19),0),Color(colors[4],dice.randf_range(.1,.42)),1)
	var front := y+depth*.45
	draw_colored_polygon(PackedVector2Array([Vector2(x,front),Vector2(x+w,front),Vector2(x+w,front+lip*.55),
		Vector2(x+w-18,front+lip),Vector2(x+18,front+lip),Vector2(x,front+lip*.55)]),colors[0])
	_box(x,front,w,3,colors[4])
	_box(x+2,front+4,w-4,4,colors[2])
	for i in range(roundi(w/step)):
		var px := x+step*i
		var a := 14.0 if i==0 else 2.0
		var b := 14.0 if px+step>x+w-1 else 2.0
		if tech:
			_band(px+a,front+9,step-a-b,lip-13,3,colors[1])
			for j in range(3):
				_band(px+a+5+9*j,front+9,5,lip-13,5,colors[3].darkened(.15))
			if i%2==1 and main:
				_light(Vector2(px+step*.43,front+16),step*.39,colors[6] if i%3 else colors[5])
		else:
			var tint := colors[2].darkened(dice.randf_range(.01,.25))
			_band(px+a,front+7,step-a-b,lip-10,2,tint)
			_box(px+a,front+7,step-a-b,2,colors[3].darkened(.18))
			if wood:
				for j in range(3):
					_box(px+a+4,front+9+j*3,step-a-b-9,1,colors[1])
		for bolt in [px+a+2,px+step-b-4]:
			draw_circle(Vector2(bolt,front+lip*.56),1.8,colors[0])
	if not main:
		if tech:
			_light(Vector2(x+w*.24,front+lip-4),w*.52,colors[5])
			for side in [-1,1]:
				var mount: float = x+w*.5+side*(w*.5-43)
				_band(mount-16,front+lip-2,32,11,-side*5.0,colors[0])
				_light(Vector2(mount-9,front+lip+6),18,colors[6])
		elif wood:
			_lantern(Vector2(x+w*.25,front+lip+17))
			_lantern(Vector2(x+w*.75,front+lip+17))
		else:
			for i in range(6):
				var pos := Vector2(x+32+(w-64)*float(i)/5,front+lip-3)
				draw_colored_polygon(PackedVector2Array([pos-Vector2(10,0),pos+Vector2(10,0),
					pos+Vector2(2,14.0 if i%2 else 19.0)]),colors[5] if i%2 else colors[6])
