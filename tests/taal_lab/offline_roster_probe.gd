extends SceneTree

var checks := 0
var failures := 0
var game
var input: Dictionary = {}

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool,message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func settle(count: int) -> void:
	for i in range(count):
		await physics_frame
		await process_frame

func run() -> void:
	var original = load("res://scenes/main.tscn").instantiate()
	root.add_child(original)
	await settle(2)
	check(original.catalog.roster.size()==10 and not original.catalog.combat_profiles.has("taal"),"default roster remains ten")
	check(original.lan!=null,"default LAN feature still initializes")
	original.queue_free()
	await settle(2)
	game = load("res://extras/taal/offline_roster.tscn").instantiate()
	root.add_child(game)
	await settle(2)
	check(game.catalog.roster.size()==11 and game.catalog.roster[10]["id"]=="taal","offline roster has eleven fighters")
	check(game.lan==null and game.arcade==null,"offline branch ignores LAN and tournament flags")
	var shared = game.menu.find_child("SharedRoster",true,false)
	var tile: Button = shared.get_node("Roster10")
	check(tile.visible and game.pick1.selected==10 and game.fighter_name1.text=="TAAL","real picker opens on Taal P1")
	shared.get_node("NextFighter").pressed.emit()
	check(not tile.visible and game.pick1.selected==0,"paging wraps back to the original roster")
	shared.get_node("EditOpponent").pressed.emit()
	check(not tile.visible,"opponent has an independent selected page")
	game.pick2.select(0)
	shared.get_node("PreviousFighter").pressed.emit()
	check(tile.visible and game.pick2.selected==10 and game.fighter_name2.text=="TAAL","real picker wraps to Taal P2")
	game.selection = [1,10,10,0]
	game.start_match()
	await settle(8)
	game.fighters[0].profile["heavy"]["damage"] = 11.0
	check(game.fighters[1].profile["heavy"]["damage"]==6.0 and game.taal_hud.size()==2,"mirror timing state and meters are independent")
	for arena in range(3):
		for original_id in range(10):
			for side in range(2):
				game.selection = [1,10 if side==0 else original_id,original_id if side==0 else 10,arena]
				game.start_match()
				var taal = game.fighters[side]
				var rival = game.fighters[1-side]
				var who := "%s on map %d in slot %d" % [rival.fighter_id,arena,side+1]
				taal.position.x = 600.0 if side==0 else 660.0
				rival.position.x = 660.0 if side==0 else 600.0
				taal.external_input = func(action: String,_held: bool): return bool(input.get(action,false))
				rival.external_input = func(_action: String,_held: bool): return false
				await settle(8)
				check(taal.fighter_id=="taal" and rival.fighter_id==game.catalog.roster[original_id]["id"],who+" correct matchup")
				check(taal.is_on_floor() and rival.is_on_floor() and game.taal_hud.has(side),who+" grounded and beat HUD present")
				check(taal.art.flip_h==(side==1),who+" correct mirrored facing")
				taal.beat_phase=0.0
				input["heavy"]=true
				await settle(1)
				input.clear()
				await settle(21)
				var expected := 100.0-15.0*float(rival.profile["damage_taken"])
				check(taal.last_heavy=="ON BEAT" and absf(rival.health()-expected)<0.01,who+" verified real timed hit")
	game.show_menu()
	await settle(2)
	check(not game.running and game.catalog.roster.size()==11 and game.lan==null,"return to menu stays offline")
	game.queue_free()
	await settle(2)
	print("TAAL_OFFLINE_ROSTER_RESULT matchups=60 checks=%d failures=%d" % [checks,failures])
	quit(0 if failures==0 else 1)
