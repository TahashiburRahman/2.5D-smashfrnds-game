extends SceneTree
class Phone extends "res://scripts/standard_game.gd":
	func runtime_platform() -> String:
		return "Android"
var failures := 0
var checks := 0
func _initialize() -> void:
	call_deferred("run")
func check(ok: bool,label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)
func run() -> void:
	for phone in [false,true]:
		root.size = Vector2i(932,430) if phone else Vector2i(1280,720)
		set_meta(&"smashfrnds_open_setup",true)
		var game = Phone.new() if phone else load("res://scenes/main.tscn").instantiate()
		root.add_child(game)
		await process_frame
		var setup_mode := game.menu.find_child("SetupMode",true,false) as OptionButton
		var mode_index := setup_mode.item_count-1
		check(setup_mode.selected==0,"CPU remains the default")
		check(setup_mode.get_item_text(mode_index)=="Same Wi-Fi (1 vs 1)","Wi-Fi in guided mode selector")
		var wi_fi := game.menu.find_child("SetupModeChoice%d" % mode_index,true,false) as Button
		check(wi_fi != null and wi_fi.visible,"Wi-Fi is a visible choice, not hidden in a popup")
		wi_fi.pressed.emit()
		(game.menu.find_child("SetupPreviousArena",true,false) as Button).pressed.emit()
		game.menu.find_child("SetupReady",true,false).pressed.emit()
		await process_frame
		check(game.guided_wi_fi and game.cpu_difficulty_option.disabled,"Wi-Fi picker hides CPU difficulty")
		game.menu.find_child("FeaturedTaal",true,false).pressed.emit()
		var cta := game.menu.find_child("FightAction",true,false) as Button
		check(cta.text=="WI-FI LOBBY","Wi-Fi picker uses lobby CTA")
		cta.pressed.emit()
		await process_frame
		check(is_instance_valid(game.lan.lobby) and not game.running,"CTA opens lobby without starting an offline match")
		check(game.lan.wanted_config==Vector3i(10,1,4),"lobby gets chosen Taal and Storm Observatory")
		game.show_menu()
		game.menu.find_child("ChangeMatchSetup",true,false).pressed.emit()
		await process_frame
		setup_mode = game.menu.find_child("SetupMode",true,false) as OptionButton
		check(setup_mode.selected==mode_index,"return to setup preserves the Wi-Fi mode")
		(game.menu.find_child("SetupModeChoice0",true,false) as Button).pressed.emit()
		game.menu.find_child("SetupReady",true,false).pressed.emit()
		await process_frame
		cta = game.menu.find_child("FightAction",true,false) as Button
		check(not game.guided_wi_fi and cta.text=="START MATCH","offline route remains ordinary")
		cta.pressed.emit()
		await process_frame
		check(game.running and game.fighters[1].cpu and game.fighters[0].fighter_id=="taal","CPU path still launches a real match with selected Taal")
		game.queue_free()
		await process_frame
	print("GUIDED_WI_FI_RESULT checks=%d failures=%d" % [checks,failures])
	quit(0 if failures==0 else 1)
