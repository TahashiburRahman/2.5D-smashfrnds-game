extends "res://tests/regen_touch_probe.gd"
const Session = preload("res://scripts/network/lan_session.gd")
class Phone extends "res://scripts/standard_game.gd":
	var platform := "Android"
	func mobile_settings_path() -> String:
		return "user://thumbstick_probe_" + platform + ".cfg"
	func runtime_platform() -> String:
		return platform

func shot(label: String) -> void:
	var out := OS.get_environment("OUT")
	if out.is_empty() or DisplayServer.get_name()=="headless":
		return
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	check(image.save_webp(out+"/"+label+".webp",true,0.97)==OK,"capture")

func run() -> void:
	var c := Controls.new()
	for button in Controls.BUTTONS:
		if not InputMap.has_action(button.action):
			InputMap.add_action(button.action)
	root.add_child(c)
	c.set_active(true)
	for view in [Vector2(1280,720),Vector2(1600,720),Vector2(1280,960)]:
		for hand in [false,true]:
			for ios in [false,true]:
				for scale_choice in range(3):
					var safe := Rect2(44,8,view.x-72,view.y-26)
					c.preserve_ios_default_spacing=ios
					c.configure(view,scale_choice,1,hand,{},safe,{},true)
					var center := c.button_center(c.JOYSTICK)
					var radius := c.button_radius(c.JOYSTICK)
					var screen: Vector2 = center+(view-c.BASE_VIEW)*0.5
					check(safe.encloses(Rect2(screen-Vector2.ONE*radius,Vector2.ONE*radius*2)),"stick clear of insets")
					for item in c.targets:
						if item.action != c.STICK:
							check(c.button_center(item).distance_to(center)>=radius+c.button_radius(item),"clear "+item.action)
					touch(c,1,center,true)
					check(c.held.is_empty(),"dead zone")
					drag(c,1,center+Vector2.RIGHT*radius*0.6)
					check(Input.is_action_pressed("p1_right"),"east")
					drag(c,1,center+Vector2.RIGHT*radius*0.30)
					check(Input.is_action_pressed("p1_right"),"hysteresis")
					drag(c,1,center+Vector2.RIGHT*radius*0.15)
					check(c.held.is_empty(),"neutral")
					drag(c,1,center+Vector2(-0.55,0.65)*radius)
					check(Input.is_action_pressed("p1_left") and Input.is_action_pressed("p1_down"),"down-left")
					touch(c,3,center+Vector2.RIGHT*radius*0.8,true)
					check(c.stick_id==1,"no stealing")
					touch(c,2,c.button_center(Controls.BUTTONS[3]),true)
					check((Session.local_input() & 25)==25,"ordinary LAN left down light bits")
					drag(c,1,center+Vector2.UP*radius*0.75)
					check(c.held.size()==1 and Input.is_action_pressed("p1_light"),"up never jumps; attack survives")
					drag(c,1,center+Vector2.DOWN*radius*0.7)
					touch(c,4,c.button_center(Controls.BUTTONS[5]),true)
					check(Input.is_action_pressed("p1_down") and Input.is_action_pressed("p1_jump"),"dedicated jump with down")
					drag(c,1,center+Vector2.RIGHT*radius*2)
					check(not Input.is_action_pressed("p1_down") and not Input.is_action_pressed("p1_right"),"exit clears directions")
					drag(c,1,center+Vector2.RIGHT*radius*0.8)
					touch(c,1,center,false)
					check(c.held.size()==2 and c.stick_id==-1,"lift preserves attack and jump")
					touch(c,1,center+Vector2.LEFT*radius*0.7,true)
					c._notification(NOTIFICATION_APPLICATION_FOCUS_OUT)
					check(c.held.is_empty() and c.fingers.is_empty() and c.stick_id==-1 and not Input.is_action_pressed("p1_left"),"focus loss")
	c.free()
	for platform in ["Android","iOS"]:
		var game := Phone.new()
		game.platform = platform
		var old := ConfigFile.new()
		old.set_value("touch","joystick",false)
		old.set_value("touch","positions",{"p1_left":Vector2(0.11,0.71)})
		old.set_value("touch","button_styles",{"p1_right":{"opacity":0}})
		old.save(game.mobile_settings_path())
		root.add_child(game)
		await process_frame
		game.show_menu_touch_settings()
		await process_frame
		var pad := game.mobile_controls
		check(not pad.joystick and pad.targets.size()==10,"explicit Buttons preference survives")
		game.mobile_movement_button.pressed.emit()
		check(pad.joystick and pad.targets.size()==8,"menu toggle")
		await shot(platform+"-controls")
		game.begin_mobile_layout_edit()
		await process_frame
		var transform := pad.get_global_transform_with_canvas()
		touch(pad,3,transform*pad.button_center(pad.JOYSTICK),true)
		drag(pad,3,transform*Vector2(408,515))
		touch(pad,3,transform*Vector2(408,515),false)
		check(pad.edit_action==pad.STICK and pad.custom_positions.has(pad.STICK),"stick movement saved")
		game.mobile_edit_size_button.pressed.emit()
		game.mobile_edit_opacity_button.pressed.emit()
		await process_frame
		await shot(platform+"-edit")
		game.finish_mobile_layout_edit()
		game.close_menu_touch_settings()
		game.mobile_joystick=false
		game.load_mobile_settings()
		check(game.mobile_joystick and game.mobile_button_styles.get(pad.STICK,{})=={"size":2,"opacity":2},"independent styles persisted")
		check(game.mobile_positions.get("p1_left")==Vector2(0.11,0.71) and game.mobile_button_styles["p1_right"].opacity==0,"button profile preserved")
		game.selection=[1,0,1,0]
		game.start_match()
		await process_frame
		pad=game.mobile_controls
		check(pad.joystick and pad.button_center(pad.JOYSTICK).distance_to(Vector2(408,515))<1,"restored in match")
		game.toggle_pause()
		await process_frame
		game.mobile_movement_button.pressed.emit()
		check(not pad.joystick,"pause toggle restores buttons")
		game.mobile_movement_button.pressed.emit()
		game.toggle_pause()
		game.mobile_positions.clear()
		game.mobile_button_styles.clear()
		for size in [Vector2i(740,333),Vector2i(1600,720),Vector2i(1024,768)]:
			root.size=size
			for frame in range(4):
				await process_frame
			game.update_mobile_layout()
			var point := pad.button_center(pad.JOYSTICK)+Vector2.RIGHT*pad.button_radius(pad.JOYSTICK)*0.7
			var start_x: float = game.fighters[0].position.x
			touch(pad,0,pad.get_global_transform_with_canvas()*point,true)
			for frame in range(7):
				await physics_frame
			check(game.fighters[0].position.x>start_x,"physical movement "+str(size))
			await shot(platform+"-"+str(size.x))
			touch(pad,0,point,false)
		game.clear_match()
		game.queue_free()
		await process_frame
	for frame in range(5):
		await process_frame
	print("JOYSTICK checks=",checks," failures=",failures)
	quit(1 if failures else 0)
