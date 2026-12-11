extends SceneTree
var game
var checks := 0
var failures := 0
var directory := ""

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("FAIL: "+message)

func frames(n: int) -> void:
	for i in range(n):
		await process_frame

func capture(name: String) -> void:
	await frames(2)
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	check(img!=null and not img.is_empty(),name+" rendered")
	if img!=null and not img.is_empty():
		# Detect uniform/black frame captures, not pixel-perfect visual correctness.
		var sample := img.get_pixel(0,0)
		var varied := false
		for y in range(0,img.get_height(),16):
			for x in range(0,img.get_width(),16):
				var pixel := img.get_pixel(x,y)
				if absf(pixel.r-sample.r)+absf(pixel.g-sample.g)+absf(pixel.b-sample.b)>0.08:
					varied = true
					break
			if varied:
				break
		check(varied,name+" contains non-uniform visible content")
	if img!=null and not img.is_empty() and not directory.is_empty():
		check(img.save_png(directory+"/"+name+".png")==OK,name+" saved")

func portrait_draws(portrait: TextureRect) -> bool:
	if portrait.texture != null:
		return true
	var idle := portrait.get_node_or_null("IdlePreview") as AnimatedSprite2D
	return idle != null and idle.visible and idle.sprite_frames != null and idle.sprite_frames.has_animation(idle.animation) and idle.sprite_frames.get_frame_count(idle.animation) > 0

func run() -> void:
	if DisplayServer.get_name()=="headless":
		quit(1)
		return
	root.size = Vector2i(1280,720)
	directory = OS.get_environment("UI_CAPTURE_DIR")
	if not directory.is_empty():
		DirAccess.make_dir_recursive_absolute(directory)
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await frames(15)
	check(game.catalog.problems.is_empty(),"catalog initialized")
	for i in range(10):
		game.pick1.select(i)
		game.pick2.select(9-i)
		game.refresh_previews(0)
		check(portrait_draws(game.portrait1) and portrait_draws(game.portrait2),"both static or animated portraits loaded")
		check(game.fighter_name1.text==str(game.catalog.roster[i]["name"]).to_upper(),"selection identity")
	for i in range(3):
		game.set_graphics_quality(i)
		check(game.quality_option.selected==i,"quality dropdown")
	game.pick1.select(0)
	game.pick2.select(1)
	game.refresh_previews(0)
	await capture("01-character-selection")
	game.show_loading()
	check(game.loading_portraits==10 and is_instance_valid(game.loading_screen),"original illustrated loading composition")
	await capture("00-loading-screen")
	game.start_match()
	await frames(30)
	check(game.loading_screen==null and game.running,"loading teardown")
	await capture("02-gameplay")
	game.toggle_pause()
	await capture("03-pause")
	game.toggle_pause()
	check(game.running and not game.paused,"resume")
	game.show_menu()
	await frames(4)
	game.start_selected()
	await frames(2)
	check(game.match_loading and is_instance_valid(game.loading_screen),"actual fight button begins loading")
	for i in range(90):
		await process_frame
		if game.running:
			break
	check(game.running and not game.match_loading and game.loading_screen==null,"actual match starts after loading")
	game.show_menu()
	await frames(3)
	check(is_instance_valid(game.menu) and not game.running and game.loading_screen==null,"clean return to menu")
	print("UI_RENDER_RESULT checks=%d failures=%d" % [checks,failures])
	game.queue_free()
	await frames(2)
	quit(0 if failures==0 else 1)
