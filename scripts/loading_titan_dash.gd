extends Control
## Loading-only sprint: uses the 4.1 Titan sheet at both lane heights.

const TITAN := preload("res://assets/characters/animations/titan_animations.png")
var duration := 0.56
var elapsed := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(delta: float) -> void:
	elapsed = minf(elapsed + delta, duration)
	queue_redraw()
	if elapsed >= duration:
		set_process(false)

func _draw() -> void:
	var phase := clampf(elapsed / duration, 0.0, 1.0)
	var extent := size.y * 1.10
	var x := lerpf(0.0, size.x - extent, ease(phase, 0.70))
	var cell := TITAN.get_size() * 0.25
	var dashing := phase > 0.24 and phase < 0.91
	var frame := 13 if dashing else 2 + mini(3, int(phase * 12.0) % 4)
	var source := Rect2(Vector2(frame % 4, floori(float(frame) / 4.0)) * cell, cell)
	var target := Rect2(x, size.y - extent, extent, extent)
	draw_line(Vector2(0,size.y-3),Vector2(size.x,size.y-3),Color("243347"),3)
	draw_line(Vector2(0,size.y-3),Vector2(phase*size.x,size.y-3),Color("23ebd7"),3)
	if dashing:
		draw_texture_rect_region(TITAN, Rect2(target.position - Vector2(25, 0), target.size), source, Color(0.73, 0.87, 1.0, 0.14))
		draw_texture_rect_region(TITAN, Rect2(target.position - Vector2(12, 0), target.size), source, Color(0.88, 0.94, 1.0, 0.34))
	draw_texture_rect_region(TITAN, target, source)
