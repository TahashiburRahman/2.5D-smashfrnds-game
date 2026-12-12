extends Node2D
const Buoy = preload("res://scripts/rescue_ring.gd")

var shots: Array = []

func set_shots(value: Array) -> void:
	shots = value
	queue_redraw()

func _draw() -> void:
	for shot in shots:
		var tint: Color = shot[1]
		var code := tint.to_rgba32()
		if Buoy.seat(code):
			Buoy.flight(self,shot[0],(code&2)!=0,-1 if code&4 else 1)
			continue
		draw_circle(shot[0], 13.0, Color(tint.r, tint.g, tint.b, 0.3))
		draw_circle(shot[0], 7.0, tint)
