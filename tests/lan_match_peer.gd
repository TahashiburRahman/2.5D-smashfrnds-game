extends SceneTree

const Session = preload("res://scripts/network/lan_session.gd")
class AndroidMenu extends "res://scripts/standard_game.gd":
	func runtime_platform() -> String:
		return "Android"

var game
var adapter
var checks := 0
var failures := 0
var expanded := ""
var healing := false

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, reason: String) -> bool:
	checks += 1
	if not condition:
		failures += 1
		push_error(reason)
	return condition

func wait_until(checkpoint: Callable, seconds: float = 4.0) -> bool:
	var deadline := Time.get_ticks_msec() + int(1000 * seconds)
	while Time.get_ticks_msec() < deadline:
		if checkpoint.call():
			return true
		await process_frame
	return false

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var mode := args[0]
	if mode not in ["host","client"] or args.size()<3:
		quit(2)
		return
	var port := int(args[1])
	if "--expanded-heal" in args:
		expanded = "storm_observatory"
		healing = true
	elif "--expanded-no-heal" in args:
		expanded = "ferry_ghat"
	# Make the guest's local rule deliberately opposite to the host's selection.
	# Its HUD and gameplay must still follow the host.
	game = AndroidMenu.new() if "--touch-match" in args and mode == "client" else load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	adapter = game.lan
	game.recovery_enabled = healing if mode=="host" else not healing
	if not check(adapter != null, "main loads opt-in LAN adapter"):
		quit(1)
		return
	if mode == "host":
		await run_host(port)
	else:
		await run_client(port)
	game.show_menu()
	print("SMASHFRNDS_LAN_SESSION_RESULT role=%s checks=%d failures=%d" % [mode, checks, failures])
	quit(0 if failures == 0 else 1)

func roster_index(id: String) -> int:
	for i in range(game.catalog.roster.size()):
		if game.catalog.roster[i].id == id:
			return i
	return -1

func run_host(port: int) -> void:
	game.pick1.select(roster_index("taal" if not expanded.is_empty() else "volt"))
	game.pick2.select(roster_index("blaze"))
	if not expanded.is_empty():
		game.pickmap.select(4 if healing else 3)
	adapter.open_lobby()
	if not check(adapter.open_connection(true,"127.0.0.1",port) == OK, "host lobby starts"):
		return
	print("SMASHFRNDS_LAN_LISTENING")
	if not check(await wait_until(func(): return not adapter.start_button.disabled), "host start activates after handshake"):
		return
	adapter.start_button.pressed.emit()
	if not check(await wait_until(func(): return game.running and game.fighters.size() == 2), "host enters real game scene"):
		return
	var first = game.fighters[0]
	var second = game.fighters[1]
	var lane: float = first.floor_y
	first.position = Vector2(585,lane-8)
	second.position = Vector2(635,lane-8)
	check(game.recovery_active==healing,"host selects the healing rule")
	if not expanded.is_empty():
		check(adapter.session.config.z==(4 if healing else 3) and first.fighter_id=="taal","host starts Taal on requested new arena")
		first.damage = 20.0
		first.facing = 1
		await create_timer(0.10).timeout
		first.beat_phase = 0.0
		Input.action_press("p1_heavy")
		for i in range(3):
			await physics_frame
		Input.action_release("p1_heavy")
		if not check(await wait_until(func(): return second.health() < 100.0),"Taal lands real heavy input"):
			return
		check(is_equal_approx(first.health(),88.0 if healing else 80.0),"heavy applies only the host-selected heal")
		check(game.recovery_labels.size()==(2 if healing else 0),"host shows cooldown only when healing is enabled")
		await create_timer(0.35).timeout
		first.position = Vector2(585,lane-8)
		second.position = Vector2(635,lane-8)
		first.invuln = 0.0
	first.damage = 98.0
	check(not first.cpu and not second.cpu and second.external_input.is_valid(), "remote fighter uses dedicated input, not CPU or host keys")
	if not check(await wait_until(func(): return game.ended), "remote P1 light causes real host KO"):
		return
	check(first.health() == 0.0 and adapter.session.result == 2, "host authoritatively records P2 win")
	if not check(await wait_until(func(): return is_instance_valid(game.overlay)), "host shows results"):
		return
	press_rematch()
	if not check(await wait_until(func(): return adapter.active_epoch == 2 and game.running), "mutual rematch enters new gameplay"):
		return
	check(game.fighters[0].health() == 100.0 and game.fighters[1].health() == 100.0 and game.recovery_active==healing, "rematch restores HP and preserves the host rule")
	check(await wait_until(func(): return is_instance_valid(game.menu) and not game.running and adapter.session == null), "guest leaves and host returns to menu")

func run_client(port: int) -> void:
	adapter.open_lobby()
	if not check(adapter.open_connection(false,"127.0.0.1",port) == OK, "guest lobby connects"):
		return
	if not expanded.is_empty():
		if not check(await wait_until(func(): return adapter.active_epoch==1 and game.fighters.size()==2 and game.fighters[1].health()<100.0),"guest receives real Taal heavy hit"):
			return
		check(game.fighters[0].fighter_id=="taal" and game.stage_root.get_child(0).texture.resource_path.contains(expanded),"guest loads Taal and requested new arena")
		check(game.recovery_active==healing and is_equal_approx(game.fighters[0].health(),88.0 if healing else 80.0),"guest sees exact host-selected rule and HP despite opposite local rule")
		check(game.recovery_labels.size()==(2 if healing else 0),"guest only shows healing HUD for host-enabled rounds")
		if healing:
			check(game.recovery_labels[0].text.begins_with("HEAL: 1") and game.recovery_labels[1].text=="HEAL: LAND HEAVY","guest receives independent host cooldown on both slots")
		var state: int = adapter.session.latest_snapshot.hud_state[2]
		var meter: ProgressBar = game.taal_hud[0][1]
		check(state!=0 and absf(meter.value-100.0*float(state & Session.TAAL_PHASE_MASK)/Session.TAAL_PHASE_MS)<0.02,"guest Taal rhythm HUD mirrors authoritative phase")
	if not check(await wait_until(func(): return adapter.active_epoch == 1 and game.fighters.size() == 2 and game.fighters[0].health() < 3.0), "guest renders actual host HP and position"):
		return
	check_touch_leave_caption()
	game.toggle_pause()
	check(is_instance_valid(adapter.leave_prompt), "open Leave confirmation while fight continues")
	check(not game.fighters[0].is_physics_processing() and not game.fighters[1].is_physics_processing(), "guest does not simulate fighter combat")
	# Wait for host staging positions to settle, then tap using the actual shared binding.
	await create_timer(0.20).timeout
	Input.action_press("p1_light")
	for i in range(3):
		await physics_frame
	Input.action_release("p1_light")
	if not check(await wait_until(func(): return game.ended and is_instance_valid(game.overlay)), "guest receives host KO and opens actual results"):
		return
	check(game.fighters[0].health() == 0.0 and adapter.session.result == 2, "guest mirrors exact host result and final HP")
	check(not is_instance_valid(adapter.leave_prompt), "KO results dismiss stale in-match Leave prompt")
	press_rematch()
	if not check(await wait_until(func(): return adapter.active_epoch == 2 and game.running), "guest rematch starts"):
		return
	check(game.fighters[0].health() == 100.0 and game.fighters[1].health() == 100.0, "guest rematch resets displayed HP")
	check(game.fighters[0].fighter_name == ("Volt" if expanded.is_empty() else "Taal") and game.fighters[1].fighter_name == "Blaze" and game.recovery_active==healing, "match config preserved")
	check_touch_leave_caption()
	if is_instance_valid(game.mobile_pause):
		game.mobile_pause.pressed.emit()
	else:
		game.toggle_pause()
	check(is_instance_valid(adapter.leave_prompt) and not game.paused, "leave dialog does not pause remote match")
	var keep := find_button(adapter.leave_prompt,"KEEP PLAYING")
	if check(keep!=null,"guest can dismiss the confirmation"):
		keep.pressed.emit()
		check(adapter.leave_prompt==null and game.running,"keep playing preserves the active match")
		game.toggle_pause()
	# Give the host poll a chance to observe the rematch before the guest exits.
	await create_timer(0.25).timeout
	var leave := find_button(adapter.leave_prompt,"LEAVE")
	if check(leave != null, "guest can select Leave"):
		leave.pressed.emit()

func check_touch_leave_caption() -> void:
	if not game.uses_touch_ui():
		return
	var button: Button = game.mobile_pause
	if not check(is_instance_valid(button),"touch LAN has a leave control"):
		return
	var captions: Array[String] = []
	for child in button.get_children():
		if child is Label and child.visible:
			captions.append(child.text)
	check(button.text.is_empty() and captions==["LEAVE"], "touch LAN renders one LEAVE caption without overlapping PAUSE")
	check(button.tooltip_text == "Leave Wi-Fi match","touch LAN tooltip describes the leave action")

func press_rematch() -> void:
	var button := find_button(game.overlay,"REMATCH")
	if check(button != null, "result scene has rematch button"):
		button.pressed.emit()
		check(button.disabled and button.text=="WAITING FOR OTHER PLAYER","rematch confirms local consent while waiting")

func find_button(node: Node, caption: String) -> Button:
	if node is Button and node.text == caption:
		return node
	for child in node.get_children():
		var found := find_button(child,caption)
		if found != null:
			return found
	return null
