extends SceneTree
const Manifest = preload("res://scripts/roster_manifest.gd")
const Motion = preload("res://scripts/fighter_motion.gd")
const Graphics = preload("res://scripts/graphics_quality.gd")
var failures := 0
var checks := 0
var out := OS.get_environment("ANIM_OUT")

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, why: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(why)

func ticks(count: int) -> void:
	for i in range(count):
		await physics_frame
		await process_frame

func capture(label: String) -> void:
	if not out.is_empty() and DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		check(root.get_texture().get_image().save_webp(out + "/" + label + ".webp",true,0.91)==OK,label)

func run() -> void:
	root.size = Vector2i(1280,720)
	var game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	await ticks(4)
	Graphics.set_preset(Graphics.HIGH)
	var styles := {}
	for i in range(game.catalog.roster.size()):
		var id: String = game.catalog.roster[i].id
		game.selection = [1,i,(i+1)%game.catalog.roster.size(),0]
		game.start_match()
		var f = game.fighters[0]
		var rival = game.fighters[1]
		f.position.x = 555.0
		rival.position.x = 675.0
		var motion = f.get_node("FighterMotion")
		check(Motion.STYLES.has(id) and not styles.has(motion.style),id+" distinct profile")
		styles[motion.style] = true
		check(f.art.material != rival.art.material,id+" independent uniforms")
		await ticks(10)
		var initial: Vector4 = motion.pose
		await ticks(9)
		check(motion.pose != initial and motion.pose.is_finite(),id+" idle cycle")
		check(f.art.offset == game.catalog.visual_settings(id).offset,id+" original foot anchor")
		if i == 0:
			await capture("duel")
		Input.action_press("p1_light")
		await ticks(2)
		Input.action_release("p1_light")
		await ticks(7)
		if i == 0:
			await capture("light")
		Graphics.set_preset(Graphics.PERFORMANCE)
		await ticks(2)
		check(motion.pose == Vector4.ZERO,id+" low preset")
		Graphics.set_preset(Graphics.HIGH)
	check(styles.size()==Manifest.COUNT,"full roster")
	game.queue_free()
	await process_frame
	print("MOTION_CHECKS=",checks," failures=",failures)
	quit(1 if failures else 0)
