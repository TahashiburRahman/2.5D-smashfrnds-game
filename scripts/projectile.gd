extends Node2D
## Horizontal swept collision against the opponent's body; no asset dependency.
var source
var target
var source_stock := 0
var target_stock := 0
var direction := 1
var heavy := false
var move: Dictionary = {}
var tint := Color.WHITE
var distance_left := 0.0
var speed := 0.0
var hit_callback: Callable
var age := 0.0

func setup(attacker, victim, data: Dictionary, is_heavy: bool, callback: Callable) -> void:
	source = attacker
	target = victim
	source_stock = attacker.stocks
	target_stock = victim.stocks
	direction = attacker.facing
	heavy = is_heavy
	move = data.duplicate()
	tint = Color(str(attacker.profile["tint"]))
	speed = float(data["speed"])
	distance_left = float(data["reach"])
	position = attacker.position + Vector2(direction*20,-48)
	z_index = 18
	hit_callback = callback
	add_to_group("match_projectile")

func _physics_process(delta: float) -> void:
	if not is_instance_valid(source) or not is_instance_valid(target):
		queue_free()
		return
	if not source.active or not target.active or source.stocks != source_stock or target.stocks != target_stock:
		queue_free()
		return
	var step := minf(distance_left,speed*delta)
	var next_x := position.x + direction*step
	var center: Vector2 = target.position + Vector2(0,-46)
	if absf(center.y-position.y)<=52 and center.x>=minf(position.x,next_x)-24 and center.x<=maxf(position.x,next_x)+24:
		position.x = center.x
		set_physics_process(false)
		hit_callback.call(source,target,move,heavy,direction)
		queue_free()
		return
	position.x = next_x
	distance_left -= step
	age += delta
	queue_redraw()
	if distance_left<=0.0 or position.x < -150 or position.x > 1430:
		queue_free()

func _draw() -> void:
	var shape := str(move.get("shape","orb"))
	var d := float(direction)
	var s := 1.35 if heavy else 1.0
	var glow := Color(tint.r,tint.g,tint.b,0.25)
	var tail := Vector2(-d*43*s,0)
	draw_line(tail,Vector2.ZERO,glow,13*s,true)
	match shape:
		"arrow":
			draw_line(tail,Vector2(d*14*s,0),tint,3*s,true)
			draw_colored_polygon(PackedVector2Array([Vector2(d*17*s,0),Vector2(d*4*s,-6*s),Vector2(d*4*s,6*s)]),Color.WHITE)
		"shard":
			draw_colored_polygon(PackedVector2Array([Vector2(d*15*s,0),Vector2(-d*5*s,-10*s),Vector2(-d*16*s,0),Vector2(-d*5*s,10*s)]),tint)
			draw_line(Vector2(-d*9*s,0),Vector2(d*12*s,0),Color.WHITE,2,true)
		"bolt":
			var points := PackedVector2Array([Vector2(-d*32*s,0),Vector2(-d*16*s,-7*s),Vector2(-d*8*s,7*s),Vector2(d*5*s,-5*s),Vector2(d*16*s,0)])
			draw_polyline(points,tint,7*s,true)
			draw_polyline(points,Color.WHITE,2*s,true)
		_:
			draw_circle(Vector2.ZERO,16*s,glow)
			draw_circle(Vector2.ZERO,10*s,tint)
			draw_circle(Vector2(d*2,-2),5*s,Color.WHITE)
