extends RefCounted
## CPU decision cadence only. Never changes fighter health, moves, or stats.
enum Level { EASY, NORMAL, HARD }
const NAMES := ["Easy", "Normal", "Hard"]

static func think_interval(level: int, jitter: float) -> float:
	match level:
		Level.EASY:
			return 0.34 + jitter * 0.22
		Level.HARD:
			return 0.09 + jitter * 0.11
		_:
			# Preserve the original bot's cadence as Normal.
			return 0.18 + jitter * 0.18
