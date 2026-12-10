extends SceneTree
## 45 distinct cross-matchups, one per pairing, sharded across three arenas.
## Actual input for both fighters, damage/effect checks, F3 and rendered pixels.
const Geometry = preload("res://scripts/combat_geometry.gd")
const Quality = preload("res://scripts/graphics_quality.gd")
var game
var failures := 0
var checks := 0
var matches := 0
var rendered := 0
var out_dir := ""
var worst_ms := 0.0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("FAIL: "+description)

func ticks(count: int) -> void:
	for i in range(count):
		var start := Time.get_ticks_usec()
		await physics_frame
		await process_frame
		worst_ms = maxf(worst_ms,float(Time.get_ticks_usec()-start)/1000.0)

func capture(name: String) -> void:
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image==null or image.is_empty():
		check(false,name+" rendered viewport")
		return
	var colors := {}
	for y in range(0,image.get_height(),32):
		for x in range(0,image.get_width(),32):
			colors[image.get_pixel(x,y).to_html(false)] = true
	check(colors.size()>40,name+" nonblank rendered viewport")
	if colors.size()>40:
		rendered += 1
		if not out_dir.is_empty():
			check(image.save_png(out_dir+"/"+name+".png")==OK,name+" capture saved")

func reset_for_attack(a,b) -> void:
	a.set_physics_process(true)
	b.set_physics_process(false)
	var floor_y: float = a.floor_y
	a.facing = 1 if a.player==1 else -1
	a.position = Vector2(605 if a.player==1 else 675,floor_y)
	b.position = a.position+Vector2(a.facing*70,0)
	b.facing = -a.facing
	for f in [a,b]:
		f.velocity = Vector2.ZERO
		f.damage = 0.0
		f.invuln = 0.0
		f.stun = 0.0
		f.guard = false
		f.reflect_left = 0.0
		f.statuses.clear()
		f.attack_left = 0.0
		f.attack_cd = 0.0
		f.dodge_left = 0.0
		f.dodge_cd = 0.0
		f.charge_ready = false
		f.rush_ready = false
		f.clip(&"idle")
		f.shield.hide()
	for shot in get_nodes_in_group("match_projectile"):
		shot.retire()

func exercise(a,b,tag: String,save_capture: bool) -> void:
	var releases: Array = []
	var record := func(who,heavy: bool): releases.append([heavy,who.art.frame,who.strike_active_tick])
	a.strike.connect(record)
	for heavy in [false,true]:
		reset_for_attack(a,b)
		await ticks(3)
		var move: Dictionary = a.profile["heavy" if heavy else "light"]
		var action := "p%d_%s" % [a.player,"heavy" if heavy else "light"]
		var before: float = game.time_left
		Input.action_press(action)
		await ticks(2)
		Input.action_release(action)
		await ticks(10 if not heavy else 12)
		if save_capture and heavy:
			await capture(tag)
		await ticks(44)
		var n := 2 if heavy else 1
		check(releases.size()==n,tag+" one release per input")
		if releases.size()==n:
			check(releases.back()[0]==heavy and releases.back()[1]==a.attack_strike_frame(heavy) and releases.back()[2],tag+" release synchronized")
		check(b.damage>0.0 and is_finite(float(b.damage)),tag+" frontal hit lands")
		var effect := str(move.get("effect",""))
		# Target physics is disabled to hold geometry stable; status clocks are not advanced.
		if not effect.is_empty():
			check(b.statuses.has(effect),tag+" signature status "+effect)
		check(a.attack_left<=0 and a.art.animation==&"idle" and a.art.is_playing(),tag+" attack recovery")
		check(game.running and not game.paused and not paused and game.time_left<before,tag+" match continues")
	a.strike.disconnect(record)
	reset_for_attack(a,b)
	await ticks(3)
	var dodge_action := "p%d_dodge" % a.player
	Input.action_press(dodge_action)
	await ticks(2)
	Input.action_release(dodge_action)
	check(a.dodge_left>0 and a.dodge_cd>0,tag+" dodge activated")
	await ticks(28)
	check(a.dodge_left<=0 and a.position.is_finite() and a.art.animation!=&"dodge",tag+" dodge recovery")
	check(a.get_child(0).shape.size==Geometry.BODY_SIZE,tag+" collision body size")
	b.set_physics_process(true)

func run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("Graphical display required")
		quit(1)
		return
	var arena := int(OS.get_environment("FINAL_ARENA"))
	if arena<0 or arena>2:
		quit(1)
		return
	out_dir = OS.get_environment("FINAL_CAPTURE_DIR")
	if not out_dir.is_empty():
		DirAccess.make_dir_recursive_absolute(out_dir)
	root.size = Vector2i(1280,720)
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await ticks(12)
	if not game.catalog.problems.is_empty() or game.catalog.roster.size()!=10:
		quit(1)
		return
	for i in range(10):
		for j in range(i+1,10):
			if (i+j)%3!=arena:
				continue
			seed(15000+i*101+j*17)
			game.set_graphics_quality((i+j+int(i/3))%3)
			game.selection = [1,i,j,arena]
			game.start_match()
			await ticks(25)
			var a = game.fighters[0]
			var b = game.fighters[1]
			var tag := "%s-vs-%s" % [a.fighter_id,b.fighter_id]
			game.debug_lines.show()
			await exercise(a,b,tag,true)
			await exercise(b,a,tag,false)
			# End with both sides under actual CPU control for a short exchange.
			a.cpu = true
			b.cpu = true
			await ticks(90)
			check(game.running and not game.paused and not paused and a.position.is_finite() and b.position.is_finite(),tag+" live exchange")
			game.show_menu()
			await ticks(3)
			check(game.fighters.is_empty() and get_nodes_in_group("match_projectile").is_empty(),tag+" cleanup")
			matches += 1
			print("FINAL_MATCH ",tag," arena=",arena," quality=",Quality.NAMES[Quality.preset])
	print("FINAL_MATCHUP_RESULT matches=%d rendered=%d checks=%d failures=%d worst_interval_ms=%.2f" % [matches,rendered,checks,failures,worst_ms])
	game.queue_free()
	await process_frame
	quit(0 if failures==0 and matches==15 and rendered==15 else 1)
