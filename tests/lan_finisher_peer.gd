extends "res://tests/lan_match_peer.gd"
## python3 tests/run_lan_two_process.py --probe finisher --touch-match
const TouchPad = preload("res://scripts/mobile_controls.gd")

func run_host(port: int) -> void:
	game.pick1.select(roster_index("aegis"))
	game.pick2.select(roster_index("taal"))
	adapter.open_lobby()
	if not check(adapter.open_connection(true,"127.0.0.1",port)==OK,"host lobby"):
		return
	print("SMASHFRNDS_LAN_LISTENING")
	if not check(await wait_until(func(): return not adapter.start_button.disabled),"handshake"):
		return
	adapter.start_button.pressed.emit()
	if not check(await wait_until(func(): return game.running and game.fighters.size()==2),"match"):
		return
	var a = game.fighters[0]
	var b = game.fighters[1]
	a.position = Vector2(535,a.floor_y-2)
	b.position = Vector2(615,b.floor_y-2)
	await create_timer(0.35).timeout
	check(not b.finisher_spent and not b.finisher_active,"early guest input cannot unlock the move")
	check(b.receive_hit(60,1,true,0.0,true),"charge from an authoritative hit")
	if not check(await wait_until(func(): return b.finisher_active),"guest finisher on host"):
		return
	check(await wait_until(func(): return a.health()==40),"exact host loss")
	await create_timer(0.8).timeout
	check(b.finisher_spent and not b.finisher_active and a.health()==40,"spent after recovery")
	await create_timer(0.3).timeout

func run_client(port: int) -> void:
	adapter.open_lobby()
	if not check(adapter.open_connection(false,"127.0.0.1",port)==OK,"guest lobby"):
		return
	if not check(await wait_until(func(): return game.running and game.fighters.size()==2),"guest match"):
		return
	var a = game.fighters[0]
	var b = game.fighters[1]
	check(not b.is_physics_processing(),"guest cannot simulate damage")
	adapter.session.submit_input(0,256)
	if not check(await wait_until(func(): return b.finisher_ready()),"host charge arrived"):
		return
	await create_timer(0.50).timeout
	if "--touch-match" in OS.get_cmdline_user_args():
		var pad = game.mobile_controls
		check(pad.active and pad.finisher_ready,"guest touch reads P2 charge")
		for pressed in [true,false]:
			var touch := InputEventScreenTouch.new()
			touch.index = 0
			touch.pressed = pressed
			touch.position = pad.get_global_transform_with_canvas()*pad.button_center(TouchPad.BUTTONS.back())
			pad._input(touch)
			await create_timer(0.06).timeout
	else:
		Input.action_press("p1_finisher")
		await create_timer(0.06).timeout
		Input.action_release("p1_finisher")
	check(await wait_until(func(): return b.finisher_active and b.command_fx.visible and b.command_fx.move.get("finisher",false)),"host telegraph projected")
	check(await wait_until(func(): return a.health()==40 and a.finisher_ready()),"damage and charge projected")
	check(await wait_until(func(): return b.finisher_spent and not b.finisher_active),"spent projected")
	await create_timer(0.85).timeout
