extends SceneTree
const Rail = preload("res://scripts/storm_rail_platform.gd")
const Transport = preload("res://scripts/network/lan_transport.gd")
class Phone extends "res://scripts/standard_game.gd":
	func runtime_platform() -> String: return "Android"

var count := 0
var bad := 0
func _initialize() -> void: call_deferred("run")
func check(ok: bool, why: String) -> void:
	count += 1
	if not ok:
		bad += 1
		push_error(why)
func frames(n: int) -> void:
	for i in range(n): await physics_frame

func run() -> void:
	root.size = Vector2i(1216,548)
	var game := Phone.new()
	root.add_child(game)
	await process_frame
	var which := -1
	for i in range(game.arena_pool.size()):
		if game.arena_pool[i].id == "storm_observatory":
			which = i
	check(which >= 0,"Storm accessible through existing arena list")
	check(Transport.VERSION==12+(preload("res://scripts/roster_manifest.gd").COUNT-11),"Current release protects the moving Storm geometry")
	check(is_equal_approx(Rail.displacement(0),Rail.displacement(Rail.CYCLE_TICKS)),"Motion cycle wraps exactly")
	check(absf(Rail.displacement(Rail.CYCLE_TICKS/2)-Rail.TRAVEL)<0.01,"Motion reaches specified upper rail limit")
	if which < 0:
		quit(1)
		return
	var stage: Dictionary = game.arena_pool[which]
	game.selection=[0,0,1,which]
	game.start_match()
	await frames(4)
	check(is_instance_valid(game.storm_rail),"Storm has an actual moving one-way body")
	if not is_instance_valid(game.storm_rail):
		quit(1)
		return
	var rail = game.storm_rail
	var rider = game.fighters[0]
	game.fighters[1].set_physics_process(false)
	rider.position=Vector2(rail.position.x,rail.lip_y-18.0)
	rider.velocity=Vector2.ZERO
	await frames(22)
	check(rider.is_on_floor(),"Fighter lands on the moving rail")
	var rider_start: float = rider.position.x
	var rail_start: float = rail.position.x
	await frames(40)
	var moved: float = rail.position.x-rail_start
	check(moved>35,"Platform visibly travels across the arena")
	check(rider.is_on_floor() and absf(rider.position.x-rider_start-moved)<7.0,"Moving collider carries standing rider")
	check(absf(rider.position.y-rail.lip_y)<2.0,"Feet match moving lip")
	var projectile_line: Vector3 = game.projectile_platforms[1]
	check(absf((projectile_line.x+projectile_line.y)*0.5-rail.position.x)<4,"Projectile layer tracks actual moving collider")
	check(game.projectile_platforms[0]==stage.floor and game.projectile_platforms[2]==stage.ledges[1],"Other terrain unchanged")
	var tick := game.storm_visible_tick
	root.size=Vector2i(960,600)
	game.update_mobile_layout()
	check(tick==game.storm_visible_tick,"Window aspect does not change rail phase")
	Input.action_press("p1_jump")
	await frames(2)
	Input.action_release("p1_jump")
	await frames(8)
	check(not rider.is_on_floor() and rider.position.y<rail.lip_y-10,"Jump lifts off moving ledge normally")
	rider.position=Vector2(rail.position.x,rail.lip_y-18.0)
	rider.velocity=Vector2.ZERO
	await frames(22)
	check(rider.is_on_floor(),"Rider can re-land on moving ledge")
	Input.action_press("p1_down")
	Input.action_press("p1_jump")
	await frames(2)
	Input.action_release("p1_jump")
	Input.action_release("p1_down")
	await frames(12)
	check(not rider.is_on_floor() and rider.position.y>rail.lip_y+12,"Down plus Jump drops through the moving one-way ledge")
	await frames(30)
	check(rider.is_on_floor() and absf(rider.position.y-stage.floor.z)<2 and rider.health()==100.0,"Drop onto lower deck is free")
	game.show_menu()
	await process_frame
	check(not is_instance_valid(game.storm_rail),"Returning to menu removes moving collider")
	game.selection=[0,0,1,0]
	game.start_match()
	await frames(4)
	check(not is_instance_valid(game.storm_rail),"Other maps stay static")
	game.queue_free()
	await process_frame
	print("STORM_RAIL_RESULT checks=%d failures=%d" % [count,bad])
	quit(0 if bad==0 else 1)
