extends "res://tests/visual_readability_probe.gd"
const Graphics = preload("res://scripts/graphics_quality.gd")
func snap(label:String, shot=null) -> void:
	if DisplayServer.get_name()=="headless":return
	RenderingServer.force_draw(true)
	var img=root.get_texture().get_image()
	test(img.save_png(out+"/"+label+".png")==OK,"real capture")
	if shot:
		var p:Vector2 = shot.get_screen_transform()*Vector2.ZERO
		print("SAMPLE ",label," ",p," id=",shot.get_instance_id()," reflected=",shot.reflected," tint=",shot.tint," direction=",shot.direction)
func run():
	out=OS.get_environment("READABILITY_CAPTURES")
	root.size=Vector2i(740,360)
	set_meta(&"smashfrnds_open_setup",true)
	var game=Phone.new()
	root.add_child(game)
	await wait_frames(3)
	Graphics.set_preset(Graphics.PERFORMANCE)
	for stage in [2,1]:
		var slot:=0 if stage==2 else 1
		game.selection=[1,12 if slot==0 else 2,2 if slot==0 else 12,stage]
		game.start_match()
		await wait_frames(12)
		var f=game.fighters[slot]
		var b=game.fighters[1-slot]
		test(f.fighter_id=="kheya" and b.fighter_id=="aegis","correct fighters")
		var side: String = "p%d_"%(slot+1)
		var block: String = "p%d_block"%(2-slot)
		var walk := side+("right" if slot==0 else "left")
		Input.action_press(walk)
		for tick in range(100):
			if absf(f.position.x-b.position.x)<275:break
			await wait_frames(1)
		Input.action_release(walk)
		await wait_frames(16)
		print("LIVE ",side," arena ",game.arena_pool[stage].id," gap ",absf(f.position.x-b.position.x)," heavy timing ",f.attack_timings[1])
		Input.action_press(side+"heavy")
		await wait_frames(2)
		Input.action_release(side+"heavy")
		await wait_frames(6)
		test(f.art.animation==&"heavy_attack" and f.art.frame==0 and not f.attack_fired,"heavy windup before strike")
		snap(side+"windup")
		var seen:=0
		var reflected:=false
		var triggered:=false
		var outbound:=false
		var inbound:=false
		var post:=0
		for tick in range(105):
			await wait_frames(1)
			var shots=get_nodes_in_group("match_projectile")
			if shots.is_empty():continue
			if shots.size()>1: test(false,"stacked duplicate")
			var shot=shots[0]
			if seen==0: seen=shot.get_instance_id()
			if seen!=shot.get_instance_id():test(false,"second projectile")
			if not shot.reflected:
				if not outbound and absf(shot.position.x-f.position.x)>115:
					outbound=true
					snap(side+"out",shot)
				if not triggered and absf(shot.position.x-b.position.x)<95:
					Input.action_press(block)
					triggered=true
			else:
				if not reflected:
					reflected=true
					test(shot.source==b and shot.target==f and shot.direction==-f.facing,"swaps owner and direction")
					snap(side+"reflect",shot)
				if reflected and not inbound and absf(shot.position.x-b.position.x)>112:
					inbound=true
					snap(side+"in",shot)
				post+=1
		Input.action_release(block)
		print("RESULT ",side," f ",f.health()," b ",b.health()," reflected ticks ",post)
		test(is_equal_approx(f.health(),88.8) and b.health()==100,"11.2 damage once on return, none to Aegis")
		test(inbound and outbound and get_nodes_in_group("match_projectile").is_empty(),"single flight cleared")
		snap(side+"done")
		await wait_frames(2)
	game.show_menu()
	await wait_frames(60)
	game.queue_free()
	await wait_frames(3)
	print("LANE ",checks," fail ",failures)
	quit(1 if failures else 0)
