extends Node
## Simulator-only QA autoload injected into an archived copy. No synthetic
## platform override: the app must create its own default mobile HUD and stick.
# Obtain constants from the live HUD: autoloads parse before first SVG/font import.
var checks := 0
var failures := 0
var receipt: String = ""

func record(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
	receipt += ("PASS " if ok else "FAIL ") + description + "\n"

func save_text(name: String, content: String) -> void:
	var out := FileAccess.open("user://"+name,FileAccess.WRITE)
	out.store_string(content)
	out.close()

func touch(index: int, at: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.pressed = pressed
	event.position = at
	get_tree().root.push_input(event,true)

func drag(at: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = 0
	event.position = at
	get_tree().root.push_input(event,true)

func wait_ticks(amount: int) -> void:
	for i in amount:
		await get_tree().physics_frame

func _ready() -> void:
	if DisplayServer.get_name()=="headless":
		return # host uses the same imported archive without driving Simulator UI
	call_deferred("run")

func run() -> void:
	var tree := get_tree()
	var start: Button
	while not is_instance_valid(start) or not start.is_visible_in_tree():
		await tree.process_frame
		if tree.current_scene:
			start = tree.current_scene.get_node_or_null("StartAction") as Button
	# Leave the normal boot scene up for the existing simulator screenshot.
	save_text("stick-ready.txt",OS.get_name())
	while not FileAccess.file_exists("user://stick-go.txt"):
		await tree.process_frame
	start.pressed.emit()
	await tree.process_frame
	await tree.process_frame
	var game = tree.current_scene
	record(OS.get_name()=="iOS" and game.uses_touch_ui(),"iOS production touch platform")
	record(game.catalog.roster.size()==20,"all twenty in packaged roster")
	game.selection = [1,11,2,0]
	game.start_match()
	await wait_ticks(20)
	var player = game.fighters[0]
	var pad = game.mobile_controls
	record(pad.active and pad.joystick and pad.stick_id==-1,"fresh joystick active")
	var xf: Transform2D = pad.get_global_transform_with_canvas()
	var center: Vector2 = xf*pad.button_center(pad.JOYSTICK)
	var east: Vector2 = xf*(pad.button_center(pad.JOYSTICK)+Vector2.RIGHT*pad.button_radius(pad.JOYSTICK)*0.7)
	var fire: Vector2 = xf*pad.button_center(pad.BUTTONS[3])
	record(game.mobile_safe_area(game.get_viewport().get_visible_rect().size).has_point(center),"joystick center inside safe area")
	touch(0,center,true)
	record(pad.stick_id==0 and not Input.is_action_pressed("p1_right"),"center contact in dead zone")
	var x0: float = player.position.x
	drag(east)
	var frames := {}
	for step in 22:
		await tree.physics_frame
		if player.art.animation==&"run":
			frames[player.art.frame] = true
	record(player.position.x>x0+10 and frames.size()>=2,"east moves fighter with animated run")
	touch(1,fire,true)
	await wait_ticks(3)
	record(player.art.animation==&"light_attack" and Input.is_action_pressed("p1_right"),"second finger attacks without losing direction")
	await RenderingServer.frame_post_draw
	var image := tree.root.get_texture().get_image()
	record(image!=null and not image.is_empty() and image.save_png("user://stick-active.png")==OK,"captured native viewport")
	touch(1,fire,false)
	record(not Input.is_action_pressed("p1_light") and Input.is_action_pressed("p1_right"),"lifting attack keeps stick")
	drag(center)
	record(not Input.is_action_pressed("p1_right"),"recenter releases movement")
	drag(center-(east-center))
	record(Input.is_action_pressed("p1_left") and not Input.is_action_pressed("p1_right"),"opposite direction")
	touch(0,center,false)
	record(pad.stick_id==-1 and pad.held.is_empty() and not Input.is_action_pressed("p1_left"),"lift leaves no stuck input")
	await wait_ticks(45)
	record(player.art.animation==&"idle","returns to idle")
	receipt += "SIM_JOYSTICK platform=%s checks=%d failures=%d\n" % [OS.get_name(),checks,failures]
	save_text("stick-result.txt",receipt)
	if FileAccess.file_exists("user://cross-enable.txt"):
		await cross_match(game)

func until(criterion: Callable, seconds: float = 7.0) -> bool:
	var end := Time.get_ticks_msec() + int(1000*seconds)
	while Time.get_ticks_msec() < end:
		if criterion.call():
			return true
		await get_tree().process_frame
	return false

func cross_match(game) -> void:
	# No physical LAN or discovery. The paired host runs on this same Mac.
	checks = 0
	failures = 0
	receipt = ""
	game.guided_setup = false
	game.show_menu()
	await get_tree().process_frame
	var net = game.lan
	if not is_instance_valid(net):
		save_text("cross-result.txt","FAIL missing LAN adapter")
		return
	net.open_lobby()
	save_text("cross-ready.txt",OS.get_name())
	if not await until(func(): return FileAccess.file_exists("user://cross-port.txt"),40.0):
		save_text("cross-result.txt","FAIL host never sent port")
		return
	var port := FileAccess.get_file_as_string("user://cross-port.txt").strip_edges().to_int()
	if net.open_connection(false,"127.0.0.1",port)!=OK:
		save_text("cross-result.txt","FAIL could not join loopback")
		return
	if not await until(func(): return game.running and net.is_guest_match() and net.applied_tick>0):
		save_text("cross-result.txt","FAIL no authoritative frame")
		return
	var p2 = game.fighters[1]
	var pad = game.mobile_controls
	record(not p2.is_physics_processing() and pad.active and pad.joystick,"guest renders remote fighter; real guest stick active")
	var x0: float = p2.position.x
	var first_tick: int = net.applied_tick
	var xf: Transform2D = pad.get_global_transform_with_canvas()
	var origin: Vector2 = pad.button_center(pad.JOYSTICK)
	var radius: float = pad.button_radius(pad.JOYSTICK)
	touch(0,xf*(origin+Vector2.LEFT*radius*0.8),true)
	record(await until(func(): return is_instance_valid(p2) and p2.position.x < x0-20 and net.applied_tick>first_tick),"guest sees host-confirmed left movement")
	drag(xf*(origin+Vector2(0.62,0.68)*radius))
	record(Input.is_action_pressed("p1_right") and Input.is_action_pressed("p1_down"),"guest held down-right")
	await get_tree().create_timer(0.28).timeout
	touch(0,xf*origin,false)
	record(pad.held.is_empty() and not Input.is_action_pressed("p1_right") and not Input.is_action_pressed("p1_down"),"guest direction release")
	await get_tree().create_timer(0.15).timeout
	receipt += "CROSS_STICK platform=%s checks=%d failures=%d first_tick=%d last_tick=%d\n" % [OS.get_name(),checks,failures,first_tick,net.applied_tick]
	save_text("cross-result.txt",receipt)
