extends SceneTree
## Short, deterministic CPU-vs-CPU balance diagnostics, not a human tier list.
const SUBJECTS = ["blaze","meilin"]
const SECONDS := 20
var game
var totals: Dictionary = {}

func _initialize() -> void:
	call_deferred("run_bench")

func index_for(id: String) -> int:
	for i in range(game.catalog.roster.size()):
		if game.catalog.roster[i]["id"]==id:
			return i
	return -1

func run_bench() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	if not game.catalog.problems.is_empty():
		push_error("Balance catalog failed")
		quit(1)
		return
	for subject in SUBJECTS:
		totals[subject] = {"win":0,"loss":0,"draw":0,"stock_margin":0,"damage_margin":0.0}
		for entry in game.catalog.roster:
			var rival := str(entry["id"])
			if rival==subject:
				continue
			for side in range(2):
				# Same map/seed per mirrored pair; use all three maps across rivals.
				var arena := (index_for(rival)+index_for(subject))%3
				seed(6100+index_for(rival)*31+index_for(subject)*17)
				var left := index_for(subject) if side==0 else index_for(rival)
				var right := index_for(rival) if side==0 else index_for(subject)
				game.selection = [0,left,right,arena]
				game.start_match()
				game.fighters[0].cpu = true
				for frame in range(SECONDS*60):
					await physics_frame
					if game.ended:
						break
				await process_frame
				var a = game.fighters[side]
				var b = game.fighters[1-side]
				var stock_margin: int = a.stocks-b.stocks
				var damage_margin: float = b.damage-a.damage
				var result := "draw"
				if stock_margin>0 or (stock_margin==0 and damage_margin>0.01):
					result = "win"
				elif stock_margin<0 or (stock_margin==0 and damage_margin< -0.01):
					result = "loss"
				totals[subject][result] += 1
				totals[subject]["stock_margin"] += stock_margin
				totals[subject]["damage_margin"] += damage_margin
				print("BALANCE_MATCH ",JSON.stringify({"subject":subject,"rival":rival,"side":side+1,"arena":arena,"result":result,"stocks":[a.stocks,b.stocks],"damage":[snappedf(a.damage,0.1),snappedf(b.damage,0.1)]}))
				game.show_menu()
				await process_frame
	for subject in SUBJECTS:
		print("BALANCE_SUMMARY ",subject," ",JSON.stringify(totals[subject]))
	print("BALANCE_BENCH_RESULT matches=36")
	game.queue_free()
	await process_frame
	quit(0)
