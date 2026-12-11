extends SceneTree

var game
var failures := 0
var rounds := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, detail: String) -> void:
	if not ok:
		failures += 1
		push_error("AUDIT FAIL " + detail)

func ticks(count: int) -> void:
	for frame in range(count):
		await physics_frame

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await ticks(8)
	if game.catalog.roster.size() != 11 or not game.catalog.problems.is_empty():
		push_error("Expected the production eleven-fighter roster")
		quit(1)
		return
	for arena in range(5):
		for first in range(11):
			for second in range(11):
				var label := "%d/%d arena=%d" % [first, second, arena]
				seed(44000 + arena * 1000 + first * 33 + second)
				game.selection = [1, first, second, arena]
				game.start_match()
				await ticks(2)
				check(game.running and game.fighters.size() == 2, label + " starts two-player")
				if game.fighters.size() != 2:
					game.show_menu()
					await ticks(2)
					continue
				var left = game.fighters[0]
				var right = game.fighters[1]
				check(left.fighter_id == game.catalog.roster[first]["id"] and right.fighter_id == game.catalog.roster[second]["id"], label + " selected roster IDs load")
				check(absf(float(game.time_left) - 180.0) < 3.0, label + " resets timer")
				check(left.health() == 100 and right.health() == 100, label + " resets health")
				left.cpu = true
				right.cpu = true
				await ticks(180)
				for fighter in game.fighters:
					check(fighter.position.is_finite() and fighter.velocity.is_finite(), label + " finite movement")
					check(is_finite(float(fighter.health())) and fighter.health() >= 0 and fighter.health() <= 100, label + " finite HP bounds")
				game.show_menu()
				await ticks(2)
				check(game.fighters.is_empty() and get_nodes_in_group("match_projectile").is_empty(), label + " clears participants/projectiles")
				rounds += 1
		print("CROSS_AUDIT_ARENA index=%d rounds=%d failures=%d" % [arena, rounds, failures])
	print("CROSS_AUDIT_RESULT rounds=%d failures=%d" % [rounds, failures])
	game.queue_free()
	await process_frame
	quit(0 if failures == 0 and rounds == 605 else 1)
