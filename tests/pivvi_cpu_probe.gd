extends "res://tests/cpu_taal_410_probe.gd"

func run() -> void:
	var game = Match.new()
	root.add_child(game)
	await process_frame
	game.mode.select(0)
	game.pick1.select(3)
	game.pick2.select(preload("res://scripts/roster_manifest.gd").IDS.find("pivvi"))
	game.pickmap.select(0)
	game.start_selected()
	var bot = game.fighters[1]
	var rival = game.fighters[0]
	check(bot.cpu and bot.fighter_id=="pivvi" and rival.fighter_id=="dune","Pivvi vs Dune")
	for i in range(90):
		await physics_frame
		if bot.is_on_floor() and rival.is_on_floor(): break
	check(bot.is_on_floor(),"grounded")
	bot.position.x = 640
	rival.position = bot.position - Vector2(62,0)
	bot.bot_difficulty = 1
	bot.attack_cd = 0.0
	bot.attack_left = 0.0
	bot.stun = 0.0
	bot.dodge_left = 0.0
	bot.dodge_cd = 0.0
	bot.bot_tick = 4.0/60.0
	rival.attack_left = 0.12
	rival.attack_fired = true
	bot.bot_controls()
	check(bot.bot_light and not bot.bot_heavy,"near-decision Upstep")
	rival.attack_fired = false
	rival.attack_elapsed = 0.04
	bot.bot_tick = 0.0
	bot.bot_controls()
	check((bot.bot_light or bot.bot_heavy) and not bot.bot_guard,"no instant read")
	rival.attack_elapsed = 0.07
	bot.bot_tick = 0.0
	bot.bot_controls()
	check(not bot.bot_light and bot.bot_guard,"wait out committed swing")
	rival.attack_fired = true
	bot.bot_tick = 5.0/60.0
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
	rival.position.x = 380 # Outside generic approach-dash distance.
	var shot = Shot.new()
	bot.get_parent().add_child(shot)
	shot.setup(rival,bot,rival.profile["light"],false,Callable())
	shot.position.x = 510 # The shot has advanced into the dodge window.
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
	check(not bot.bot_dodge and not bot.bot_jump,"ignore high shots")
	shot.retire()
	rival.position.x = 540
	bot.bot_tick = 0.0
	bot.bot_controls()
	check(bot.bot_heavy and not bot.bot_light,"same deck at 100 px still sweeps")
	rival.position.y -= 25.0
	bot.bot_tick = 0.0
	bot.bot_controls()
	check(not bot.bot_heavy,"raised opponent never triggers sweep")
	rival.position.y += 25.0
	rival.attack_left = 0.15
	rival.attack_fired = false
	rival.attack_elapsed = 0.09
	bot.bot_tick = 0.0
	bot.bot_controls()
	check(bot.bot_guard and not bot.bot_heavy,"committed windup at edge of sweep")
	game.queue_free()
	await process_frame
	print("PIVVI_CPU_RESULT checks=%d failures=%d" % [checks,failures])
	quit(int(failures>0))
