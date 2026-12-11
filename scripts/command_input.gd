extends RefCounted
## Consume ordered fresh button presses, not held states or key repeat.
## Client input ticks are continuously stamped at 60 Hz in Wi-Fi matches.
const DOWN_WINDOW := 24
const LIGHT_WINDOW := 20
const MIN_SEPARATION := 2
var step := 0
var last_tick := -1

func reset() -> void:
	step = 0
	last_tick = -1

func feed(tick: int, down_pressed: bool, light_pressed: bool, interrupted := false) -> bool:
	if interrupted:
		reset()
		return false
	if step != 0 and tick-last_tick > (DOWN_WINDOW if step == 1 else LIGHT_WINDOW):
		reset()
	if light_pressed:
		var ready := step == 2 and not down_pressed and tick > last_tick
		reset()
		return ready
	if down_pressed:
		if step == 1 and tick-last_tick >= MIN_SEPARATION:
			step = 2
			last_tick = tick
		elif step == 0 or (step == 2 and tick-last_tick >= MIN_SEPARATION):
			step = 1
			last_tick = tick
	return false
