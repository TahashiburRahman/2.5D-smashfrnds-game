extends RefCounted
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
	check(game.catalog.problems.is_empty(),"catalog initializes")
	if not game.catalog.problems.is_empty():
		return 1
	check(game.catalog.roster.size()==10,"ten roster entries")
	for c in game.catalog.roster:
		var frames: SpriteFrames = game.catalog.frames_for(c["id"])
		check(frames.get_animation_names().size()==10,str(c["id"])+" animation clips")
		check(frames.get_frame_count("run")==4,str(c["id"])+" running poses")
	for i in range(3):
		game.selection = [1,0,1,i]
		game.start_match()
		await ticks(game,25)
		check(game.fighters.size()==2,"two fighters on stage %d" % i)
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
		var low_power: float = b.velocity.x
		check(low_power>0,"knockback away")
		b.invuln = 0
		b.damage = 100.0
		game.resolve_strike(a,false)
		check(b.velocity.x>low_power,"percent increases knockback")
		b.invuln = 0
		b.damage = 0
		b.guard = true
		b.facing = -1
		game.resolve_strike(a,true)
		check(is_equal_approx(b.damage,4.0),"front block reduces heavy damage")
		b.invuln = 0.2
		game.resolve_strike(a,true)
		check(is_equal_approx(b.damage,4.0),"invulnerability ignores hits")
		b.lose_stock()
		check(b.stocks==2 and b.damage==0.0 and b.invuln>0,"stock reset and protection")
		game.toggle_pause()
		var time_at_pause: float = game.time_left
		var pos_at_pause: Vector2 = a.position
		for frame in range(4):
			await game.get_tree().process_frame
		check(is_equal_approx(game.time_left,time_at_pause) and a.position==pos_at_pause,"pause freezes timer and movement")
		game.toggle_pause()
		game.time_left = 0
		await game.get_tree().process_frame
		await game.get_tree().process_frame
		check(game.ended,"timeout ends match")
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
	game.show_menu()
	await game.get_tree().process_frame
	check(game.fighters.is_empty() and not game.running,"menu clears match")
	print("SMASHFRNDS_SMOKE_RESULT checks=%d failures=%d" % [checks,failures])
	return 0 if failures==0 else 1
