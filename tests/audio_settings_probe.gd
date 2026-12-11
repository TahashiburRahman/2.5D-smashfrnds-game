extends SceneTree
## End-to-end menu and offline Pause on a simulated notched Android display.
const Platform = preload("res://scripts/mobile_platform.gd")

class Phone extends "res://scripts/standard_game.gd":
	func runtime_platform() -> String:
		return "Android"
	func dialogue_preview_enabled() -> bool:
		return true
	func mobile_safe_area(view_size: Vector2) -> Rect2:
		return Platform.safe_area_in_viewport(view_size,get_window().size,Rect2i(40,8,693,310))

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func verify(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(description)

func control_rect(control: Control) -> Rect2:
	var t := control.get_global_transform_with_canvas()
	var origin: Vector2 = t * Vector2.ZERO
	return Rect2(origin,t * control.size - origin)

func tap(control: Control, x: float = 0.5) -> void:
	var rect := control_rect(control)
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.position = rect.position + rect.size*Vector2(x,0.5)
	mouse.pressed = true
	root.push_input(mouse,true)
	mouse.pressed = false
	root.push_input(mouse,true)

func run() -> void:
	root.size = Vector2i(740,333)
	var path := "user://smashfrnds-probe-audio-%s.cfg" % Time.get_ticks_usec()
	set_meta(&"smashfrnds_open_setup",true)
	var game := Phone.new()
	game.audio_mix.preferences_path = path
	root.add_child(game)
	await process_frame
	verify(game.menu.name==&"ModeMapSetup","guided setup loaded")
	var audio := game.menu.find_child("SetupAudioSettings",true,false) as Button
	verify(audio != null and game.mobile_safe_rect.encloses(control_rect(audio)),"setup Audio is visible inside notch")
	tap(audio)
	await process_frame
	verify(is_instance_valid(game.audio_panel) and not game.menu.visible,"real setup tap opens modal")
	var master := game.audio_panel.find_child("MasterVolume",true,false) as HSlider
	var music := game.audio_panel.find_child("MusicVolume",true,false) as HSlider
	var sfx := game.audio_panel.find_child("SFXVolume",true,false) as HSlider
	var menu_song := game.audio_panel.find_child("MenuMusicToggle",true,false) as Button
	var done := game.audio_panel.find_child("CloseAudioSettings",true,false) as Button
	for control: Control in [master,music,sfx,menu_song,done]:
		verify(game.mobile_safe_rect.encloses(control_rect(control)),"%s inside safe area" % control.name)
	verify(master.value==100 and music.value==100 and sfx.value==100 and not menu_song.button_pressed,"unchanged default sound")
	tap(music,0.35)
	verify(music.value>15 and music.value<55,"real tap changes Music live")
	verify(is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(&"Music")),linear_to_db(music.value/100.0)),"Music bus reacts immediately")
	master.value = 0
	sfx.value = 62
	verify(AudioServer.is_bus_mute(AudioServer.get_bus_index(&"Master")),"Master zero mutes downstream audio")
	verify(not AudioServer.is_bus_mute(AudioServer.get_bus_index(&"SFX")) and is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(&"SFX")),linear_to_db(0.62)),"SFX remains independent")
	verify(game.fighter_dialogue.voice.bus==&"SFX","voice routed to SFX")
	tap(menu_song)
	await process_frame
	verify(is_instance_valid(game.menu_music) and game.menu_music.bus==&"Music" and game.audio_mix.menu_music_enabled,"menu song explicitly enabled on Music bus")
	tap(done)
	await process_frame
	verify(game.menu.visible and not is_instance_valid(game.audio_panel),"Done restores setup")
	var restored = game.AudioMix.new()
	restored.preferences_path = path
	restored.load_preferences()
	verify(restored.levels[&"Master"]==0 and restored.levels[&"SFX"]==62 and restored.menu_music_enabled,"config reload retains changes")
	tap(game.menu.find_child("SetupReady",true,false))
	await process_frame
	var picker_audio := game.menu.find_child("MenuAudioSettings",true,false) as Button
	var taal := game.menu.find_child("FeaturedTaal",true,false) as Button
	var controls := game.menu.find_child("MenuTouchSettings",true,false) as Button
	verify(not control_rect(picker_audio).intersects(control_rect(taal)) and not control_rect(picker_audio).intersects(control_rect(controls)),"picker Audio does not overlap Taal or Controls")
	tap(picker_audio)
	await process_frame
	verify(is_instance_valid(game.audio_panel),"real picker Audio tap")
	tap(game.audio_panel.find_child("CloseAudioSettings",true,false))
	await process_frame
	tap(game.menu.find_child("FightAction",true,false))
	await create_timer(1.0).timeout
	game.toggle_pause()
	await process_frame
	var pause_audio := game.overlay.find_child("PauseAudioSettings",true,false) as Button
	verify(pause_audio != null and game.mobile_safe_rect.encloses(control_rect(pause_audio)),"Pause Audio reachable")
	tap(pause_audio)
	await process_frame
	verify(is_instance_valid(game.audio_panel) and paused and game.paused,"opening Audio keeps match paused")
	tap(game.audio_panel.find_child("CloseAudioSettings",true,false))
	await process_frame
	verify(paused and game.paused and game.overlay.visible,"Done returns to Pause without resuming")
	game.toggle_pause()
	verify(not paused and not game.paused,"Resume works")
	game.clear_match()
	await create_timer(0.25).timeout
	game.queue_free()
	await process_frame
	await process_frame
	DirAccess.remove_absolute(path)
	print("SMASHFRNDS_AUDIO_SETTINGS_RESULT checks=%d failures=%d" % [checks,failures])
	quit(int(failures>0))
