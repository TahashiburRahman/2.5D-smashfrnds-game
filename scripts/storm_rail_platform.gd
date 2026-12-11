extends AnimatableBody2D
## Experimental moving one-way deck. Separate draw + collision share a body.
const TRAVEL := 184.0
const CYCLE_TICKS := 320
const HALF_DEPTH := 6.0
# Render only the authored lip silhouette from the original Storm detail art.
const BODY_ART = preload("res://extras/arena_lab/art/storm_observatory.webp")
const LIP_SOURCE := [Vector2(307,488),Vector2(555,488),Vector2(555,504),
	Vector2(552,514),Vector2(320,514),Vector2(306,507)]
var home_x := 0.0
var platform_width := 0.0
var lip_y := 0.0

func setup(line: Vector3) -> void:
	home_x = (line.x+line.y)*0.5
	platform_width = line.y-line.x
	lip_y = line.z
	position = Vector2(home_x,lip_y+HALF_DEPTH)
	collision_layer = 4
	collision_mask = 0
	z_index = -4
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(platform_width,HALF_DEPTH*2.0)
	collision.shape = shape
	collision.one_way_collision = true
	collision.one_way_collision_margin = 3.0
	add_child(collision)

static func displacement(tick: int) -> float:
	# Integer authoritative ticks, no wall-clock or viewport dependency.
	return TRAVEL*0.5*(1.0-cos(TAU*float(posmod(tick,CYCLE_TICKS))/float(CYCLE_TICKS)))

func set_phase(tick: int) -> Vector3:
	var center_x := home_x+displacement(tick)
	position.x = center_x
	return Vector3(center_x-platform_width*0.5,center_x+platform_width*0.5,lip_y)

func _draw() -> void:
	var half := platform_width*0.5
	var dark := Color("233937")
	var steel := Color("476466")
	# Bogies sit under the painted plate and move with the one-way shape.
	for x in [-half+26.0,half-26.0]:
		draw_rect(Rect2(x-9.0,10,18,21),dark)
		draw_rect(Rect2(x-5.0,12,10,17),steel)
		draw_circle(Vector2(x,25),3.0,Color("e4a75a"))
	var size := BODY_ART.get_size()
	var art_scale := platform_width/248.0
	var silhouette := PackedVector2Array()
	var uvs := PackedVector2Array()
	for px: Vector2 in LIP_SOURCE:
		silhouette.append((px-Vector2(431,488))*art_scale-Vector2(0,HALF_DEPTH))
		uvs.append(px/size)
	draw_polygon(silhouette,PackedColorArray([Color.WHITE]),uvs,BODY_ART)

static func rail_art(line: Vector3) -> Node2D:
	var rail := Node2D.new()
	rail.name = "StormRailTrack"
	rail.z_index = -6
	var rail_start := line.x+16.0
	var rail_end := line.y+TRAVEL-16.0
	for i in range(3):
		var bar := Line2D.new()
		bar.width = [10.0,2.0,2.0][i]
		bar.default_color = [Color("263b3e"),Color("3e5556"),Color("58676a")][i]
		var y := line.z+26.0+float(i-1)*4.0
		bar.points = PackedVector2Array([Vector2(rail_start,y),Vector2(rail_end,y)])
		rail.add_child(bar)
	for x in [rail_start,rail_end]:
		var mount := Polygon2D.new()
		mount.color = Color("394f51")
		mount.polygon = PackedVector2Array([Vector2(x-6,line.z+19),Vector2(x+6,line.z+19),Vector2(x+6,line.z+47),Vector2(x-6,line.z+47)])
		rail.add_child(mount)
	return rail
