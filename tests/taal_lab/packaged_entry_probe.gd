extends SceneTree
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func run() -> void:
	change_scene_to_file("res://scenes/main.tscn")
	await process_frame
	await process_frame
	var game = current_scene
	check(game.catalog.roster.size()==10 and game.lan!=null,"standard kept ten and LAN")
	var stock_path: String = game.mobile_settings_path()
	var entry := game.menu.find_child("TaalLabEntry",true,false) as Button
	check(entry!=null and entry.visible and not entry.disabled,"Taal Lab button visible and enabled")
	entry.pressed.emit()
	await process_frame
	await process_frame
	game = current_scene
	check(game.catalog.roster.size()==11 and game.lan==null and game.pick1.selected==10,"entry opens offline picker on Taal")
	check(game.mobile_settings_path()!=stock_path,"experimental touch settings do not overwrite standard layout")
	var back := game.menu.find_child("TaalLabExit",true,false) as Button
	check(back!=null and back.visible and not back.disabled,"Back button visible")
	back.pressed.emit()
	await process_frame
	await process_frame
	game = current_scene
	check(game.catalog.roster.size()==10 and game.lan!=null,"return restores standard LAN and stock roster")
	print("TAAL_PACKAGED_ENTRY_RESULT checks=%d failures=%d" % [checks,failures])
	quit(0 if failures==0 else 1)
