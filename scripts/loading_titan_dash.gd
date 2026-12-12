extends Control
## Loading-only sprint: uses the 4.1 Titan sheet at both lane heights.

const TITAN := preload("res://assets/characters/animations/titan_animations.png")
var duration := 0.56
var elapsed := 0.0
var title_run := false
var waiting_for_scene := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(delta: float) -> void:
	elapsed += delta
	queue_redraw()
	if elapsed >= duration and not waiting_for_scene:
		set_process(false)

func _draw() -> void:
	var phase := clampf(elapsed / duration, 0.0, 0.89 if waiting_for_scene else 1.0)
	var extent := size.y * 1.06
	var x := lerpf(0.0, size.x - extent, phase if title_run else ease(phase, 0.70))
	var cell := TITAN.get_size() * 0.25
	var dashing := phase > 0.24 and phase < 0.91
	var frame := 13 if dashing else 2 + mini(3, int(phase * 12.0) % 4)
	if title_run:
		frame = 2 + int(elapsed * 7.0) % 4
	var source := Rect2(Vector2(frame % 4, floori(float(frame) / 4.0)) * cell, cell)
	var target := Rect2(x, size.y - extent - 4.0, extent, extent)
	# One tapered speed streak runs beneath both caption and sprinter.
	var start := -position.x
	var tip := size.y - 9.0
	var fill := clampf(x + extent * 0.56,0.0,size.x-10.0) if phase < 1.0 else size.x-10.0
	draw_colored_polygon(PackedVector2Array([Vector2(start,tip+4),Vector2(size.x,tip-4),Vector2(size.x-15,tip+4),Vector2(start+25,tip+6)]),Color("604029"))
	draw_colored_polygon(PackedVector2Array([Vector2(start,tip+3),Vector2(fill+10,tip-4),Vector2(fill,tip+3),Vector2(start+22,tip+5)]),Color("ffb139"))
	draw_colored_polygon(PackedVector2Array([Vector2(start+32,tip+8),Vector2(fill,tip+4),Vector2(fill-7,tip+8)]),Color("24efdf"))
	for i in 3:
		var edge := Vector2(fill-12*i,tip-4)
		draw_colored_polygon(PackedVector2Array([edge,edge+Vector2(7,0),edge+Vector2(-1,7),edge+Vector2(-8,7)]),Color("fff2d9"))
	if dashing:
		draw_texture_rect_region(TITAN, Rect2(target.position - Vector2(25, 0), target.size), source, Color(0.73, 0.87, 1.0, 0.14))
		draw_texture_rect_region(TITAN, Rect2(target.position - Vector2(12, 0), target.size), source, Color(0.88, 0.94, 1.0, 0.34))
	draw_texture_rect_region(TITAN, target, source)
