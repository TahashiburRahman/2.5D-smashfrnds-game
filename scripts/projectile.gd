extends Node2D
## Visual projectile; all swept movement and collisions are resolved together by ProjectileSystem.
const Geometry = preload("res://scripts/combat_geometry.gd")
const Graphics = preload("res://scripts/graphics_quality.gd")
var source
var launched_by: int
var ring_seat := 0
var ring_ink: ShaderMaterial
var target
var source_epoch := 0
var target_epoch := 0
var direction := 1
var heavy := false
var move: Dictionary = {}
var tint := Color.WHITE
var distance_left := 0.0
var speed := 0.0
var hit_callback: Callable
var age := 0.0
var live := true
var reflected := false
# Ignore the remainder of an overlap if it began during invulnerability.
var bypassing_target := false
var strength := 1
var radius := 9.0
var wind_visual := false
var wind_curve := PackedVector2Array()
var redraw_elapsed := 0.0

func setup(attacker, victim, data: Dictionary, is_heavy: bool, callback: Callable) -> void:
	source = attacker
	launched_by = attacker.get_instance_id()
	target = victim
	_snapshot_respawn_epochs()
	direction = attacker.facing
	heavy = is_heavy
	strength = 2 if heavy else 1
	radius = Geometry.shot_radius(heavy)
	move = data.duplicate()
	if move.get("shape","")=="lifeline":
		ring_seat = attacker.player
		ring_ink = attacker.art.material as ShaderMaterial
		if ring_ink:
			ring_ink.set_shader_parameter("buoy_away",true)
			tree_exiting.connect(_stow_buoy)
	wind_visual = str(move.get("shape","orb"))=="wind"
	if wind_visual:
		build_wind_curve()
	tint = Color(str(attacker.profile["tint"]))
	speed = float(data["speed"])
	distance_left = float(data["reach"])
	position = Geometry.muzzle(attacker.position,direction,move)
	# Overlapping hurtboxes do not turn a forward shot into a rear hit.
	bypassing_target = (victim.position.x-attacker.position.x)*direction<0 and Geometry.contains_contact(Geometry.projectile_box(victim.position,radius),position)
	z_index = 18
	hit_callback = callback
	add_to_group("match_projectile")

# A fall starts a new fighter lifetime for this shot; taking a hit does not.
func _snapshot_respawn_epochs() -> void:
	source_epoch = source.respawn_epoch
	target_epoch = target.respawn_epoch

func valid_shot() -> bool:
	if not live or is_queued_for_deletion():
		return false
	if not is_instance_valid(source) or not is_instance_valid(target):
		return false
	return (
		source.active and target.active
		and source.health() > 0.0 and target.health() > 0.0
		and source.respawn_epoch == source_epoch
		and target.respawn_epoch == target_epoch
	)

func _stow_buoy() -> void:
	if ring_ink:
		ring_ink.set_shader_parameter("buoy_away",false)
		ring_ink = null

func retire() -> void:
	_stow_buoy()
	live = false
	hide()
	queue_free()

# A parry redirects ownership as well as velocity. One reflection per shot.
func reflect_at(point: Vector2,damage_factor: float = -1.0) -> void:
	var reflector = target
	target = source
	source = reflector
	_snapshot_respawn_epochs()
	direction = -direction
	if wind_visual:
		build_wind_curve()
	reflected = true
	bypassing_target = false
	var factor := float(source.profile.get("reflect_damage",0.8)) if damage_factor<0 else damage_factor
	move["damage"] = float(move["damage"])*factor
	if damage_factor>=0:
		move["knockback"] = float(move.get("knockback",1.0))*0.8
	distance_left = float(move["reach"])
	position = point+Vector2(direction*2,0)
	tint = tint.lerp(Color("d6eeff"),0.4)
	queue_redraw()

func weaken() -> void:
	strength = 1
	move["damage"] = float(move["damage"])*0.75
	move["knockback"] = float(move.get("knockback",1.0))*0.85

func advance(step: float,delta: float) -> void:
	position.x += direction*step
	distance_left = maxf(0,distance_left-step)
	age += delta
	# Wind is a retained canvas item: moving it does not require rebuilding its geometry.
	if not wind_visual:
		redraw_elapsed += delta
		if redraw_elapsed>=Graphics.fx_interval()-0.000001:
			redraw_elapsed = 0.0
			queue_redraw()
	if distance_left<=0.0 or position.x < -150 or position.x > 1430:
		retire()

func build_wind_curve() -> void:
	wind_curve.clear()
	var s := 1.35 if heavy else 1.0
	for i in range(13):
		var angle := -1.22+float(i)*2.44/12.0
		wind_curve.append(Vector2(float(direction)*(cos(angle)*24-10),sin(angle)*25)*s)

func _draw() -> void:
	var shape := str(move.get("shape","orb"))
	var d := float(direction)
	var s := 1.35 if heavy else 1.0
	if shape=="lifeline":
		preload("res://scripts/rescue_ring.gd").flight(self,Vector2.ZERO,reflected,direction)
		return
	var glow := Color(tint.r,tint.g,tint.b,0.25)
	var outer := Color(tint.r,tint.g,tint.b,0.09)
	if Graphics.optional_glow():
		draw_circle(Vector2.ZERO,22*s,outer)
	for i in range(Graphics.detail_count(4)):
		var fade := fmod((0.0 if wind_visual else age)*5.0+float(i)*0.24,1.0)
		var spark := Vector2(-d*(12+42*fade)*s,sin((0.0 if wind_visual else age)*16.0+i*2.4)*8*s)
		draw_circle(spark,maxf(1.0,3.0*(1-fade))*s,Color(tint.r,tint.g,tint.b,(1-fade)*0.8))
	var tail := Vector2(-d*43*s,0)
	if Graphics.optional_glow():
		draw_line(tail,Vector2.ZERO,glow,13*s,Graphics.antialias())
	match shape:
		"wind":
			draw_polyline(wind_curve,glow,17*s,false)
			draw_polyline(wind_curve,tint,7*s,false)
			draw_polyline(wind_curve,Color.WHITE,2*s,false)
		"arrow":
			draw_line(tail,Vector2(d*14*s,0),tint,3*s,Graphics.antialias())
			draw_colored_polygon(PackedVector2Array([Vector2(d*17*s,0),Vector2(d*4*s,-6*s),Vector2(d*4*s,6*s)]),Color.WHITE)
		"shard":
			draw_colored_polygon(PackedVector2Array([Vector2(d*15*s,0),Vector2(-d*5*s,-10*s),Vector2(-d*16*s,0),Vector2(-d*5*s,10*s)]),tint)
			draw_line(Vector2(-d*9*s,0),Vector2(d*12*s,0),Color.WHITE,2,Graphics.antialias())
		"bolt":
			var points := PackedVector2Array([Vector2(-d*32*s,0),Vector2(-d*16*s,-7*s),Vector2(-d*8*s,7*s),Vector2(d*5*s,-5*s),Vector2(d*16*s,0)])
			draw_polyline(points,tint,7*s,Graphics.antialias())
			draw_polyline(points,Color.WHITE,2*s,Graphics.antialias())
		_:
			draw_circle(Vector2.ZERO,16*s,glow)
			draw_circle(Vector2.ZERO,10*s,tint)
			draw_circle(Vector2(d*2,-2),5*s,Color.WHITE)
