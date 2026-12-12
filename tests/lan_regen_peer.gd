extends "res://tests/lan_match_peer.gd"
## python3 tests/run_lan_two_process.py --probe regen [--touch-match]
const Pad = preload("res://scripts/mobile_controls.gd")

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
	var a = game.fighters[0]
	var b = game.fighters[1]
	await create_timer(0.45).timeout
	check(b.regen_cooldown == 0,"full guest ignored")
	a.damage = 50
	b.damage = 60
	Input.action_press("p1_regen")
	await create_timer(0.06).timeout
	Input.action_release("p1_regen")
	check(a.health()==65 and a.regen_cooldown>29,"host independently heals")
	if not check(await wait_until(func(): return b.health()==55),"guest edge reaches host"):
		return
	await create_timer(0.55).timeout
	check(b.health()==55 and b.regen_cooldown > 29 and b.regen_cooldown < 29.6,"spam neither heals nor restarts cooldown")
	a.damage = 100
	await rematch()

func run_client(port: int) -> void:
	adapter.open_lobby()
	if not check(adapter.open_connection(false,"127.0.0.1",port)==OK,"join"):
		return
	if not check(await wait_until(func(): return game.running),"start"):
		return
	var a = game.fighters[0]
	var b = game.fighters[1]
	check(not b.is_physics_processing(),"guest simulation disabled")
	check(adapter.session.send_snapshot(99,Vector2.ZERO,Vector2.ZERO,100,100,90)==ERR_UNAUTHORIZED,"cannot author HP")
	adapter.session.submit_input(0,512)
	if not check(await wait_until(func(): return a.health()==65 and b.health()==40),"authoritative HP arrived"):
		return
	check(a.regen_cooldown>29 and b.regen_cooldown==0,"timers mapped by slot")
	await create_timer(0.1).timeout
	if "--touch-match" in OS.get_cmdline_user_args():
		var pad = game.mobile_controls
		check(pad.active and pad.regen_ready,"touch sees guest unlocked")
		for pressed in [true,false]:
			var event := InputEventScreenTouch.new()
			event.index = 1
			event.pressed = pressed
			event.position = pad.get_global_transform_with_canvas()*pad.button_center(Pad.BUTTONS[8])
			pad._input(event)
			await create_timer(0.06).timeout
	else:
		Input.action_press("p1_regen")
		await create_timer(0.06).timeout
		Input.action_release("p1_regen")
	if not check(await wait_until(func(): return b.health()==55 and b.regen_cooldown>29),"host applied guest action"):
		return
	for i in range(8):
		adapter.session.submit_input(512,512)
		await physics_frame
	check(b.health()==55 and game.regen_labels[1].text.contains("30s"),"guest timer projected")
	if "--touch-match" in OS.get_cmdline_user_args():
		check(not game.mobile_controls.regen_ready and game.mobile_controls.regen_seconds==30,"touch shows synced cooldown")
	await rematch()

func rematch() -> void:
	if not check(await wait_until(func(): return game.ended and is_instance_valid(game.overlay)),"KO"):
		return
	press_rematch()
	if not check(await wait_until(func(): return adapter.active_epoch==2 and game.running),"rematch"):
		return
	check(game.fighters[0].regen_cooldown==0 and game.fighters[1].regen_cooldown==0,"both timers reset")
	await create_timer(0.2).timeout
