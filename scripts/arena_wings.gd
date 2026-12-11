extends Node2D
## Native canvas geometry for the non-playable margin. It never reads, mirrors or rescales the map.
const ARENA := Vector2(1280,720)
# Feather only in the outer art margin; current floors begin at x=45.
const FEATHER_PX := 23.0
const EDGE_Y := [0.0,0.12,0.24,0.36,0.48,0.60,0.72,0.84,1.0]
# Edge samples are representative colours, not pixels reproduced from the art.
# Outside colours and silhouettes are original atmospheric decoration; no flat ledges.
const STYLES := {
	"neon":{
		"left":["a083a0","bc8a89","3d3034","171805","2c2429","312524","282023","51464d","0d0d0f"],
		"right":["7e6d89","805e7a","946574","806679","42363e","201d26","31282e","624f5a","17170e"],
		"outer":["795b8b","a0698c","a56480","8e637e","715a79","665675","51445e","514358","35314a"],
		"detail":"ce8496",
	},
	"forest":{
		"left":["4e4b15","464331","393530","211f16","363222","35411e","526a76","32331e","121d0a"],
		"right":["16281c","36443a","2b2b1f","3c3222","3e3325","2c392c","5a6d7c","5e7366","101c12"],
		"outer":["647c63","70866d","689178","5b7d70","526f66","50776d","4d7778","456b6c","35504e"],
		"detail":"a5cca2",
	},
	"bazaar":{
		"left":["443614","74522c","8a512c","af6a3c","785a42","593c2d","844638","662f1f","351a0d"],
		"right":["a1714f","44250d","694217","eeac6a","663114","9f5e32","efb077","723b20","33130d"],
		"outer":["9e7e6e","ac836c","bd8b66","b87e59","a76f54","956355","925c52","7a524b","543a3a"],
		"detail":"f3b882",
	},
	"ferry_ghat":{
		"left":["3f4f61","704a54","89565b","35424d","293b45","142e39","0a242d","071e25","052227"],
		"right":["163f52","1b3a4a","1b3f50","092e39","23373e","0d2d39","07232c","052128","052228"],
		"outer":["53728b","626f88","796e8b","55758a","426a80","396b7c","286273","255767","244856"],
		"detail":"80bace",
	},
	"storm_observatory":{
		"left":["3f507a","41547f","4c5e89","333f59","161f2f","242c3f","0e1219","0a1017","0f1520"],
		"right":["303961","313b63","4a5a88","506393","273144","1a2130","0d1119","0b121d","0e1724"],
		"outer":["626f9d","737cad","7989b4","656f9b","526785","495976","49546e","3d4a6a","353f5b"],
		"detail":"a3add3",
	},
}

var arena_id := ""
var feather_only := false
var view_size := ARENA

func show_arena(id: String) -> void:
	arena_id = id
	show()
	queue_redraw()

func fit(size: Vector2) -> void:
	if not view_size.is_equal_approx(size):
		view_size = size
		queue_redraw()

## Reused by the actual draw pass and geometry regression checks.
static func margins(view: Vector2) -> Array[Rect2]:
	var inner := Rect2((view-ARENA)*0.5,ARENA)
	var strips: Array[Rect2] = []
	if inner.position.x > 0.5:
		strips.append(Rect2(0,0,inner.position.x,view.y))
		strips.append(Rect2(inner.end.x,0,view.x-inner.end.x,view.y))
	if inner.position.y > 0.5:
		strips.append(Rect2(maxf(0.0,inner.position.x),0,minf(view.x,ARENA.x),inner.position.y))
		strips.append(Rect2(maxf(0.0,inner.position.x),inner.end.y,minf(view.x,ARENA.x),view.y-inner.end.y))
	return strips

func _draw() -> void:
	if not STYLES.has(arena_id):
		return
	var style: Dictionary = STYLES[arena_id]
	if feather_only:
		_draw_feathers(style)
		return
	for r in margins(view_size):
		if r.size.y >= view_size.y-0.01:
			var left := r.position.x <= 0.0
			_draw_wing(r,left,style)
		else:
			var edge: Color = Color(style.outer.front()) if r.position.y <= 0.0 else Color(style.outer.back())
			draw_rect(r,edge)

func _band(rect: Rect2, y0: float, y1: float, left_top: Color, right_top: Color,
	left_bottom: Color, right_bottom: Color) -> void:
	var x := rect.position.x
	var right := rect.end.x
	var top := rect.position.y+rect.size.y*y0
	var bottom := rect.position.y+rect.size.y*y1
	draw_polygon(PackedVector2Array([Vector2(x,top),Vector2(right,top),
		Vector2(right,bottom),Vector2(x,bottom)]),
		PackedColorArray([left_top,right_top,right_bottom,left_bottom]))

func _draw_wing(r: Rect2, left: bool, style: Dictionary) -> void:
	var near: Array = style.left if left else style.right
	var outer: Array = style.outer
	for i in range(EDGE_Y.size()-1):
		var a := _near_color(near,outer,i)
		var b := _near_color(near,outer,i+1)
		var c := Color(outer[i])
		var d := Color(outer[i+1])
		if left:
			_band(r,EDGE_Y[i],EDGE_Y[i+1],c,a,d,b)
		else:
			_band(r,EDGE_Y[i],EDGE_Y[i+1],a,c,b,d)
	_draw_atmosphere(r,left,Color(style.detail))

func _near_color(near: Array, outer: Array, index: int) -> Color:
	return Color(near[index]).lerp(Color(outer[index]),0.10)

func _draw_feathers(style: Dictionary) -> void:
	if view_size.x > ARENA.x+1.0:
		var width := minf(FEATHER_PX,(view_size.x-ARENA.x)*0.5)
		var left := Rect2(0,0,width,ARENA.y)
		var right := Rect2(ARENA.x-width,0,width,ARENA.y)
		for i in range(EDGE_Y.size()-1):
			var a := _near_color(style.left,style.outer,i)
			var b := _near_color(style.left,style.outer,i+1)
			var c := _near_color(style.right,style.outer,i)
			var d := _near_color(style.right,style.outer,i+1)
			_band(left,EDGE_Y[i],EDGE_Y[i+1],a,Color(a,0.0),b,Color(b,0.0))
			_band(right,EDGE_Y[i],EDGE_Y[i+1],Color(c,0.0),c,Color(d,0.0),d)
	if view_size.y > ARENA.y+1.0:
		var height := minf(FEATHER_PX,(view_size.y-ARENA.y)*0.5)
		var sky := Color(style.outer.front())
		var ground := Color(style.outer.back())
		_band(Rect2(0,0,ARENA.x,height),0.0,1.0,sky,sky,Color(sky,0.0),Color(sky,0.0))
		_band(Rect2(0,ARENA.y-height,ARENA.x,height),0.0,1.0,Color(ground,0.0),Color(ground,0.0),ground,ground)

func _draw_atmosphere(r: Rect2, left: bool, hue: Color) -> void:
	if r.size.x < 14.0:
		return
	# Small original silhouettes affect only the outer margin and stay out of the
	# collision-height band. Opposite sides have different silhouettes.
	var salt := 3 if left else 9
	var detail := Color(hue.r,hue.g,hue.b,0.22)
	var shadow := Color(0.09,0.13,0.18,0.14)
	var far_width := r.size.x*0.64
	var start := r.position.x if left else r.end.x-far_width
	var limit := start+far_width
	if arena_id == "neon" or arena_id == "bazaar":
		for i in range(6):
			var height := 0.035+0.014*float(posmod(13*i+salt,7))
			var top := r.size.y*(0.38-height)
			var step := far_width/6.0
			var x := start+i*step
			var roof := Vector2(x+step*0.45,top-(5.0 if i%2==0 else 2.0))
			draw_colored_polygon(PackedVector2Array([Vector2(x,top+4),roof,Vector2(x+step*0.9,top+4),
				Vector2(x+step*0.9,r.size.y*0.40),Vector2(x,r.size.y*0.40)]),shadow)
			if step > 8.0 and posmod(i+salt,3) != 0:
				draw_rect(Rect2(x+step*0.35,top+11,step*0.22,2.0),detail)
	elif arena_id == "forest":
		for i in range(5):
			var x := start+far_width*(float(i)+0.35)/5.0
			var stem := r.size.y*(0.154+0.026*float(posmod(i*3+salt,5)))
			var width := far_width*0.121
			draw_colored_polygon(PackedVector2Array([Vector2(x-width,stem+65),Vector2(x+2,stem),
				Vector2(x+width,stem+62),Vector2(x+width*0.62,stem+77),Vector2(x-width*0.7,stem+77)]),shadow)
	else:
		for i in range(5):
			var shift := float(posmod(i*13+salt,8))/8.0
			var y := r.size.y*(0.79+0.034*i)
			var a := lerpf(start,limit,shift*0.48)
			var b := minf(limit,a+far_width*(0.29+0.36*shift))
			draw_line(Vector2(a,y),Vector2(b,y-2.5-shift),detail,1.5,true)
		if arena_id == "storm_observatory":
			draw_colored_polygon(PackedVector2Array([Vector2(start,r.size.y*0.31),
				Vector2(lerpf(start,limit,0.41),r.size.y*0.21),Vector2(limit,r.size.y*0.34),
				Vector2(limit,r.size.y*0.38),Vector2(start,r.size.y*0.37)]),shadow)
