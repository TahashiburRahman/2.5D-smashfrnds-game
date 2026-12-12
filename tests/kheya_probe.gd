extends "res://tests/command_special_probe.gd"
## Local real-input regression. Optional KHEYA_CAPTURE directory for Godot renders.
const Geometry = preload("res://scripts/combat_geometry.gd")
const Quality = preload("res://scripts/graphics_quality.gd")
var out := OS.get_environment("KHEYA_CAPTURE")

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
	var i := Manifest.IDS.find("kheya")
	check(i>=12,"Kheya appended without replacing an original fighter")
	for step in range(Manifest.COUNT-i):
		bench.get_node("PreviousFighter").pressed.emit()
	await ticks(15)
	check(game.fighter_name1.text=="KHEYA" and game.pick1.selected==i,"picker wraps to Kheya")
	await shot("01-kheya-select")
	game.menu.find_child("FightAction",true,false).pressed.emit()
	await ticks(40)
	check(game.running and game.fighters[0].fighter_id=="kheya","Start Match spawns correct fighter")
	for sample in [[76,9],[90,0]]:
		await reset_round(i,2)
		game.fighters[1].position.x = 540+sample[0]
		await tap(KEY_F)
		await ticks(17)
		check(game.fighters[1].health()==100-sample[1],"Dock Tap spacing "+str(sample))
	for mode in ["clean","guard","reflect","dodge","jump","whiff"]:
		await reset_round(i,2)
		var a = game.fighters[0]
		var b = game.fighters[1]
		b.position.x = 540+(340 if mode=="whiff" else 200)
		if mode=="guard": key(KEY_L,true)
		await tap(KEY_G)
		await ticks(4)
		check(a.attack_left>0 and not a.attack_fired and a.invuln==0,"committed ring tell")
		if mode=="clean": await shot("02-lifeline-windup")
		await ticks(11)
		var shots := get_nodes_in_group("match_projectile")
		check(shots.size()==1 and shots[0].move.shape=="lifeline","single visible buoy")
		if mode=="clean":
			await shot("03-lifeline")
			game.resolve_strike(a,true)
			check(get_nodes_in_group("match_projectile").size()==1,"duplicate strike cannot stack")
		if mode=="jump": await tap(KEY_UP)
		if mode=="dodge": await tap(KEY_U)
		if mode=="reflect":
			await ticks(6)
			key(KEY_L,true)
			await ticks(9)
			check(shots[0].reflected,"raised guard reflects Lifeline")
			game.resolve_strike(a,true)
			check(get_nodes_in_group("match_projectile").size()==1,"redirected buoy still counts")
			await shot("04-return")
		await ticks(46)
		key(KEY_L,false)
		check(is_equal_approx(b.health(),float({"clean":86,"guard":96.78}.get(mode,100))),"Lifeline "+mode+" victim "+str(b.health()))
		check(is_equal_approx(a.health(),88.8 if mode=="reflect" else 100.0),"return "+mode+" thrower "+str(a.health()))
		check(get_nodes_in_group("match_projectile").is_empty(),"no persistent trap")
		await ticks(2)
	for fin in [false,true]:
		await reset_round(i,2)
		var f = game.fighters[0]
		if fin:
			f.receive_hit(60,-1,true,0.0,true)
			await ticks(30)
			await tap(KEY_T)
		else:
			await combo()
		check(f.command_move.get("kind","")=="lifeline","ring silhouette")
		await ticks(9)
		if fin: await shot("06-finisher")
		await ticks(23 if fin else 10)
		check(game.fighters[1].health()==(40 if fin else 60),"one clean impact")
		if not fin: await shot("05-last-crossing")
		await ticks(48)
		check(game.fighters[1].health()==(40 if fin else 60) and f.command_move.is_empty(),"no repeated contact")
	game.queue_free()
	await ticks(3)
	print("KHEYA_RESULT checks=",checks," failures=",failures)
	quit(1 if failures else 0)
