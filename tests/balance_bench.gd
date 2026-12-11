extends SceneTree
## Paired diagnostic, not a human competitive tier list.
## Baseline profiles use the same engine and seed; all new mechanics are profile gated.
const SECONDS := 20
var game

func _initialize() -> void:
	call_deferred("run_bench")

func run_bench() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	if not game.catalog.problems.is_empty():
		push_error("Balance catalog failed")
		quit(1)
		return
	var baseline = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/balance_v6.json"))
	if not baseline is Dictionary or baseline.get("fighters",{}).size()!=10:
		push_error("Balance baseline missing")
		quit(1)
		return
	var candidate: Dictionary = game.catalog.combat_profiles.duplicate(true)
	for phase in ["baseline","candidate"]:
		var profiles: Dictionary = baseline["fighters"] if phase=="baseline" else candidate
		for entry in game.catalog.roster.slice(0,10):
			entry["combat"] = profiles[entry["id"]]
		await tournament(phase)
	print("BALANCE_BENCH_RESULT matches=180")
	game.queue_free()
	await process_frame
	quit(0)

func tournament(phase: String) -> void:
	var totals: Dictionary = {}
	for entry in game.catalog.roster.slice(0,10):
		totals[entry["id"]] = {"win":0,"loss":0,"draw":0,"hp_margin":0}
	for i in range(10):
		for j in range(i+1,10):
			for side in range(2):
				var arena := (i+j)%3
				seed(6100+i*31+j*17)
				game.selection = [0,i if side==0 else j,j if side==0 else i,arena]
				game.start_match()
				game.fighters[0].cpu = true
				for frame in range(SECONDS*60):
					await physics_frame
					if game.ended:
						break
				await process_frame
				var a = game.fighters[0]
				var b = game.fighters[1]
				var margin: float = a.health()-b.health()
				var damage_margin: float = b.damage-a.damage
				var winner := 0
				if margin>0 or (margin==0 and damage_margin>0.01):
					winner = 1
				elif margin<0 or (margin==0 and damage_margin< -0.01):
					winner = -1
				totals[a.fighter_id]["win" if winner==1 else ("loss" if winner==-1 else "draw")] += 1
				totals[b.fighter_id]["win" if winner==-1 else ("loss" if winner==1 else "draw")] += 1
				totals[a.fighter_id]["hp_margin"] += margin
				totals[b.fighter_id]["hp_margin"] -= margin
				print("BALANCE_MATCH ",phase," ",JSON.stringify({"left":a.fighter_id,"right":b.fighter_id,"winner":winner,"arena":arena,"health":[a.health(),b.health()],"damage":[snappedf(a.damage,0.1),snappedf(b.damage,0.1)]}))
				game.show_menu()
				await process_frame
	for id in totals:
		print("BALANCE_SUMMARY ",phase," ",id," ",JSON.stringify(totals[id]))
