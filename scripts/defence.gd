extends RefCounted
## One scale for human and CPU fighters. Neutral 100; each point above
## neutral takes 1% off regular incoming unguarded damage, not max HP.
const NEUTRAL := 100
const MIN_RATING := 97
const MAX_RATING := 103
const RATINGS := {
	"ghum": 100,
	"benu": 100,
	"orrik": 100,
	"nuri": 100,
	"kiln": 100,
	"jori": 100,
	"pivvi": 100,
	"kheya": 100,
	"rivet": 100,
	"aegis": 100,
	"blaze": 100,
	"dune": 100,
	"frost": 100,
	"meilin": 100,
	"nyx": 100,
	"shade": 100,
	"taal": 100,
	"thorn": 100,
	"titan": 100,
	"volt": 100,
}

static func normalize(value: float) -> int:
	return clampi(roundi(value),MIN_RATING,MAX_RATING) if is_finite(value) else NEUTRAL

static func rating(id: String) -> int:
	return normalize(float(RATINGS.get(id,NEUTRAL)))

static func multiplier(value: float) -> float:
	return float(2*NEUTRAL-normalize(value))/float(NEUTRAL)
