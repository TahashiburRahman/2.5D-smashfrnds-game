extends "res://tests/command_special_probe.gd"

func grant(fighter, amount: float) -> void:
	check(fighter.receive_hit(amount,-fighter.facing,true,0.0,true),"enemy damage accepted")
	fighter.stun = 0.0
	fighter.invuln = 0.0

func run() -> void:
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	await ticks(3)
	check(game.catalog.roster.size()==Manifest.COUNT,"full roster present")
	for index in range(game.catalog.roster.size()):
		await reset_round(index)
		var f = game.fighters[0]
		var target = game.fighters[1]
		check(f.finisher_charge==0 and not f.finisher_spent,"fresh round")
		grant(f,59.0)
		await tap(KEY_T)
		check(not f.finisher_ready() and not f.finisher_active,"locked at 59")
		f.damage -= 8.0
		grant(f,1.0)
		check(f.finisher_ready() and f.health()==48.0,"healing does not erase earned charge")
		f.command_cooldown = 4.0
		await tap(KEY_T)
		check(f.finisher_spent and f.finisher_active and f.command_fx.visible,"spend at windup, independent of command cooldown")
		await ticks(22)
		check(target.health()==100.0 and f.finisher_state()==62,"gold tell before impact")
		await ticks(70)
		check(target.health()==40.0,"%s deals 60 once, HP=%s" % [f.fighter_id,target.health()])
		check(f.finisher_state()==61 and target.finisher_ready(),"only victim gains charge")
		grant(f,2)
		await tap(KEY_T)
		check(f.finisher_spent and not f.finisher_active and f.finisher_charge==0,"cannot reuse")
	await reset_round(10)
	var fighter = game.fighters[0]
	grant(fighter,20)
	fighter.fall_out()
	check(fighter.finisher_charge==20 and fighter.health()==55,"fall neither awards nor erases charge")
	await reset_round(10)
	fighter = game.fighters[0]
	fighter.guard = true
	fighter.receive_hit(20,-fighter.facing,false)
	check(fighter.finisher_charge==fighter.damage and fighter.damage<20,"charge actual chip only")
	await reset_round(10)
	grant(game.fighters[0],60)
	key(KEY_L,true)
	await ticks(3)
	await tap(KEY_T)
	await ticks(85)
	check(game.fighters[1].health()==100 and game.fighters[0].finisher_spent,"front guard no chip")
	key(KEY_L,false)
	await reset_round(10)
	grant(game.fighters[0],60)
	await tap(KEY_T)
	await ticks(23)
	await tap(KEY_U)
	await ticks(70)
	check(game.fighters[1].health()==100 and game.fighters[0].finisher_spent,"dodge prevents contact")
	await reset_round(10)
	grant(game.fighters[1],60)
	await tap(KEY_O)
	check(game.fighters[1].finisher_active,"second keyboard")
	grant(game.fighters[1],1)
	check(not game.fighters[1].finisher_active and game.fighters[1].finisher_spent,"interrupted attempt consumed")
	await reset_round(10)
	grant(game.fighters[0],60)
	await combo()
	await ticks(70)
	check(game.fighters[0].finisher_ready() and game.fighters[1].health()==60,"old command unchanged")
	var session := LanSession.new()
	session.transport.hosting = true
	session.transport.ready = true
	session._apply_start(1,0,1,0,false)
	send_edge(session,3,1024)
	check(session.take_remote_edges()==0,"reject unknown bits")
	send_edge(session,4,256)
	send_edge(session,4,256)
	check(session.take_remote_edges()==256 and session.take_remote_edges()==0,"one reliable ninth action")
	send_edge(session,4,256)
	check(session.take_remote_edges()==0,"reject replay")
	var poses := PackedByteArray([1,0,8,0,0,1])
	check(LanSession._valid_finishers(PackedByteArray([62,60]),poses),"active and charged projection")
	check(not LanSession._valid_finishers(PackedByteArray([63,60]),poses),"invalid state rejected")
	check(not LanSession._valid_finishers(PackedByteArray([0,62]),poses),"active projection requires pose")
	game.queue_free()
	await ticks(3)
	print("FINISHER_RESULT checks=%d failures=%d" % [checks,failures])
	quit(1 if failures else 0)
