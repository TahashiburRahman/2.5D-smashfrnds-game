extends SceneTree
## Real Main scene, timing/cancellation and optional capture from the game viewport.
const Graphics = preload("res://scripts/graphics_quality.gd")

class Phone extends "res://scripts/main.gd":
	func runtime_platform() -> String:
		return "Android"
	func mobile_safe_area(view_size: Vector2) -> Rect2:
		return Rect2(Vector2(48,14),view_size-Vector2(96,28))

var game
var checks := 0
var failures := 0
var capture_dir := ""
var pick_dune := false

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, msg: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(msg)

func frames(n: int) -> void:
	for i in range(n):
		await physics_frame
		await process_frame

func button(root_node: Node, caption: String) -> Button:
	if root_node is Button and root_node.text == caption:
		return root_node
	for child in root_node.get_children():
		var match_button := button(child,caption)
		if match_button:
			return match_button
	return null

func contains(root_node: Node, caption: String) -> bool:
	if root_node is Label and caption in root_node.text:
		return true
	for child in root_node.get_children():
		if contains(child,caption):
			return true
	return false

func shot(name: String) -> void:
	if capture_dir.is_empty():
		return
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	check(img != null and img.save_png(capture_dir.path_join(name+".png"))==OK,"render "+name)

func reset_round() -> void:
	game.show_menu()
	await frames(3)
	if pick_dune:
		for i in range(game.catalog.roster.size()):
			if game.catalog.roster[i].id == "dune":
				game.pick1.select(i)
	var fight := button(game.menu,"FIGHT")
	check(fight!=null,"actual FIGHT control exists")
	fight.pressed.emit()
	for i in range(110):
		await process_frame
		if game.running:
			break
	check(game.running,"actual FIGHT starts a round")
	game.fighters[1].cpu = false
	game.fighters[0].position.x = 413.0
	game.fighters[1].position.x = 865.0
	await frames(5)

func run() -> void:
	for value in OS.get_cmdline_user_args():
		if value.begins_with("--capture-dir="):
			capture_dir = value.trim_prefix("--capture-dir=")
	var phone := "--phone" in OS.get_cmdline_user_args()
	root.size = Vector2i(740,333) if phone else Vector2i(1280,720)
	game = Phone.new() if phone else load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	Graphics.set_preset(Graphics.BALANCED)
	pick_dune = true
	await reset_round()
	var defeated = game.fighters[1]
	var before_x: float = defeated.position.x
	defeated.damage = 97
	Input.action_press("p1_light")
	await frames(1)
	Input.action_release("p1_light")
	for i in range(100):
		if game.ended:
			break
		await frames(1)
	check(defeated.health()==0.0,"existing Dune projectile delivers the lethal hit")
	var banner: Label = game.finish_banner
	check(game.ended and banner!=null and banner.text=="K.O." and game.overlay==null,"KO precedes results when health reaches zero")
	check(defeated.visible and not defeated.active and not defeated.is_physics_processing(),"defeated pose is visible but never participates in gameplay")
	check(defeated.art.animation==&"hit","transition starts with the authored hit pose")
	game.finish_match()
	check(game.finish_banner==banner,"duplicate finish call does not duplicate cue or restart sequence")
	await frames(14)
	await shot("01-knockout")
	check(defeated.visible and defeated.art.animation==&"knockout" and absf(defeated.position.x-before_x)>1.0,"defeated fighter visibly enters knockout with small recoil")
	await frames(24)
	await shot("02-winner-pose")
	check(banner.text.ends_with(" WINS") and game.fighters[0].art.animation==&"idle" and game.overlay==null,"winner presentation is visible before buttons")
	await frames(23)
	await shot("03-rematch")
	check(game.finish_banner==null and is_instance_valid(game.overlay) and contains(game.overlay,game.fighters[0].fighter_name.to_upper()+" WINS"),"results agree with actual health winner")
	check(defeated.visible and defeated.art.animation==&"knockout","results keep defeated fighter on stage")
	if phone:
		var rematch := button(game.overlay,"REMATCH")
		var bounds: Rect2 = game.presentation_layer().get_final_transform() * rematch.get_global_rect()
		var safe: Rect2 = game.mobile_safe_rect
		check(safe.encloses(bounds),"actual touch Rematch button lies within fitted safe inset")
	button(game.overlay,"REMATCH").pressed.emit()
	for i in range(110):
		await process_frame
		if game.running:
			break
	check(game.running and not game.ended and game.finish_banner==null,"real Rematch restores gameplay and cleans UI")

	await reset_round()
	game.time_left = 0.0
	await frames(3)
	check(game.finish_banner!=null and game.finish_banner.text=="TIME UP","healthy timeout shows TIME UP, not K.O.")
	check(game.fighters.all(func(f): return f.art.animation==&"idle"),"timeout does not put fighters in KO pose")
	await shot("04-time-up")
	await frames(37)
	check(game.finish_banner!=null and game.finish_banner.text=="DRAW","draw reveal precedes results")
	await frames(22)
	check(game.overlay!=null and contains(game.overlay,"DRAW") and contains(game.overlay,"TIME UP"),"draw result explains timeout")

	await reset_round()
	Graphics.set_preset(Graphics.PERFORMANCE)
	game.fighters[0].damage = 100
	game.fighters[1].damage = 100
	await frames(2)
	check(game.finish_banner.text=="DOUBLE K.O.","simultaneous zero health reads DOUBLE K.O.")
	check(game.fighters.all(func(f): return f.visible and f.art.animation==&"knockout" and not f.art.is_playing()),"Performance mode uses static visible authored poses")
	game.show_menu()
	await frames(65)
	check(game.menu!=null and game.finish_banner==null and game.overlay==null,"old finish timers cannot show a stale overlay after leaving")
	game.queue_free()
	await process_frame
	print("FINISH_PRESENTATION_RESULT checks=%d failures=%d" % [checks,failures])
	quit(1 if failures else 0)
