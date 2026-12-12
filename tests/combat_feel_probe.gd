extends SceneTree
## Exercise human input and host-side remote actions in the actual standard arena.
const Ink = preload("res://scripts/contact_ink.gd")
var game
var fighter
var checks := 0
var failures := 0
var edges := {}
var elapsed_strikes := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func ticks(count: int = 1) -> void:
	for _i in range(count):
		await physics_frame
		await process_frame

func start() -> void:
	for action in ["light","heavy","left","right","jump","down","block","dodge"]:
		Input.action_release("p1_"+action)
	game.selection = [1,0,1,0]
	game.start_match()
	await ticks(15)
	fighter = game.fighters[0]
	edges.clear()
	check(fighter.is_on_floor(),"standard match is grounded")

func tap(action: String) -> void:
	Input.action_press("p1_"+action)
	await ticks(1)
	Input.action_release("p1_"+action)

func enqueue() -> void:
	fighter.attack_cd = 0.08
	await tap("heavy")
	check(fighter.queued_attack==&"heavy" and fighter.attack_left==0.0,"early edge received, no cooldown bypass")

func run() -> void:
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	await ticks(3)
	await start()
	fighter.strike.connect(func(_who, _heavy): elapsed_strikes += 1)
	await tap("light")
	check(fighter.attack_left>0.0 and not fighter.attack_heavy,"initial jab")
	for i in range(60):
		if fighter.attack_cd<=0.080: break
		await ticks()
	check(fighter.attack_cd>0 and fighter.attack_fired,"real recovery after strike")
	Input.action_press("p1_heavy")
	await ticks()
	check(fighter.queued_attack==&"heavy" and fighter.attack_left==0,"last five ticks accept the next strike")
	await ticks(7)
	check(fighter.attack_heavy and fighter.attack_left>0 and fighter.queued_attack==&"","heavy committed after jab")
	await ticks(80)
	Input.action_release("p1_heavy")
	check(elapsed_strikes==2 and fighter.attack_left==0,"held follow-up never auto-repeats")
	await start()
	fighter.attack_cd = 0.18
	await tap("light")
	await ticks(16)
	check(fighter.attack_left==0 and fighter.queued_attack==&"","premature attack forgotten")
	for cancel in ["jump","dodge","block","down"]:
		await start()
		await enqueue()
		await tap(cancel)
		await ticks(9)
		check(fighter.queued_attack==&"" and fighter.attack_left==0.0,"cancelled by "+cancel)
	await start()
	await enqueue()
	fighter.receive_hit(8.0,-1,false)
	check(fighter.queued_attack==&"","hit clears link")
	await start()
	await enqueue()
	fighter.reset_after_fall()
	check(fighter.queued_attack==&"","respawn clears link")
	await start()
	await enqueue()
	game.toggle_pause()
	check(fighter.queued_attack==&"","pause clears link")
	game.toggle_pause()
	await start()
	await enqueue()
	await tap("light")
	await ticks(7)
	check(fighter.attack_left>0 and not fighter.attack_heavy and fighter.command_move.is_empty(),"latest tap replaces queued heavy, no special")
	await start()
	fighter.external_input = func(action: String,_held: bool) -> bool: return edges.has(action)
	fighter.external_command = func(_available: bool) -> bool: return false
	fighter.attack_cd=0.08
	edges["light"]=true
	await ticks()
	edges.clear()
	check(fighter.queued_attack==&"light" and fighter.attack_left==0,"host accepts one remote edge")
	await ticks(6)
	check(fighter.attack_left>0.0 and not fighter.attack_heavy,"remote edge uses the same timing")
	await start()
	fighter.velocity.x=220.0
	Input.action_press("p1_left")
	await ticks()
	check(fighter.velocity.x<180.0 and fighter.velocity.x>160.0,"ground plant decelerates by 3200 px/s²")
	await ticks(15)
	check(absf(fighter.velocity.x)<=fighter.move_speed,"top speed unchanged")
	Input.action_release("p1_left")
	await start()
	var target=game.fighters[1]
	var move: Dictionary=fighter.profile.light
	target.guard=true
	target.facing=-1
	game.apply_combat_hit(fighter,target,move,false,1)
	var sparks: Array=game.stage_root.get_children().filter(func(n):return n is Ink)
	check(sparks.size()==1 and sparks[0].blocked and sparks[0].scale.x>0,"guard has directional arc")
	check(is_equal_approx(target.damage,float(move.damage)*float(target.profile.guard)),"guard chip unchanged")
	await ticks(22)
	check(game.stage_root.get_children().filter(func(n):return n is Ink).is_empty(),"expired contact cleaned")
	target.damage=99.0
	game.apply_combat_hit(fighter,target,move,false,-1)
	sparks=game.stage_root.get_children().filter(func(n):return n is Ink)
	check(sparks.size()==1 and not sparks[0].blocked and sparks[0].finishing and sparks[0].scale.x<0,"lethal hit uses a distinct mirrored burst")
	check(target.health()==0.0,"lethal hit clamps at zero")
	await ticks(145)
	check(game.ended,"normal knockout resolution")
	game.queue_free()
	await ticks(2)
	print("COMBAT_FEEL_RESULT checks=%d failures=%d" % [checks,failures])
	quit(1 if failures else 0)
