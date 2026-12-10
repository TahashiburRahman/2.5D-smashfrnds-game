extends SceneTree
const Fighter = preload("res://scripts/fighter.gd")
const Difficulty = preload("res://scripts/cpu_difficulty.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run_tests")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func run_tests() -> void:
	check(Difficulty.think_interval(Difficulty.Level.HARD, 0.5) < Difficulty.think_interval(Difficulty.Level.NORMAL, 0.5), "Hard reacts sooner than Normal")
	check(Difficulty.think_interval(Difficulty.Level.NORMAL, 0.5) < Difficulty.think_interval(Difficulty.Level.EASY, 0.5), "Normal reacts sooner than Easy")
	check(is_equal_approx(Difficulty.think_interval(Difficulty.Level.NORMAL, 0.5), 0.27), "Normal retains reaction cadence")
	var f = Fighter.new()
	var opponent = Fighter.new()
	f.opponent = opponent
	f.position = Vector2(100, 480)
	f.floor_y = 470
	f.velocity.y = 100
	f.jumps = 1
	f.bot_tick = 0.31
	check(f.bot_controls() == 1.0 and f.bot_jump, "recent attack thinking does not prevent left-edge recovery")
	check(f.bot_controls() == 1.0 and not f.bot_jump, "recovery jump has its own cooldown")
	f.position.x = 1180
	f.bot_recovery_tick = 0.0
	f.stun = 0.2
	check(f.bot_controls() == -1.0 and not f.bot_jump, "stunned bot does not spend recovery")
	f.stun = 0.0
	check(f.bot_controls() == -1.0 and f.bot_jump, "bot can recover after stun ends")
	f.free()
	opponent.free()

	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	check(game.cpu_difficulty_option.selected == Difficulty.Level.NORMAL, "character select defaults to Normal")
	var has_local_mode: bool = game.mode.item_count > 1
	if has_local_mode:
		game.mode.select(1)
		game.mode.item_selected.emit(1)
		check(game.cpu_difficulty_option.disabled, "local multiplayer disables CPU setting")
		game.mode.select(0)
		game.mode.item_selected.emit(0)
		check(not game.cpu_difficulty_option.disabled, "returning to CPU enables setting")
	game.cpu_difficulty_option.select(Difficulty.Level.EASY)
	game.cpu_difficulty_option.item_selected.emit(Difficulty.Level.EASY)
	game.start_selected()
	await process_frame
	var cpu = game.fighters[1]
	var human = game.fighters[0]
	check(cpu.cpu and cpu.bot_difficulty == Difficulty.Level.EASY, "early menu choice reaches CPU")
	check(not human.cpu and human.bot_difficulty == Difficulty.Level.NORMAL, "human fighter does not receive CPU preset")
	cpu.position = Vector2(600, cpu.floor_y)
	human.position = cpu.position + Vector2(70, 0)
	human.attack_left = 0.3
	cpu.bot_tick = 0.3
	cpu.bot_controls()
	check(not cpu.bot_guard, "Easy does not instantly guard between decisions")
	cpu.bot_difficulty = Difficulty.Level.HARD
	cpu.bot_controls()
	check(cpu.bot_guard, "Hard guards the same visible attack")
	var easy_normal_profile: Dictionary = cpu.profile.duplicate(true)
	game.start_match()
	check(game.fighters[1].bot_difficulty == Difficulty.Level.EASY, "rematch keeps selected CPU level")
	game.cpu_difficulty = Difficulty.Level.HARD
	game.start_match()
	check(game.fighters[1].bot_difficulty == Difficulty.Level.HARD and game.fighters[1].profile == easy_normal_profile and game.fighters[1].health() == 100.0, "Hard changes policy, not combat stats")
	if has_local_mode:
		game.selection[0] = 1
		game.start_match()
		check(not game.fighters[0].cpu and not game.fighters[1].cpu, "local match remains two human fighters")
	game.queue_free()
	await process_frame
	print("SMASHFRNDS_CPU_DIFFICULTY_RESULT checks=%d failures=%d" % [checks, failures])
	quit(1 if failures else 0)
