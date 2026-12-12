extends "res://tests/lan_match_peer.gd"
## python3 tests/run_lan_two_process.py --probe joystick --touch-match

func run_host(port: int) -> void:
	adapter.open_lobby()
	if not check(adapter.open_connection(true,"127.0.0.1",port)==OK,"listen"):
		return
	print("SMASHFRNDS_LAN_LISTENING")
	if not check(await wait_until(func(): return not adapter.start_button.disabled),"connect"):
		return
	adapter.start_button.pressed.emit()
	if not check(await wait_until(func(): return game.running),"start"):
		return
	var remote = game.fighters[1]
	var start_x: float = remote.position.x
	if not check(await wait_until(func(): return is_instance_valid(remote) and remote.position.x < start_x-20),"guest movement on host"):
		return
	check(await wait_until(func(): return (adapter.remote_held & 10)==10),"guest down-right on host")
	check(await wait_until(func(): return adapter.remote_held==0),"host releases all directions")
	await create_timer(0.4).timeout

func run_client(port: int) -> void:
	game.mobile_joystick=true
	adapter.open_lobby()
	if not check(adapter.open_connection(false,"127.0.0.1",port)==OK,"join"):
		return
	if not check(await wait_until(func(): return game.running and adapter.applied_tick>0),"first host frame"):
		return
	var c=game.mobile_controls
	if not check(is_instance_valid(c) and c.joystick,"guest joystick"):
		return
	var remote = game.fighters[1]
	var start_x: float = remote.position.x
	var origin: Vector2 = c.button_center(c.JOYSTICK)
	var radius: float = c.button_radius(c.JOYSTICK)
	var transform: Transform2D = c.get_global_transform_with_canvas()
	var event:=InputEventScreenTouch.new()
	event.index=3
	event.position=transform*(origin+Vector2.LEFT*radius*0.8)
	event.pressed=true
	c._input(event)
	check(await wait_until(func(): return is_instance_valid(remote) and remote.position.x < start_x-20),"host movement projected")
	var drag:=InputEventScreenDrag.new()
	drag.index=3
	drag.position=transform*(origin+Vector2(0.62,0.68)*radius)
	c._input(drag)
	await create_timer(0.23).timeout
	event.pressed=false
	c._input(event)
	check(c.held.is_empty() and Session.local_input()==0,"local directions released")
	await create_timer(0.15).timeout
