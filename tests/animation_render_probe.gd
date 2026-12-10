extends SceneTree
## Graphical rendering regression, not a GPU performance certification.
var game
var failures := 0
var checks := 0
var worst_ms := 0.0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("FAIL: "+description)
	else:
		print("PASS: "+description)

func ticks(count: int) -> void:
	for i in range(count):
		var start := Time.get_ticks_usec()
		await physics_frame
		await process_frame
		worst_ms = maxf(worst_ms,float(Time.get_ticks_usec()-start)/1000.0)

func run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("Render probe requires a real graphical display")
		quit(1)
		return
	root.size = Vector2i(1280,720)
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await ticks(12)
	if not game.catalog.problems.is_empty():
		push_error("Asset initialization failed")
		quit(1)
		return
	var index := -1
	var dune := -1
	for i in range(game.catalog.roster.size()):
		if game.catalog.roster[i]["id"]=="meilin":
			index = i
		if game.catalog.roster[i]["id"]=="dune":
			dune = i
	if index<0 or dune<0:
		quit(1)
		return
	for arena in range(3):
		# Exercise one quality preset per arena, preserving the prior attack checks.
		game.set_graphics_quality(arena)
		check(preload("res://scripts/graphics_quality.gd").preset==arena,"render quality preset selected")
		game.selection = [1,index,dune,arena]
		game.start_match()
		await ticks(25)
		var a = game.fighters[0]
		var b = game.fighters[1]
		b.set_physics_process(false)
		var floor_y: float = a.floor_y
		var releases: Array = []
		a.strike.connect(func(who,heavy: bool): releases.append([heavy,who.art.frame]))
		for n in range(6):
			var heavy := n%2==1
			a.position = Vector2(530 if n%4<2 else 750,floor_y)
			a.velocity = Vector2.ZERO
			a.facing = 1 if n%4<2 else -1
			b.position = a.position+Vector2(a.facing*(85 if heavy else 235),0)
			b.invuln = 0.0
			b.damage = 0.0
			var before: float = game.time_left
			var action := "p1_heavy" if heavy else "p1_light"
			Input.action_press(action)
			await ticks(2)
			Input.action_release(action)
			await ticks(18)
			await RenderingServer.frame_post_draw
			var image := root.get_texture().get_image()
			check(image!=null and not image.is_empty(),"rendered attack arena %d repetition %d" % [arena,n])
			await ticks(42)
			check(releases.size()==n+1 and a.attack_left<=0 and a.art.animation==&"idle" and a.art.is_playing(),"attack completed with idle recovery")
			check(game.time_left<before and not paused and not game.paused and b.damage>0.0,"timer advances, hit lands and match stays unpaused")
		game.show_menu()
		await ticks(3)
	print("ANIMATION_RENDER_RESULT checks=%d failures=%d worst_observed_interval_ms=%.2f" % [checks,failures,worst_ms])
	game.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
