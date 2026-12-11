extends RefCounted
## Local four-player tournament. Player IDs are zero-based registration slots.
## The fighting scene owns all combat; it reports a left-side win, right-side win, or draw.
enum Phase { EMPTY, SEMIFINAL_ONE, SEMIFINAL_TWO, FINAL, COMPLETE }
enum Result { REJECTED, REPLAY, ADVANCED, CHAMPION }
const NO_PAIR := Vector2i(-1, -1)

var _names: Array[String] = []
var _phase := Phase.EMPTY
var _semifinal_winners := NO_PAIR
var _champion := -1
var _last_ticket := 0
var _active_ticket := 0

func start(names: Array[String]) -> bool:
	if names.size() != 4:
		return false
	var clean: Array[String] = []
	for display_name in names:
		var trimmed := display_name.strip_edges()
		if trimmed.is_empty():
			return false
		clean.append(trimmed)
	reset()
	_names = clean
	_phase = Phase.SEMIFINAL_ONE
	return true

func reset() -> void:
	_names.clear()
	_phase = Phase.EMPTY
	_semifinal_winners = NO_PAIR
	_champion = -1
	# Keep the sequence increasing so an old scene cannot report into a new bracket.
	_active_ticket = 0

func restart() -> bool:
	return start(_names)

func phase() -> int:
	return _phase

func champion() -> int:
	return _champion

func player_name(id: int) -> String:
	return _names[id] if id >= 0 and id < _names.size() else ""

func current_pair() -> Vector2i:
	match _phase:
		Phase.SEMIFINAL_ONE:
			return Vector2i(0, 1)
		Phase.SEMIFINAL_TWO:
			return Vector2i(2, 3)
		Phase.FINAL:
			return _semifinal_winners
		_:
			return NO_PAIR

## A ticket identifies one actual match attempt. Zero means not started.
func begin_match() -> int:
	if _active_ticket != 0 or current_pair() == NO_PAIR:
		return 0
	_last_ticket += 1
	_active_ticket = _last_ticket
	return _active_ticket

## Leaving a match reopens the same pairing with no winner recorded.
func leave_match(ticket: int) -> bool:
	if ticket <= 0 or ticket != _active_ticket:
		return false
	_active_ticket = 0
	return true

## winner_side refers to the local combat result: -1 draw, 0 left, 1 right.
func report_result(ticket: int, winner_side: int) -> int:
	if winner_side < -1 or winner_side > 1 or not leave_match(ticket):
		return Result.REJECTED
	if winner_side == -1:
		return Result.REPLAY

	var pair := current_pair()
	var winner := pair[winner_side]
	match _phase:
		Phase.SEMIFINAL_ONE:
			_semifinal_winners.x = winner
			_phase = Phase.SEMIFINAL_TWO
		Phase.SEMIFINAL_TWO:
			_semifinal_winners.y = winner
			_phase = Phase.FINAL
		Phase.FINAL:
			_champion = winner
			_phase = Phase.COMPLETE
			return Result.CHAMPION
	return Result.ADVANCED
