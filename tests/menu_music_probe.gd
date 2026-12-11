extends SceneTree

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	var args := OS.get_cmdline_user_args()
	if "--smashfrnds-menu-music" not in args:
		check(game.menu != null and game.menu_music == null, "ordinary launch has no music player")
	else:
		var music: AudioStreamPlayer = game.menu_music
		check(music != null and music.playing, "opted-in fighter selection plays music")
		if music != null:
			var stream: AudioStreamOggVorbis = music.stream
			check(stream.loop and is_equal_approx(stream.loop_offset, 0.0), "native loop starts at zero")
			check(absf(stream.get_length() - 17.142854) < 0.0001, "duration retained after import")
			music.seek(stream.get_length() - 0.12)
			await create_timer(0.45).timeout
			check(music.playing and music.get_playback_position() < 1.5, "native playback wraps and keeps playing")
			if "--smashfrnds-fighter-dialogue" in args:
				var dialogue = game.fighter_dialogue
				dialogue.arm_audio()
				var fighter: Dictionary = game.catalog.roster[0]
				check(dialogue.present("select", fighter["id"], fighter["name"]), "selection caption opens")
				check(dialogue.voice.stream != null, "selection has a real voice stream")
				await process_frame
				await process_frame
				check(music.volume_db == -14.0, "music ducks during voiced caption")
				await dialogue.hide_timer.timeout
				await process_frame
				await process_frame
				check(music.playing and music.volume_db == 0.0, "music restores after caption expiry")
			if "--smashfrnds-lan-preview" in args:
				game.lan.open_lobby()
				await process_frame
				await process_frame
				check(not music.playing, "LAN lobby does not play music")
				game.show_menu()
				await process_frame
				await process_frame
				check(music.playing, "returning from LAN restarts music")
			if "--smashfrnds-arcade-night" in args:
				game.arcade.open()
				await process_frame
				await process_frame
				check(not music.playing, "arcade registration does not play music")
				game.show_menu()
				await process_frame
				await process_frame
				check(music.playing, "returning from arcade restarts music")
			game.start_selected()
			check(not music.playing, "music stops synchronously at the play transition")
			await process_frame
			await process_frame
			check(game.running and not music.playing, "no music in match")
			game.show_menu()
			await process_frame
			await process_frame
			check(not game.running and music.playing, "return to fighter selection restarts music")
	game.stop_menu_music()
	game.lan = null
	game.queue_free()
	await create_timer(0.10).timeout
	await process_frame
	print("SMASHFRNDS_MENU_MUSIC_RESULT checks=%d failures=%d" % [checks, failures])
	quit(1 if failures else 0)
