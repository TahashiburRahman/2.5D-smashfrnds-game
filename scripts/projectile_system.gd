extends RefCounted
## Resolve all shots from the same physics snapshot. Earlier contacts win;
## at the same time terrain precedes clashes, which precede fighter hits.
static func entry_time(x: float,dx: float,lo: float,hi: float) -> float:
	if x>=lo and x<=hi:
		return 0.0
	if absf(dx)<0.00001:
		return INF
	var a := (lo-x)/dx
	var b := (hi-x)/dx
	var first := minf(a,b)
	var last := maxf(a,b)
	if last<0.0 or first>1.0:
		return INF
	return maxf(0.0,first)

static func step(stage: Node2D,delta: float,platforms: Array,on_clash: Callable,on_reflect: Callable,on_defense: Callable) -> void:
	var shots: Array = []
	var travel: Array[float] = []
	for shot in stage.get_tree().get_nodes_in_group("match_projectile"):
		if shot.get_parent()!=stage:
			continue
		if not shot.valid_shot():
			shot.retire()
			continue
		shots.append(shot)
		travel.append(minf(float(shot.distance_left),float(shot.speed)*delta)*shot.direction)
	var events: Array[Dictionary] = []
	for i in range(shots.size()):
		var a = shots[i]
		# The actual stage rectangles, including one-way ledges, are solid for shots.
		for line in platforms:
			if a.position.y<line.z-a.radius or a.position.y>line.z+12+a.radius:
				continue
			var t := entry_time(a.position.x,travel[i],line.x-a.radius,line.y+a.radius)
			if t<=1.0:
				events.append({"t":t,"kind":0,"i":i,"j":-1})
		var center: Vector2 = a.target.position+Vector2(0,-46)
		if absf(center.y-a.position.y)<=52:
			var t := entry_time(a.position.x,travel[i],center.x-24,center.x+24)
			if t<=1.0:
				events.append({"t":t,"kind":2,"i":i,"j":-1})
		for j in range(i+1,shots.size()):
			var b = shots[j]
			if a.source==b.source or absf(a.position.y-b.position.y)>a.radius+b.radius:
				continue
			var radius: float = a.radius+b.radius
			var t := entry_time(a.position.x-b.position.x,travel[i]-travel[j],-radius,radius)
			if t<=1.0:
				events.append({"t":t,"kind":1,"i":i,"j":j})
	events.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
		if a["t"]==b["t"]:
			if a["kind"]==b["kind"]:
				if a["i"]==b["i"]:
					return a["j"]<b["j"]
				return a["i"]<b["i"]
			return a["kind"]<b["kind"]
		return a["t"]<b["t"])
	# A redirected shot gets a new sweep next tick, never stale contacts from this snapshot.
	var redirected: Dictionary = {}
	for event in events:
		var i: int = event["i"]
		var a = shots[i]
		if redirected.has(i) or not a.valid_shot():
			continue
		var point: Vector2 = a.position+Vector2(travel[i]*float(event["t"]),0)
		match int(event["kind"]):
			0:
				a.retire()
				on_clash.call(point,a.tint,false)
			1:
				var j: int = event["j"]
				var b = shots[j]
				if redirected.has(j) or not b.valid_shot():
					continue
				var other: Vector2 = b.position+Vector2(travel[j]*float(event["t"]),0)
				on_clash.call((point+other)*0.5,a.tint.lerp(b.tint,0.5),true)
				if a.strength==b.strength:
					a.retire()
					b.retire()
				elif a.strength>b.strength:
					b.retire()
					a.weaken()
				else:
					a.retire()
					b.weaken()
			2:
				if a.target.can_charge_through(a.direction):
					a.target.consume_charge()
					a.retire()
					on_defense.call(point,"SHATTER")
				elif not a.reflected and a.target.can_deflect(a.direction):
					a.target.consume_deflect()
					a.reflect_at(point,float(a.target.profile["deflect_damage"]))
					redirected[i] = true
					on_defense.call(point,"DEFLECT!")
				elif not a.reflected and a.target.can_reflect(a.direction):
					a.target.consume_reflect()
					a.reflect_at(point)
					redirected[i] = true
					on_reflect.call(point)
				else:
					a.retire()
					a.hit_callback.call(a.source,a.target,a.move,a.heavy,a.direction)
	for i in range(shots.size()):
		var shot = shots[i]
		if redirected.has(i):
			continue
		if shot.valid_shot():
			shot.advance(absf(travel[i]),delta)
		elif shot.live:
			shot.retire()
