extends RefCounted
## Visual settings only. Physics, input, hitboxes and attack clocks are independent.
const PERFORMANCE := 0
const BALANCED := 1
const HIGH := 2
const NAMES := ["Performance","Balanced","High"]
static var preset: int = BALANCED

static func set_preset(value: int) -> void:
	preset = clampi(value,PERFORMANCE,HIGH)

static func fx_interval() -> float:
	return 1.0/[15.0,30.0,60.0][preset]

static func detail_count(full: int) -> int:
	return maxi(1,ceili(full*[0.4,0.75,1.0][preset]))

static func antialias() -> bool:
	return preset==HIGH

static func optional_glow() -> bool:
	return preset!=PERFORMANCE
