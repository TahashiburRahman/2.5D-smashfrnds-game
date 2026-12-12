extends "res://tests/command_special_probe.gd"
## Five real arenas, both seats. Optional READABILITY_CAPTURES for GL mode.
const Geometry = preload("res://scripts/combat_geometry.gd")
var out := OS.get_environment("READABILITY_CAPTURES")

func snap(label: String) -> void:
	if not out.is_empty() and DisplayServer.get_name()!="headless":
		RenderingServer.force_draw(true)
		check(root.get_texture().get_image().save_png(out.path_join(label+".png"))==OK,label)

func press(action: String) -> void:
	Input.action_press(action)
	await ticks()
	Input.action_release(action)

func arrange(id: String, seat: int, stage: int, opponent: String, gap: float) -> void:
	var i := Manifest.IDS.find(id)
	var j := Manifest.IDS.find(opponent)
	game.selection = [1,i if seat==0 else j,j if seat==0 else i,stage]
	game.start_match()
	game.fighters[0].position.x=640.0-gap/2
	game.fighters[1].position.x=640.0+gap/2
	await ticks(12)
	check(game.fighters[seat].fighter_id==id and game.fighters[seat].is_on_floor(),"spawn "+id)

func run() -> void:
	root.size=Vector2i(740,360)
	set_meta(&"smashfrnds_open_setup",true)
	game=load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await ticks(4)
	check(game.arena_pool.size()==5,"five arenas")
	for id in ["orrik","benu","ghum"]:
		for seat in [0,1]:
			var prefix := "p%d_"%(seat+1)
			for stage in range(5):
				for button in ["light","heavy"]:
					await arrange(id,seat,stage,"blaze",68)
					var a=game.fighters[seat]
					var b=game.fighters[1-seat]
					var move: Dictionary=a.profile[button]
					var edge: float=move.reach*Geometry.MELEE_REACH_SCALE
					var front: Vector2 = Vector2.RIGHT*a.facing
					check(Geometry.melee_hits(Vector2.ZERO,a.facing,front*(edge-0.1),move) and not Geometry.melee_hits(Vector2.ZERO,a.facing,front*(edge+0.1),move),"melee edge")
					var label := "%s_%s_%d"%[id,button,seat]
					await press(prefix+button)
					await ticks(3)
					check(a.art.frame==0 and not a.attack_fired and b.health()==100 and a.invuln==0,"unprotected tell "+label)
					if stage==2: snap(label+"_tell")
					for n in 20:
						if a.attack_fired: break
						await ticks()
					check(a.attack_fired and a.art.frame==1 and b.health()==100-move.damage,"contact "+label+" HP="+str(b.health()))
					if stage==2:
						print(label," elapsed=",a.attack_elapsed," remaining=",a.attack_left," velocity=",b.velocity)
						snap(label+"_hit")
					if id=="orrik" and button=="heavy":
						check(absf(b.velocity.x)>500 and absf(b.velocity.y)<0.26*absf(b.velocity.x),"Pass Shove horizontal impulse")
					if id=="ghum" and button=="heavy":
						check(a.attack_left>0.37,"Tail Roll commits to recovery")
					await ticks(26)
					check(b.health()==100-move.damage,"one contact only "+label)
		for mode in ["guard","dodge","jump","punish","rush","air"]:
			var gap := 68
			if mode=="punish": gap={"orrik":113,"benu":96,"ghum":131}[id]
			await arrange(id,0,0,"thorn" if mode=="punish" else ("meilin" if mode=="dodge" else "blaze"),gap)
			var a=game.fighters[0]
			var b=game.fighters[1]
			if mode=="guard": Input.action_press("p2_block")
			if mode=="air":
				await press("p1_jump")
				await ticks(5)
			if mode=="jump": await press("p2_jump")
			await press("p1_heavy")
			await ticks(5)
			if mode in ["rush","dodge"]: await press("p2_dodge")
			await ticks(9)
			Input.action_release("p2_block")
			if mode=="guard":
				check(is_equal_approx(b.health(),100-float(a.profile.heavy.damage)*float(b.profile.guard)),"guard "+id)
			else:
				check(b.health()==100,"%s %s escaped (%s)"%[id,mode,b.health()])
			if mode=="rush":
				check(a.health()<100 and a.attack_left==0,"rush interrupt "+id)
			if mode=="punish":
				check(a.attack_left>0.14,"committed whiff "+id)
				await press("p2_light")
				await ticks(9)
				check(a.health()<100 and a.stun>0,"Thorn punish "+id)
		if id=="ghum":
			await arrange(id,0,2,"blaze",88)
			await press("p1_heavy")
			await ticks(9)
			await press("p2_jump")
			await ticks(4)
			check(game.fighters[0].attack_fired and game.fighters[1].health()==100,"late jump clears Tail Roll")
		if id=="benu":
			await arrange(id,0,2,"blaze",112)
			await press("p1_light")
			await ticks(12)
			check(game.fighters[1].health()==93,"Long Step reaches beyond Pin Turn")
	game.queue_free()
	await ticks(3)
	print("PORTER_DANCER_BAKER_RESULT checks=",checks," failures=",failures)
	quit(1 if failures else 0)
