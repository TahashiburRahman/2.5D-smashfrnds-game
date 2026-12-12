extends "res://tests/command_special_probe.gd"
## Run with --fixed-fps 60. Verify local pose accents without altering gameplay.
const Quality = preload("res://scripts/graphics_quality.gd")

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await ticks(4)
	Quality.set_preset(Quality.HIGH)
	check(game.catalog.roster.size()==Manifest.COUNT,"roster")
	for i in range(game.catalog.roster.size()):
		for heavy in [false,true]:
			await reset_round(i,1)
			var a = game.fighters[0]
			var b = game.fighters[1]
			var motion = a.get_node("FighterMotion")
			var button := "p1_heavy" if heavy else "p1_light"
			Input.action_press(button)
			await ticks(2)
			Input.action_release(button)
			var contacts := []
			a.strike.connect(func(who,_heavy): contacts.append(who.art.frame))
			var poses := {}
			for n in range(40):
				await ticks()
				if motion.previous == a.attack_clip(heavy):
					poses[motion.step] = motion.pose
			check(contacts == [1],a.fighter_id+" one contact")
			check(poses.has(0) and poses[0].x<0,a.fighter_id+" anticipation")
			check(poses.has(1) and poses[1].x>0,a.fighter_id+" extension")
			check(poses.has(2) and poses[2].x<poses[1].x,a.fighter_id+" release")
			check(a.art.offset == game.catalog.visual_settings(a.fighter_id).offset,a.fighter_id+" anchored")
			check(b.health() > 0,"nonlethal")
	await reset_round(4,1)
	var titan = game.fighters[0]
	var victim = game.fighters[1]
	victim.damage = 98
	Input.action_press("p1_heavy")
	await ticks(2)
	Input.action_release("p1_heavy")
	for frame in range(25):
		if game.ended:
			break
		await ticks()
	check(game.ended and titan.art.animation==&"heavy_attack" and titan.art.frame==1,"winning contact visible")
	check(not titan.command_fx.visible and not victim.command_fx.visible,"effects retired")
	await ticks(9)
	check(titan.art.frame==2 and victim.art.animation==&"knockout","follow-through")
	await ticks(30)
	check(titan.art.animation==&"idle" and victim.art.animation==&"knockout","stance and down")
	await ticks(32)
	for arena in [1,4]:
		for quiet in [false,true]:
			game.selection=[1,4,1,arena]
			game.start_match()
			await ticks(10)
			game.apply_dynamic_platform_tick(58)
			var rail: Vector3 = game.projectile_platforms[1]
			var target = game.fighters[1]
			target.position = Vector2((rail.x+rail.y)*0.5,rail.z)
			target.damage = 100
			Quality.set_preset(Quality.PERFORMANCE if quiet else Quality.HIGH)
			game.finish_match()
			await ticks(40)
			check(absf(target.position.y-rail.z)<0.1,"actual ledge height %s %s" % [arena,quiet])
			await ticks(28)
	game.queue_free()
	await ticks(3)
	print("MOTION_CONTACT checks=%d failures=%d" % [checks,failures])
	quit(1 if failures else 0)
