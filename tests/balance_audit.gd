extends SceneTree
## Expanded balance audit. Unmodified production profiles, both starting sides,
## all three arenas and two seed sets. One arena/seed per process (90 matches).
var game

func _initialize() -> void:
	call_deferred("run_audit")

func run_audit() -> void:
	var arena := int(OS.get_environment("BALANCE_ARENA"))
	var trial := int(OS.get_environment("BALANCE_TRIAL"))
	var full_round := OS.get_environment("BALANCE_MODE")=="full"
	var seconds := 181 if full_round else 30
	var expected := 30 if full_round else 90
	if arena<0 or arena>2 or trial<0 or trial>2 or (trial==2)!=full_round:
		push_error("Invalid audit shard")
		quit(1)
		return
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	if not game.catalog.problems.is_empty() or game.catalog.roster.size()!=10:
		push_error("Balance catalog failed")
		quit(1)
		return
	var matches := 0
	var finished := 0
	for i in range(10):
		for j in range(i+1,10):
			if full_round and (i+j)%3!=arena:
				continue
			for side in range(2):
				var match_seed := 17201+trial*100000+arena*10000+i*101+j*17
				seed(match_seed)
				game.selection = [0,i if side==0 else j,j if side==0 else i,arena]
				game.start_match()
				game.fighters[0].cpu = true
				for frame in range(seconds*60):
					await physics_frame
					if game.ended:
						break
				await process_frame
				var a = game.fighters[0]
				var b = game.fighters[1]
				if not is_finite(float(a.damage)) or not is_finite(float(b.damage)) or a.health()<0 or b.health()<0:
					push_error("Invalid match state")
					quit(1)
					return
				var margin: float = a.health()-b.health()
				var damage_margin: float = b.damage-a.damage
				var winner := 0
				if margin>0 or (margin==0 and damage_margin>0.01):
					winner = 1
				elif margin<0 or (margin==0 and damage_margin< -0.01):
					winner = -1
				matches += 1
				if game.ended:
					finished += 1
				print("AUDIT_MATCH ",JSON.stringify({"arena":arena,"trial":trial,"seed":match_seed,"left":a.fighter_id,"right":b.fighter_id,"winner":winner,"health":[a.health(),b.health()],"damage":[snappedf(a.damage,0.1),snappedf(b.damage,0.1)],"finished":game.ended}))
				game.show_menu()
				await process_frame
	print("AUDIT_RESULT ",JSON.stringify({"arena":arena,"trial":trial,"matches":matches,"finished":finished,"mode":"full" if full_round else "short"}))
	game.queue_free()
	await process_frame
	quit(0 if matches==expected and (not full_round or finished==expected) else 1)
