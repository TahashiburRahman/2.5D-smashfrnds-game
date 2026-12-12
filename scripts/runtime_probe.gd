extends RefCounted
const Manifest = preload("res://scripts/roster_manifest.gd")
const Geometry = preload("res://scripts/combat_geometry.gd")
## Shared runtime probe for source and exported build; does not replace human playtesting.
var failures := 0
var checks := 0

func check(condition: bool, description: String) -> void:
	checks += 1
	if condition:
		print("PASS: ",description)
	else:
		failures += 1
		push_error("FAIL: "+description)

func ticks(game, count: int) -> void:
	for i in range(count):
		await game.get_tree().physics_frame
	await game.get_tree().process_frame

func run(game) -> int:
	seed(71)
	check(game.catalog.problems.is_empty(),"catalog initializes")
	if not game.catalog.problems.is_empty():
		return 1
	check(Manifest.matches(game.catalog.roster,Manifest.IDS),"standard roster matches all manifest slots")
	var g_key := InputEventKey.new()
	g_key.physical_keycode = KEY_G
	var p_key := InputEventKey.new()
	p_key.physical_keycode = KEY_P
	check(InputMap.event_is_action(p_key,"match_guide") and not InputMap.event_is_action(p_key,"p1_heavy"),"P assigned only to guide")
	check(InputMap.event_is_action(g_key,"p1_heavy") and not InputMap.event_is_action(g_key,"match_guide"),"G restored to P1 heavy")
	for c in game.catalog.roster:
		var frames: SpriteFrames = game.catalog.frames_for(c["id"])
		check(frames.get_animation_names().size()==10,str(c["id"])+" animation clips")
		var clips: Dictionary = game.catalog.clips_for(c["id"])
		check(frames.get_frame_count("run")==clips["run"]["frames"].size(),str(c["id"])+" running poses")
		var settings: Dictionary = game.catalog.visual_settings(c["id"])
		var grid: Dictionary = game.catalog.grid_for(c["id"])
		var anchor: Array = game.catalog.anchor_for(c["id"])
		var cell := Vector2(float(grid["cell_width"]),float(grid["cell_height"]))
		var foot := Vector2(float(anchor[0]),float(anchor[1]))
		var offset: Vector2 = settings["offset"]
		check((foot-cell*0.5+offset).is_zero_approx(),str(c["id"])+" foot anchor aligns")
		game.catalog.cache.clear()
	# Synthetic metadata only: prove the same world size for 4x source resolution.
	game.catalog.fighter_visuals["__hd_probe"] = {"grid":{"columns":8,"rows":8,"cell_width":512,"cell_height":512},"anchor_px":[256,448]}
	var hd: Dictionary = game.catalog.visual_settings("__hd_probe")
	var hd_scale: Vector2 = hd["scale"]
	var hd_offset: Vector2 = hd["offset"]
	check(is_equal_approx(hd_scale.y*512.0,216.0) and hd_offset==Vector2(0,-192),"HD cell retains world size and foot anchor")
	game.catalog.fighter_visuals.erase("__hd_probe")
	for i in range(3):
		game.selection = [1,0,1,i]
		game.start_match()
		await ticks(game,25)
		check(game.fighters.size()==2,"two fighters on stage %d" % i)
		check(game.health_bars.size()==2 and game.health_bars[0].value==100.0 and game.health_bars[1].value==100.0,"both HP bars start full")
		check(game.guide_button.visible and not game.guide_open and not game.guide_left.visible and not game.guide_right.visible,"guide starts closed")
		game.guide_button.pressed.emit()
		check(game.guide_open and game.guide_left.visible and game.guide_right.visible and not game.get_tree().paused,"button opens both guides without pausing")
		var left_rect: Rect2 = game.guide_left.get_global_rect()
		var right_rect: Rect2 = game.guide_right.get_global_rect()
		var timer_rect: Rect2 = game.guide_button.get_parent().get_global_rect()
		check(left_rect.position.x>=356 and left_rect.end.x<=484 and right_rect.position.x>=792 and right_rect.end.x<=922 and left_rect.position.y>=20 and right_rect.position.y>=20 and left_rect.end.y<=116 and right_rect.end.y<=116,"guide panels fit marked HUD gaps")
		check(not left_rect.intersects(timer_rect) and not right_rect.intersects(timer_rect) and not left_rect.intersects(right_rect),"guide panels do not overlap timer")
		game.guide_button.pressed.emit()
		check(not game.guide_open and not game.guide_left.visible and not game.guide_right.visible,"button closes both guides")
		if i==0:
			var guide_press := InputEventKey.new()
			guide_press.physical_keycode = KEY_P
			guide_press.pressed = true
			Input.parse_input_event(guide_press)
			Input.flush_buffered_events()
			await game.get_tree().process_frame
			check(game.guide_open,"P key opens guide")
			var guide_release := InputEventKey.new()
			guide_release.physical_keycode = KEY_P
			guide_release.pressed = false
			Input.parse_input_event(guide_release)
			Input.flush_buffered_events()
			await game.get_tree().process_frame
			Input.parse_input_event(guide_press)
			Input.flush_buffered_events()
			await game.get_tree().process_frame
			check(not game.guide_open,"P key closes guide")
			Input.parse_input_event(guide_release)
			Input.flush_buffered_events()
		var a = game.fighters[0]
		var b = game.fighters[1]
		check(a.is_on_floor() and b.is_on_floor(),"stable floor contact stage %d" % i)
		check(a.jumps==2 and b.jumps==2,"ground restores jumps")
		# Exercise real keyboard action state and buffered jumping.
		Input.action_press("p1_jump")
		await ticks(game,3)
		Input.action_release("p1_jump")
		check(a.velocity.y<0 and a.jumps==1,"first jump")
		await ticks(game,4)
		Input.action_press("p1_jump")
		await ticks(game,3)
		Input.action_release("p1_jump")
		check(a.jumps==0,"double jump consumes aerial jump")
		await ticks(game,4)
		Input.action_press("p1_jump")
		await ticks(game,3)
		Input.action_release("p1_jump")
		check(a.jumps==0,"no third jump")
		a.position = b.position-Vector2(60,0)
		a.velocity = Vector2.ZERO
		a.facing = -1
		game.resolve_strike(a,false)
		check(is_equal_approx(b.damage,0.0),"wrong direction misses")
		a.facing = 1
		game.resolve_strike(a,false)
		check(is_equal_approx(b.damage,8.0),"light attack damage")
		game.update_hud()
		check(is_equal_approx(game.health_bars[1].value,92.0) and game.health_bars[0].value==100.0,"damage reduces only target HP indicator")
		var low_power: float = b.velocity.x
		check(low_power>0,"knockback away")
		b.invuln = 0
		b.damage = 90.0
		game.resolve_strike(a,false)
		check(b.velocity.x>low_power,"percent increases knockback")
		game.update_hud()
		check(game.health_bars[1].value==2.0 and b.active,"low health stays alive until zero")
		b.invuln = 0
		b.damage = 0
		b.guard = true
		b.facing = -1
		game.resolve_strike(a,true)
		var heavy_damage := float(a.profile["heavy"]["damage"])*float(b.profile["damage_taken"])
		var guarded_damage := heavy_damage*float(b.profile["guard"])
		check(guarded_damage>0.0 and guarded_damage<heavy_damage and is_equal_approx(float(b.damage),guarded_damage),"front block reduces heavy damage")
		b.invuln = 0.2
		game.resolve_strike(a,true)
		check(is_equal_approx(float(b.damage),guarded_damage),"invulnerability ignores hits")
		b.fall_out()
		check(is_equal_approx(float(b.damage),guarded_damage+25.0) and b.invuln>0,"fall costs 25 HP and grants respawn protection")
		game.update_hud()
		check(is_equal_approx(float(game.health_bars[1].value),100.0-guarded_damage-25.0),"fall does not refill health")
		game.guide_button.pressed.emit()
		game.toggle_pause()
		check(not game.guide_open and not game.guide_button.visible,"pause closes and hides guide")
		var time_at_pause: float = game.time_left
		var pos_at_pause: Vector2 = a.position
		for frame in range(4):
			await game.get_tree().process_frame
		check(is_equal_approx(game.time_left,time_at_pause) and a.position==pos_at_pause,"pause freezes timer and movement")
		game.toggle_pause()
		check(game.guide_button.visible and not game.guide_open,"resume restores guide button")
		game.time_left = 0
		await game.get_tree().process_frame
		await game.get_tree().process_frame
		check(game.ended,"timeout ends match")
		check(not game.guide_open and not game.guide_button.visible,"results hide guide")
		check(is_instance_valid(game.finish_banner) and game.finish_banner.text=="TIME UP" and game.overlay==null,"time-up banner shown before results")
		check(not a.is_physics_processing() and not b.is_physics_processing(),"fighters freeze during time-up presentation")
		await ticks(game,65)
		check(game.finish_banner==null and is_instance_valid(game.overlay),"finish presentation transitions to results")
	await test_signature_combat(game)
	await test_clashes_and_blink(game)
	await test_paladin_reflect(game)
	await test_signature_polish(game)
	await test_nyx_echo(game)
	await test_regression_edges(game)
	await test_scaled_combat(game)
	await test_ember_rush(game)
	await test_balance_v7(game)
	await test_release_audit_edges(game)
	await test_balance_v8(game)
	await test_animation_recovery(game)
	await test_graphics_quality(game)
	await test_final_debug_state(game)
	await test_roster_sweep(game)
	if OS.get_name() in ["Windows", "macOS", "Linux"]:
		await test_native_keys(game)
	# CPU is tested in a fresh match at close range.
	game.selection = [0,0,1,0]
	game.start_match()
	await ticks(game,25)
	var player = game.fighters[0]
	var cpu = game.fighters[1]
	player.position.x = cpu.position.x-65
	cpu.facing = -1
	cpu.bot_tick = 0
	await ticks(game,50)
	check(player.damage>0,"CPU lands an attack")
	player.damage = 75.0
	var epoch_before_ko_fall: int = player.respawn_epoch
	player.position.y = 900
	await game.get_tree().process_frame
	await game.get_tree().process_frame
	check(game.ended and player.health()==0.0 and is_instance_valid(game.finish_banner) and game.finish_banner.text=="K.O.","lethal fall shows K.O.")
	check(game.health_bars[0].value==0.0 and player.respawn_epoch==epoch_before_ko_fall,"lethal fall leaves zero HP without respawning")
	await ticks(game,65)
	check(is_instance_valid(game.overlay),"KO results shown")
	# Nonzero subpixel center offsets still use each fighter's starting side.
	game.start_match()
	await ticks(game,25)
	for i in range(2):
		var centered = game.fighters[i]
		var middle: float = (centered.stage_floor.x+centered.stage_floor.y)*0.5
		var expected_side := 1 if i==0 else -1
		centered.position = Vector2(middle+float(expected_side)*0.00012,900.0)
		centered.velocity = Vector2.ZERO
		var measured: float = centered.position.x-middle
		check(signf(measured)==expected_side and absf(measured)<0.001,"P%d center fall uses a real subpixel offset" % (i+1))
		centered.fall_out()
		check(centered.health()==75.0 and signf(centered.position.x-middle)==expected_side
			and centered.facing==-expected_side,"P%d near center fall respawns opposite starting side" % (i+1))
	# Reproduce the reported Frost vs Volt case: damage must end the match.
	game.selection = [1,roster_index(game,"frost"),roster_index(game,"volt"),1]
	game.start_match()
	await ticks(game,25)
	var frost = game.fighters[0]
	var volt = game.fighters[1]
	frost.position.x = 400
	volt.position.x = 550
	frost.facing = 1
	volt.damage = 95.0
	game.resolve_strike(frost,true)
	check(volt.health()==0.0 and volt.damage==100.0,"Frost heavy drains remaining HP without overflow")
	check(not volt.receive_hit(1.0,1,false),"zero-HP fighter rejects further damage")
	await ticks(game,2)
	check(game.ended and game.health_bars[1].value==0.0 and not volt.active,"zero HP finishes match without ring-out")
	await ticks(game,65)
	check(is_instance_valid(game.overlay),"health KO shows results")
	game.start_match()
	await ticks(game,25)
	check(game.fighters[0].health()==100.0 and game.fighters[1].health()==100.0,"rematch resets both health bars")
	var poisoned = game.fighters[1]
	poisoned.damage = 99.9
	poisoned.apply_status("poison",1.0,20.0)
	await ticks(game,5)
	check(game.ended and poisoned.health()==0.0,"damage over time causes knockout")
	# A real travelling ice shard must finish a low-HP opponent.
	game.start_match()
	await ticks(game,25)
	frost = game.fighters[0]
	volt = game.fighters[1]
	frost.position.x = 400
	volt.position.x = 620
	frost.facing = 1
	volt.damage = 95.0
	game.resolve_strike(frost,false)
	check(volt.health()==5.0,"lethal projectile is not instant damage")
	await ticks(game,45)
	check(game.ended and volt.health()==0.0 and not volt.active,"lethal ice shard triggers health KO")
	check(game.get_tree().get_nodes_in_group("match_projectile").is_empty(),"KO retires projectiles")
	await test_packaged_motion_arenas(game)
	game.show_menu()
	await game.get_tree().process_frame
	check(game.fighters.is_empty() and not game.running,"menu clears match")
	check(game.guide_button==null and game.guide_left==null and game.guide_right==null,"menu clears guide references")
	check(game.health_bars.is_empty() and game.finish_banner==null,"menu clears health and finish references")
	print("SMASHFRNDS_SMOKE_RESULT checks=%d failures=%d" % [checks,failures])
	return 0 if failures==0 else 1

func test_packaged_motion_arenas(game) -> void:
	# Run in the exported EXE/app as well as source. A missing packed texture
	# must fail rather than silently falling back to the older static arena.
	for stage_id in ["forest","storm_observatory"]:
		var index := -1
		for i in range(game.arena_pool.size()):
			if game.arena_pool[i]["id"] == stage_id:
				index = i
				break
		check(index >= 0,stage_id+" exists in the normal arena list")
		if index < 0:
			continue
		var texture_path: String = preload("res://scripts/arena_stage_410.gd").art_path(stage_id)
		check(ResourceLoader.exists(texture_path,"Texture2D"),stage_id+" moving background is present in this build")
		game.selection = [1,0,1,index]
		game.start_match()
		await ticks(game,5)
		var moves_left: Node2D = game.forest_chain if stage_id == "forest" else game.storm_rail
		var moves_right: Node2D = game.forest_chain_right if stage_id == "forest" else null
		var stage_root: Node = game.stage_root
		check(is_instance_valid(moves_left),stage_id+" normal match activates the left moving platform")
		check(stage_root.get_child_count()>0 and stage_root.get_child(0) is Sprite2D and stage_root.get_child(0).texture.resource_path==texture_path,stage_id+" match loads the new artwork instead of its static fallback")
		check(is_instance_valid(moves_right)==(stage_id=="forest"),stage_id+" normal match uses the approved number of moving platforms")
		if not is_instance_valid(moves_left):
			continue
		var left_start: Vector2 = moves_left.position
		var right_start: Vector2 = moves_right.position if is_instance_valid(moves_right) else Vector2.ZERO
		await ticks(game,40)
		check(moves_left.position.distance_to(left_start)>2.0,stage_id+" packed left platform actually moves")
		if is_instance_valid(moves_right):
			check(moves_right.position.distance_to(right_start)>2.0,stage_id+" packed right platform actually moves")

func roster_index(game,id: String) -> int:
	for i in range(game.catalog.roster.size()):
		if game.catalog.roster[i]["id"]==id:
			return i
	return -1

func test_signature_combat(game) -> void:
	check(game.catalog.combat_profiles.size()==Manifest.COUNT and game.catalog.combat_profiles.has("taal"),"all offline combat profiles loaded")
	for id in ["dune","frost","shade","volt","meilin"]:
		game.selection = [1,roster_index(game,id),roster_index(game,"meilin"),0]
		game.start_match()
		await ticks(game,25)
		var a = game.fighters[0]
		var b = game.fighters[1]
		a.position.x = 330
		b.position.x = 630
		a.facing = 1
		game.resolve_strike(a,false)
		check(is_equal_approx(float(b.damage),0.0),id+" projectile is not instant damage")
		check(game.get_tree().get_nodes_in_group("match_projectile").size()==1,id+" projectile spawned")
		var shot = game.get_tree().get_nodes_in_group("match_projectile")[0]
		var shot_pos: Vector2 = shot.position
		game.toggle_pause()
		await ticks(game,4)
		check(shot.position==shot_pos,id+" projectile pauses")
		game.toggle_pause()
		await ticks(game,56)
		check(float(b.damage)>0,id+" ranged attack reaches target")
		check(game.get_tree().get_nodes_in_group("match_projectile").is_empty(),id+" projectile removed after hit")
		if id=="frost":
			check(b.statuses.has("slow"),"ice shard applies slow")
	# One direct hit per projectile, and wrong-facing projectile expires without damage.
	game.selection = [1,roster_index(game,"dune"),roster_index(game,"meilin"),0]
	game.start_match()
	await ticks(game,25)
	var a = game.fighters[0]
	var b = game.fighters[1]
	a.position.x = 420
	b.position.x = 720
	a.facing = -1
	game.resolve_strike(a,false)
	await ticks(game,65)
	check(is_equal_approx(float(b.damage),0.0),"wrong-facing projectile misses")
	check(game.get_tree().get_nodes_in_group("match_projectile").is_empty(),"missed projectile expires")
	a.facing = 1
	game.resolve_strike(a,false)
	var shots = game.get_tree().get_nodes_in_group("match_projectile")
	check(shots.size()==1 and shots[0].valid_shot(),"projectile valid before target fall")
	if shots.size()==1:
		b.damage = 5.0
		check(shots[0].valid_shot(),"ordinary health loss does not invalidate projectile")
		var old_epoch: int = b.respawn_epoch
		b.fall_out()
		check(b.respawn_epoch==old_epoch+1 and b.health()==70.0,"nonlethal fall increments generation and retains damage")
		check(not shots[0].valid_shot(),"target respawn invalidates stale projectile")
	await ticks(game,2)
	check(game.get_tree().get_nodes_in_group("match_projectile").is_empty(),"respawn cancels stale projectile")
	# Source fall must also retire the old shot; a fresh shot uses the new epoch.
	a.position.x = 420
	b.position.x = 720
	a.facing = 1
	game.resolve_strike(a,false)
	shots = game.get_tree().get_nodes_in_group("match_projectile")
	check(shots.size()==1 and shots[0].valid_shot(),"fresh projectile after target fall")
	a.fall_out()
	if shots.size()==1:
		check(not shots[0].valid_shot(),"source respawn invalidates stale projectile")
	await ticks(game,2)
	check(game.get_tree().get_nodes_in_group("match_projectile").is_empty(),"source fall retires old shot")
	# Real move effects, block behavior and nonstacking hard crowd control.
	game.selection = [1,roster_index(game,"frost"),roster_index(game,"meilin"),0]
	game.start_match()
	await ticks(game,25)
	a = game.fighters[0]
	b = game.fighters[1]
	a.position.x = 400
	b.position.x = 550
	a.facing = 1
	game.resolve_strike(a,true)
	check(b.statuses.has("freeze"),"glacial prison applies freeze")
	check(not b.statuses.apply("stun",0.6),"hard CC lock prevents stacking")
	b.reset_after_fall()
	check(b.statuses.effects.is_empty(),"respawn clears statuses")
	game.selection = [1,roster_index(game,"nyx"),roster_index(game,"meilin"),0]
	game.start_match()
	await ticks(game,25)
	a = game.fighters[0]
	b = game.fighters[1]
	a.position.x = b.position.x-65
	a.facing = 1
	b.guard = true
	b.facing = -1
	game.resolve_strike(a,false)
	check(not b.statuses.has("poison"),"front guard prevents poison")
	b.invuln = 0
	b.guard = false
	game.resolve_strike(a,true)
	check(b.statuses.has("poison"),"toxic crossstrike applies poison")
	var before: float = b.damage
	await ticks(game,20)
	check(b.damage>before,"poison ticks damage")
	game.show_menu()
	await ticks(game,2)
	check(game.get_tree().get_nodes_in_group("match_projectile").is_empty(),"menu clears projectiles")

func test_clashes_and_blink(game) -> void:
	# Equal power cancels; a heavy shot survives a light shot at reduced damage.
	game.selection = [1,roster_index(game,"dune"),roster_index(game,"frost"),0]
	game.start_match()
	await ticks(game,25)
	var a = game.fighters[0]
	var b = game.fighters[1]
	a.position.x = 350
	b.position.x = 720
	a.facing = 1
	b.facing = -1
	game.resolve_strike(a,false)
	game.resolve_strike(b,false)
	await ticks(game,40)
	check(game.get_tree().get_nodes_in_group("match_projectile").is_empty(),"equal light projectiles clash and cancel")
	check(a.damage==0 and b.damage==0,"clash prevents both fighter hits")
	game.resolve_strike(a,true)
	game.resolve_strike(b,false)
	await ticks(game,50)
	check(a.damage==0 and is_equal_approx(float(b.damage),10.5),"heavy projectile wins clash with reduced damage")
	# Stage ledge collision uses the same rectangles as the platforms.
	game.start_match()
	await ticks(game,25)
	a = game.fighters[0]
	b = game.fighters[1]
	a.set_physics_process(false)
	b.set_physics_process(false)
	var ledge: Vector3 = game.projectile_platforms[1]
	var intersects_y := ledge.z+6.0-Geometry.MUZZLE.y
	a.position = Vector2(ledge.x-55.0,intersects_y)
	b.position = Vector2(ledge.y+70.0,intersects_y)
	a.facing = 1
	game.resolve_strike(a,false)
	check(game.get_tree().get_nodes_in_group("match_projectile").size()==1,"intersecting shot launches before reaching ledge")
	await ticks(game,55)
	check(b.damage==0 and game.get_tree().get_nodes_in_group("match_projectile").is_empty(),"ledge blocks projectile before target")
	a.position.y = ledge.z-25.0-Geometry.MUZZLE.y
	b.position.y = a.position.y
	game.resolve_strike(a,false)
	await ticks(game,55)
	check(b.damage>0,"shot above ledge passes")
	# Teleport triggered by real dodge input, crosses fighter but not arena edge.
	game.selection = [1,roster_index(game,"shade"),roster_index(game,"dune"),0]
	game.start_match()
	await ticks(game,25)
	a = game.fighters[0]
	b = game.fighters[1]
	a.position.x = 400
	b.position.x = 470
	a.facing = 1
	Input.action_press("p1_dodge")
	await ticks(game,2)
	Input.action_release("p1_dodge")
	check(a.position.x>530 and a.position.x<=556 and a.position.x>b.position.x+38,"Shade blinks through opponent")
	check(a.dodge_cd>0 and a.invuln>0,"blink grants cooldown and dodge protection")
	var blink_x: float = a.position.x
	await ticks(game,2)
	Input.action_press("p1_dodge")
	await ticks(game,2)
	Input.action_release("p1_dodge")
	check(absf(a.position.x-blink_x)<2,"blink cannot repeat during cooldown")
	await ticks(game,65)
	var safe_right: float = a.stage_floor.y-Geometry.BODY_SIZE.x*0.5-2.0
	var edge_start := safe_right-28.0
	a.position.x = edge_start
	a.facing = 1
	Input.action_press("p1_dodge")
	await ticks(game,2)
	Input.action_release("p1_dodge")
	check(a.position.x>edge_start and a.position.x<=safe_right+0.1,"blink advances without crossing the actual safe stage endpoint")
	await ticks(game,65)
	a.position.x = 400
	b.position.x = 555
	a.facing = 1
	Input.action_press("p1_dodge")
	await ticks(game,2)
	Input.action_release("p1_dodge")
	check(a.position.x>400 and absf(a.position.x-b.position.x)>=38,"blink searches for clear landing instead of overlapping opponent")
	game.show_menu()
	await ticks(game,2)

func test_paladin_reflect(game) -> void:
	game.selection = [1,roster_index(game,"dune"),roster_index(game,"aegis"),0]
	game.start_match()
	await ticks(game,25)
	var a = game.fighters[0]
	var b = game.fighters[1]
	a.position.x = 360
	b.position.x = 650
	a.facing = 1
	b.facing = -1
	game.resolve_strike(a,false)
	await ticks(game,17)
	Input.action_press("p2_block")
	await ticks(game,8)
	var shots = game.get_tree().get_nodes_in_group("match_projectile")
	check(b.damage==0.0 and b.reflect_cd>0 and b.reflect_left<=0,"Aegis timed guard reflects without damage")
	check(shots.size()==1,"reflected projectile survives")
	if shots.size()==1:
		check(shots[0].reflected and shots[0].source==b and shots[0].target==a and shots[0].direction==-1,"reflection reverses direction and transfers ownership")
	await ticks(game,35)
	check(is_equal_approx(float(a.damage),5.6) and b.damage==0.0,"reflected arrow hits original shooter at 80 percent damage")
	Input.action_release("p2_block")
	await ticks(game,2)
	# Holding guard early is not a permanent reflector.
	game.start_match()
	await ticks(game,25)
	a = game.fighters[0]
	b = game.fighters[1]
	a.position.x = 360
	b.position.x = 650
	a.facing = 1
	b.facing = -1
	Input.action_press("p2_block")
	await ticks(game,18)
	check(b.reflect_left<=0 and b.guard,"parry expires while held guard remains")
	game.resolve_strike(a,false)
	await ticks(game,38)
	check(a.damage==0.0 and b.damage>0.0 and b.damage<2.0,"late projectile is normally blocked rather than reflected")
	Input.action_release("p2_block")
	await ticks(game,2)
	# Guard facing away cannot parry a shot.
	game.start_match()
	await ticks(game,25)
	a = game.fighters[0]
	b = game.fighters[1]
	a.position.x = 360
	b.position.x = 650
	a.facing = 1
	b.facing = 1
	game.resolve_strike(a,false)
	await ticks(game,17)
	Input.action_press("p2_block")
	await ticks(game,10)
	check(b.damage>5.0 and a.damage==0.0,"rear projectile bypasses reflector")
	Input.action_release("p2_block")
	await ticks(game,2)
	b.reset_after_fall()
	check(b.reflect_left==0.0 and b.reflect_cd==0.0,"respawn clears parry state")
	# Distinct defensive affinities shorten matching status effects only.
	for spec in [["blaze","burn",0.5],["frost","slow",0.6],["nyx","poison",0.5],["thorn","root",0.6],["volt","stun",0.7]]:
		game.selection = [1,roster_index(game,str(spec[0])),roster_index(game,"dune"),0]
		game.start_match()
		await ticks(game,2)
		a = game.fighters[0]
		a.apply_status(str(spec[1]),0.8,2.0)
		check(is_equal_approx(float(a.statuses.effects[spec[1]]["left"]),0.8*float(spec[2])),str(spec[0])+" unique status resistance")
	game.show_menu()
	await ticks(game,2)

func test_signature_polish(game) -> void:
	# Meilin intercepts a close incoming projectile with actual light input.
	game.selection = [1,roster_index(game,"dune"),roster_index(game,"meilin"),0]
	game.start_match()
	await ticks(game,25)
	var a = game.fighters[0]
	var b = game.fighters[1]
	a.position.x = 360
	b.position.x = 650
	a.facing = 1
	b.facing = -1
	game.resolve_strike(a,false)
	await ticks(game,15)
	Input.action_press("p2_light")
	await ticks(game,2)
	Input.action_release("p2_light")
	await ticks(game,9)
	var shots = game.get_tree().get_nodes_in_group("match_projectile")
	check(b.damage==0 and b.deflect_cd>0,"Gale Palm deflects a nearby incoming arrow")
	check(shots.size()==1,"deflection consumes punch instead of spawning a second shot")
	if shots.size()==1:
		check(shots[0].reflected and shots[0].source==b and shots[0].target==a,"wind deflection transfers ownership")
	await ticks(game,40)
	check(is_equal_approx(float(a.damage),4.55),"deflected light arrow returns at 65 percent damage")
	# No automatic reflection and no deflection from behind.
	game.start_match()
	await ticks(game,25)
	a = game.fighters[0]
	b = game.fighters[1]
	a.position.x = 360
	b.position.x = 650
	a.facing = 1
	b.facing = 1
	game.resolve_strike(a,false)
	await ticks(game,15)
	Input.action_press("p2_light")
	await ticks(game,2)
	Input.action_release("p2_light")
	await ticks(game,15)
	check(b.damage>0 and b.deflect_cd==0,"rear projectile cannot be deflected by Gale Palm")
	# Titan survives a head-on projectile beyond the short general invulnerability.
	game.selection = [1,roster_index(game,"dune"),roster_index(game,"titan"),0]
	game.start_match()
	await ticks(game,25)
	a = game.fighters[0]
	b = game.fighters[1]
	a.position.x = 330
	b.position.x = 730
	a.facing = 1
	b.facing = -1
	game.resolve_strike(a,false)
	await ticks(game,16)
	var origin: float = b.position.x
	Input.action_press("p2_dodge")
	await ticks(game,2)
	Input.action_release("p2_dodge")
	await ticks(game,13)
	check(b.damage==0 and not b.charge_ready and b.dodge_cd>0,"Titan charge consumes incoming projectile armor")
	check(b.position.x<origin-80,"Titan continues forward through projectile")
	check(game.get_tree().get_nodes_in_group("match_projectile").is_empty(),"charge shatters intercepted shot")
	# Thorn's grounded bind stops the initial launch, but a rooted fighter can attack or guard.
	game.selection = [1,roster_index(game,"thorn"),roster_index(game,"dune"),0]
	game.start_match()
	await ticks(game,25)
	a = game.fighters[0]
	b = game.fighters[1]
	a.position.x = 400
	b.position.x = 530
	a.facing = 1
	game.resolve_strike(a,true)
	check(b.statuses.has("root") and b.velocity==Vector2.ZERO,"Briar Binding pins grounded victim")
	var bound_x: float = b.position.x
	Input.action_press("p2_right")
	await ticks(game,18)
	Input.action_release("p2_right")
	check(absf(b.position.x-bound_x)<2,"bound fighter cannot walk away")
	check(not b.apply_status("stun",0.7),"binding shares hard-control immunity")
	# Volt must contact with the heavy blast; normal ranged light does not paralyze.
	game.selection = [1,roster_index(game,"volt"),roster_index(game,"dune"),0]
	game.start_match()
	await ticks(game,25)
	a = game.fighters[0]
	b = game.fighters[1]
	a.position.x = 400
	b.position.x = 545
	a.facing = 1
	game.resolve_strike(a,true)
	check(b.damage==0 and not b.statuses.has("stun"),"Volt contact overload misses outside contact range")
	b.position.x = 475
	game.resolve_strike(a,true)
	check(b.statuses.has("stun"),"Volt close contact overload paralyzes")
	check(not b.apply_status("freeze",0.6),"paralysis cannot chain with freeze")
	# Blaze pressure rewards getting a second clean hit while burn is active.
	game.selection = [1,roster_index(game,"blaze"),roster_index(game,"dune"),0]
	game.start_match()
	await ticks(game,25)
	a = game.fighters[0]
	b = game.fighters[1]
	a.position.x = 400
	b.position.x = 465
	a.facing = 1
	b.apply_status("burn",1.0,2.0)
	game.resolve_strike(a,false)
	check(is_equal_approx(float(b.damage),10.0),"Blaze follow-up punch gains small burning-target bonus")
	game.show_menu()
	await ticks(game,2)

func test_nyx_echo(game) -> void:
	game.selection = [1,roster_index(game,"nyx"),roster_index(game,"dune"),0]
	game.start_match()
	await ticks(game,25)
	var a = game.fighters[0]
	var b = game.fighters[1]
	a.position.x = 400
	b.position.x = 800
	a.facing = 1
	check(is_instance_valid(a.shadow_echo) and not is_instance_valid(b.shadow_echo),"only Nyx has shadow echoes")
	Input.action_press("p1_light")
	await ticks(game,2)
	Input.action_release("p1_light")
	await ticks(game,8)
	check(a.shadow_echo.echoes.size()==2,"Nyx light strike creates two visual echoes")
	check(b.damage==0.0 and game.fighters.size()==2,"echoes do not create extra fighters or ranged damage")
	game.toggle_pause()
	var chain_at_pause: float = a.shadow_echo.chain_left
	await ticks(game,4)
	check(a.shadow_echo.chain_left==chain_at_pause and a.shadow_echo.echoes.size()==2,"echo lifetime pauses with match")
	game.toggle_pause()
	await ticks(game,25)
	check(a.shadow_echo.echoes.is_empty(),"echo sprites fade and expire")
	b.position.x = a.position.x+60
	Input.action_press("p1_light")
	await ticks(game,2)
	Input.action_release("p1_light")
	await ticks(game,8)
	check(a.shadow_echo.echoes.size()==3,"rapid successive light creates three echoes")
	check(float(b.damage)>=6.0 and float(b.damage)<7.0 and b.statuses.has("poison"),"rapid strike deals ordinary single-hit damage and poison")
	a.reset_after_fall()
	check(a.shadow_echo.echoes.is_empty() and a.shadow_echo.chain_left==0.0,"respawn clears Nyx echoes and streak")
	game.show_menu()
	await ticks(game,2)

func test_regression_edges(game) -> void:
	# Real CPU parry must stay active until the arrow reaches the shield.
	game.selection = [0,roster_index(game,"dune"),roster_index(game,"aegis"),0]
	game.start_match()
	await ticks(game,25)
	var a = game.fighters[0]
	var b = game.fighters[1]
	a.position.x = 340
	b.position.x = 700
	a.facing = 1
	game.resolve_strike(a,false)
	await ticks(game,38)
	check(b.damage==0.0 and b.reflect_cd>0,"CPU Aegis retains timed guard until impact")
	await ticks(game,45)
	check(a.damage>0.0,"CPU Aegis returns projectile damage")
	# Ordinary invulnerability must let a projectile pass, not shatter it.
	game.selection = [1,roster_index(game,"dune"),roster_index(game,"shade"),0]
	game.start_match()
	await ticks(game,25)
	a = game.fighters[0]
	b = game.fighters[1]
	a.set_physics_process(false)
	b.set_physics_process(false)
	a.position.x = 400
	b.position.x = 500
	a.facing = 1
	b.invuln = 0.22
	game.resolve_strike(a,false)
	await ticks(game,7)
	var shots = game.get_tree().get_nodes_in_group("match_projectile")
	check(shots.size()==1 and b.damage==0.0,"invulnerable fighter does not destroy shot")
	if shots.size()==1:
		check(shots[0].bypassing_target,"overlap recorded during invulnerability")
	b.invuln = 0.0
	await ticks(game,12)
	check(b.damage==0.0,"protected overlap does not hit again as immunity expires")
	shots = game.get_tree().get_nodes_in_group("match_projectile")
	check(shots.size()==1 and shots[0].position.x>b.position.x+24,"ordinary dodge lets shot continue beyond fighter")
	# Nearly expired shot must not clash at a fictitious later time.
	game.selection = [1,roster_index(game,"dune"),roster_index(game,"dune"),0]
	game.start_match()
	await ticks(game,25)
	a = game.fighters[0]
	b = game.fighters[1]
	a.set_physics_process(false)
	b.set_physics_process(false)
	a.position.x = 350
	b.position.x = 850
	a.facing = 1
	b.facing = -1
	game.resolve_strike(a,false)
	game.resolve_strike(b,false)
	shots = game.get_tree().get_nodes_in_group("match_projectile")
	var first = shots[0]
	var second = shots[1]
	first.position.x = 600
	second.position.x = 625
	first.distance_left = 1.0
	# Full relative travel is ~22.7px/tick; clash entry is 7px away.
	# First shot expires after ~0.088 of a tick, before contact at ~0.309.
	await ticks(game,2)
	shots = game.get_tree().get_nodes_in_group("match_projectile")
	check(shots.size()==1 and shots[0].source==b,"expired projectile cannot cancel a later arriving shot")
	# Defensive facing cannot flip during a CPU charge.
	game.selection = [0,roster_index(game,"dune"),roster_index(game,"titan"),0]
	game.start_match()
	await ticks(game,25)
	a = game.fighters[0]
	b = game.fighters[1]
	a.position.x = 800
	b.position.x = 600
	b.facing = -1
	b.dodge_left = 0.22
	b.dodge_cd = 1.0
	b.charge_ready = true
	await ticks(game,4)
	check(b.facing==-1 and b.position.x<580,"CPU Titan keeps committed charge direction")
	# A ledge between palm and shot cannot be bypassed by deflection.
	var system = preload("res://scripts/projectile_system.gd")
	check(not system.path_clear(Vector2(210,300),Vector2(270,300),9.0,[Vector3(220,462,294)]),"ledge occludes Gale Palm deflection")
	check(system.path_clear(Vector2(210,260),Vector2(270,260),9.0,[Vector3(220,462,294)]),"clear overhead deflection path")
	game.show_menu()
	await ticks(game,2)

func test_roster_sweep(game) -> void:
	# Each roster member on all available maps; alternate CPU and local mode.
	# Exercise real P1 light/heavy/dodge inputs and repeatedly tear down stages.
	for arena in range(game.arena_pool.size()):
		for index in range(Manifest.COUNT):
			var mode := (index+arena)%2
			game.selection = [mode,index,(index+1)%Manifest.COUNT,arena]
			game.start_match()
			await ticks(game,25)
			var a = game.fighters[0]
			var b = game.fighters[1]
			var tag := "%s / arena %d / mode %d" % [a.fighter_id,arena,mode]
			check(a.active and b.active and a.is_on_floor() and b.is_on_floor(),tag+" starts with grounded fighters")
			check(b.cpu==(mode==0) and a.profile.has("light") and a.profile.has("heavy"),tag+" mode and move profile")
			a.position.x = 400
			b.position.x = 520
			a.facing = 1
			Input.action_press("p1_light")
			await ticks(game,2)
			Input.action_release("p1_light")
			await ticks(game,34)
			Input.action_press("p1_heavy")
			await ticks(game,2)
			Input.action_release("p1_heavy")
			await ticks(game,45)
			Input.action_press("p1_dodge")
			await ticks(game,2)
			Input.action_release("p1_dodge")
			await ticks(game,12)
			check(is_finite(a.damage) and is_finite(b.damage) and a.position.is_finite() and b.position.is_finite(),tag+" finite combat state")
			game.show_menu()
			await ticks(game,2)
			check(game.fighters.is_empty() and game.get_tree().get_nodes_in_group("match_projectile").is_empty(),tag+" clean menu teardown")

func test_scaled_combat(game) -> void:
	var geometry = preload("res://scripts/combat_geometry.gd")
	var system = preload("res://scripts/projectile_system.gd")
	check(is_equal_approx(geometry.FIGHTER_SCALE,1.25),"fighter art scale is 125 percent")
	check(geometry.BODY_SIZE==Vector2(45,115),"physics and hurtbox dimensions scale together")
	check(not system.path_clear(Vector2(250,260),Vector2(250,350),0.0,[Vector3(220,462,294)]),"vertical strike path cannot cross solid ledge")
	check(system.path_clear(Vector2(200,260),Vector2(200,350),0.0,[Vector3(220,462,294)]),"vertical strike path clear outside ledge")
	for id in Manifest.IDS:
		game.selection = [1,roster_index(game,id),roster_index(game,"dune"),0]
		game.start_match()
		await ticks(game,25)
		var a = game.fighters[0]
		var b = game.fighters[1]
		a.position.x = 400
		b.position.x = 465
		a.facing = 1
		var collider := a.get_child(0) as CollisionShape2D
		check(collider!=null and collider.shape.size==geometry.BODY_SIZE and collider.position==geometry.BODY_CENTER,id+" scaled body at foot anchor")
		var events: Array = []
		a.strike.connect(func(who,heavy: bool): events.append([heavy,who.art.frame,who.attack_strike_frame(heavy)]))
		for heavy in [false,true]:
			# Disable opponent movement and invulnerability only for frame inspection.
			b.set_physics_process(false)
			b.invuln = 0.0
			b.position.x = 465
			a.position.x = 400
			a.facing = 1
			var action := "p1_heavy" if heavy else "p1_light"
			Input.action_press(action)
			await ticks(game,2)
			Input.action_release(action)
			check(a.art.frame==0,id+" attack starts at preparation")
			await ticks(game,40)
			check(events.size()==(2 if heavy else 1),id+" exactly one strike event per attack")
			if not events.is_empty():
				var last: Array = events.back()
				check(last[0]==heavy and last[1]==last[2],id+" damage released on actual strike frame")
		game.show_menu()
		await ticks(game,2)
	var sample := {"reach":100,"vertical":80}
	check(geometry.melee_hits(Vector2(400,470),1,Vector2(514,470),sample),"scaled melee hits at front edge")
	check(not geometry.melee_hits(Vector2(400,470),1,Vector2(516,470),sample),"scaled melee misses beyond edge")
	check(not geometry.melee_hits(Vector2(400,470),1,Vector2(360,470),sample),"scaled melee rejects rear contact")
	check(not geometry.melee_hits(Vector2(400,470),1,Vector2(430,350),sample),"scaled melee rejects vertical miss")

func test_ember_rush(game) -> void:
	game.selection = [1,roster_index(game,"blaze"),roster_index(game,"dune"),0]
	game.start_match()
	await ticks(game,25)
	var a = game.fighters[0]
	var b = game.fighters[1]
	b.set_physics_process(false)
	a.position.x = 400
	b.position.x = 550
	a.facing = 1
	Input.action_press("p1_dodge")
	await ticks(game,2)
	Input.action_release("p1_dodge")
	await ticks(game,14)
	check(is_equal_approx(float(b.damage),4.0) and b.statuses.has("burn"),"Ember Rush closes gap and applies one contact hit")
	check(not a.rush_ready and a.dodge_cd>0,"Ember Rush consumes contact and starts cooldown")
	b.invuln = 0
	await ticks(game,8)
	check(is_equal_approx(float(b.damage),4.0),"Ember Rush cannot repeatedly hit an overlapping target")
	game.show_menu()
	await ticks(game,2)

func test_balance_v7(game) -> void:
	game.selection = [1,roster_index(game,"thorn"),roster_index(game,"dune"),0]
	game.start_match()
	await ticks(game,25)
	var a = game.fighters[0]
	var b = game.fighters[1]
	a.position.x = 400
	b.position.x = 580
	a.facing = 1
	game.resolve_strike(a,true)
	check(b.statuses.has("root") and is_equal_approx(float(b.damage),float(a.profile["heavy"]["damage"])),"Thorn extended bind reaches target")
	b.invuln = 0
	game.resolve_strike(a,false)
	check(is_equal_approx(float(b.damage),float(a.profile["heavy"]["damage"])+float(a.profile["light"]["damage"])+3.0),"Thorn bound-target lash gains three damage points")
	b.invuln = 0
	b.guard = true
	b.facing = -1
	var before: float = b.damage
	game.resolve_strike(a,false)
	check(is_equal_approx(float(b.damage)-before,float(a.profile["light"]["damage"])*float(b.profile["guard"])),"guard prevents Thorn bound-target bonus")
	game.selection = [1,roster_index(game,"nyx"),roster_index(game,"dune"),0]
	game.start_match()
	await ticks(game,25)
	a = game.fighters[0]
	b = game.fighters[1]
	a.position.x = 400
	b.position.x = 510
	a.facing = 1
	game.resolve_strike(a,false)
	check(is_equal_approx(float(b.damage),6.0) and b.statuses.has("poison"),"Nyx extended light reach preserves poison")
	game.selection = [1,roster_index(game,"volt"),roster_index(game,"dune"),0]
	game.start_match()
	await ticks(game,25)
	a = game.fighters[0]
	b = game.fighters[1]
	a.position.x = 400
	b.position.x = 532
	a.facing = 1
	game.resolve_strike(a,true)
	check(is_equal_approx(float(b.damage),14.0) and b.statuses.has("stun"),"Volt improved close-range overload")
	check(not b.apply_status("freeze",0.6),"buffed overload preserves shared control immunity")
	game.show_menu()
	await ticks(game,2)

func test_release_audit_edges(game) -> void:
	var geometry = preload("res://scripts/combat_geometry.gd")
	check(geometry.contains_contact(Rect2(0,0,10,10),Vector2(10,10)),"inclusive projectile overlap matches contact at boundary")
	# Area attacks cannot ignore the solid ledge separating two fighters.
	game.selection = [1,roster_index(game,"shade"),roster_index(game,"dune"),0]
	game.start_match()
	await ticks(game,25)
	var a = game.fighters[0]
	var b = game.fighters[1]
	a.set_physics_process(false)
	b.set_physics_process(false)
	a.position = Vector2(300,294)
	b.position = Vector2(340,370)
	a.facing = 1
	game.resolve_strike(a,true)
	check(b.damage==0.0,"area strike cannot hit through ledge")
	a.position = Vector2(500,294)
	b.position = Vector2(540,370)
	game.resolve_strike(a,true)
	check(b.damage>0.0,"area strike succeeds with clear path")
	# A muzzle cannot skip a platform edge between body and release point.
	game.selection = [1,roster_index(game,"dune"),roster_index(game,"shade"),0]
	game.start_match()
	await ticks(game,25)
	a = game.fighters[0]
	b = game.fighters[1]
	a.set_physics_process(false)
	b.set_physics_process(false)
	a.position = Vector2(205,354)
	b.position = Vector2(500,354)
	a.facing = 1
	game.resolve_strike(a,false)
	check(game.get_tree().get_nodes_in_group("match_projectile").is_empty(),"projectile muzzle cannot spawn across ledge")
	a.position = Vector2(400,470)
	b.position = Vector2(395,470)
	game.resolve_strike(a,false)
	await ticks(game,8)
	check(b.damage==0.0,"overlapping rear target is not hit by forward projectile")
	# Early Gale defense displays the strike immediately without another release.
	game.selection = [1,roster_index(game,"meilin"),roster_index(game,"dune"),0]
	game.start_match()
	await ticks(game,25)
	a = game.fighters[0]
	b = game.fighters[1]
	a.position.x = 400
	b.position.x = 800
	a.facing = 1
	Input.action_press("p1_light")
	await ticks(game,2)
	Input.action_release("p1_light")
	a.consume_deflect()
	check(a.art.frame==a.attack_strike_frame(false),"early deflection shows strike pose immediately")
	await ticks(game,1)
	check(a.art.frame>=a.attack_strike_frame(false),"early deflection does not rewind to preparation")
	await ticks(game,25)
	check(game.get_tree().get_nodes_in_group("match_projectile").is_empty(),"early deflection does not emit an extra projectile")
	game.show_menu()
	await ticks(game,2)

func test_balance_v8(game) -> void:
	game.selection = [1,roster_index(game,"frost"),roster_index(game,"dune"),0]
	game.start_match()
	await ticks(game,25)
	var a = game.fighters[0]
	var b = game.fighters[1]
	a.set_physics_process(false)
	b.set_physics_process(false)
	a.position = Vector2(400,470)
	b.position = Vector2(650,470)
	a.facing = 1
	game.resolve_strike(a,false)
	var shots = game.get_tree().get_nodes_in_group("match_projectile")
	check(shots.size()==1 and is_equal_approx(float(shots[0].speed),550.0),"Frost faster ice shard uses configured speed")
	await ticks(game,32)
	check(is_equal_approx(float(b.damage),float(a.profile["light"]["damage"])) and b.statuses.has("slow"),"Frost improved shard keeps slowing effect")
	b.position.x = 520
	b.invuln = 0
	game.resolve_strike(a,true)
	check(b.statuses.has("freeze"),"Frost closer heavy retains freeze")
	game.selection = [0,roster_index(game,"dune"),roster_index(game,"shade"),0]
	game.start_match()
	await ticks(game,25)
	a = game.fighters[0]
	b = game.fighters[1]
	a.set_physics_process(false)
	a.position = Vector2(400,470)
	b.position = Vector2(600,470)
	b.velocity = Vector2.ZERO
	b.facing = -1
	b.attack_left = 0.0
	b.attack_cd = 0.0
	b.dodge_left = 0.0
	b.dodge_cd = 0.0
	b.stun = 0.0
	b.statuses.clear()
	await ticks(game,2)
	check(b.position.x<490 and b.dodge_cd>0,"CPU Shade uses existing blink to close gap")
	check(b.position.x>a.position.x+44,"CPU Shade blink keeps safe separation")
	game.show_menu()
	await ticks(game,2)

func test_animation_recovery(game) -> void:
	for entry in game.catalog.roster:
		var id: String = entry["id"]
		game.selection = [1,roster_index(game,id),roster_index(game,"dune"),0]
		game.start_match()
		await ticks(game,25)
		var a = game.fighters[0]
		var b = game.fighters[1]
		b.set_physics_process(false)
		var strikes: Array = []
		a.strike.connect(func(who,heavy: bool): strikes.append([heavy,who.art.frame]))
		for n in range(4):
			a.position = Vector2(500,470)
			a.velocity = Vector2.ZERO
			b.position = Vector2(1050,470)
			a.facing = 1
			var action := "p1_light" if n%2==0 else "p1_heavy"
			Input.action_press(action)
			await ticks(game,2)
			Input.action_release(action)
			await ticks(game,12)
			if n==0:
				var before: float = a.attack_left
				var pose: int = a.art.frame
				var time_before: float = game.time_left
				game.toggle_pause()
				await ticks(game,4)
				check(a.attack_left==before and a.art.frame==pose and game.time_left==time_before,id+" attack pauses only with intentional pause")
				game.toggle_pause()
			await ticks(game,38)
			check(a.attack_left<=0 and a.art.animation==&"idle" and a.art.is_playing() and not game.get_tree().paused,id+" repeated attack returns to playing idle")
			check(strikes.size()==n+1,id+" repeated attack releases exactly once")
			var start_x: float = a.position.x
			Input.action_press("p1_right")
			await ticks(game,8)
			Input.action_release("p1_right")
			check(a.position.x>start_x+5 and a.art.animation==&"run",id+" movement resumes after attack")
			await ticks(game,8)
		game.show_menu()
		await ticks(game,2)
	game.selection = [1,roster_index(game,"meilin"),roster_index(game,"dune"),0]
	game.start_match()
	await ticks(game,25)
	var a = game.fighters[0]
	var b = game.fighters[1]
	a.position.x = 500
	b.position.x = 1000
	Input.action_press("p1_heavy")
	await ticks(game,2)
	Input.action_release("p1_heavy")
	a.receive_hit(1.0,1,false)
	check(a.attack_left==0.0 and a.art.animation==&"hit","Meilin interrupted heavy leaves attack pose")
	await ticks(game,60)
	check(a.art.animation==&"idle" and a.art.is_playing() and not game.get_tree().paused,"Meilin recovers from interrupted attack")
	game.show_menu()
	await ticks(game,2)

func test_graphics_quality(game) -> void:
	var quality = preload("res://scripts/graphics_quality.gd")
	var original: int = quality.preset
	for preset in range(3):
		game.set_graphics_quality(preset)
		check(quality.preset==preset and game.quality_option.selected==preset,"quality selection changes visual preset")
		game.selection = [1,roster_index(game,"meilin"),roster_index(game,"dune"),0]
		game.start_match()
		await ticks(game,25)
		var a = game.fighters[0]
		var b = game.fighters[1]
		a.set_physics_process(false)
		b.set_physics_process(false)
		a.position = Vector2(400,470)
		b.position = Vector2(600,470)
		a.facing = 1
		game.resolve_strike(a,false)
		await ticks(game,30)
		check(is_equal_approx(float(b.damage),7.0),"quality preset preserves projectile damage")
		check(game.get_tree().get_nodes_in_group("match_projectile").is_empty(),"quality preset preserves projectile retirement")
		game.show_menu()
		await ticks(game,2)
	game.set_graphics_quality(original)
	check(quality.preset==original,"quality restored after test")

func test_final_debug_state(game) -> void:
	game.selection = [1,roster_index(game,"meilin"),roster_index(game,"dune"),0]
	game.start_match()
	await ticks(game,25)
	var a = game.fighters[0]
	var b = game.fighters[1]
	a.position = Vector2(500,470)
	b.position = Vector2(950,470)
	b.set_physics_process(false)
	var released: Array = []
	a.strike.connect(func(who,heavy: bool): released.append(who.strike_active_tick and who.art.frame==who.attack_strike_frame(heavy)))
	check(a.status_label.text=="GALE READY","Gale readiness visible")
	Input.action_press("p1_light")
	await ticks(game,2)
	Input.action_release("p1_light")
	await ticks(game,18)
	check(released.size()==1 and released[0],"debug active indicator matches actual release tick")
	await ticks(game,2)
	check(not a.strike_active_tick,"debug indicator does not imply lingering hitbox")
	await ticks(game,30)
	check(a.status_label.text=="GALE READY" and a.art.animation==&"idle","readiness and animation restored")
	game.show_menu()
	await ticks(game,2)

# Synthetic keyboard events, not Input.action_press, in the actual desktop export.
func native_key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func test_native_keys(game) -> void:
	var prior := failures
	var start := checks
	game.selection = [1, roster_index(game,"rivet"), roster_index(game,"aegis"), 0]
	game.start_match()
	await ticks(game,20)
	var p1 = game.fighters[0]
	var p2 = game.fighters[1]
	check(not is_instance_valid(game.mobile_controls),"desktop no virtual stick")
	var x1: float = p1.position.x
	var x2: float = p2.position.x
	native_key(KEY_D,true)
	native_key(KEY_LEFT,true)
	var trace := {}
	for step in 22:
		await game.get_tree().physics_frame
		if p1.art.animation == &"run":
			trace[p1.art.frame] = true
	native_key(KEY_D,false)
	native_key(KEY_LEFT,false)
	check(p1.position.x>x1+10 and p2.position.x<x2-10,"D and Left move both players")
	check(trace.size()>=2,"Rivet animated run advances")
	await ticks(game,10)
	check(not Input.is_action_pressed("p1_right") and not Input.is_action_pressed("p2_left"),"movement release")
	native_key(KEY_F,true)
	native_key(KEY_K,true)
	await ticks(game,3)
	native_key(KEY_F,false)
	native_key(KEY_K,false)
	check(p1.art.animation==&"light_attack" and p2.art.animation==&"heavy_attack","F and K enter distinct attack clips")
	await ticks(game,55)
	check(p1.art.animation==&"idle" and p2.art.animation==&"idle","both recover to idle")
	native_key(KEY_W,true)
	await ticks(game,3)
	native_key(KEY_W,false)
	check(p1.velocity.y<0 and p1.art.animation==&"jump","W initiates animated jump")
	game.show_menu()
	await ticks(game,2)
	print("NATIVE_KEYBOARD platform=%s checks=%d failures=%d run_frames=%d" % [OS.get_name(),checks-start,failures-prior,trace.size()])
