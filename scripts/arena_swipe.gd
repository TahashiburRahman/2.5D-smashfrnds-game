extends Control
## One horizontal gesture changes one arena. Only the preview receives it.
signal swiped(direction: int)
const MIN_DISTANCE := 60.0
var finger := -1
var mouse_down := false
var origin := Vector2.ZERO

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and finger == -1 and not mouse_down:
			finger = event.index
			origin = event.position
			accept_event()
		elif not event.pressed and event.index == finger:
			finger = -1
			accept_event()
			_finish(event.position - origin)
	elif event is InputEventScreenDrag and event.index == finger:
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and finger == -1:
		if event.pressed:
			mouse_down = true
			origin = event.position
			accept_event()
		elif mouse_down:
			mouse_down = false
			accept_event()
			_finish(event.position - origin)

func _finish(offset: Vector2) -> void:
	if absf(offset.x) >= MIN_DISTANCE and absf(offset.x) >= absf(offset.y) * 1.3:
		swiped.emit(1 if offset.x < 0.0 else -1)
