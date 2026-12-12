extends RefCounted
## Ground-only, fully committed command attacks: same hit damage, different geometry.
const Geometry = preload("res://scripts/combat_geometry.gd")
const DAMAGE := 40.0
const FINISHER_HP := 60.0
const FINISHER_WINDUP := 0.56
const COOLDOWN := 8.0
const MOVES := {
	"ghum": {"name":"Closing Time","kind":"tail","windup":0.37,"active":0.1,"recovery":0.5,"reach":101.0,"tint":"ffae62","swing":"heavy_attack","tone":131.0},
	"benu": {"name":"Standing Ovation","kind":"encore","windup":0.29,"active":0.09,"recovery":0.43,"reach":101.0,"tint":"7272ff","swing":"light_attack","tone":698.0},
	"orrik": {"name":"Express Route","kind":"porter","windup":0.34,"active":0.1,"recovery":0.44,"reach":83.0,"tint":"ff6348","swing":"heavy_attack","tone":174.0},
	"nuri": {"name":"Night Shift","kind":"wingflash","windup":0.34,"active":0.09,"recovery":0.44,"reach":92.0,"tint":"ffe534","swing":"heavy_attack","tone":698.0},
	"kiln": {"name":"Maker’s Mark","kind":"kiln_seal","windup":0.39,"active":0.11,"recovery":0.43,"reach":80.0,"tint":"ff793b","swing":"heavy_attack","tone":330.0},
	"jori": {"name":"Loose Ends","kind":"bobbin","windup":0.37,"active":0.09,"recovery":0.41,"reach":164.0,"tint":"fc267e","swing":"heavy_attack","tone":488.0},
	"pivvi":  {"name":"Curtain Bounce","kind":"spring","windup":0.32,"active":0.14,"recovery":0.46,"reach":100.0,"tint":"ffde22","swing":"heavy_attack","tone":588.0},
	"kheya": {"name":"Last Crossing","kind":"lifeline","windup":0.34,"active":0.10,"recovery":0.43,"reach":106.0,"tint":"ff742f","swing":"heavy_attack","tone":349.0},
	"rivet":  {"name":"Overhaul","kind":"jack","windup":0.35,"active":0.10,"recovery":0.46,"reach":72.0,"tint":"16d9ce","swing":"heavy_attack","tone":294.0},
	"blaze":  {"name":"Cinder Brake","kind":"lunge","windup":0.30,"active":0.10,"recovery":0.40,"reach":105.0,"tint":"ff784c","swing":"heavy_attack","tone":184.0},
	"meilin": {"name":"Silk Turn","kind":"palm","windup":0.24,"active":0.08,"recovery":0.36,"reach":73.0,"tint":"59efd1","swing":"light_attack","tone":528.0},
	"aegis":  {"name":"Bell Gate","kind":"shield","windup":0.33,"active":0.10,"recovery":0.38,"reach":98.0,"tint":"ffe285","swing":"heavy_attack","tone":392.0},
	"dune":   {"name":"Dune Wake","kind":"sand","windup":0.38,"active":0.40,"recovery":0.43,"reach":260.0,"tint":"ffb964","swing":"heavy_attack","tone":146.0},
	"titan":  {"name":"Anchor Drop","kind":"ring","windup":0.39,"active":0.12,"recovery":0.44,"reach":124.0,"tint":"b7df69","swing":"heavy_attack","tone":98.0},
	"nyx":    {"name":"Cut Frame","kind":"slice","windup":0.28,"active":0.09,"recovery":0.43,"reach":95.0,"tint":"ed78ff","swing":"light_attack","tone":733.0},
	"volt":   {"name":"Circuit Rung","kind":"pillar","windup":0.32,"active":0.11,"recovery":0.44,"reach":108.0,"tint":"6cf4ff","swing":"heavy_attack","tone":784.0},
	"frost":  {"name":"Still Air","kind":"shard","windup":0.36,"active":0.46,"recovery":0.37,"reach":260.0,"tint":"aee7ff","swing":"heavy_attack","tone":659.0},
	"thorn":  {"name":"Briar Hinge","kind":"fan","windup":0.30,"active":0.10,"recovery":0.38,"reach":106.0,"tint":"9deb77","swing":"heavy_attack","tone":247.0},
	"shade":  {"name":"Lantern Snuff","kind":"feint","windup":0.42,"active":0.08,"recovery":0.43,"reach":88.0,"tint":"c291ff","swing":"heavy_attack","tone":131.0},
	"taal":   {"name":"Closing Beat","kind":"pulse","windup":0.34,"active":0.13,"recovery":0.41,"reach":95.0,"tint":"ffd584","swing":"heavy_attack","tone":220.0}
}

# Share each fighter's collision geometry, poses and traversal. The longer
# warning must not turn a short dash into an arena-wide rush.
static func finisher_for(id: String) -> Dictionary:
	var move: Dictionary = MOVES[id].duplicate()
	move["finisher"] = true
	move["base"] = MOVES[id]
	move["windup"] = FINISHER_WINDUP
	move["tint"] = "ffcc44"
	return move

static func total(move: Dictionary) -> float:
	return float(move.windup)+float(move.active)+float(move.recovery)

static func movement(move: Dictionary, elapsed: float) -> float:
	if move.get("finisher",false):
		var extra := FINISHER_WINDUP - float(move.base.windup)
		if elapsed < extra:
			return 0.0
		elapsed -= extra
		return movement(move["base"],elapsed)
	match move.kind:
		"lunge": return 195.0 if elapsed < move.windup+0.04 else 0.0
		"slice": return 355.0 if elapsed > 0.08 and elapsed < move.windup+0.03 else 0.0
		"feint": return -128.0 if elapsed < 0.18 else (148.0 if elapsed < move.windup else 0.0)
		_: return 0.0

static func lane_box(feet: Vector2, facing: int, a: float, b: float, yt: float, yb: float) -> Rect2:
	return Rect2(feet + Vector2(minf(a*facing,b*facing),yt), Vector2(b-a,yb-yt))

static func hit_box(move: Dictionary, feet: Vector2, facing: int, low: float, high: float, supported_reach: float) -> Rect2:
	var reach: float = move.reach
	match move.kind:
		"bobbin": return lane_box(feet,facing,78,reach,-81,-69)
		"kiln_seal": return lane_box(feet,facing,23,reach,-89,-36)
		"wingflash": return lane_box(feet,facing,-reach,reach,-116,-52)
		"porter": return lane_box(feet,facing,23,reach,-94,-48)
		"encore": return lane_box(feet,facing,23,reach,-115,-65)
		"tail": return lane_box(feet,facing,23,reach,-39,-9)
		"spring":
			# One out-and-up rebound, never a second damage event.
			if low<0.5:
				return lane_box(feet,facing,24,reach,-49,-22)
			return lane_box(feet,facing,23,reach*0.55,-102,-57)
		"jack": return lane_box(feet,facing,23,reach,-165,-59)
		"lifeline": return lane_box(feet,facing,24,reach,-90,-28)
		"lunge": return lane_box(feet,facing,7,reach,-48,-9)
		"palm": return lane_box(feet,facing,5,reach,-87,-45)
		"shield": return lane_box(feet,facing,10,reach,-99,-21)
		"sand","shard":
			var a := low*reach
			if a > supported_reach:
				return Rect2()
			var b := minf(high*reach,supported_reach)
			return lane_box(feet,facing,maxf(1,a-8),maxf(1,b+7),-28 if move.kind=="sand" else -77,-5 if move.kind=="sand" else -52)
		"ring": return lane_box(feet,facing,-reach,reach,-29,-6)
		"slice": return lane_box(feet,facing,12,reach,-99,-40)
		"pillar": return lane_box(feet,facing,reach-34,reach+27,-152,-2)
		"fan": return lane_box(feet,facing,17,reach,-153,-53)
		"feint": return lane_box(feet,facing,8,reach,-78,-32)
		"pulse": return lane_box(feet,facing,-reach,reach,-70,-24)
	return Rect2()

static func grounded_reach(feet: Vector2, facing: int, surfaces: Array) -> float:
	for level in surfaces:
		if absf(feet.y-level.z) < 4 and feet.x >= level.x-2 and feet.x <= level.y+2:
			return maxf(0.0,(level.y-feet.x) if facing > 0 else (feet.x-level.x))
	return 0.0
