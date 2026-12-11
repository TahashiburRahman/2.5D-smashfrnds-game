extends SceneTree
const Catalog = preload("res://scripts/catalog.gd")
var game
var failures := 0
var checks := 0
func _initialize() -> void:
	call_deferred("run")
func tick_for(n: int) -> void:
	for i in range(n):
		await physics_frame
		await process_frame
func check(value: bool,label: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(label)
func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await tick_for(1)
	for arena in range(Catalog.MAPS.size()):
		var map: Dictionary = Catalog.MAPS[arena]
		for side in range(2):
			for diff in range(3):
				game.selection=[1,0,0,arena]
				game.start_match()
				var bot=game.fighters[side]
				var target=game.fighters[1-side]
				var ledge: Vector3 = map["ledges"][side]
				var x := (ledge.x+ledge.y)*0.5
				bot.position=Vector2(x,ledge.z-15)
				target.position=Vector2(x,float(map["floor"].z)-15)
				await tick_for(25)
				check(bot.is_on_floor() and bot.position.y<float(map["floor"].z)-35.0,"first fighter landed on upper ledge")
				check(target.is_on_floor() and target.position.y>float(map["floor"].z)-8.0,"second fighter landed on lower floor")
				bot.bot_difficulty=diff
				bot.cpu=true
				var descended := false
				var used_platform_drop := false
				for frame in range(120):
					await tick_for(1)
					used_platform_drop = used_platform_drop or bot.drop_left>0.0
					if bot.position.y>float(map["floor"].z)-35.0:
						descended=true
						break
				check(descended and used_platform_drop,"bot can descend to reach lower rival {%s/%d/%d}"%[map["id"],side,diff])
				check(bot.respawn_epoch==0,"ledge drop not a fall-out")
	game.show_menu()
	await tick_for(55)
	game.queue_free()
	await process_frame
	print("CPU_LEDGE_DESCENT_RESULT checks=%d failures=%d" % [checks,failures])
	quit(0 if failures==0 else 1)
