extends "res://tests/command_special_probe.gd"
## Local real-input regression. Optional RIVET_CAPTURE directory for Godot renders.
const Geometry = preload("res://scripts/combat_geometry.gd")
const Quality = preload("res://scripts/graphics_quality.gd")
var out := OS.get_environment("RIVET_CAPTURE")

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
	var i := Manifest.IDS.find("rivet")
	check(i>=11,"Rivet appended without replacing an original fighter")
	for step in range(Manifest.COUNT-i):
		bench.get_node("PreviousFighter").pressed.emit()
	await ticks(15)
	check(game.fighter_name1.text=="RIVET" and game.pick1.selected==i,"picker wraps to Rivet")
	await shot("01-rivet-select")
	game.menu.find_child("FightAction",true,false).pressed.emit()
	await ticks(40)
	check(game.running and game.fighters[0].fighter_id=="rivet","Start Match spawns correct fighter")
	var move: Dictionary = game.fighters[0].profile.heavy
	for d in [-1,1]:
		for sample in [[65,-159,true],[66,0,false],[58,-161,false],[-1,-35,false],[58,60,false],[58,0,true]]:
			check(Geometry.melee_hits(Vector2.ZERO,d,Vector2(sample[0]*d,sample[1]),move)==sample[2],"Lift Jack envelope %d: %s" % [d,sample])
	for preset in [Quality.HIGH,Quality.PERFORMANCE]:
		Quality.set_preset(preset)
		await reset_round(i,0)
		var a = game.fighters[0]
		var b = game.fighters[1]
		b.position.x = a.position.x+58
		Input.action_press("p2_jump")
		await press("p1_heavy")
		Input.action_release("p2_jump")
		await ticks(9)
		check(b.health()==100 and a.art.frame==0 and a.attack_left>0 and a.invuln==0,"crouched windup is vulnerable")
		if preset==Quality.HIGH:
			await shot("02-lift-jack-tell")
		await ticks(4)
		check(b.health()==83 and b.position.y<a.floor_y-100 and a.is_on_floor(),"real jump intercepted by grounded Lift Jack")
		check(a.art.frame==1 and a.get_node("RivetTrail").cue==2,"forward arc visible on contact")
		if preset==Quality.HIGH:
			await shot("03-lift-jack")
		await ticks(32)
		check(b.health()==83,"uppercut hits once")
		await reset_round(i,0)
		a = game.fighters[0]
		b = game.fighters[1]
		await press("p1_heavy")
		await ticks(15)
		check(b.health()==100 and a.attack_fired and a.attack_left>0.25 and a.invuln==0,"whiff at 90 remains vulnerable")
		await press("p2_light")
		await ticks(8)
		check(a.health()==92 and b.health()==100 and a.stun>0.0,"opponent punishes missed uppercut with normal light")
		if preset==Quality.HIGH:
			await shot("04-whiff-punish")
	Quality.set_preset(Quality.HIGH)
	await reset_round(i,0)
	await combo()
	var f = game.fighters[0]
	while not f.command_move.is_empty() and f.attack_elapsed<0.36:
		await ticks()
	check(f.command_move.get("name","")=="Overhaul" and game.fighters[1].health()==60,"Overhaul hits once")
	await shot("05-overhaul")
	await ticks(45)
	check(game.fighters[1].health()==60 and f.command_cooldown>0,"standard command cooldown")
	await reset_round(i,0)
	Input.action_press("p2_block")
	await combo()
	await ticks(60)
	Input.action_release("p2_block")
	check(game.fighters[1].health()==100,"front guard nullifies Overhaul")
	await reset_round(i,0)
	await press("p1_light")
	await ticks(8)
	check(game.fighters[1].health()==91,"Bolt Check tags the 90-unit opening")
	await reset_round(0,i)
	var bot = game.fighters[1]
	bot.cpu = true
	game.fighters[0].position = bot.position+Vector2(-58,-135)
	game.fighters[0].velocity = Vector2(0,100)
	bot.bot_tick = 0
	await ticks(2)
	check(bot.attack_heavy and not bot.bot_jump and bot.is_on_floor(),"CPU reads visible descent instead of jumping")
	await ticks(13)
	check(game.fighters[0].health()==83,"CPU intercept lands")
	game.queue_free()
	await process_frame
	print("RIVET_RESULT checks=%d failures=%d" % [checks,failures])
	quit(1 if failures else 0)
