extends Control
## Ringside: resolution-independent print graphics. Retained drawing only; no
## per-frame work, input capture, imported textures or combat state.
enum Cut { HEADER, DUEL, CORNER, CLOCK, TICKS, FINISH, RESULT }
const AQUA := Color("15eddf")
const RED := Color("ff593a")
const INK := Color("091322")
const HONEY := Color("ffcc56")
var cut: Cut
var side := 0

static func mount(host: Control, shape: Cut, team := 0) -> void:
	var art := new()
	art.cut = shape
	art.side = team
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	host.add_child(art)
	host.move_child(art,0)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art.resized.connect(art.queue_redraw)
	if shape in [Cut.CORNER,Cut.CLOCK,Cut.FINISH,Cut.RESULT]:
		host.add_theme_stylebox_override("panel",StyleBoxEmpty.new())

func _slash(x: float, y: float, w: float, h: float, shear: float, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(x+shear,y),Vector2(x+w+shear,y),
		Vector2(x+w,y+h),Vector2(x,y+h)]), color)

func _screen(x: float, y: float, rows: int, columns: int, shade: Color) -> void:
	for row in rows:
		for col in columns:
			draw_circle(Vector2(x+col*9+(row%2)*4,y+row*9),2.8*(1.0-float(row)/rows),shade)

func _draw() -> void:
	var w := size.x
	var h := size.y
	var hue := AQUA if side == 0 else RED
	match cut:
		Cut.HEADER:
			var band := 122 if side else 91
			var cut_x := w*(0.34 if side else 0.29)
			_slash(0,0,w,band,0,INK)
			_slash(0,0,75,band,0,Color("174251"))
			_slash(0,0,cut_x,band,54,Color("174251"))
			for i in 3:
				_slash(cut_x+i*17,0,10,band,54,AQUA.darkened(i*0.25))
			_screen(cut_x+100,5,9,11,Color("1d3342"))
			_slash(0,0,8,band,0,AQUA)
		Cut.DUEL:
			# Screen-printed corner posters frame the live animated fighters.
			var color := Color("038b97") if side == 0 else Color("c83423")
			_slash(8,2,w-17,h-4,-15,INK)
			_slash(7,3,w-17,h-65,-12,color)
			_screen(13,9,14,33,Color("09132254"))
			draw_circle(Vector2(w/2,128),92,hue.lightened(0.18))
			draw_arc(Vector2(w/2,128),100,-2.7,0.7,44,Color("ffefd4"),3,true)
			for i in 4:
				var y := 128+i*19
				draw_colored_polygon(PackedVector2Array([Vector2(8,y+21),Vector2(w-9,y-70),Vector2(8,y+34)]),Color("fff8db42"))
			draw_colored_polygon(PackedVector2Array([Vector2(6,211),Vector2(w-9,180),Vector2(w-9,230),Vector2(6,230)]),INK)
			draw_line(Vector2(6,211),Vector2(w-9,180),hue,3,true)
			_slash(4,6,169,31,16,INK)
		Cut.CORNER:
			_slash(12,0,w-12,h,-12,Color("07101df0"))
			_slash(12,3,64,h-3,-12,hue.darkened(0.52))
			_slash(78,3,4,h-3,-12,hue)
			for i in 3:
				_slash(w-55+i*11,0,6,9,5,hue)
		Cut.CLOCK:
			_slash(12,0,w-24,h,-12,Color("07101dec"))
			_slash(0,0,5,h,-12,AQUA)
			_slash(w-4,0,5,h,-12,RED)
			_slash(0,0,w-24,2,0,HONEY)
		Cut.TICKS:
			for i in range(1,10):
				draw_line(Vector2(w*i/10,0),Vector2(w*i/10,h),Color("050917ad"),2.0)
			draw_rect(Rect2(2,1,w-4,3),Color("ffffff55"))
		Cut.FINISH:
			for i in 5:
				_slash(i*15-34,12, w+4-i*22,94,44,RED if i%2==0 else INK)
			_slash(8,0,w-60,h,44,INK)
			_slash(34,0,w-72,6,3,HONEY)
			_screen(62,16,8,9,Color("27313d"))
			_screen(w-151,16,8,9,Color("27313d"))
		Cut.RESULT:
			_slash(0,0,w,h,0,INK)
			_slash(0,0,416,h,74,Color("163342"))
			for i in 3:
				_slash(416+i*14,0,8,h,74,AQUA.darkened(i*0.25))
			_slash(0,0,w,3,0,HONEY)
