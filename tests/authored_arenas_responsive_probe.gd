extends SceneTree
const Arena = preload("res://scripts/responsive_arena.gd")
const Catalog = preload("res://scripts/catalog.gd")
const Transport = preload("res://scripts/network/lan_transport.gd")
class Phone extends "res://scripts/standard_game.gd":
	var notch_left := true
	func runtime_platform() -> String: return "Android"
	func mobile_safe_area(size: Vector2) -> Rect2:
		var offset := 61.0 if notch_left else 8.0
		return Rect2(offset,9.0,size.x-69.0,size.y-21.0)
var checks := 0
var failures := 0
func _initialize():
	call_deferred("run")
func check(ok: bool, message: String):
	checks += 1
	if not ok:
		failures += 1
		push_error(message)
func steps(n: int):
	for i in range(n): await physics_frame
func check_arena(game: Phone, stage: Dictionary, index: int) -> void:
	var frame: Rect2 = stage.world_frame
	var play: Rect2 = stage.play_frame
	var image: Rect2 = stage.image_rect
	for size in [Vector2(1280,960),Vector2(1280,800),Vector2(1280,720),Vector2(1600,720),Vector2(1760,720)]:
		var camera: Transform2D = Arena.camera(size,frame,play,image)
		var visible := Rect2(Vector2.ZERO,size)
		var p := Rect2(camera*play.position,camera*play.end-camera*play.position)
		var painted := Rect2(camera*image.position,camera*image.end-camera*image.position)
		check(visible.grow(.01).encloses(p),"Full gameplay visible: %s" % size)
		if size != Vector2(1280,960):
			check(painted.grow(.01).encloses(visible),"Original illustration fills phone aspects: %s %s" % [stage.id,size])
		check(is_equal_approx(camera.get_scale().x,camera.get_scale().y),"Uniform scale: %s" % size)
		check(absf((camera*frame.get_center()).x-size.x/2.0)<0.01,"World center remains screen-centered horizontally: %s" % size)
		if size != Vector2(1280,960):
			check((camera*frame.get_center()).is_equal_approx(size*0.5),"Authored composition stays centered: %s %s" % [stage.id,size])
	game.selection=[0,0,1,index]
	game.start_match()
	await process_frame
	var art := game.stage_root.get_child(0) as Sprite2D
	check(art.texture.get_size()==Vector2(1536,1024),"One complete original 1536×1024 asset")
	check(not game.arena_wings.visible and not game.mobile_backdrop.visible,"No artificial margin layers")
	check(art.position.is_equal_approx(image.position) and (art.texture.get_size()*art.scale).is_equal_approx(image.size),
		"Native single-texture art position is registered")
	var floor: Vector3 = stage.floor
	var left: Vector3 = stage.ledges[0]
	for aspect in [Vector2i(960,600),Vector2i(1280,720),Vector2i(1216,548)]:
		root.size = aspect
		await process_frame
		var effective: Vector3 = game.projectile_platforms[1]
		var moving: bool = is_instance_valid(game.storm_rail) or is_instance_valid(game.forest_chain)
		var left_ok: bool = effective==left if not moving else (
			absf(effective.z-left.z)<7.0 and is_equal_approx(effective.y-effective.x,left.y-left.x))
		var right: Vector3 = game.projectile_platforms[2]
		var right_home: Vector3 = stage.ledges[1]
		var right_ok: bool = right==right_home if not is_instance_valid(game.forest_chain_right) else (
			absf(right.z-right_home.z)<7.0 and is_equal_approx(right.y-right.x,right_home.y-right_home.x))
		check(game.projectile_platforms[0]==floor and right_ok and left_ok,"Same collider and projectile extents despite resize")
		var before := root.canvas_transform
		var before_ui := game.mobile_ui.offset
		game.notch_left = not game.notch_left
		game.update_mobile_layout()
		check(root.canvas_transform.is_equal_approx(before)
			and not game.mobile_ui.offset.is_equal_approx(before_ui),
			"Notch reversal moves HUD but never the stage: %s" % aspect)
	var p1 = game.fighters[0]
	game.fighters[1].set_physics_process(false)
	for px in [floor.x+48,floor.y-48]:
		p1.position=Vector2(px,floor.z-5)
		p1.velocity=Vector2.ZERO
		await steps(20)
		check(p1.is_on_floor() and absf(p1.position.y-floor.z)<2,"Extended side deck supports a real fighter")
	var hp: float = p1.health()
	var platform_x := (left.x+left.y)*0.5
	if is_instance_valid(game.storm_rail) or is_instance_valid(game.forest_chain):
		game.storm_local_tick = 0
		game.apply_dynamic_platform_tick(0)
	p1.position=Vector2(platform_x,floor.z-2)
	p1.velocity=Vector2.ZERO
	await steps(6)
	Input.action_press("p1_jump")
	await steps(3)
	Input.action_release("p1_jump")
	await steps(120)
	var actual_deck: Vector3 = game.projectile_platforms[1]
	check(p1.is_on_floor() and absf(p1.position.y-actual_deck.z)<2,"Input-driven jump lands on the painted upper platform")
	p1.position=Vector2(stage.fall_x.y+5,floor.z)
	await steps(3)
	check(is_equal_approx(p1.health(),hp-25.0) and p1.position.x<640.0,"True edge exit costs 25 HP and spawns opposite")
	game.show_menu()
	await process_frame
	check(game.active_art_stage.is_empty(),"Normal camera restored on return to picker")
func run() -> void:
	root.size = Vector2i(1216,548)
	var game := Phone.new()
	root.add_child(game)
	await process_frame
	check(game.arena_pool.size()==5 and game.arena_pool[0].id=="neon","Keep all five IDs in order")
	check(Transport.VERSION==12+(preload("res://scripts/roster_manifest.gd").COUNT-11),"New geometry is protected by the mixed-version guard")
	var count := 0
	for i in range(game.arena_pool.size()):
		var stage: Dictionary = game.arena_pool[i]
		if stage.has("world_frame"):
			await check_arena(game,stage,i)
			count += 1
	check(count == 5,"Preview exercises all five authored panoramic stages")
	game.queue_free()
	await process_frame
	print("AUTHORED_ARENAS_RESULT checks=%d failures=%d" % [checks,failures])
	quit(0 if failures==0 else 1)
