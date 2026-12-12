extends "res://tests/command_special_probe.gd"
## Actual keyboard projectile, then staged end-state permutations. Run at 60 Hz.
const Quality = preload("res://scripts/graphics_quality.gd")

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await ticks(4)
	Quality.set_preset(Quality.HIGH)
	var dune := Manifest.IDS.find("dune")
	var meilin := Manifest.IDS.find("meilin")
	for side in [0,1]:
		game.selection = [1,dune if side==0 else meilin,meilin if side==0 else dune,3]
		game.start_match()
		await ticks(18)
		var shooter = game.fighters[side]
		var victim = game.fighters[1-side]
		shooter.position.x = 523 if side==0 else 757
		victim.position.x = 970 if side==0 else 310
		victim.damage = 97
		await ticks(3)
		await tap(KEY_F if side==0 else KEY_J)
		await ticks(17)
		check(get_nodes_in_group("match_projectile").size()==1,"arrow in flight")
		await tap(KEY_W if side==0 else KEY_UP)
		for tick in 60:
			if game.ended: break
			await ticks()
		check(game.ended and victim.health()==0 and shooter.position.y<shooter.floor_y-50,"lethal arrow during jump")
		check(not shooter.shadow.visible and not shooter.is_physics_processing(),"airborne winner has no floating shadow")
		await ticks(24)
		check(absf(shooter.position.y-shooter.floor_y)<1 and shooter.shadow.visible,"shooter lands before victory title")
		check(shooter.art.animation==&"idle" and victim.art.animation==&"knockout" and victim.shadow.visible,"both end poses")
		check(shooter.health()==100 and victim.health()==0 and get_nodes_in_group("match_projectile").is_empty(),"no extra hit")
	for preset in [Quality.HIGH,Quality.PERFORMANCE]:
		Quality.set_preset(preset)
		for arena in range(5):
			for lethal in [false,true]:
				game.selection = [1,dune,meilin,arena]
				game.start_match()
				await ticks(18)
				var left = game.fighters[0]
				var right = game.fighters[1]
				var deck: Vector3 = game.projectile_platforms[0]
				var x := (deck.x+deck.y)*0.5
				left.position = Vector2(x,deck.z-60)
				right.position = Vector2(x,deck.z+34)
				left.shadow.hide()
				right.shadow.hide()
				if lethal:
					left.art.play(&"heavy_attack")
					left.art.set_frame_and_progress(1,0)
					right.damage = 100
				else:
					game.time_left = 0
				game.finish_match()
				if preset==Quality.PERFORMANCE:
					check(absf(left.position.y-deck.z)<1 and absf(right.position.y-right.floor_y)<1,"reduced motion immediate")
				elif lethal:
					check(left.art.animation==&"heavy_attack" and left.art.frame==1,"contact pose preserved")
				await ticks(25)
				check(absf(left.position.y-deck.z)<1,"land on frozen ledge "+str(arena))
				check(absf(right.position.y-right.floor_y)<1,"no teleport onto overhead platform")
				check(left.shadow.visible and right.shadow.visible,"ground shadows")
				check(left.art.animation==&"idle" and right.art.animation==(&"knockout" if lethal else &"idle"),"result poses")
				check(not left.is_physics_processing() and not right.is_physics_processing() and game.ended,"no resumed combat")
	game.queue_free()
	await ticks(3)
	print("MIDAIR_RESULT checks=",checks," failures=",failures)
	quit(1 if failures else 0)
