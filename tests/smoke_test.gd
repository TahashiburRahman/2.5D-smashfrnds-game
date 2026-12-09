extends SceneTree
## Run after the editor imports all assets.
var failures := 0
func check(condition: bool, description: String) -> void:
	if condition:
		print("PASS: ",description)
	else:
		failures += 1
		push_error("FAIL: "+description)

func _initialize() -> void:
	call_deferred("run_tests")

func run_tests() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	check(game.catalog.problems.is_empty(),"catalog initializes")
	if not game.catalog.problems.is_empty():
		quit(1)
		return
	for c in game.catalog.roster:
		var frames: SpriteFrames = game.catalog.frames_for(c["id"])
		check(frames.get_animation_names().size()==10,c["id"]+" animation clips")
	for i in range(3):
		game.selection = [1,0,1,i]
		game.start_match()
		await process_frame
		check(game.fighters.size()==2,"two fighters on map %d" % i)
		for frame in range(20):
			await physics_frame
		var a = game.fighters[0]
		var b = game.fighters[1]
		check(a.is_on_floor() and b.is_on_floor(),"spawn on floor map %d" % i)
		a.position = b.position-Vector2(60,0)
		a.facing = 1
		game.resolve_strike(a,false)
		check(is_equal_approx(b.damage,8.0),"light attack damage")
		check(b.velocity.x>0,"knockback away")
		b.lose_stock()
		check(b.stocks==2 and b.damage==0.0,"stock reset")
		game.time_left = 0
		await process_frame
		await process_frame
		check(game.ended,"timeout ends match")
	game.queue_free()
	print("Smoke test failures: ",failures)
	quit(0 if failures==0 else 1)
