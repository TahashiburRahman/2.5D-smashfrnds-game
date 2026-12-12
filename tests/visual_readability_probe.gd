extends SceneTree
class Phone extends "res://scripts/standard_game.gd":
	func runtime_platform() -> String: return "Android"
	func mobile_safe_area(size: Vector2) -> Rect2: return Rect2(53,6,size.x-63,size.y-16)

var checks := 0
var failures := 0
var out := ""
func _initialize() -> void: call_deferred("run")
func test(ok: bool,label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)
func tap(node: Control) -> void:
	assert(is_instance_valid(node) and node.is_visible_in_tree())
	var pointer := InputEventMouseButton.new()
	pointer.button_index=MOUSE_BUTTON_LEFT
	pointer.position=node.get_global_transform_with_canvas()*(node.size*0.5)
	pointer.pressed=true
	root.push_input(pointer,true)
	pointer.pressed=false
	root.push_input(pointer,true)
func wait_frames(n: int) -> void:
	for i in range(n): await process_frame
func capture(name: String) -> void:
	if out.is_empty() or DisplayServer.get_name()=="headless":
		return
	await wait_frames(2)
	await RenderingServer.frame_post_draw
	test(root.get_texture().get_image().save_png(out+"/"+name+".png")==OK,"Captured "+name)
func bounds(control: Control) -> Rect2:
	return control.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,control.size)
func run() -> void:
	out=OS.get_environment("READABILITY_CAPTURES")
	var phone := "--phone" in OS.get_cmdline_user_args()
	root.size=Vector2i(1216,548) if phone else Vector2i(1280,720)
	set_meta(&"smashfrnds_open_setup",true)
	var game = Phone.new() if phone else load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await wait_frames(3)
	tap(game.menu.find_child("SetupNextArena",true,false))
	tap(game.menu.find_child("SetupReady",true,false))
	await wait_frames(4)
	var rules := game.menu.find_child("HeroMatchRules",true,false) as Label
	test(rules!=null and rules.is_visible_in_tree() and rules.text.contains("Falls cost 25 HP"),"both layouts expose round and fall rules")
	if phone:
		var rule_bounds := bounds(rules)
		test(Rect2(Vector2.ZERO,root.get_visible_rect().size).encloses(rule_bounds),"the new rules fit the actual phone viewport")
	await capture("01-hero-select")
	tap(game.menu.find_child("FightAction",true,false))
	for i in range(150):
		if game.running: break
		await process_frame
	test(game.running and game.active_art_stage.id=="forest","public Setup/Ready/Start flow enters Forest")
	if not game.running:
		quit(1);return
	for i in range(2):
		var fighter = game.fighters[i]
		fighter.set_physics_process(false)
		# force the coordinates of standing on the upper deck so the HUD
		# case is repeatable even while the deck is swinging beneath.
		var seg: Vector3 = game.projectile_platforms[i+1]
		fighter.position = Vector2((seg.x+seg.y)*0.5,seg.z-7.0)
		fighter.status_label.text = "READY"
	game.avoid_fighter_tag_overlap()
	for fighter in game.fighters:
		for label: Label in [fighter.fighter_marker,fighter.status_label]:
			var hit := false
			for c: Control in game.fighter_hud_cards:
				hit = hit or bounds(c).intersects(bounds(label))
			test(not hit,"upper deck fighter badge remains outside the projected HUD")
	await capture("02-forest-hud")
	if phone:
		var controls = game.mobile_controls
		# Exercise both the active movement layout and its alternative without
		# saving preferences. Legacy arrows are not joystick touch targets.
		var original: bool = game.mobile_joystick
		for stick in [original,not original]:
			game.mobile_joystick = stick
			game.update_mobile_layout()
			var target: Dictionary = controls.JOYSTICK if stick else controls.BUTTONS[1]
			var action: String = target.action
			var center: Vector2 = controls.button_center(target)
			var radius: float = controls.button_radius(target)
			var transform: Transform2D = controls.get_global_transform_with_canvas()
			var fighter_transform: Transform2D = game.fighters[0].get_parent().get_global_transform_with_canvas().affine_inverse()
			var fighter = game.fighters[0]
			fighter.position = Vector2(640,fighter.stage_floor.z-1.0)
			for i in range(4):
				game.update_arena_control_visibility(0.08)
			test(float(controls.fighter_overlap.get(action,0.0))<0.1,"unobscured "+action+" starts clear")
			var previous: String = controls.action_at(center)
			fighter.position.x = (fighter_transform*(transform*center)).x
			for i in range(4):
				game.update_arena_control_visibility(0.08)
			test(float(controls.fighter_overlap.get(action,0.0))>0.9,action+" fades under a fighter")
			test(previous==action and controls.action_at(center)==action and controls.button_radius(target)==radius,"faded "+action+" retains the same tap bounds")
			await capture("03-visible-faded-stick" if stick else "03-visible-faded-arrow")
		game.mobile_joystick = original
		game.update_mobile_layout()
	else:
		test(game.desktop_shortcuts.is_visible_in_tree(),"desktop living match still shows keyboard guide hint")
	game.fighters[1].damage=100
	game.finish_match(0)
	for i in range(240):
		if is_instance_valid(game.overlay): break
		await process_frame
	test(is_instance_valid(game.overlay),"KO still reaches actual results")
	if not phone:
		test(not game.desktop_shortcuts.is_visible_in_tree(),"desktop shortcut backing and caption are both hidden under Results")
	for fighter in game.fighters:
		test(not fighter.fighter_marker.visible,"fight markers do not float above defeated or idle results poses")
	await capture("04-results")
	game.queue_free()
	await process_frame
	print("VISUAL_READABILITY_RESULT phone=%s checks=%d failures=%d" % [phone,checks,failures])
	quit(0 if failures==0 else 1)
