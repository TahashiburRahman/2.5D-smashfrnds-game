extends SceneTree
## Run with -- --smashfrnds-plain-sprites and a real display to exercise Android fallback.
const Motion = preload("res://scripts/fighter_motion.gd")
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func run() -> void:
	root.size = Vector2i(1280,720)
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	check(game.catalog.roster.size()==20,"complete roster")
	for i in range(game.catalog.roster.size()):
		var id: String = game.catalog.roster[i].id
		game.selection = [1,i,(i+1)%game.catalog.roster.size(),0]
		game.start_match()
		await physics_frame
		await process_frame
		var a: AnimatedSprite2D = game.fighters[0].art
		var settings: Dictionary = game.catalog.visual_settings(id)
		var fit: Vector3 = Motion.CELL_FIT.get(id,Vector3.ONE)
		check(a.material==null and a.is_visible_in_tree() and a.is_playing(),id+" plain atlas")
		check(a.offset==settings.offset,id+" foot anchor")
		paused = true
		for step in [[&"heavy_attack",0,fit.x],[&"heavy_attack",1,fit.y],[&"knockout",0,fit.z],[&"idle",0,1.0]]:
			a.animation = step[0]
			a.frame = step[1]
			check(a.scale.is_equal_approx(settings.scale*step[2]),id+" optical scale "+str(step))
		if DisplayServer.get_name()!="headless":
			await RenderingServer.frame_post_draw
			var visible := root.get_texture().get_image()
			var out := OS.get_environment("PLAIN_CAPTURE")
			if not out.is_empty():
				visible.save_png(out.path_join(id+".png"))
			a.hide()
			await RenderingServer.frame_post_draw
			var background := root.get_texture().get_image()
			var foot := Vector2i(a.get_global_transform_with_canvas().origin)
			var pixels := 0
			for y in range(maxi(0,foot.y-180),mini(visible.get_height(),foot.y)):
				for x in range(maxi(0,foot.x-85),mini(visible.get_width(),foot.x+85)):
					var c := visible.get_pixel(x,y)-background.get_pixel(x,y)
					if absf(c.r)+absf(c.g)+absf(c.b)>0.15:
						pixels += 1
			print(id," changed pixels ",pixels)
			check(pixels>1000,id+" visible body pixels")
			a.show()
		paused = false
	game.queue_free()
	await process_frame
	print("PLAIN_SPRITES checks=",checks," failures=",failures)
	quit(int(failures>0))
