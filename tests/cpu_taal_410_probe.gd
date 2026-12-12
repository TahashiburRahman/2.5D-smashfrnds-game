extends SceneTree

const Match = preload("res://scripts/standard_game.gd")
const Shot = preload("res://scripts/projectile.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(value: bool,label: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(label)

func run() -> void:
	var game = Match.new()
	root.add_child(game)
	await process_frame
	game.mode.select(0)
	game.pick1.select(3)
	game.pick2.select(10)
	game.pickmap.select(0)
	game.start_selected()
	var bot = game.fighters[1]
	var rival = game.fighters[0]
	check(bot.cpu and bot.fighter_id=="taal" and rival.fighter_id=="dune","Taal vs Dune")
	for i in range(90):
		await physics_frame
		if bot.is_on_floor(): break
	check(bot.is_on_floor(),"grounded")
	bot.position.x = 640
	rival.position = bot.position - Vector2(75,0)
	bot.bot_difficulty = 1
	bot.attack_cd = 0.0
	bot.attack_left = 0.0
	bot.stun = 0.0
	bot.dodge_left = 0.0
	bot.dodge_cd = 0.0
	bot.beat_phase = 0.5
	bot.bot_tick = 0.04
	rival.attack_left = 0.12
	rival.attack_fired = true
	bot.bot_controls()
	check(bot.bot_light and not bot.bot_heavy,"answer spent strike")
	rival.attack_fired = false
	bot.beat_phase = 0.0
	rival.attack_elapsed = 0.06
	bot.bot_controls()
	check(bot.bot_heavy and not bot.bot_guard,"no instant read")
	rival.attack_elapsed = 0.07
	bot.bot_controls()
	check(not bot.bot_heavy and bot.bot_guard,"wait out a committed swing")
	rival.attack_fired = true
	bot.beat_phase = 0.50
	bot.bot_tick = 0.10
	bot.bot_controls()
	check(not bot.bot_light,"no early counter outside decision window")
	bot.bot_tick = 0.04
	bot.beat_phase = 0.0
	bot.bot_controls()
	check(bot.bot_heavy and not bot.bot_light,"timed heavy remains first choice")
	bot.beat_phase = 0.50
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
	game.queue_free()
	await process_frame
	print("TAAL_CPU_RESULT checks=%d failures=%d" % [checks,failures])
	quit(int(failures>0))
