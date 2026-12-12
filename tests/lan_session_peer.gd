extends SceneTree

const Session = preload("res://scripts/network/lan_session.gd")
const Transport = preload("res://scripts/network/lan_transport.gd")
var session := Session.new()
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, reason: String) -> bool:
	checks += 1
	if not condition:
		failures += 1
		push_error(reason)
	return condition

func wait_until(checkpoint: Callable, milliseconds: int = 2500) -> bool:
	var deadline := Time.get_ticks_msec() + milliseconds
	while Time.get_ticks_msec() < deadline:
		session.poll()
		if checkpoint.call():
			return true
		await create_timer(0.012).timeout
	return false

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2:
		quit(2)
		return
	var mode := args[0]
	var port := int(args[1])
	if mode == "host":
		await run_host(port)
	else:
		await run_client(port)
	session.close()
	print("SMASHFRNDS_LAN_SESSION_RESULT role=%s checks=%d failures=%d" % [mode, checks, failures])
	quit(0 if failures == 0 else 1)

func run_host(port: int) -> void:
	if not check(session.transport.host(port, "127.0.0.1") == OK, "host binds"):
		return
	print("SMASHFRNDS_LAN_LISTENING")
	if not check(await wait_until(func(): return session.transport.ready), "host handshake"):
		return
	check(session.start_match(Session.FIGHTER_COUNT, 1, 0) == ERR_INVALID_PARAMETER, "unknown fighter rejected")
	if not check(session.start_match(4, 8, 1) == OK, "host starts first match"):
		return
	check(session.start_match(4, 8, 1) == ERR_BUSY, "active match cannot be replaced")
	if not check(await wait_until(func(): return session.remote_input() == 18), "host receives P1-format guest input"):
		return
	check(session.phase == Session.Phase.MATCH, "guest cannot force a result")
	check(session.latest_snapshot.is_empty(), "host does not apply a guest snapshot")
	check(session.send_snapshot(0, Vector2(320, 420), Vector2(800, 420), 100.0, 82.5, 175.0) == OK, "host sends snapshot")
	check(session.send_snapshot(0, Vector2.ZERO, Vector2.ZERO, 0.0, 0.0, 0.0) == ERR_INVALID_PARAMETER, "duplicate snapshot rejected")
	check(session.send_snapshot(1, Vector2.INF, Vector2.ZERO, 0.0, 0.0, 0.0) == ERR_INVALID_PARAMETER, "non-finite position rejected")
	check(await wait_until(func(): return session.remote_input() == 0), "held input times out when traffic stops")
	if not check(session.finish_match(1) == OK, "host declares result"):
		return
	check(session.start_match(4, 8, 1) == ERR_BUSY, "one-sided rematch refused")
	check(session.request_rematch() == OK, "host accepts rematch")
	if not check(await wait_until(func(): return session.remote_wants_rematch), "host receives guest rematch consent"):
		return
	check(session.start_match(4, 8, 1) == OK and session.epoch == 2, "mutual rematch increments epoch")
	check(session.remote_input() == 0, "rematch starts without inherited input")
	check(await wait_until(func(): return session.remote_input() == 36), "new epoch accepts reset guest tick")
	check(await wait_until(func(): return session.phase == Session.Phase.DISCONNECTED), "graceful guest disconnect is detected")
	check(session.remote_input() == 0 and session.latest_snapshot.is_empty() and session.epoch == 0, "disconnect clears input and snapshots")

func run_client(port: int) -> void:
	if not check(session.transport.join("127.0.0.1",port) == OK, "guest connects"):
		return
	if not check(await wait_until(func(): return session.phase == Session.Phase.MATCH), "guest receives host match config"):
		return
	check(session.config == Vector3i(4,8,1) and session.epoch == 1, "host chooses fighters, arena and epoch")
	check(session.finish_match(2) == ERR_UNAUTHORIZED and session.start_match(0, 1, 0) == ERR_UNAUTHORIZED, "guest cannot author match transitions")
	check(session.send_snapshot(0, Vector2.ZERO, Vector2.ZERO, 100.0, 100.0, 180.0) == ERR_UNAUTHORIZED, "guest cannot author HP")
	var fake := Session._new_packet(Session.FINISH, 7, 1)
	fake[6] = 2
	check(session.transport.send_message(fake, true) == OK, "wire-level unauthorized result sent to verify role enforcement")
	if not check(session.submit_input(18) == OK, "guest sends input only"):
		return
	if not check(await wait_until(func(): return not session.latest_snapshot.is_empty()), "guest receives host HP, position and timer"):
		return
	check(session.latest_snapshot.hp == [100.0,82.5] and session.latest_snapshot.seconds == 175.0 and session.latest_snapshot.positions[1] == Vector2(800,420), "snapshot exact")
	if not check(await wait_until(func(): return session.phase == Session.Phase.RESULTS and session.remote_wants_rematch), "guest receives result and rematch offer"):
		return
	check(session.result == 1 and session.submit_input(1) == ERR_UNAUTHORIZED, "results prevent guest input")
	check(session.request_rematch() == OK, "guest accepts rematch")
	if not check(await wait_until(func(): return session.phase == Session.Phase.MATCH and session.epoch == 2), "guest begins next host epoch"):
		return
	check(session.latest_snapshot.is_empty() and session.result == -1, "new epoch clears earlier result and snapshot")
	var old := Session._new_packet(Session.PLAYER_INPUT, 12, 1)
	old.encode_u32(6, 1000)
	old[10] = 255
	check(session.transport.send_message(old, false) == OK, "stale epoch input sent to verify rejection")
	check(session.submit_input(36) == OK, "fresh epoch input sent")
	await wait_until(func(): return false, 180)
	# ENet disconnect is normally queued. Explicitly send a graceful peer disconnect
	# before process exit so this test stays fast and deterministic.
	var enet: ENetPacketPeer = session.transport.peer.get_peer(1)
	enet.peer_disconnect()
	await wait_until(func(): return not session.transport.ready, 400)
