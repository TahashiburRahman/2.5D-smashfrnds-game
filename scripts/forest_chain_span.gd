extends Node2D
## Visual-only slack chain suspended between the inner forged eyes.
const Deck = preload("res://scripts/forest_chain_platform.gd")
var west: Deck
var east: Deck

func _ready() -> void:
	name = "ForestCenterLink"
	z_index = -7

func _process(_delta: float) -> void:
	if is_instance_valid(west) and is_instance_valid(east):
		queue_redraw()

func endpoints() -> PackedVector2Array:
	# Read the actual synchronized bodies, not their next target transform.
	var a := Vector2(float(west.platform_width)*0.5-15.0,12.0)
	var b := Vector2(-float(east.platform_width)*0.5+15.0,12.0)
	return PackedVector2Array([west.position+a,east.position+b])

static func chain_sag(gap: float) -> float:
	return lerpf(100.0,22.0,inverse_lerp(292.0,590.0,clampf(gap,292.0,590.0)))

static func chain_point(a: Vector2,b: Vector2,t: float,sag: float) -> Vector2:
	return a.lerp(b,t)+Vector2(0,4.0*sag*t*(1.0-t))

func _draw() -> void:
	if not is_instance_valid(west) or not is_instance_valid(east):
		return
	var end := endpoints()
	var a := end[0]
	var b := end[1]
	var sag := chain_sag(a.distance_to(b))
	var count := maxi(20,roundi((a.distance_to(b)+sag*0.5)/10.0))
	for i in range(count+1):
		var alpha := float(i)/float(count)
		var at := chain_point(a,b,alpha,sag)
		var tangent := (chain_point(a,b,alpha+0.004,sag)-at).normalized()
		var cross := tangent.orthogonal()
		var loop := PackedVector2Array()
		for j in range(9):
			var theta := TAU*float(j)/8.0
			loop.append(at+tangent*sin(theta)*5.7+cross*cos(theta)*(3.5 if i%2==0 else 1.7))
		draw_polyline(loop,Color(0.14,0.12,0.10,0.87),2.5,true)
		draw_polyline(loop,Color(0.48,0.42,0.35,0.73),0.85,true)
