extends SceneTree
## Test-only Linux peer. Bind to loopback so the Android emulator can reach it via 10.0.2.2.

func _initialize() -> void:
	call_deferred("run")

func wait_until(checkpoint: Callable, seconds: float) -> bool:
	var deadline := Time.get_ticks_msec() + int(seconds * 1000.0)
	while Time.get_ticks_msec() < deadline:
		if checkpoint.call():
			return true
		await process_frame
	return false

func run() -> void:
	var game := (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	var adapter: Variant = game.lan
	if adapter == null:
		fail("LAN preview switch missing")
		return
	adapter.open_lobby()
	if adapter.open_connection(true, "127.0.0.1") != OK:
		fail("Could not bind the emulator's loopback UDP port")
		return
	print("SMASHFRNDS_ANDROID_LAN_HOST_LISTENING")
	if not await wait_until(func(): return not adapter.start_button.disabled, 45.0):
		fail("No compatible Android peer handshake")
		return
	print("SMASHFRNDS_ANDROID_LAN_HOST_JOINED")
	adapter.request_start()
	if not await wait_until(func(): return game.running and game.fighters.size() == 2, 6.0):
		fail("Host could not enter LAN match")
		return
	var guest: Variant = game.fighters[1]
	if guest.cpu or not guest.external_input.is_valid():
		fail("Second fighter is not driven by the LAN peer")
		return
	var initial_x: float = guest.position.x
	if not await wait_until(func(): return is_instance_valid(guest) and guest.position.x >= initial_x + 12.0 and adapter.remote_held & 2, 50.0):
		fail("Android right control did not move the authoritative fighter")
		return
	print("SMASHFRNDS_ANDROID_LAN_HOST_INPUT_APPLIED")
	if not await wait_until(func():return adapter.remote_held==0 and is_instance_valid(guest) and absf(guest.velocity.x)<1.0,5.0):
		fail("Guest joystick failed to return to neutral")
		return
	print("SMASHFRNDS_ANDROID_LAN_NEUTRAL")
	await create_timer(3.0).timeout
	game.show_menu()
	quit(0)

func fail(reason: String) -> void:
	push_error(reason)
	quit(1)
