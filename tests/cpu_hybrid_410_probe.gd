extends "res://tests/cpu_taal_410_probe.gd"

func run() -> void:
	var game = Match.new()
	root.add_child(game)
	await process_frame
	for index in [1, 6, 7, 9]:
		game.show_menu()
		game.mode.select(0)
		game.pick1.select(2)
		game.pick2.select(index)
		game.pickmap.select(0)
		game.start_selected()
		var bot = game.fighters[1]
		var rival = game.fighters[0]
		for i in range(90):
			await physics_frame
			if bot.is_on_floor(): break
		check(bot.is_on_floor() and bot.cpu and rival.fighter_id=="aegis", "grounded vs Aegis")
		bot.position.x = 640
		rival.position = bot.position - Vector2(248,0)
		bot.bot_difficulty = 1
		bot.attack_cd = 0.0
		bot.attack_left = 0.0
		bot.stun = 0.0
		bot.dodge_left = 0.0
		bot.dodge_cd = 1.0
		bot.bot_tick = 0.0
		rival.reflect_cd = 0.0
		rival.reflect_left = 0.0
		check(bot.bot_controls()<0 and not bot.bot_light,"avoid feeding a ready reflect")
		rival.position.x = 565
		bot.bot_tick = 0.0
		bot.bot_controls()
		check(bot.bot_heavy and not bot.bot_light,"close with heavy vs reflect")
		rival.position.x = 392
		rival.reflect_cd = 1.0
		bot.bot_tick = 0.0
		bot.bot_controls()
		check(bot.bot_light and not bot.bot_heavy,"resume projectile on cooldown")
		rival.reflect_cd = 0.0
		bot.bot_difficulty = 0
		bot.bot_tick = 0.0
		bot.bot_controls()
		check(bot.bot_light,"Easy does not read reflect")
	for index in [1, 3, 6, 7, 9]:
		game.show_menu()
		game.mode.select(0)
		game.pick1.select(0)
		game.pick2.select(index)
		game.pickmap.select(0)
		game.start_selected()
		var bot = game.fighters[1]
		var rival = game.fighters[0]
		for i in range(90):
			await physics_frame
			if bot.is_on_floor(): break
		check(bot.is_on_floor() and bot.cpu and rival.fighter_id=="blaze", "grounded vs Blaze")
		bot.position.x = 640
		rival.position = bot.position - Vector2(125,0)
		bot.bot_difficulty = 1
		bot.attack_cd = 0.0
		bot.attack_left = 0.0
		bot.stun = 0.0
		bot.dodge_left = 0.0
		bot.dodge_cd = 1.0
		bot.bot_tick = 0.15
		rival.rush_ready = true
		rival.dodge_left = 0.15
		rival.facing = 1
		bot.bot_controls()
		check(bot.bot_guard==(index in [1,6,7]),"only eligible hybrids read a committed rush")
		rival.facing = -1
		bot.bot_controls()
		check(not bot.bot_guard,"ignore retreating rush")
		rival.facing = 1
		bot.bot_difficulty=0
		bot.bot_controls()
		check(not bot.bot_guard,"Easy keeps normal decisions")
	game.queue_free()
	await process_frame
	print("HYBRID_CPU_RESULT checks=%d failures=%d" % [checks,failures])
	quit(int(failures>0))
