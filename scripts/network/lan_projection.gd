extends Node2D

var shots: Array = []

func set_shots(value: Array) -> void:
	shots = value
	queue_redraw()

func _draw() -> void:
	for shot in shots:
		var tint: Color = shot[1]
		draw_circle(shot[0], 13.0, Color(tint.r, tint.g, tint.b, 0.3))
		draw_circle(shot[0], 7.0, tint)
