extends AnimatableBody2D
## Chain-hung Forest ledge, fixed anchors and a level moving one-way deck.
const CYCLE_TICKS := 420
const ARM_LENGTH := 370.0
const SWING := 0.19
const HALF_DEPTH := 6.0
const BODY_ART = preload("res://assets/maps/forest_ruins_arena.png")
const WEST_STONE := [Vector2(295,439),Vector2(566,439),Vector2(569,450),
	Vector2(564,465),Vector2(547,475),Vector2(320,476),Vector2(305,468),Vector2(295,457)]
const EAST_STONE := [Vector2(971,439),Vector2(1243,439),Vector2(1247,450),
	Vector2(1241,462),Vector2(1228,476),Vector2(1000,476),Vector2(981,467),Vector2(971,457)]
# Source coordinates converted to existing 1:1 Forest world.
const ANCHORS := [Vector2(112,149),Vector2(392,149)]
var right_side := false
var home_x := 0.0
var platform_width := 0.0
var home_y := 0.0

func setup(line: Vector3, east: bool = false) -> void:
	right_side = east
	home_x = (line.x+line.y)*0.5
	platform_width = line.y-line.x
	home_y = line.z
	position = Vector2(home_x,home_y+HALF_DEPTH)
	collision_layer = 4
	collision_mask = 0
	z_index = -4
	var hitbox := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(platform_width,HALF_DEPTH*2.0)
	hitbox.shape = shape
	hitbox.one_way_collision = true
	hitbox.one_way_collision_margin = 3.0
	add_child(hitbox)

static func displacement(tick: int, east: bool = false) -> Vector2:
	var phase := TAU*float(posmod(tick,CYCLE_TICKS))/float(CYCLE_TICKS)
	var angle := SWING*sin(phase)*(-1.0 if east else 1.0)
	return Vector2(sin(angle),cos(angle)-1.0)*ARM_LENGTH

func set_phase(tick: int) -> Vector3:
	var offset := displacement(tick,right_side)
	position = Vector2(home_x,home_y+HALF_DEPTH)+offset
	queue_redraw()
	return Vector3(home_x+offset.x-platform_width*0.5,home_x+offset.x+platform_width*0.5,home_y+offset.y)

func _draw() -> void:
	var half := platform_width*0.5
	var top := -HALF_DEPTH
	for i in range(2):
		var anchor: Vector2 = mirrored(ANCHORS[1-i] if right_side else ANCHORS[i],right_side)-position
		var eye := Vector2((-half+24.0) if i==0 else (half-24.0),top+1.0)
		_draw_chain(anchor,eye)
	var art_size := BODY_ART.get_size()
	var outline := PackedVector2Array()
	var uvs := PackedVector2Array()
	var stone: Array = EAST_STONE if right_side else WEST_STONE
	var source_center := Vector2(1107.0 if right_side else 431.0,444.0)
	for pt: Vector2 in stone:
		outline.append(pt-source_center+Vector2(0,top))
		uvs.append(pt/art_size)
	draw_polygon(outline,PackedColorArray([Color.WHITE]),uvs,BODY_ART)
	for i in [-1.0,1.0]:
		var eye := Vector2(i*(half-24.0),top+0.5)
		draw_circle(eye,5.0,Color("302519"))
		draw_arc(eye,3.5,0.0,TAU,10,Color("938074"),1.15,true)
	var inner := Vector2((-1.0 if right_side else 1.0)*(half-15.0),12.0)
	draw_circle(inner,4.5,Color("332b23"))
	draw_arc(inner,3.4,0.0,TAU,10,Color("968370"),1.0,true)

func _draw_chain(anchor: Vector2, eye: Vector2) -> void:
	var direction := (eye-anchor).normalized()
	var cross := direction.orthogonal()
	# Interlocking links are drawn along the fixed anchor-to-deck span.
	var count := maxi(8,roundi(anchor.distance_to(eye)/9.5))
	for i in range(count+1):
		var at := anchor.lerp(eye,float(i)/float(count))
		var points := PackedVector2Array()
		for j in range(9):
			var theta := TAU*float(j)/8.0
			points.append(at+direction*sin(theta)*5.8+cross*cos(theta)*(3.6 if i%2==0 else 2.0))
		draw_polyline(points,Color("29211b"),2.65,true)
		draw_polyline(points,Color("786656"),0.95,true)

static func mirrored(point: Vector2, east: bool) -> Vector2:
	return Vector2(1280.0-point.x,point.y) if east else point

static func fixed_support(east: bool = false) -> Node2D:
	var frame := Node2D.new()
	frame.name = "ForestEastChainAnchor" if east else "ForestWestChainAnchor"
	frame.z_index = -6
	# Dark timber crossbeam tied into the left ruin. It has no collision.
	var beam := Polygon2D.new()
	beam.color = Color("53483a")
	beam.polygon=PackedVector2Array([mirrored(Vector2(68,122),east),mirrored(Vector2(405,127),east),
		mirrored(Vector2(402,147),east),mirrored(Vector2(68,141),east)])
	frame.add_child(beam)
	var upper := Line2D.new()
	upper.width = 3.0
	upper.default_color = Color("796c55")
	upper.points = PackedVector2Array([mirrored(Vector2(69,124),east),mirrored(Vector2(403,129),east)])
	frame.add_child(upper)
	for raw: Vector2 in ANCHORS:
		var point := mirrored(raw,east)
		var sleeve := Polygon2D.new()
		sleeve.color = Color("393530")
		sleeve.polygon=PackedVector2Array([point+Vector2(-6,-19),point+Vector2(6,-19),point+Vector2(5,6),point+Vector2(-5,6)])
		frame.add_child(sleeve)
	return frame
