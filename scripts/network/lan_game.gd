extends RefCounted
## Opt-in LAN preview adapter. No public matchmaking, discovery, or automatic port forwarding.
const Buoy = preload("res://scripts/rescue_ring.gd")
const Session = preload("res://scripts/network/lan_session.gd")
const Transport = preload("res://scripts/network/lan_transport.gd")
const ProjectileProjection = preload("res://scripts/network/lan_projection.gd")

var game: Node
var session: RefCounted
var lobby: Control
var status: Label
var host_ip: OptionButton
var join_ip: LineEdit
var start_button: Button
var wanted_config := Vector3i.ZERO
var wanted_recovery := false
var active_epoch := 0
var snapshot_tick := 0
var applied_tick := -1
var guest_pressed_previous := 0
var remote_held := 0
var remote_edges := 0
var started_at_ms := 0
var projection: Node2D
var leave_prompt: Control

func _android_preview_marker(marker: String) -> void:
	if OS.has_feature("android") and OS.has_feature("lan_preview"):
		print(marker)

func _init(owner: Node) -> void:
	game = owner

func add_menu_button(parent: Control) -> void:
	game.button_at(parent,"WI-FI 1V1 PREVIEW",Rect2(974,637,222,38),open_lobby)

func open_lobby() -> void:
	wanted_config = Vector3i(game.pick1.selected,game.pick2.selected,game.pickmap.selected)
	wanted_recovery = game.recovery_enabled
	game.selection = [game.mode.selected,wanted_config.x,wanted_config.y,wanted_config.z]
	game.menu.hide()
	lobby = game.screen()
	var card: Control = game.panel(lobby,Rect2(300,140,680,440),Color("142132"))
	game.text_at(card,"WI-FI 1V1 PREVIEW",Vector2(36,24),30)
	game.text_at(card,"Both players must use the same preview build and Wi-Fi.",Vector2(36,74),17)
	game.text_at(card,"Host address",Vector2(36,122),18)
	host_ip = OptionButton.new()
	host_ip.position = Vector2(194,112)
	host_ip.size = Vector2(230,44)
	host_ip.disabled = true
	for address in IP.get_local_addresses():
		if is_private_ipv4(address) and not address.begins_with("127."):
			host_ip.add_item(address)
			host_ip.disabled = false
	if host_ip.item_count == 0:
		host_ip.add_item("No private Wi-Fi IP found")
	card.add_child(host_ip)
	var host_button: Button = game.button_at(card,"HOST",Rect2(460,112,182,44),func():
		if host_ip.disabled:
			status.text = "Connect to Wi-Fi before hosting."
			return
		open_connection(true,host_ip.get_item_text(host_ip.selected)))
	host_button.disabled = host_ip.disabled
	game.text_at(card,"Join address",Vector2(36,180),18)
	join_ip = LineEdit.new()
	join_ip.position = Vector2(194,170)
	join_ip.size = Vector2(230,44)
	join_ip.placeholder_text = "192.168.1.10"
	join_ip.max_length = 15
	card.add_child(join_ip)
	game.button_at(card,"JOIN",Rect2(460,170,182,44),func(): open_connection(false,join_ip.text.strip_edges()))
	var rules := "Healing on" if wanted_recovery else "Healing off"
	var summary := "%s vs %s  /  %s  /  %s" % [game.catalog.roster[wanted_config.x].name,game.catalog.roster[wanted_config.y].name,game.arena_pool[wanted_config.z].name,rules]
	var config_summary: Label = game.muted_at(card,summary,Vector2(36,229),16)
	config_summary.name = &"HostMatchSummary"
	config_summary.size = Vector2(606,26)
	config_summary.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	status = game.text_at(card,"Host's setup governs both players.",Vector2(36,264),17)
	status.size = Vector2(606,52)
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	start_button = game.button_at(card,"START MATCH",Rect2(348,330,294,52),request_start)
	start_button.disabled = true
	game.button_at(card,"BACK",Rect2(36,330,294,52),func(): game.show_menu())
	_android_preview_marker("SMASHFRNDS_ANDROID_LAN_LOBBY_READY")

static func is_private_ipv4(address: String) -> bool:
	if not address.is_valid_ip_address() or address.contains(":"):
		return false
	var octets := address.split(".")
	if octets.size() != 4:
		return false
	var one := int(octets[0])
	var two := int(octets[1])
	return one == 10 or one == 127 or (one == 172 and two >= 16 and two <= 31) or (one == 192 and two == 168)

func open_connection(as_host: bool, address: String, port: int = Transport.PORT) -> Error:
	if as_host and not Session.valid_config(wanted_config.x,wanted_config.y,wanted_config.z):
		set_status("Choose valid fighters and an arena before hosting.")
		return ERR_INVALID_PARAMETER
	if not is_private_ipv4(address):
		set_status("Enter the host’s private IPv4 address.")
		return ERR_INVALID_PARAMETER
	if session:
		session.close()
	session = Session.new()
	var error: Error = session.transport.host(port,address) if as_host else session.transport.join(address,port)
	if error != OK:
		set_status("Could not %s: %s" % ["open the host" if as_host else "join",error_string(error)])
		session.close()
		session = null
		return error
	started_at_ms = Time.get_ticks_msec()
	set_status(("Waiting for a friend. Share %s." % address) if as_host else "Connecting to %s…" % address)
	sync_lobby()
	return OK

func set_status(value: String) -> void:
	if is_instance_valid(status):
		status.text = value

func sync_lobby() -> void:
	if not is_instance_valid(start_button):
		return
	start_button.disabled = not session or not session.transport.hosting or not session.transport.ready

func request_start() -> void:
	if session and session.transport.hosting and session.transport.ready:
		if not Session.valid_config(wanted_config.x,wanted_config.y,wanted_config.z):
			set_status("Choose valid fighters and an arena before hosting.")
			return
		session.start_match(wanted_config.x,wanted_config.y,wanted_config.z,wanted_recovery)

func is_lan_match() -> bool:
	return active_epoch > 0 and session != null

func is_guest_match() -> bool:
	return is_lan_match() and not session.transport.hosting

func tick() -> void:
	if not session:
		return
	session.poll()
	if session.phase == Session.Phase.DISCONNECTED:
		clear_connection()
		game.show_menu()
		game.text_at(game.menu,"Wi-Fi peer disconnected.",Vector2(630,646),16)
		return
	if is_instance_valid(lobby):
		if session.transport.incompatible:
			set_status("Different build, roster or rules. Use the same build on both devices.")
		elif session.transport.ready:
			set_status("Connected. Start when ready." if session.transport.hosting else "Connected. Waiting for the host to start.")
		elif session.transport.hosting and session.transport.incompatible_joiner:
			set_status("Guest build, roster or rules differ. Use the same build on both devices.")
		elif not session.transport.hosting and Time.get_ticks_msec()-started_at_ms > 8000:
			session.close()
			session = null
			set_status("No compatible host responded. Check Wi-Fi, address and firewall, then rejoin.")
		sync_lobby()
		if not session:
			return
	if session.phase == Session.Phase.MATCH and active_epoch != session.epoch:
		load_match()
	if not is_lan_match():
		return
	if session.transport.hosting:
		remote_held = session.remote_input()
		remote_edges = session.take_remote_edges()
		if session.phase == Session.Phase.RESULTS and session.local_wants_rematch and session.remote_wants_rematch:
			session.start_match(wanted_config.x,wanted_config.y,wanted_config.z,wanted_recovery)
		elif game.running and session.phase == Session.Phase.MATCH:
			snapshot_tick += 1
			if snapshot_tick % 2 == 0:
				publish_snapshot(false)
	else:
		if session.phase == Session.Phase.MATCH:
			var held: int = Session.local_input()
			# Mirror Fighter.fresh_action: a touch hold may be sampled before
			# its event edge, but it must produce only one reliable packet.
			var pressed := held & (Session.SESSION_MASK & ~3)
			for i in range(2,Session.ACTIONS.size()):
				if Input.is_action_just_pressed("p1_" + Session.ACTIONS[i]):
					pressed |= 1 << i
			var edges := pressed & ~guest_pressed_previous
			guest_pressed_previous = pressed
			session.submit_input(held,edges)
		apply_snapshot()
		if session.phase == Session.Phase.RESULTS and game.running:
			game.finish_match(session.result-1)

func load_match() -> void:
	if is_instance_valid(lobby):
		lobby.hide()
		lobby.queue_free()
		lobby = null
	dismiss_leave_prompt()
	active_epoch = session.epoch
	applied_tick = -1
	snapshot_tick = 0
	guest_pressed_previous = 0
	var config: Vector3i = session.config
	if config.x >= game.catalog.roster.size() or config.y >= game.catalog.roster.size() or config.z >= game.arena_pool.size():
		# Defense in depth if a custom build omits one of the public assets.
		clear_connection()
		game.show_menu()
		game.text_at(game.menu,"Wi-Fi match content unavailable in this build.",Vector2(32,683),16)
		return
	game.selection = [1,config.x,config.y,config.z]
	game.start_match()
	if session.transport.hosting:
		game.fighters[1].external_input = read_remote_action
		game.fighters[1].external_command = read_remote_command
	else:
		for fighter in game.fighters:
			fighter.set_physics_process(false)
			fighter.art.pause()
		projection = ProjectileProjection.new()
		projection.z_index = 12
		game.stage_root.add_child(projection)
		_android_preview_marker("SMASHFRNDS_ANDROID_LAN_JOINED")

func read_remote_action(action: String, held: bool) -> bool:
	var index := Session.ACTIONS.find(action)
	return index >= 0 and (((remote_held if held else remote_edges) & (1 << index)) != 0)

func read_remote_command(available: bool) -> int:
	return session.take_remote_command(available) if session != null and is_lan_match() else 0

func publish_snapshot(reliable: bool) -> void:
	if game.fighters.size() != 2:
		return
	var a = game.fighters[0]
	var b = game.fighters[1]
	var poses := PackedByteArray()
	for fighter in [a,b]:
		poses.append(maxi(0,Session.CLIPS.find(fighter.art.animation)))
		poses.append(clampi(fighter.art.frame,0,31))
		poses.append((1 if fighter.art.flip_h else 0) | (2 if fighter.shield.visible else 0) | (4 if not fighter.visible else 0) | (fighter.projected_command_flags() << 3))
	var shots: Array = []
	for shot in game.get_tree().get_nodes_in_group("match_projectile"):
		if shot.live and shot.is_visible_in_tree():
			var color: int = shot.tint.to_rgba32()
			if shot.ring_seat:
				color = Buoy.encode(shot.ring_seat,shot.reflected,shot.direction)
			shots.append([shot.position,color])
			if shots.size() == Session.MAX_PROJECTILES:
				break
	var state := PackedInt32Array([0,0,0,0])
	for i in range(2):
		if game.recovery_active:
			state[i] = clampi(roundi((game.time_left-game.recovery_ready_at[i])*1000.0),0,Session.RECOVERY_MAX_MS)
		state[i+2] = game.network_taal_hud_state(i)
	var regen := PackedInt32Array([ceili(a.regen_cooldown * 1000.0),ceili(b.regen_cooldown * 1000.0)])
	session.send_snapshot(snapshot_tick,a.position,b.position,a.health(),b.health(),game.time_left,poses,shots,reliable,state,PackedByteArray([a.finisher_state(),b.finisher_state()]),regen)

func apply_snapshot() -> void:
	var frame: Dictionary = session.latest_snapshot
	if frame.is_empty() or frame.tick <= applied_tick or game.fighters.size() != 2:
		return
	var first_snapshot := applied_tick == -1
	applied_tick = frame.tick
	# Snapshot precedes this tick's host physics update; render the last
	# integrated platform state beside the authoritative fighter positions.
	game.apply_dynamic_platform_tick(maxi(0,frame.tick-1))
	game.time_left = frame.seconds
	for i in range(2):
		var fighter = game.fighters[i]
		fighter.position = frame.positions[i]
		fighter.damage = 100.0 - frame.hp[i]
		var flags: int = frame.poses[i*3+2]
		fighter.art.animation = Session.CLIPS[frame.poses[i*3]]
		var total: int = fighter.art.sprite_frames.get_frame_count(fighter.art.animation)
		fighter.art.set_frame_and_progress(clampi(frame.poses[i*3+1],0,maxi(0,total-1)),0.0)
		fighter.art.flip_h = (flags & 1) != 0
		if fighter.fighter_id=="kheya" and fighter.art.material is ShaderMaterial:
			var away := false
			for shot in frame.shots:
				if Buoy.seat(shot[1].to_rgba32())==i+1:
					away = true
					break
			fighter.art.material.set_shader_parameter("buoy_away",away)
		fighter.shield.visible = (flags & 2) != 0
		fighter.visible = (flags & 4) == 0
		fighter.project_finisher_state(frame.finishers[i])
		fighter.regen_cooldown = frame.regen_ms[i] * 0.001
		fighter.project_command_flags(flags >> 3)
		if game.recovery_active:
			game.recovery_ready_at[i] = game.time_left-float(frame.hud_state[i])*0.001
		game.apply_network_taal_hud(i,frame.hud_state[i+2])
	if is_instance_valid(projection):
		projection.set_shots(frame.shots)
	game.update_hud()
	if first_snapshot:
		_android_preview_marker("SMASHFRNDS_ANDROID_LAN_SNAPSHOT_APPLIED")

func publish_finish(winner: int) -> void:
	if is_lan_match() and session.transport.hosting and session.phase == Session.Phase.MATCH:
		snapshot_tick += 1
		publish_snapshot(true)
		session.finish_match(winner+1)

func request_rematch(button: Button) -> void:
	if session and session.request_rematch() == OK:
		button.text = "WAITING FOR OTHER PLAYER"
		button.disabled = true

func dismiss_leave_prompt() -> void:
	if is_instance_valid(leave_prompt):
		leave_prompt.hide()
		leave_prompt.queue_free()
	leave_prompt = null

func toggle_leave_prompt() -> void:
	if is_instance_valid(leave_prompt):
		dismiss_leave_prompt()
		return
	if not game.running:
		return
	leave_prompt = game.screen()
	var card: Control = game.panel(leave_prompt,Rect2(420,235,440,248),Color("142132"))
	game.text_at(card,"LEAVE WI-FI MATCH?",Vector2(36,32),28)
	game.text_at(card,"The match continues unless you leave.",Vector2(36,82),16)
	game.button_at(card,"KEEP PLAYING",Rect2(36,135,368,45),toggle_leave_prompt)
	game.button_at(card,"LEAVE",Rect2(36,189,368,45),func(): game.show_menu())

func clear_connection() -> void:
	if session:
		session.close()
	session = null
	active_epoch = 0
	remote_held = 0
	remote_edges = 0
	if is_instance_valid(lobby):
		lobby.hide()
		lobby.queue_free()
	lobby = null
	dismiss_leave_prompt()
