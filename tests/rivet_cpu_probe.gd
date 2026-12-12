extends "res://tests/cpu_taal_410_probe.gd"

const G = preload("res://scripts/combat_geometry.gd")
const Paths = preload("res://scripts/projectile_system.gd")

func capture_lift(f,heavy,game,blocked: bool) -> void:
	check(heavy and G.melee_hits(f.position,f.facing,f.opponent.position,f.profile.heavy),"enemy inside Lift Jack shape")
	var clear := Paths.path_clear(f.position+G.BODY_CENTER,f.opponent.position+G.BODY_CENTER,0.0,game.projectile_platforms)
	print("LIFT PATH ",f.position," to ",f.opponent.position," facing ",f.facing," clear ",clear," HP ",f.opponent.health())
	check(clear!=blocked,"solid platform decides whether an in-range hit lands")

func run() -> void:
	var game = Match.new()
	root.add_child(game)
	await process_frame
	game.mode.select(0)
	game.pick1.select(3)
	game.pick2.select(preload("res://scripts/roster_manifest.gd").IDS.find("rivet"))
	game.pickmap.select(0)
	game.start_selected()
	var bot = game.fighters[1]
	var rival = game.fighters[0]
	check(bot.cpu and bot.fighter_id=="rivet" and rival.fighter_id=="dune","Rivet vs Dune")
	for i in range(90):
		await physics_frame
		if bot.is_on_floor() and rival.is_on_floor(): break
	check(bot.is_on_floor(),"grounded")
	bot.position.x = 640
	rival.position = bot.position - Vector2(75,0)
	bot.bot_difficulty = 1
	bot.attack_cd = 0.0
	bot.attack_left = 0.0
	bot.stun = 0.0
	bot.dodge_left = 0.0
	bot.dodge_cd = 0.0
	bot.bot_tick = 0.03
	rival.attack_left = 0.12
	rival.attack_fired = true
	bot.bot_controls()
	check(bot.bot_light and not bot.bot_heavy,"near-decision Bolt Check")
	rival.attack_fired = false
	rival.attack_elapsed = 0.04
	bot.bot_tick = 0.0
	bot.bot_controls()
	check(bot.bot_light and not bot.bot_guard,"no instant read")
	rival.attack_elapsed = 0.07
	bot.bot_tick = 0.0
	bot.bot_controls()
	check(not bot.bot_light and bot.bot_guard,"wait out committed swing")
	rival.attack_fired = true
	bot.bot_tick = 0.10
	bot.bot_controls()
	check(not bot.bot_light,"no early counter outside decision window")
	bot.bot_tick = 0.03
	bot.attack_cd = 0.25
	bot.bot_controls()
	check(not bot.bot_light,"recovery still applies")
	bot.attack_cd = 0.0
	bot.bot_difficulty = 0
	bot.bot_controls()
	check(not bot.bot_light,"Easy follows original cadence")
	bot.bot_difficulty = 1
	rival.attack_left = 0.0
	rival.facing = 1
	rival.position.x = 480
	var shot = Shot.new()
	bot.get_parent().add_child(shot)
	shot.setup(rival,bot,rival.profile["light"],false,Callable())
	bot.bot_controls()
	check(bot.bot_dodge and not bot.bot_jump and bot.facing==-1,"slip incoming shot")
	bot.dodge_cd = 1.0
	bot.bot_controls()
	check(not bot.bot_dodge and bot.bot_jump,"cooldown falls back to jump")
	bot.bot_difficulty = 0
	bot.dodge_cd = 0.0
	bot.bot_controls()
	check(not bot.bot_dodge,"no Easy auto-dodge")
	bot.bot_difficulty = 1
	shot.position.y -= 160
	bot.bot_controls()
	check(not bot.bot_dodge,"ignore high shots")
	shot.retire()
	# Use a real jump, with no regular decision due during its first 18 frames.
	for setup in [[640,-1,false],[640,1,false],[902,-1,false],[902,1,true],[378,1,false],[378,-1,true]]:
		var sign_x: int = setup[1]
		var blocked: bool = setup[2]
		game.start_match()
		bot = game.fighters[1]
		rival = game.fighters[0]
		bot.bot_tick = 1.0
		for i in range(90):
			await physics_frame
			if bot.is_on_floor() and rival.is_on_floor(): break
		bot.position.x = setup[0]
		bot.strike.connect(capture_lift.bind(game,blocked))
		rival.position = bot.position+Vector2(51*sign_x,0)
		bot.velocity = Vector2.ZERO
		bot.bot_tick = 0.31
		Input.action_press("p1_jump")
		await physics_frame
		Input.action_release("p1_jump")
		for i in range(5): await physics_frame
		check(bot.is_on_floor() and bot.attack_heavy and bot.attack_left>0 and not bot.attack_fired,"visible jump starts grounded tell")
		check(rival.health()==100 and bot.invuln==0,"no early hit or free armor")
		for i in range(11): await physics_frame
		print("LIFT ",sign_x," ",bot.attack_fired," ",bot.position," ",rival.position," ",bot.facing," ",rival.health()," ",rival.is_on_floor())
		check(bot.attack_fired and rival.health()==(100 if blocked else 83) and not rival.is_on_floor(),"uppercut lands once only in clear space")
	game.queue_free()
	await process_frame
	print("RIVET_CPU_RESULT checks=%d failures=%d" % [checks,failures])
	quit(int(failures>0))

