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
		var expected := "right" if step%2==1 else "left"
		var direction := 1.0 if expected == "right" else -1.0
		if not await wait_until(func(): return not adapter.read_remote_action("left",true) \
			and not adapter.read_remote_action("right",true) and absf(guest.velocity.x) < 1.0, 8.0):
			fail("Neutral before step %d not observed (position %.2f velocity %.2f)" % [step,guest.position.x,guest.velocity.x])
			return
		var start: float = guest.position.x
		print("CROSSPLAY_INPUT_READY step=%d direction=%s x=%.2f" % [step,expected,start])
		if not await wait_until(func(): return adapter.read_remote_action(expected,true), 18.0):
			fail("Android input packet for step %d (%s) did not reach the host" % [step,expected])
			return
		print("CROSSPLAY_INPUT_PACKET step=%d direction=%s" % [step,expected])
		if not await wait_until(func(): return direction*(guest.position.x-start) >= 10.0, 5.0):
			fail("Confirmed packet for step %d did not move the authoritative fighter (x %.2f → %.2f)" % [step,start,guest.position.x])
			return
		print("CROSSPLAY_INPUT_APPLIED step=%d direction=%s x=%.2f" % [step,expected,guest.position.x])
	await create_timer(10.0).timeout
	quit(0)

func fail(reason: String) -> void:
	push_error(reason)
	quit(1)
