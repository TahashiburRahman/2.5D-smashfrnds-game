extends SceneTree
var game
var checks := 0
var failures := 0
func _initialize() -> void:
	call_deferred("run")
func check(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(message)
func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.selection = [0, 0, 1, 0]
	game.start_match()
	await process_frame
	game.update_hud()
	for i in range(2):
		var name: Label = game.stats[i]
		var hp: Label = game.health_values[i]
		var bar: ProgressBar = game.health_bars[i]
		var card: Panel = bar.get_parent()
		check(hp.text == "100 HP" and bar.value == 100.0,"full health shown as text and bar")
		check(card.get_global_rect().encloses(name.get_global_rect()) and card.get_global_rect().encloses(hp.get_global_rect()) and card.get_global_rect().encloses(bar.get_global_rect()),"health UI within card")
		check(not name.get_global_rect().intersects(hp.get_global_rect()) and not hp.get_global_rect().intersects(bar.get_global_rect()),"identity, number and bar don't overlap")
		var name_color := name.get_theme_color("font_color")
		game.fighters[i].damage = 75.0
		game.update_hud()
		check(hp.text == "25 HP" and bar.value == 25.0,"low health stays readable")
		check(hp.get_theme_color("font_color") == Color("ff987d") and name.get_theme_color("font_color") == name_color,"only HP tint changes while name stays legible")
	for fighter in game.catalog.roster:
		for i in range(2):
			var name: Label = game.stats[i]
			var hp: Label = game.health_values[i]
			game.fighters[i].fighter_name = str(fighter["name"])
			game.fighters[i].damage = 0.0
			game.update_hud()
			check(name.get_global_rect().end.x<=hp.get_global_rect().position.x, "fighter name and full HP fit: "+name.text)
	game.show_menu()
	await process_frame
	check(game.health_values.is_empty(), "cleans up references")
	print("SMASHFRNDS_HEALTH_HUD_RESULT checks=%d failures=%d" % [checks,failures])
	game.queue_free()
	await process_frame
	quit(0 if failures == 0 else 1)
