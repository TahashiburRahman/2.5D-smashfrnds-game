extends "res://tests/command_special_probe.gd"
## Real grounded keyboard inputs; optional Godot render captures.
const Quality = preload("res://scripts/graphics_quality.gd")
var out := OS.get_environment("WAVE_B_CAPTURE")

func shot(tag: String) -> void:
	if out.is_empty() or DisplayServer.get_name()=="headless":
		return
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(out.path_join(tag+".png"))==OK,tag)

func press(action: String) -> void:
	Input.action_press(action)
	await ticks()
	Input.action_release(action)

func picker(id: String) -> void:
	var bench = game.menu.find_child("SharedRoster",true,false)
	var i := Manifest.IDS.find(id)
	for step in range(posmod(game.pick1.selected-i,Manifest.COUNT)):
		bench.get_node("PreviousFighter").pressed.emit()
	await ticks(14)
	check(game.pick1.selected==i and game.fighter_name1.text==id.to_upper(),"picker: "+id)
	var stream: AudioStream = game.fighter_dialogue.voice.stream
	check(stream!=null and stream.resource_path.contains("/"+id+"/select-"),"spoken line: "+id)
	await shot(id+"-select")

func spawn(id: String,gap: int,other := 0) -> void:
	await reset_round(Manifest.IDS.find(id),other)
	game.fighters[1].position.x = game.fighters[0].position.x+gap
	check(game.fighters[0].fighter_id==id,"selected slot "+id)

func sample(id: String,heavy: bool,gap: int,damage: float,response := "") -> void:
	await spawn(id,gap)
	var a = game.fighters[0]
	var b = game.fighters[1]
	if response!="":
		Input.action_press("p2_"+response)
	await press("p1_heavy" if heavy else "p1_light")
	await ticks(4)
	check(not a.attack_fired and a.invuln==0 and b.health()==100,id+" vulnerable windup")
	if response=="jump":
		Input.action_release("p2_jump")
	if heavy and damage>0 and response=="" and gap>0:
		await shot(id+"-tell")
	await ticks(9 if heavy else 4)
	check(a.art.frame==1 and a.attack_fired,id+" contact cell")
	if response!="":
		Input.action_release("p2_"+response)
	check(is_equal_approx(b.health(),100.0-damage),"%s gap=%d response=%s HP=%f"%[id,gap,response,b.health()])
	if heavy and damage>0 and response=="" and gap>0:
		await shot(id+"-contact")
	if id=="jori" and heavy:
		check(a.get_node("SilkTip").direction==1,"visible extension on contact")
	if gap>0 and gap<=104 and damage==0.0 and response=="":
		check(a.attack_left>0.20,id+" exposed after miss")
		await press("p2_light")
		await ticks(8)
		check(a.health()==92 and a.stun>0.0,id+" missed strike punished with Flame Jab")

func run() -> void:
	root.size=Vector2i(1280,720)
	set_meta(&"smashfrnds_open_setup",true)
	game=load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await ticks(2)
	game.menu.find_child("SetupReady",true,false).pressed.emit()
	await ticks(2)
	for id in ["nuri","kiln","jori"]:
		await picker(id)
	game.menu.find_child("FightAction",true,false).pressed.emit()
	await ticks(40)
	check(game.running and game.fighters[0].fighter_id=="jori","Play from guided setup")
	Quality.set_preset(Quality.PERFORMANCE)
	await sample("jori",false,75,8.0)
	await sample("jori",true,169,15.0)
	await sample("jori",true,188,0.0)
	await sample("jori",true,62,0.0)
	await sample("jori",true,-110,0.0)
	await sample("jori",true,148,0.0,"jump")
	await sample("jori",true,148,3.75,"block")
	await sample("kiln",false,104,10.0)
	await sample("kiln",true,92,18.0)
	await sample("kiln",true,104,0.0)
	await sample("kiln",true,-65,0.0)
	await sample("kiln",true,84,4.5,"block")
	await spawn("kiln",80)
	Input.action_press("p2_light")
	await press("p1_heavy")
	Input.action_release("p2_light")
	await ticks(15)
	check(game.fighters[0].health()==92 and game.fighters[1].health()==100,"lid is interruptible, no armor")
	await sample("nuri",true,80,14.0)
	await sample("nuri",true,-80,14.0)
	await sample("nuri",true,103,0.0)
	await sample("nuri",true,80,0.0,"jump")
	await sample("nuri",true,80,3.5,"block")
	Quality.set_preset(Quality.HIGH)
	for mode in ["hit","jump","short","guard","early_parry","reflect"]:
		await spawn("nuri",321 if mode=="short" else 202,2 if mode in ["reflect","early_parry"] else 0)
		var a = game.fighters[0]
		var b = game.fighters[1]
		await press("p1_light")
		await ticks(7)
		var shots := get_nodes_in_group("match_projectile")
		check(shots.size()==1 and b.health()==100,"one slow orb, no instant hit")
		if shots.size()!=1:
			continue
		var orb = shots[0]
		check(orb.speed==280 and orb.position.y<a.position.y-74 and orb.position.x-a.position.x<68,"spawn on palm")
		await ticks(8)
		if mode=="hit":
			await shot("nuri-wick")
		if mode=="jump":
			await press("p2_jump")
		if mode=="reflect":
			await ticks(8) # Aegis must raise guard close to impact; early guard only mitigates.
		if mode in ["guard","early_parry","reflect"]:
			Input.action_press("p2_block")
		await ticks(20)
		check(is_equal_approx(b.health(),float({"hit":93,"guard":98.25,"early_parry":98.39}.get(mode,100))),mode+" victim health "+str(b.health()))
		if mode=="reflect":
			check(is_instance_valid(orb) and orb.reflected,"standard reflection")
		Input.action_release("p2_block")
		await ticks(48)
		check(is_equal_approx(a.health(),94.4 if mode=="reflect" else 100.0),"return to caster: "+mode)
		check(get_nodes_in_group("match_projectile").is_empty(),"orb expires: "+mode)
	for id in ["jori","kiln","nuri"]:
		for guard in [true,false]:
			await spawn(id,90)
			if guard:
				Input.action_press("p2_block")
			await combo()
			var f = game.fighters[0]
			check(not f.command_move.is_empty(),id+" command accepted")
			await ticks(68)
			check(game.fighters[1].health()==(100 if guard else 60),id+" one 40 HP command, blocked for zero")
			Input.action_release("p2_block")
	game.queue_free()
	await process_frame
	await create_timer(0.35).timeout
	print("WAVE_B_RESULT checks=%d failures=%d" % [checks,failures])
	quit(1 if failures else 0)
