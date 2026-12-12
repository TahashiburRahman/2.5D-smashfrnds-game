extends SceneTree
## Source and in-game loading verification. Does not emulate a platform launcher.
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, reason: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(reason)

func run() -> void:
	var boot: String = ProjectSettings.get_setting("application/boot_splash/image", "")
	check(ProjectSettings.get_setting("application/boot_splash/show_image", false), "engine boot logo is enabled")
	check(boot == "res://assets/ui/boot_illustration.png", "illustrated banner replaces default boot image")
	var raw_png := Image.new()
	var decode := raw_png.load_png_from_buffer(FileAccess.get_file_as_bytes(boot))
	check(decode == OK and raw_png.get_size() == Vector2i(1280, 720), "engine can decode boot PNG")
	var boot_ms := int(ProjectSettings.get_setting("application/boot_splash/minimum_display_time", 0))
	check(boot_ms >= 500 and boot_ms <= 900, "boot logo is visible on a fast cold start without a long hold")

	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	check(is_instance_valid(game.menu) and not game.running, "entry scene opens fighter menu")
	var fight := game.menu.find_child("FightAction",true,false) as Button
	var options := game.menu.find_child("MatchOptionsToggle",true,false) as Button
	var details := game.menu.find_child("MatchOptionsDetails",true,false) as Control
	fight.grab_focus()
	check(root.gui_get_focus_owner() == fight, "Fight owns keyboard focus before loading")
	game.show_loading()
	await process_frame
	var loading: Control = game.loading_screen
	var art: Control = loading.get_node_or_null("MatchLoadingComposition")
	check(loading.mouse_filter == Control.MOUSE_FILTER_STOP and is_instance_valid(art), "loading owns a centered composition and blocks menu presses")
	check(loading.get_child(0).anchor_right == 1.0 and loading.get_child(0).anchor_bottom == 1.0, "backdrop covers expanded mobile viewport")
	check(art != null and art.size.is_equal_approx(Vector2(1280, 720)) and art.anchor_left == 0.5, "authored composition stays centered at original aspect")
	check(game.loading_portraits == 20 and game.catalog.roster.size() == 20 and game.arena_pool.size() == 5 and art.get_child(0).texture.resource_path == "res://assets/ui/loading_roster.webp", "match loading uses the 20-fighter illustrated banner")
	var lane := art.get_node_or_null("MatchLoadingLane") as Control
	check(lane != null and lane.clip_contents and is_instance_valid(lane.get_node_or_null("LoadingTitanDash")), "Titan is confined to an isolated match-loading strip")
	check(not game.menu.is_visible_in_tree(), "loading hides otherwise live menu controls")
	for state in [true,false]:
		var tab := InputEventAction.new()
		tab.action = &"ui_focus_next"
		tab.pressed = state
		root.push_input(tab,true)
		await process_frame
	check(root.gui_get_focus_owner() == null, "Tab cannot focus a covered menu button")
	for state in [true,false]:
		var mouse := InputEventMouseButton.new()
		mouse.position = options.get_global_transform_with_canvas()*(options.size*0.5)
		mouse.button_index = MOUSE_BUTTON_LEFT
		mouse.pressed = state
		root.push_input(mouse,true)
		await process_frame
	check(not details.visible, "clicking through the loading screen cannot open match options")
	game.show_menu()
	await process_frame
	check(game.loading_screen == null and is_instance_valid(game.menu), "leaving cancels old loading overlay")
	check(root.gui_get_focus_owner() == game.menu.find_child("EditPlayerOne",true,false), "returning to the menu restores initial keyboard focus")
	game.start_selected()
	for i in range(70):
		if game.running:
			break
		await process_frame
	check(game.running and not game.match_loading and game.loading_screen == null, "Fight completes loading and starts a real match")
	game.queue_free()
	await process_frame
	print("SMASHFRNDS_STARTUP_BRANDING_RESULT checks=%d failures=%d" % [checks, failures])
	quit(1 if failures else 0)
