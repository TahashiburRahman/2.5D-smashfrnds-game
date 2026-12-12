extends "res://tests/command_special_probe.gd"

func run() -> void:
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	await ticks(3)
	game.recovery_enabled = true
	await reset_round(10)
	var a = game.fighters[0]
	var b = game.fighters[1]
	check(a.regen_cooldown == 0 and b.regen_cooldown == 0,"starts ready")
	key(KEY_Y,true)
	await ticks(2)
	check(a.health() == 100 and a.regen_cooldown == 0,"full rejects without spending")
	a.damage = 99
	await ticks(2)
	check(a.health() == 1,"holding full press cannot auto-fire on damage")
	key(KEY_Y,false)
	await ticks(2)
	a.finisher_charge = 59
	await tap(KEY_Y)
	check(a.health() == 16 and a.regen_cooldown > 29.8,"Y heals 15")
	check(a.finisher_charge == 59 and game.recovery_ready_at[0] == 180,"heavy recovery and finisher independent")
	check(game.regen_labels[0].text == "[Y] REGEN 30s","desktop timer")
	check(game.regen_labels[0].position.x+game.regen_labels[0].get_minimum_size().x < game.recovery_labels[0].position.x,"cooldowns don't overlap")
	await tap(KEY_Y)
	check(a.health() == 16,"repeat denied")
	b.damage = 2.5
	await tap(KEY_I)
	check(b.health() == 100 and b.regen_cooldown > 29.8,"I independently capped")
	a.reset_after_fall()
	check(a.regen_cooldown > 29,"fall doesn't reset")
	a.regen_cooldown = 30.0
	for frame in range(1799):
		a.step_regen(1.0/60)
	check(not a.can_regen(),"still locked frame 1799")
	a.step_regen(1.0/60)
	check(a.can_regen(),"ready at 30s")
	a.regen_cooldown = 0.04
	key(KEY_Y,true)
	await ticks(8)
	check(a.health() == 16 and a.can_regen(),"held across cooldown rejected")
	key(KEY_Y,false)
	await ticks(2)
	await tap(KEY_Y)
	check(a.health() == 31,"fresh edge accepted after cooldown")
	await reset_round(10)
	a = game.fighters[0]
	b = game.fighters[1]
	check(a.regen_cooldown == 0 and b.regen_cooldown == 0,"rematch reset")
	a.damage = 50
	game.match_loading = true
	await tap(KEY_Y)
	check(a.health() == 50 and a.regen_cooldown == 0,"loading blocked")
	key(KEY_Y,true)
	await ticks(2)
	game.match_loading = false
	await ticks(2)
	check(a.health() == 50 and a.regen_cooldown == 0,"held loading press discarded")
	key(KEY_Y,false)
	await ticks(2)
	b.damage = 100
	check(not b.can_regen(),"dead rejected")
	await tap(KEY_Y)
	check(game.ended and a.health() == 50 and a.regen_cooldown == 0,"post KO winner cannot regenerate")
	await ticks(65)
	await reset_round(1,4,true)
	b = game.fighters[1]
	b.damage = 50
	await tap(KEY_I)
	check(not b.can_regen() and b.regen_cooldown == 0,"CPU unchanged")
	var session := LanSession.new()
	session.transport.hosting = true
	session.transport.ready = true
	session._apply_start(1,0,1,0,false)
	send_edge(session,4,512)
	check(session.take_remote_edges()==512,"reliable action bit")
	send_edge(session,4,512)
	check(session.take_remote_edges()==0,"replayed edge rejected")
	var bad := PackedInt32Array([30001,0])
	check(session.send_snapshot(1,Vector2.ZERO,Vector2.ZERO,100,100,100,PackedByteArray([0,0,0,0,0,1]),[],false,PackedInt32Array([0,0,0,0]),PackedByteArray([0,0]),bad)==ERR_INVALID_PARAMETER,"invalid timer rejected")
	game.queue_free()
	await ticks(3)
	print("REGEN_RESULT checks=%d failures=%d" % [checks, failures])
	quit(1 if failures else 0)
