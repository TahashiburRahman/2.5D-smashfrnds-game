extends SceneTree

const Controls = preload("res://scripts/mobile_controls.gd")
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(message)

func touch(controls: Node2D, index: int, point: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = point
	event.pressed = pressed
	controls._input(event)

func drag(controls: Node2D, index: int, point: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = index
	event.position = point
	controls._input(event)

func run() -> void:
	var controls := Controls.new()
	for button in Controls.BUTTONS:
		var action: String = button["action"]
		InputMap.add_action(action)
	root.add_child(controls)
	controls.set_active(true)
	for button in Controls.BUTTONS:
		check(controls.action_at(button["center"]) == button["action"], "Button center maps correctly")
	check(controls.action_at(Vector2(640,360)) == "", "Center remains unobstructed")
	controls.fingers = {0:"p1_left",1:"p1_jump",2:"p1_light"}
	controls.sync_actions()
	check(Input.is_action_pressed("p1_left") and Input.is_action_pressed("p1_jump") and Input.is_action_pressed("p1_light"), "Three actions held together")
	controls.fingers[3] = "p1_left"
	controls.fingers.erase(0)
	controls.sync_actions()
	check(Input.is_action_pressed("p1_left"), "Second finger retains movement")
	controls.fingers[3] = "p1_right"
	controls.sync_actions()
	check(not Input.is_action_pressed("p1_left") and Input.is_action_pressed("p1_right"), "Dragging switches movement")
	controls.set_active(false)
	for button in Controls.BUTTONS:
		check(not Input.is_action_pressed(button["action"]), "Pause clears all touch actions")
	controls.set_active(true)
	controls.fingers[0] = "p1_block"
	controls.sync_actions()
	controls.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(not Input.is_action_pressed("p1_block"), "Focus loss releases block")
	controls.configure(Vector2(1600,720),2,0,true)
	check(controls.size_index == 2 and controls.opacity_index == 0 and controls.mirrored, "Customization applied")
	for button in Controls.BUTTONS:
		var center := controls.button_center(button)
		var radius := controls.button_radius(button)
		check(controls.action_at(center) == button["action"], "Wide mirrored touch hit agrees with drawing")
		check(center.x-radius >= -160.0 and center.x+radius <= 1440.0 and center.y-radius >= 0.0 and center.y+radius <= 720.0, "Wide controls inside screen")
	# Real touch input entry point: edit mode must not press gameplay actions.
	controls.configure(Vector2(1280,720),2,1,false)
	var left: Dictionary = Controls.BUTTONS[0]
	var jump: Dictionary = Controls.BUTTONS[5]
	var left_start := controls.button_center(left)
	var jump_start := controls.button_center(jump)
	touch(controls,8,left_start,true)
	check(Input.is_action_pressed("p1_left"), "Touch presses movement before editor")
	controls.set_active(false)
	controls.set_editing(true)
	check(not Input.is_action_pressed("p1_left") and controls.visible, "Pause releases actions; editor shows buttons")
	touch(controls,0,left_start,true)
	touch(controls,1,jump_start,true)
	touch(controls,2,left_start,true)
	drag(controls,2,Vector2(450,355))
	check(controls.button_center(left) == left_start, "Second touch cannot steal a dragged button")
	drag(controls,0,Vector2(400,384))
	drag(controls,1,Vector2(1800,-80))
	var moved_left := controls.button_center(left)
	var moved_jump := controls.button_center(jump)
	var jump_radius := controls.button_radius(jump)
	check(moved_left.distance_to(Vector2(400,384)) < 0.1, "First button follows its finger")
	check(moved_jump.x+jump_radius <= 1270.1 and moved_jump.y-jump_radius >= 127.9, "Drag stays in viewport and below toolbar")
	check(not Input.is_action_pressed("p1_left") and not Input.is_action_pressed("p1_jump"), "Dragging never enters combat actions")
	touch(controls,0,moved_left,false)
	touch(controls,1,moved_jump,false)
	check(controls.drag_fingers.is_empty(), "Release ends both drags")
	controls.move_button("p1_left",moved_jump)
	check(controls.button_center(left) == moved_left, "A placement cannot bury a neighboring button")

	var cfg := ConfigFile.new()
	var path := "user://mobile_layout_probe.cfg"
	cfg.set_value("touch","positions",controls.custom_positions)
	check(cfg.save(path) == OK, "Custom positions serialize")
	var restored := ConfigFile.new()
	check(restored.load(path) == OK, "Custom positions reload")
	check(Controls.sanitize_positions({"p1_left":Vector2(INF,0),"invalid":Vector2.ONE}).is_empty(), "Invalid positions ignored")
	controls.set_editing(false)
	controls.configure(Vector2(1280,720),2,1,false,Controls.sanitize_positions(restored.get_value("touch","positions")))
	check(controls.button_center(left).distance_to(moved_left) < 0.1, "Reload restores moved button")
	controls.set_active(true)
	touch(controls,4,moved_left,true)
	touch(controls,5,moved_jump,true)
	check(Input.is_action_pressed("p1_left") and Input.is_action_pressed("p1_jump"), "Customized buttons retain concurrent gameplay input")
	touch(controls,4,moved_left,false)
	check(not Input.is_action_pressed("p1_left") and Input.is_action_pressed("p1_jump"), "One release does not clear another customized action")
	touch(controls,5,moved_jump,false)
	controls.configure(Vector2(1600,720),2,1,true,controls.custom_positions)
	check(controls.action_at(controls.button_center(left)) == "p1_left" and controls.button_center(left).x > 640.0, "Mirroring reflects the normalized position after resize")
	controls.reset_layout()
	check(controls.custom_positions.is_empty() and controls.button_center(left).distance_to(controls.default_center(left)) < 0.1, "Reset restores viewport defaults")
	# One thumb can keep moving while the other alternates all five actions.
	for handed in [false,true]:
		controls.configure(Vector2(1280,720),2,1,handed)
		var attacks := [Controls.BUTTONS[3],Controls.BUTTONS[4],Controls.BUTTONS[6],Controls.BUTTONS[7]]
		var outer: Vector2 = controls.button_center(attacks[0])
		var inner: Vector2 = controls.button_center(attacks[1])
		var above: Vector2 = controls.button_center(jump)
		var movement_arrow: Vector2 = controls.button_center(Controls.BUTTONS[1])
		var edge := 1280.0 if not handed else 0.0
		check(absf(outer.x-edge) < absf(inner.x-edge) and is_equal_approx(outer.y,inner.y), "Primary attack is outermost on the attack row")
		var top: Vector2 = controls.button_center(attacks[2])
		var bottom: Vector2 = controls.button_center(attacks[3])
		check(top.y < outer.y and bottom.y > outer.y and is_equal_approx(top.x,bottom.x), "Block and dodge align above and below the attack row")
		check(is_equal_approx(top.y,above.y) and is_equal_approx(top.x+above.x,1280.0), "Movement and attack diamonds align symmetrically")
		check((above.x < 640.0) != handed and above.y < movement_arrow.y and is_equal_approx(above.x, controls.button_center(Controls.BUTTONS[2]).x), "Jump mirrors with the movement cluster centered above Down")
		check(above.distance_to(movement_arrow) >= controls.button_radius(jump)+controls.button_radius(Controls.BUTTONS[1]), "Jump and movement targets remain separate at XXL")
		for i in range(attacks.size()):
			for j in range(i+1,attacks.size()):
				var a: Dictionary = attacks[i]
				var b: Dictionary = attacks[j]
				check(controls.button_center(a).distance_to(controls.button_center(b)) >= controls.button_radius(a)+controls.button_radius(b), "Action targets remain distinct at XXL")
		var move_center := controls.button_center(left)
		touch(controls,10,move_center,true)
		for action_button in attacks:
			var action: String = action_button["action"]
			var point := controls.button_center(action_button)
			touch(controls,11,point,true)
			check(Input.is_action_pressed("p1_left") and Input.is_action_pressed(action), "Attack thumb does not cancel movement thumb")
			touch(controls,11,point,false)
			check(Input.is_action_pressed("p1_left") and not Input.is_action_pressed(action), "Action release does not release movement")
		touch(controls,10,move_center,false)
		check(not Input.is_action_pressed("p1_left"), "Movement release clears movement")
	controls.configure(Vector2(1280,720),1,1,false)
	controls.set_editing(true)
	var heavy: Dictionary = Controls.BUTTONS[4]
	var light: Dictionary = Controls.BUTTONS[3]
	var heavy_start := controls.button_center(heavy)
	touch(controls,14,heavy_start,true)
	touch(controls,14,heavy_start,false)
	check(controls.edit_action == "p1_heavy","Tapping an edit target selects only that button")
	controls.cycle_edit_style("size")
	controls.cycle_edit_style("opacity")
	check(controls.button_radius(heavy) > controls.button_radius(light),"Only selected control changes hit size")
	check(controls.style_index("p1_heavy","opacity") == 2 and controls.style_index("p1_light","opacity") == 1,"Only selected control changes opacity")
	cfg.set_value("touch","styles",controls.button_styles)
	check(cfg.save(path) == OK and restored.load(path) == OK,"Button styles save and load with ConfigFile")
	var styles := Controls.sanitize_styles(restored.get_value("touch","styles",{}))
	controls.configure(Vector2(1280,720),1,1,true,{},Rect2(),styles)
	check(controls.style_index("p1_heavy","size") == 2 and controls.style_index("p1_heavy","opacity") == 2,"Button styles survive mirroring and reload")
	check(Controls.sanitize_styles({"invalid":{"size":1},"p1_jump":{"size":-1,"opacity":"x"}}) == {"p1_jump":{"size":0}},"Saved styles reject invalid controls and cap invalid options")
	controls.reset_layout()
	check(controls.button_styles.is_empty() and controls.style_index("p1_heavy","size") == 1,"Reset clears per-button overrides without changing defaults")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	controls.free()
	print("SMASHFRNDS_MOBILE_INPUT_RESULT checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)
