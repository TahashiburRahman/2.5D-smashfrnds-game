extends "res://tests/joystick_probe.gd"

func key(code: Key, down: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.keycode = code
	event.pressed = down
	Input.parse_input_event(event)
	for frame in range(4):
		await physics_frame

func run() -> void:
	for platform in ["Android","iOS","Windows","macOS"]:
		var game := Phone.new()
		game.platform = platform
		var path := game.mobile_settings_path()
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		root.add_child(game)
		await process_frame
		game.selection = [0,0,1,0]
		game.start_match()
		await process_frame
		if platform in ["Android","iOS"]:
			var pad := game.mobile_controls
			check(pad.active and pad.joystick and pad.targets == Controls.STICK_BUTTONS,platform+" fresh stick")
			var cfg := ConfigFile.new()
			cfg.set_value("touch","mirrored",true)
			cfg.save(path)
			game.load_mobile_settings()
			check(game.mobile_joystick and game.mobile_mirrored,platform+" legacy save")
			for value in [false,true,"invalid"]:
				cfg.set_value("touch","joystick",value)
				cfg.save(path)
				game.load_mobile_settings()
				check(game.mobile_joystick == (value if value is bool else true),platform+" saved preference "+str(value))
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
		else:
			check(not is_instance_valid(game.mobile_controls) and not is_instance_valid(game.mobile_ui),platform+" no touch controls")
			check(is_instance_valid(game.guide_button) and game.guide_button.visible,platform+" guide")
			var before := game.guide_open
			await key(KEY_P,true)
			await key(KEY_P,false)
			check(before != game.guide_open,platform+" guide shortcut")
			var x: float = game.fighters[0].position.x
			await key(KEY_D,true)
			check(game.fighters[0].position.x>x,platform+" keyboard movement")
			await key(KEY_D,false)
		game.clear_match()
		game.queue_free()
		await process_frame
	print("PLATFORM_DEFAULT checks=",checks," failures=",failures)
	quit(1 if failures else 0)
