extends RefCounted
## Logical stage coordinates; do not scale the CharacterBody2D transform itself.
const FIGHTER_SCALE := 1.25
const BODY_SIZE := Vector2(36,92)*FIGHTER_SCALE
const BODY_CENTER := Vector2(0,-BODY_SIZE.y*0.5)
const MUZZLE := Vector2(20,-48)*FIGHTER_SCALE
const MELEE_REACH_SCALE := 1.15
const REAR_TOLERANCE := 12.0

static func hurtbox(feet: Vector2) -> Rect2:
	return Rect2(feet+BODY_CENTER-BODY_SIZE*0.5,BODY_SIZE)

static func melee_box(feet: Vector2,facing: int,move: Dictionary) -> Rect2:
	# Reach values are center-to-center design distances. Subtract half the
	# target width so its hurtbox overlap preserves that distance contract.
	var reach := float(move["reach"])*MELEE_REACH_SCALE-BODY_SIZE.x*0.5
	# Lift Jack sweeps up to the glove, not an equally long distance below.
	if move.has("rise_px"):
		var rise := float(move.rise_px)
		return Rect2(feet+Vector2(0 if facing>0 else -reach,-rise),Vector2(reach,rise-70.0))
	if move.get("floor_sweep",false):
		return Rect2(feet+Vector2(0 if facing>0 else -reach,-49),Vector2(reach,27))
	if move.has("silk_tip"):
		# Only the gold selvage bites. Inside the bright band the thread is slack.
		var start := float(move.silk_tip)
		return Rect2(feet+Vector2(start if facing>0 else -reach,-81),Vector2(reach-start,12))
	var half_height := maxf(1.0,float(move["vertical"])*FIGHTER_SCALE-BODY_SIZE.y*0.5)
	var center := feet+BODY_CENTER
	var x := center.x-REAR_TOLERANCE if facing>0 else center.x-reach
	return Rect2(Vector2(x,center.y-half_height),Vector2(reach+REAR_TOLERANCE,half_height*2.0))

static func melee_hits(feet: Vector2,facing: int,target_feet: Vector2,move: Dictionary) -> bool:
	if (target_feet.x-feet.x)*facing < (0.0 if move.has("rise_px") or move.get("floor_sweep",false) else -REAR_TOLERANCE):
		return false
	return melee_box(feet,facing,move).intersects(hurtbox(target_feet),true)

static func projectile_box(feet: Vector2,radius: float) -> Rect2:
	return hurtbox(feet).grow(radius)

# Use inclusive bounds consistently for swept contact and protected overlap.
static func contains_contact(rect: Rect2,point: Vector2) -> bool:
	return point.x>=rect.position.x and point.x<=rect.end.x and point.y>=rect.position.y and point.y<=rect.end.y

static func shot_radius(heavy: bool) -> float:
	return 12.0 if heavy else 9.0

static func muzzle(feet: Vector2,facing: int,move: Dictionary = {}) -> Vector2:
	if move.has("muzzle_px"):
		return feet+Vector2(facing*float(move.muzzle_px[0]),float(move.muzzle_px[1]))
	return feet+Vector2(facing*MUZZLE.x,MUZZLE.y)
