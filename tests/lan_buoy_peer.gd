extends "res://tests/lan_roster_peer.gd"
const Ring = preload("res://scripts/rescue_ring.gd")

func run() -> void:
	var args:=OS.get_cmdline_user_args()
	host = args[0]=="host"
	root.size = Vector2i(1280,720) if host else Vector2i(740,333)
	set_meta(&"smashfrnds_open_setup",true)
	game = load("res://scenes/main.tscn").instantiate() if host else Phone.new()
	root.add_child(game)
	await process_frame
	adapter = game.lan
	game.menu.find_child("SetupReady",true,false).pressed.emit()
	await process_frame
	var k := Manifest.IDS.find("kheya")
	var a := Manifest.IDS.find("aegis")
	var pairs := [Vector3i(k,a,2),Vector3i(a,k,1),Vector3i(k,k,0)]
	game.pick1.select(k)
	game.pick2.select(a)
	game.pickmap.select(2)
	adapter.open_lobby()
	if not check(adapter.open_connection(host,"127.0.0.1",int(args[1]))==OK,"loopback"):
		quit(1)
		return
	if host:
		print("SMASHFRNDS_LAN_LISTENING")
		if check(await wait_for(func():return not adapter.start_button.disabled),"handshake"):
			adapter.start_button.pressed.emit()
	for i in range(3):
		if not check(await wait_for(func():return game.running and adapter.active_epoch==i+1 and game.fighters.size()==2),"match"):
			break
		var side:=i%2
		var shooter=game.fighters[side]
		var target=game.fighters[1-side]
		check(shooter.fighter_id=="kheya" and not (shooter.art.material.get_shader_parameter("buoy_away")==true),"start clear")
		if host:
			game.fighters[0].position.x=410
			game.fighters[1].position.x=650 if i<2 else 820
			await create_timer(0.18).timeout
			game.resolve_strike(shooter,true)
			var shot=get_nodes_in_group("match_projectile")[0]
			check(shot.ring_seat==side+1,"sender seat")
			if i<2:
				await physics_frame
				shot.reflect_at(shot.position+Vector2(shot.direction*142,0))
			game.resolve_strike(shooter,true)
			check(get_nodes_in_group("match_projectile").size()==1,"no second flight")
			check(await wait_for(func():return get_nodes_in_group("match_projectile").is_empty()),"resolve")
			check(not (shooter.art.material.get_shader_parameter("buoy_away")==true),"recovered")
			await create_timer(0.2).timeout
			adapter.wanted_config=pairs[(i+1)%3]
			game.finish_match(0)
		else:
			if check(await wait_for(func():return not adapter.projection.shots.is_empty()),"guest saw ring"):
				var code:int=adapter.projection.shots[0][1].to_rgba32()
				check(Ring.seat(code)==side+1,"correct seat")
				check((shooter.art.material.get_shader_parameter("buoy_away")==true),"guest empty hand")
				check(not (target.art.material.get_shader_parameter("buoy_away")==true),"opponent unchanged")
				if i<2:
					check(await wait_for(func():return not adapter.projection.shots.is_empty() and (adapter.projection.shots[0][1].to_rgba32()&2)!=0),"guest sees return")
				check(await wait_for(func():return adapter.projection.shots.is_empty()),"flight over")
				check(not (shooter.art.material.get_shader_parameter("buoy_away")==true),"guest restored")
			check(await wait_for(func():return adapter.session.phase==Session.Phase.RESULTS),"result")
		if i<2:
			check(adapter.session.request_rematch()==OK,"rematch")
		elif host:
			await create_timer(0.3).timeout
	game.show_menu()
	await create_timer(game.FINISH_DURATION+0.08).timeout
	game.queue_free()
	await process_frame
	print("BUOY_RESULT role=%s checks=%d failures=%d"%[args[0],checks,failures])
	quit(1 if failures else 0)
