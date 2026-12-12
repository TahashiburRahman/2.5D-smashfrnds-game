extends SceneTree
## Loopback: use the same picker on both peers; authority always belongs to host.
const Manifest = preload("res://scripts/roster_manifest.gd")
const Session = preload("res://scripts/network/lan_session.gd")
class Phone extends "res://scripts/standard_game.gd":
	func runtime_platform() -> String:
		return "Android"

var checks := 0
var failures := 0
var game
var adapter
var host := false

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> bool:
	checks += 1
	if not ok:
		push_error(label)
		failures += 1
	return ok

func wait_for(probe: Callable) -> bool:
	var until := Time.get_ticks_msec()+5000
	while Time.get_ticks_msec()<until:
		if probe.call():
			return true
		await process_frame
	return false

func check_picker() -> void:
	var bench = game.menu.find_child("SharedRoster",true,false)
	check(bench.cards.size()==Manifest.COUNT and bench.compact!=host,"desktop or compact picker size")
	var fake := (game.catalog.roster as Array).duplicate()
	fake.reverse()
	check(not Manifest.matches(fake,Manifest.IDS),"same-sized reordered catalog rejected")
	fake.pop_back()
	check(not Manifest.matches(fake,Manifest.IDS),"incomplete catalog rejected")
	check(not Session.valid_config(Manifest.COUNT,0,0) and not Session.valid_config(0,Manifest.COUNT,0),"out of bounds seats rejected")
	for seat in [0,1]:
		bench.get_node("EditPlayerOne" if seat==0 else "EditOpponent").pressed.emit()
		var active: OptionButton = game.pick1 if seat==0 else game.pick2
		var other: OptionButton = game.pick2 if seat==0 else game.pick1
		var fixed := other.selected
		var first := active.selected
		for direction in [1,-1]:
			for step in range(Manifest.COUNT):
				var i := posmod(first+step*direction,Manifest.COUNT)
				var row: Dictionary = game.catalog.roster[i]
				var label: Label = game.fighter_name1 if seat==0 else game.fighter_name2
				var portrait: TextureRect = game.portrait1 if seat==0 else game.portrait2
				check(active.selected==i and bench.active_index==i and other.selected==fixed,"seat independence")
				check(bench.cards[i].visible and bench.cards[i].get_node("CardName").text==row.name.to_upper(),"card and caption")
				check(label.text==row.name.to_upper() and portrait.get_meta("fighter_id")==Manifest.IDS[i],"name and preview")
				check(portrait.get_node("IdlePreview").is_playing(),"preview playing")
				bench.get_node("NextFighter" if direction>0 else "PreviousFighter").pressed.emit()
			check(active.selected==first,"full lap wraps")
		bench.fighter_selected.emit((seat if host else 1-seat))
	check(game.pick1.selected==(0 if host else 1) and game.pick2.selected==(1 if host else 0),"peers deliberately disagree before START")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	host = args[0]=="host"
	root.size = Vector2i(1280,720) if host else Vector2i(740,333)
	set_meta(&"smashfrnds_open_setup",true)
	game = load("res://scenes/main.tscn").instantiate() if host else Phone.new()
	root.add_child(game)
	await process_frame
	adapter = game.lan
	if not check(adapter!=null and Manifest.matches(game.catalog.roster,Manifest.IDS),"full catalog enables LAN"):
		quit(1)
		return
	game.menu.find_child("SetupReady",true,false).pressed.emit()
	await process_frame
	check_picker()
	game.pickmap.select(0)
	adapter.open_lobby()
	if not check(adapter.open_connection(host,"127.0.0.1",int(args[1]))==OK,"open loopback"):
		quit(1)
		return
	if host:
		print("SMASHFRNDS_LAN_LISTENING")
		if check(await wait_for(func():return not adapter.start_button.disabled),"handshake"):
			adapter.start_button.pressed.emit()
	for i in range(Manifest.COUNT):
		if not check(await wait_for(func():return game.running and adapter.active_epoch==i+1 and game.fighters.size()==2),"match %d" % i):
			break
		var config := Vector3i(i,(i+1)%Manifest.COUNT,i%Session.ARENA_COUNT)
		check(adapter.session.config==config and game.selection==[1,config.x,config.y,config.z],"wire slots and arena")
		for seat in [0,1]:
			var fighter = game.fighters[seat]
			var data: Dictionary = game.catalog.roster[config[seat]]
			check(fighter.fighter_id==Manifest.IDS[config[seat]] and fighter.fighter_name==data.name and fighter.player==seat+1,"seat ID and name")
			check(fighter.move_speed==data.combat.speed and fighter.weight==data.combat.weight and fighter.health()==100.0,"slot stats and full HP")
			check(fighter.art.sprite_frames==game.catalog.frames_for(data.id),"slot sprite frames")
		if host:
			check(game.fighters[1].external_input.is_valid() and not game.fighters[0].external_input.is_valid(),"host accepts only P2 input")
			if not check(await wait_for(func():return adapter.session.last_remote_input_tick>=0),"guest input received"):
				break
			adapter.wanted_config = Vector3i((i+1)%Manifest.COUNT,(i+2)%Manifest.COUNT,(i+1)%Session.ARENA_COUNT)
			game.finish_match(0)
		else:
			check(adapter.is_guest_match() and not game.fighters[1].is_physics_processing(),"guest renders without simulating")
			if not check(await wait_for(func():return adapter.session and adapter.session.phase==Session.Phase.RESULTS),"guest receives result"):
				break
			check(adapter.applied_tick>=0,"guest applies authoritative snapshot")
		if i+1<Manifest.COUNT:
			check(adapter.session.request_rematch()==OK,"request next pair")
		elif host:
			await create_timer(0.35).timeout
	game.show_menu()
	# Drain the asynchronous result animations while their owner is alive.
	await create_timer(game.FINISH_DURATION+0.08).timeout
	game.queue_free()
	await process_frame
	print("LAN_ROSTER_RESULT role=%s checks=%d failures=%d slots=%d version=%d" % [args[0],checks,failures,Manifest.COUNT,Session.Transport.VERSION])
	quit(1 if failures else 0)
