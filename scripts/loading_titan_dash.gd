extends Control
## Decorative loading motion using Titan’s original run and dodge atlas cells.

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
	var x := lerpf(-4.0, size.x - 56.0, ease(phase, 0.70))
	var cell := TITAN.get_size() * 0.25
	var dashing := phase > 0.24 and phase < 0.91
	var frame := 13 if dashing else 2 + mini(3, int(phase * 12.0) % 4)
	var source := Rect2(Vector2(frame % 4, floori(float(frame) / 4.0)) * cell, cell)
	var target := Rect2(x, size.y - 59.0, 64.0, 64.0)
	if dashing:
		draw_texture_rect_region(TITAN, Rect2(target.position - Vector2(25, 0), target.size), source, Color(0.73, 0.87, 1.0, 0.14))
		draw_texture_rect_region(TITAN, Rect2(target.position - Vector2(12, 0), target.size), source, Color(0.88, 0.94, 1.0, 0.34))
	draw_texture_rect_region(TITAN, target, source)
