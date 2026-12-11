extends SceneTree
## Exercise opening versus result captions through the same guided mobile path.
class Phone extends "res://scripts/standard_game.gd":
	func runtime_platform() -> String:
		return "Android"
	func dialogue_preview_enabled() -> bool:
		return true

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func click(control: Button) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = control.get_global_transform_with_canvas()*(control.size*0.5)
	event.pressed = true
	root.push_input(event,true)
	event.pressed = false
	root.push_input(event,true)

func run() -> void:
	root.size = Vector2i(740,333)
	set_meta(&"smashfrnds_open_setup",true)
	var game := Phone.new()
	root.add_child(game)
	await process_frame
	check(game.menu.name==&"ModeMapSetup","Guided setup loads")
	click(game.menu.find_child("SetupReady",true,false) as Button)
	await process_frame
	click(game.menu.find_child("FightAction",true,false) as Button)
	await process_frame
	var dialogue = game.fighter_dialogue
	check(game.running and not game.ended and game.time_left>179.5 and game.fighters[0].health()==100 and game.fighters[1].health()==100,"Both fighters enter at full health with clock at 03:00")
	check(dialogue.active_kind=="intro" and dialogue.label.text=="BLAZE  ·  Keep the sign lit. I'll be back after the bell.","Opening uses the new non-conceding Blaze line")
	check(dialogue.voice.playing and dialogue.voice.stream.resource_path.ends_with("/blaze/intro-01.ogg"),"Opening audio uses the corrected intro recording")
	var concession := RegEx.create_from_string("(?i)\\b(you win|i concede|i surrender|i give up|you got me|i lost)\\b")
	for id: String in dialogue.lines:
		var intro: Dictionary = dialogue.lines[id]["intro"][0]
		var victory: Dictionary = dialogue.lines[id]["victory"][0]
		check(concession.search(intro.text)==null and concession.search(victory.text)==null,"%s does not concede in intro or victory" % id)
		check(intro.text!=victory.text and intro.audio.ends_with("/"+id+"/intro-01.ogg") and victory.audio.ends_with("/"+id+"/victory-01.ogg"),
			"%s keeps separate matching intro and victory cues" % id)
	game.fighters[1].damage = 100.0
	game.finish_match()
	await create_timer(2.0).timeout
	check(game.ended and dialogue.active_kind=="victory" and dialogue.label.text=="BLAZE  ·  Plug in the sign. We're opening.","Finished match retains Blaze's victory line")
	check(dialogue.voice.stream.resource_path.ends_with("/blaze/victory-01.ogg"),"Result still uses the separate victory recording")
	game.clear_match()
	await create_timer(0.35).timeout
	game.queue_free()
	print("SMASHFRNDS_BLAZE_OPENING_RESULT checks=%d failures=%d" % [checks,failures])
	quit(int(failures>0))
