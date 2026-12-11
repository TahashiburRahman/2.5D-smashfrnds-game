extends SceneTree
const Session = preload("res://scripts/network/lan_session.gd")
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
	check(game.catalog.roster.size()==11 and game.lan!=null,"main picker includes eleven fighters and initializes opt-in LAN")
	check(game.pickmap.item_count==5,"normal arena selector offers all five stages")
	if failures:
		quit(1)
		return
	var entry := game.menu.find_child("FeaturedTaal",true,false) as Button
	check(entry!=null and entry.visible and not entry.disabled,"Taal shortcut is visible in the standard menu")
	if not entry:
		quit(1)
		return
	var roster: Control = game.menu.find_child("SharedRoster",true,false)
	var pick_opponent := roster.get_node("EditOpponent") as Button
	pick_opponent.pressed.emit()
	entry.pressed.emit()
	check(game.pick2.selected==10 and game.pick1.selected==0,"featured shortcut selects Taal in the active slot")
	check(game.fighter_name2.text=="TAAL","featured selection updates the normal preview")
	for slot in [0,1]:
		for stage in [3,4]:
			game.show_menu()
			game.mode.select(slot)
			game.pickmap.select(stage)
			game.pickmap.item_selected.emit(stage)
			var mode_map: String = "%s / %s" % [game.mode.get_item_text(slot),game.pickmap.get_item_text(stage)]
			check(game.stage_preview.texture.resource_path.ends_with("ferry_ghat_at_dusk.webp" if stage==3 else "storm_observatory.webp"),mode_map+" previews exact arena")
			entry = game.menu.find_child("FeaturedTaal",true,false) as Button
			game.menu.find_child("EditOpponent",true,false).pressed.emit()
			entry.pressed.emit()
			game.menu.find_child("FightAction",true,false).pressed.emit()
			await process_frame
			check(game.running and game.fighters[1].fighter_id=="taal" and game.fighters[1].cpu==(slot==0),mode_map+" starts with Taal")
			check(game.running and game.stage_root.get_child(0).texture.resource_path==str(game.arena_pool[stage].path),mode_map+" loads correct gameplay art")
			check(game.taal_hud.has(1),mode_map+" shows Taal rhythm meter")
	game.show_menu()
	game.lan.open_lobby()
	var summary: Label = game.lan.lobby.find_child("HostMatchSummary",true,false) as Label
	check(summary != null and summary.text.contains("Storm Observatory") and summary.text.contains("Taal"),"Wi-Fi lobby displays the expanded host choices")
	check(Session.valid_config(10,0,3) and Session.valid_config(0,10,4),"LAN supports Taal in both slots and both new arenas")
	check(not Session.valid_config(11,0,0) and not Session.valid_config(0,0,5),"LAN still rejects unshipped fighter and arena IDs")
	check(Session.valid_config(9,9,2),"the full original LAN range remains valid")
	print("TAAL_PACKAGED_ENTRY_RESULT checks=%d failures=%d" % [checks,failures])
	quit(0 if failures==0 else 1)
