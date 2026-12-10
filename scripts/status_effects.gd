extends RefCounted
## One timer per effect; capped control durations and shared hard-CC immunity.
var effects: Dictionary = {}
var control_lock := 0.0

func clear() -> void:
	effects.clear()
	control_lock = 0.0

func apply(kind: String, duration: float, dot: float = 0.0) -> bool:
	if not kind in ["burn","poison","slow","freeze","root","stun"] or duration <= 0.0:
		return false
	if kind in ["freeze","root","stun"]:
		if control_lock > 0.0:
			return false
		duration = minf(duration,0.85)
		control_lock = duration + 1.0
	var old: Dictionary = effects.get(kind,{})
	effects[kind] = {"left":maxf(float(old.get("left",0)),minf(duration,3.0)),"dot":maxf(float(old.get("dot",0)),clampf(dot,0,4))}
	return true

func tick(delta: float) -> float:
	control_lock = maxf(0,control_lock-delta)
	var extra := 0.0
	for key in effects.keys():
		var e: Dictionary = effects[key]
		var dt := minf(delta,float(e["left"]))
		extra += dt*float(e["dot"])
		e["left"] = maxf(0,float(e["left"])-delta)
		if e["left"] <= 0:
			effects.erase(key)
	return extra

func has(kind: String) -> bool:
	return effects.has(kind)

func locked() -> bool:
	return has("freeze") or has("stun")

func speed_factor() -> float:
	return 0.0 if has("root") else (0.58 if has("slow") else 1.0)

func label_text() -> String:
	var names: PackedStringArray = []
	for key in ["freeze","stun","root","slow","burn","poison"]:
		if has(key):
			names.append(key.to_upper())
	return " / ".join(names)
