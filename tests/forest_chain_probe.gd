extends SceneTree
const Chain = preload("res://scripts/forest_chain_platform.gd")
const Transport = preload("res://scripts/network/lan_transport.gd")
const Span = preload("res://scripts/forest_chain_span.gd")
class Phone extends "res://scripts/standard_game.gd":
	func runtime_platform() -> String: return "Android"
var checks := 0
var fails := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, why: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error(why)
func frames(n: int) -> void:
	for i in range(n): await physics_frame
func run() -> void:
	check(Transport.VERSION==12+(preload("res://scripts/roster_manifest.gd").COUNT-11),"Both Forest ledges require the current terrain protocol")
	var extreme := Chain.displacement(Chain.CYCLE_TICKS/4)
	check(extreme.x>67 and extreme.x<72 and extreme.y>-7,"Wide lateral swing without an unreachable height")
	check(Chain.displacement(0).is_equal_approx(Chain.displacement(Chain.CYCLE_TICKS)),"Integer phase wraps deterministically")
	check(absf(Chain.displacement(Chain.CYCLE_TICKS*3/4).x+extreme.x)<0.01,"Opposite swing has the same amplitude")
	var mirrored := Chain.displacement(Chain.CYCLE_TICKS/4,true)
	check(absf(mirrored.x+extreme.x)<0.01 and absf(mirrored.y-extreme.y)<0.01,"Both decks use fair mirrored displacement")
	root.size = Vector2i(1216,548)
	var game := Phone.new()
	root.add_child(game)
	await process_frame
	var stage_id := -1
	var taal := -1
	for i in range(game.arena_pool.size()):
		if game.arena_pool[i].id=="forest": stage_id=i
	for i in range(game.catalog.roster.size()):
		if game.catalog.roster[i].id=="taal": taal=i
	assert(stage_id>=0 and taal>=0)
	game.selection=[1,taal,taal,stage_id]
	game.start_match()
	await frames(4)
	check(is_instance_valid(game.forest_chain) and is_instance_valid(game.forest_chain_right) and not is_instance_valid(game.storm_rail),"Forest has both moving decks")
	if not is_instance_valid(game.forest_chain) or not is_instance_valid(game.forest_chain_right):
		quit(1)
		return
	var deck = game.forest_chain
	var rider = game.fighters[0]
	var right_deck = game.forest_chain_right
	var right_rider = game.fighters[1]
	var link := game.stage_root.get_node("ForestCenterLink") as Span
	check(is_instance_valid(link) and link.get_child_count()==0,"Visual chain adds no collision node")
	var stage: Dictionary = game.arena_pool[stage_id]
	var left: Vector3 = stage.ledges[0]
	check(right_deck.home_x-deck.home_x-deck.platform_width-2.0*extreme.x>250.0,"Physical decks never overlap")
	# Land and ride through ascent, apex and descent, which must preserve floor support.
	rider.position=Vector2(deck.position.x,deck.position.y-22.0)
	rider.velocity=Vector2.ZERO
	right_rider.position=Vector2(right_deck.position.x,right_deck.position.y-22.0)
	right_rider.velocity=Vector2.ZERO
	await frames(20)
	check(rider.is_on_floor() and right_rider.is_on_floor(),"Both fighters settle on moving stone decks")
	var r0: Vector2 = rider.position
	var d0: Vector2 = deck.position
	var r1: Vector2 = right_rider.position
	var d1: Vector2 = right_deck.position
	var before := link.endpoints()
	check(absf(before[0].y-deck.position.y-12.0)<0.01 and absf(before[1].y-right_deck.position.y-12.0)<0.01,"Center links attach to both visible stone eyes")
	await frames(75)
	var shift: Vector2 = deck.position-d0
	check(shift.x>40 and shift.y<-4.0,"Motion traverses both axes visibly")
	check(rider.is_on_floor() and (rider.position-r0-shift).length()<7.0,"West carries Taal horizontally and vertically")
	var right_shift: Vector2 = right_deck.position-d1
	check(right_shift.x < -40 and right_shift.y < -4 and right_rider.is_on_floor()
		and (right_rider.position-r1-right_shift).length()<7.0,"East carries Taal horizontally and vertically")
	var inward := link.endpoints()
	check(inward[0].x>before[0].x and inward[1].x<before[1].x
		and Span.chain_sag(inward[0].distance_to(inward[1]))>Span.chain_sag(before[0].distance_to(before[1])),
		"Attached center chain slack increases as both decks move inwards")
	await frames(65)
	check(rider.is_on_floor() and absf(rider.position.y-deck.position.y+Chain.HALF_DEPTH)<2.5,"Taal remains supported through descending arc")
	var edge: Vector3 = game.projectile_platforms[1]
	check(absf((edge.x+edge.y)*0.5-deck.position.x)<3 and absf(edge.z-deck.position.y+Chain.HALF_DEPTH)<1,"Projectile collision is registered to moving deck")
	var right_edge: Vector3 = game.projectile_platforms[2]
	check(game.projectile_platforms[0]==stage.floor and absf((right_edge.x+right_edge.y)*0.5-right_deck.position.x)<3
		and absf(right_edge.z-right_deck.position.y+Chain.HALF_DEPTH)<1,"Main floor stays fixed, right projectile collision moves")
	for aspect in [Vector2i(960,600),Vector2i(1280,720),Vector2i(1216,548)]:
		var tick := game.forest_visible_tick
		root.size=aspect
		game.update_mobile_layout()
		check(game.forest_visible_tick==tick,"Viewport changes leave authoritative phase untouched")
	Input.action_press("p1_jump")
	await frames(2)
	Input.action_release("p1_jump")
	await frames(8)
	check(rider.position.y<deck.position.y-23 and not rider.is_on_floor(),"Jump lifts off moving stone")
	# Worst-case crest jump: Taal jumps from the main floor towards the higher deck.
	game.storm_local_tick = Chain.CYCLE_TICKS/4-30
	game.apply_dynamic_platform_tick(game.storm_local_tick)
	rider.position=Vector2(deck.home_x+extreme.x,stage.floor.z-6)
	rider.velocity=Vector2.ZERO
	await frames(10)
	Input.action_press("p1_jump")
	await frames(2)
	Input.action_release("p1_jump")
	await frames(65)
	check(rider.is_on_floor() and absf(rider.position.y-deck.position.y+Chain.HALF_DEPTH)<2.5,"Weakest jumper reaches the highest point of the west ledge")
	right_rider.position=Vector2(right_deck.position.x,right_deck.position.y-20.0)
	right_rider.velocity=Vector2.ZERO
	await frames(18)
	check(right_rider.is_on_floor(),"East rider is still supported before input")
	var hp: float = rider.health()
	Input.action_press("p2_down")
	Input.action_press("p2_jump")
	Input.action_press("p1_down")
	Input.action_press("p1_jump")
	await frames(2)
	Input.action_release("p1_jump")
	Input.action_release("p1_down")
	Input.action_release("p2_jump")
	Input.action_release("p2_down")
	await frames(47)
	check(rider.is_on_floor() and absf(rider.position.y-stage.floor.z)<2.5 and rider.health()==hp,"Down+Jump drop to the floor does not penalize HP")
	check(right_rider.is_on_floor() and absf(right_rider.position.y-stage.floor.z)<2.5 and right_rider.health()==100.0,"East one-way drop costs no HP")
	# Pass straight through the low point of the decorative link.
	var end := link.endpoints()
	right_rider.position=(end[0]+end[1])*0.5+Vector2(0,24)
	right_rider.velocity=Vector2.ZERO
	await frames(35)
	check(right_rider.is_on_floor() and absf(right_rider.position.y-stage.floor.z)<2.5,"Center chain does not catch a falling fighter")
	rider.position=Vector2(stage.fall_x.y+15,stage.floor.z)
	await frames(4)
	check(rider.health()==hp-25.0 and rider.position.x<640.0,"True outer fall alone costs 25 HP and respawns opposite")
	game.show_menu()
	await process_frame
	check(not is_instance_valid(game.forest_chain) and not is_instance_valid(game.forest_chain_right),"Releasing the match clears both decks")
	game.queue_free()
	await process_frame
	print("FOREST_CHAIN_RESULT checks=%d failures=%d"%[checks,fails])
	quit(0 if fails==0 else 1)
