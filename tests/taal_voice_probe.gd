extends SceneTree
## Real guided picker controls and audio callbacks at an Android-size viewport.
class Phone extends "res://scripts/standard_game.gd":
	func runtime_platform() -> String:
		return "Android"
	func dialogue_preview_enabled() -> bool:
		return true

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, why: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(why)

func click(button: Button) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	var transform := button.get_global_transform_with_canvas()
	event.position = transform*(button.size*0.5)
	event.pressed = true
	root.push_input(event,true)
	event.pressed = false
	root.push_input(event,true)

func verify_cue(game: Phone, kind: String, suffix: String) -> void:
	var dialog = game.fighter_dialogue
	check(dialog.active_kind==kind and dialog.label.text.begins_with("TAAL"),"Taal shows the %s caption" % kind)
	check(dialog.voice.playing and dialog.voice.stream!=null and dialog.voice.stream.resource_path.ends_with(suffix),
		"Taal plays the %s recording" % kind)

func run() -> void:
	root.size = Vector2i(740,333)
	set_meta(&"smashfrnds_open_setup",true)
	var game := Phone.new()
	root.add_child(game)
	await process_frame
	check(game.menu.name==&"ModeMapSetup","guided mode setup appears")
	click(game.menu.find_child("SetupReady",true,false) as Button)
	await process_frame
	check(game.menu.find_child("PickerShell",true,false)!=null,"Ready opens normal fighter picker")
	click(game.menu.find_child("PreviousFighter",true,false) as Button)
	await process_frame
	check(game.catalog.roster[game.pick1.selected].id=="taal","picker wraps to Taal")
	verify_cue(game,"select","/taal/select-01.ogg")
	click(game.menu.find_child("FightAction",true,false) as Button)
	await process_frame
	check(game.running and game.fighters[0].fighter_id=="taal","match starts with Taal")
	verify_cue(game,"intro","/taal/intro-01.ogg")
	game.fighter_dialogue.clear_context()
	game.resolve_strike(game.fighters[0],true)
	verify_cue(game,"signature","/taal/signature-01.ogg")
	game.fighters[1].damage = 100.0
	game.finish_match()
	await create_timer(2.1).timeout
	verify_cue(game,"victory","/taal/victory-01.ogg")
	game.clear_match()
	await create_timer(0.25).timeout
	game.queue_free()
	print("SMASHFRNDS_TAAL_VOICE_RESULT checks=%d failures=%d" % [checks,failures])
	quit(int(failures>0))
