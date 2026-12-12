extends SceneTree

const Specials = preload("res://scripts/command_specials.gd")
const Sequence = preload("res://scripts/command_input.gd")
const Mobile = preload("res://scripts/mobile_controls.gd")
const LanSession = preload("res://scripts/network/lan_session.gd")
const Transport = preload("res://scripts/network/lan_transport.gd")
var game
var controls
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, detail: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(detail)

func ticks(count: int = 1) -> void:
	for _i in range(count):
		await physics_frame
		await process_frame

func key(code: int, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)

func tap(code: int) -> void:
	key(code,true)
	await ticks(2)
	key(code,false)
	await ticks(2)

func touch(action: String, index: int, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.pressed = pressed
	for button in Mobile.BUTTONS:
		if button.action == action:
			event.position = controls.get_global_transform_with_canvas()*controls.button_center(button)
			controls._input(event)
			return
	check(false,"touch API found %s" % action)

func touch_tap(action: String) -> void:
	touch(action,0,true)
	await ticks(2)
	touch(action,0,false)
	await ticks(2)

func reset_round(index: int, defender: int = 4, versus_cpu: bool = false) -> void:
	game.selection = [0 if versus_cpu else 1,index,defender,0]
	game.start_match()
	game.fighters[0].position.x = 540.0
	game.fighters[1].position.x = 630.0
	await ticks(12)
	if not versus_cpu:
		check(game.fighters[0].is_on_floor(),"attacker grounded in the actual arena")

func combo() -> void:
	await tap(KEY_S)
	await tap(KEY_S)
	await tap(KEY_F)

func send_edge(session, tick: int, buttons: int) -> void:
	var packet := LanSession._new_packet(LanSession.PLAYER_EDGE,12,session.epoch)
	packet.encode_u32(6,tick)
	packet.encode_u16(10,buttons)
	session._on_message(packet)

func run() -> void:
	var seq := Sequence.new()
	check(not seq.feed(4,true,false) and not seq.feed(6,true,false) and seq.feed(7,false,true),"ordered Down Down Light completes")
	check(not seq.feed(9,true,false) and not seq.feed(40,true,false) and not seq.feed(41,false,true),"late second Down cannot complete")
	check(not seq.feed(42,true,false) and not seq.feed(42,true,false) and not seq.feed(44,false,true),"duplicate Down tick is not a second tap")
	check(not seq.feed(50,true,false) and not seq.feed(53,true,false) and not seq.feed(54,false,true,true),"interruption flushes ready combo")
	check(not seq.feed(55,true,false) and not seq.feed(58,true,true),"same-tick Down+Light is not the approved sequence")
	check(not seq.feed(60,true,false) and not seq.feed(63,true,false) and not seq.feed(85,false,true),"late Light remains a normal press")

	var session := LanSession.new()
	session.transport.hosting = true
	session.transport.ready = true
	session._apply_start(1,0,1,0,false)
	send_edge(session,100,LanSession.COMMAND_DOWN)
	send_edge(session,103,LanSession.COMMAND_DOWN)
	send_edge(session,106,LanSession.COMMAND_LIGHT)
	check(session.take_remote_command(true) and not session.take_remote_command(true),"coalesced input delivery keeps all three ordered presses exactly once")
	send_edge(session,110,LanSession.COMMAND_DOWN)
	send_edge(session,115,LanSession.COMMAND_DOWN)
	send_edge(session,116,LanSession.COMMAND_LIGHT)
	check(not session.take_remote_command(false) and not session.take_remote_command(true),"ineligible remote state flushes queued inputs")
	send_edge(session,120,LanSession.COMMAND_DOWN)
	send_edge(session,125,LanSession.COMMAND_DOWN)
	session._apply_start(2,0,1,0,false)
	send_edge(session,130,LanSession.COMMAND_LIGHT)
	check(not session.take_remote_command(true),"no partial command survives a LAN rematch")
	check(Transport.VERSION>=10,"wire protocol changed; mixed-version behavior covered by LAN transport probe")
	check(LanSession._valid_poses(PackedByteArray([5,1,255,4,1,8])),"all five command phase bits are valid snapshot state")

	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	await ticks(3)
	check(game.catalog.roster.size()==11,"all eleven command profiles correspond to the live roster")
	var kinds := {}
	for index in range(game.catalog.roster.size()):
		var id: String = game.catalog.roster[index].id
		check(Specials.MOVES.has(id),"%s has a defined command move" % id)
		if not Specials.MOVES.has(id):
			continue
		var profile: Dictionary = Specials.MOVES[id]
		kinds[profile.kind] = true
		await reset_round(index)
		var fighter = game.fighters[0]
		var target = game.fighters[1]
		await combo()
		check(not fighter.command_move.is_empty() and fighter.command_move.name == profile.name,"%s uses the real keyboard mapping to begin its named command" % id)
		check(target.health()==100.0 and fighter.projected_command_flags()>0,"%s has visible windup without early damage" % id)
		await ticks(100)
		check(is_equal_approx(target.health(),60.0),"%s dealt exactly 40 HP once to the target (HP %0.1f)" % [id,target.health()])
		check(fighter.command_move.is_empty() and fighter.command_cooldown>0.0,"%s definitely returns to idle-ready recovery with cooldown" % id)
	check(kinds.size()==11,"eleven distinct geometry styles")

	await reset_round(1)
	await combo()
	await ticks(55)
	var fighter = game.fighters[0]
	check(fighter.command_cooldown>0,"cooldown persists after recovery")
	await combo()
	check(fighter.command_move.is_empty() and fighter.art.animation==&"light_attack","cooldown leaves a normal Light")
	await reset_round(0)
	key(KEY_S,true)
	await ticks(10)
	await tap(KEY_F)
	key(KEY_S,false)
	await ticks(1)
	check(game.fighters[0].command_move.is_empty() and game.fighters[0].art.animation==&"light_attack","holding Down cannot produce two taps")

	await reset_round(2)
	key(KEY_L,true)
	await ticks(4)
	await combo()
	await ticks(32)
	check(game.fighters[0].attack_fired and game.fighters[1].health()==100.0,"front guard consumes one command hit without chip")
	key(KEY_L,false)
	await ticks(1)
	await reset_round(2)
	await combo()
	await ticks(11)
	key(KEY_U,true)
	await ticks(2)
	key(KEY_U,false)
	check(game.fighters[1].dodge_left>0,"defender used the normal dodge input")
	await ticks(35)
	check(game.fighters[1].health()==100.0,"well-timed dodge escapes damage")

	await reset_round(0)
	controls = Mobile.new()
	root.add_child(controls)
	controls.configure(Vector2(1280,720),1,1,false)
	controls.set_active(true)
	await touch_tap("p1_down")
	await touch_tap("p1_down")
	await touch_tap("p1_light")
	check(not game.fighters[0].command_move.is_empty(),"real eight-button touch routing enters the command")
	await ticks(58)
	check(game.fighters[1].health()==60.0,"touch command uses same damage path")
	await reset_round(0)
	var ledge: Vector3 = game.arena_pool[0].ledges[0]
	game.fighters[0].position = Vector2((ledge.x+ledge.y)*0.5,ledge.z-1)
	await ticks(8)
	check(game.fighters[0].can_drop_through_platform(),"fighter can stand on a one-way ledge")
	touch("p1_down",0,true)
	touch("p1_jump",1,true)
	await ticks(2)
	check(game.fighters[0].drop_left>0 and game.fighters[0].command_move.is_empty(),"Down + Jump still drops through the ledge")
	touch("p1_down",0,false)
	touch("p1_jump",1,false)
	controls.queue_free()

	await reset_round(0,4,true)
	await ticks(140)
	check(game.fighters[1].cpu and game.fighters[1].command_cooldown==0.0,"CPU uses existing behavior and does not synthesize player commands")
	game.queue_free()
	await ticks(2)
	print("SMASHFRNDS_COMMAND_SPECIALS_RESULT checks=%d failures=%d" % [checks,failures])
	quit(1 if failures else 0)
