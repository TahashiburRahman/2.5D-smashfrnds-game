extends "res://tests/command_special_probe.gd"
## No damage injection. Use real inputs on the normal main scene.
const Geometry = preload("res://scripts/combat_geometry.gd")
var out := OS.get_environment("PIVVI_CAPTURE")

func shot(tag: String) -> void:
	if out.is_empty() or DisplayServer.get_name()=="headless":
		return
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(out.path_join(tag+".png"))==OK,tag)

func press(action: String) -> void:
	Input.action_press(action)
	await ticks()
	Input.action_release(action)

func run() -> void:
	root.size = Vector2i(1280,720)
	set_meta(&"smashfrnds_open_setup",true)
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await ticks(2)
	game.menu.find_child("SetupReady",true,false).pressed.emit()
	await ticks(2)
	var bench = game.menu.find_child("SharedRoster",true,false)
	var i := Manifest.IDS.find("pivvi")
	check(i>=11,"Pivvi appended without replacing an original fighter")
	for step in range(Manifest.COUNT-i):
		bench.get_node("PreviousFighter").pressed.emit()
	await ticks(15)
	check(game.fighter_name1.text=="PIVVI" and game.pick1.selected==i,"picker wraps to Pivvi")
	check(game.fighter_dialogue.voice.stream.resource_path.contains("/pivvi/select-"),"Pivvi selection voice")
	await shot("01-pivvi-select")
	game.menu.find_child("FightAction",true,false).pressed.emit()
	await ticks(40)
	check(game.running and game.fighters[0].fighter_id=="pivvi","Start Match spawns correct fighter")
	var sweep: Dictionary = game.fighters[0].profile.heavy
	for d in [-1,1]:
		for sample in [[121,0,true],[122,0,false],[58,-54,false],[-1,0,false],[58,120,false]]:
			check(Geometry.melee_hits(Vector2.ZERO,d,Vector2(sample[0]*d,sample[1]),sweep)==sample[2],"Floor Split envelope %d: %s" % [d,sample])
	for mode in ["hit","guard","jump","late_jump","dodge","rear","miss"]:
		await reset_round(i,1 if mode=="dodge" else 0)
		var a = game.fighters[0]
		var b = game.fighters[1]
		if mode=="miss": b.position.x=665.0
		if mode=="rear": b.position.x=470.0
		if mode=="guard": Input.action_press("p2_block")
		if mode=="jump": Input.action_press("p2_jump")
		await press("p1_heavy")
		Input.action_release("p2_jump")
		await ticks(8)
		check(b.health()==100 and a.art.frame==0 and a.attack_left>0 and a.invuln==0,"committed crouch before sweep")
		if mode=="hit": await shot("02-floor-split-tell")
		if mode=="late_jump": await press("p2_jump")
		if mode=="dodge": await press("p2_dodge")
		await ticks(5)
		check(a.attack_fired and a.art.frame==1 and a.attack_left>0.25,"release frame and recovery: %s fired=%s frame=%d left=%.3f" % [mode,a.attack_fired,a.art.frame,a.attack_left])
		check(b.health()==float({"hit":84,"guard":96}.get(mode,100)),"sweep "+mode+" HP "+str(b.health()))
		if mode=="hit": await shot("03-floor-split")
		if mode=="jump": await shot("04-jump-counter")
		await ticks(24)
		Input.action_release("p2_block")
		check(b.health()==float({"hit":84,"guard":96}.get(mode,100)),"no second hit: "+mode)
	# Blaze's dodge is an attacking rush, not an ordinary evade.
	await reset_round(i,0)
	await press("p1_heavy")
	await ticks(8)
	await press("p2_dodge")
	await ticks(5)
	check(game.fighters[0].health()<100 and game.fighters[0].attack_left==0 and game.fighters[1].health()==100,"Ember Rush interrupts the windup")
	await reset_round(i,Manifest.IDS.find("thorn"))
	game.fighters[1].position.x=675
	await press("p1_heavy")
	await ticks(14)
	check(game.fighters[1].health()==100 and game.fighters[0].attack_left>0.25,"miss leaves recovery")
	await press("p2_light")
	await ticks(8)
	check(game.fighters[0].health()==89 and game.fighters[0].stun>0,"whiff punished with Thorn's normal light")
	await reset_round(i,0)
	game.fighters[1].position.x=608
	await press("p1_light")
	await ticks(9)
	check(game.fighters[1].health()==92,"Upstep hits close")
	await reset_round(i,0)
	await press("p1_jump")
	await ticks(7)
	await press("p1_heavy")
	await ticks(15)
	check(game.fighters[0].attack_fired and game.fighters[1].health()==100,"airborne Pivvi does not sweep ground")
	await reset_round(i,0)
	var upper: Vector3 = game.projectile_platforms[1]
	game.fighters[0].position=Vector2(upper.x+40,upper.z-2)
	game.fighters[1].position.x=upper.x+116
	await ticks(5)
	check(game.fighters[0].is_on_floor() and game.fighters[1].is_on_floor(),"both decks occupied")
	await press("p1_heavy")
	await ticks(14)
	check(game.fighters[1].health()==100,"no sweep onto lower floor")
	await reset_round(i,0)
	await combo()
	var f = game.fighters[0]
	while not f.command_move.is_empty() and f.attack_elapsed<0.34:
		await ticks()
	check(f.command_move.get("name","")=="Curtain Bounce" and game.fighters[1].health()==60,"Curtain Bounce first contact")
	await shot("05-curtain-bounce")
	await ticks(45)
	check(game.fighters[1].health()==60 and f.command_cooldown>0,"one command hit and normal cooldown")
	await reset_round(i,0)
	Input.action_press("p2_block")
	await combo()
	await ticks(60)
	Input.action_release("p2_block")
	check(game.fighters[1].health()==100,"front guard stops Curtain Bounce")
	game.queue_free()
	await process_frame
	print("PIVVI_RESULT checks=%d failures=%d" % [checks,failures])
	quit(1 if failures else 0)
