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
	if not await wait_until(func(): return not adapter.start_button.disabled, 90.0):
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
	for step in range(1,7):
		var start: float = guest.position.x
		var direction := 1.0 if step%2==1 else -1.0
		if not await wait_until(func(): return direction*(guest.position.x-start) >= 10.0, 18.0):
			fail("Remote input step %d did not move the authoritative fighter" % step)
			return
		print("CROSSPLAY_INPUT_APPLIED step=%d" % step)
	await create_timer(10.0).timeout
	quit(0)

func fail(reason: String) -> void:
	push_error(reason)
	quit(1)
