extends RefCounted
## Physics ticks, not render frames. Presses must be ordered, never a chord.
## Only a short released guard tap reserves Dodge. Never start an invulnerable
## dash and then cancel it into a special (some dashes already deal damage).
enum { PASS, RESERVE, CAST, EVADE }
const BLOCK_WINDOW := 12
const LIGHT_WINDOW := 10
var step := 0
var last_tick := -1
var host_tick := -1

func reset() -> void:
	step = 0
	last_tick = -1
	host_tick = -1

func expire(now: int) -> int:
	if step and now - host_tick > (BLOCK_WINDOW if step==1 else LIGHT_WINDOW):
		var pending := step==2
		reset()
		if pending:
			return EVADE
	return PASS

func feed(tick: int, block: bool, dodge: bool, light: bool, held_block := false, held_dodge := false, now := -1) -> int:
	if now < 0:
		now = tick
	if expire(now)==EVADE:
		return EVADE
	if not (block or dodge or light):
		return PASS
	var elapsed := tick-last_tick
	if int(block)+int(dodge)+int(light)>1 or (step and elapsed<=0):
		reset()
		return PASS
	if block:
		step = 1
	elif dodge and step==1 and elapsed<=BLOCK_WINDOW and not held_block:
		step = 2
	elif light and step==2:
		reset()
		return CAST if elapsed<=LIGHT_WINDOW and not (held_block or held_dodge) else EVADE
	else:
		reset()
		return PASS
	last_tick = tick
	host_tick = now
	return RESERVE if dodge else PASS
