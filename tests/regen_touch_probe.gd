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
	var c := Controls.new()
	for button in Controls.BUTTONS:
		if not InputMap.has_action(button.action):
			InputMap.add_action(button.action)
	root.add_child(c)
	c.set_active(true)
	var regen: Dictionary = Controls.BUTTONS[8]
	check(regen.action == "p1_regen" and Controls.BUTTONS.size()==10, "distinct Regen")
	for view in [Vector2(1280,720),Vector2(1600,720),Vector2(1280,960)]:
		for mirror in [false,true]:
			for scale_choice in [0,1,2]:
				var safe := Rect2(44,8,view.x-72,view.y-26)
				c.configure(view,scale_choice,1,mirror,{},safe)
				var point := c.button_center(regen)
				var radius := c.button_radius(regen)
				var screen: Vector2 = point+(view-c.BASE_VIEW)*0.5
				check(safe.encloses(Rect2(screen-Vector2.ONE*radius,2*Vector2.ONE*radius)),"safe")
				for button in Controls.BUTTONS:
					if button.action != c.REGEN:
						check(c.button_center(button).distance_to(point)>=radius+c.button_radius(button),"no overlap "+button.action)
				c.set_regen_state(100,0)
				touch(c,1,point,true)
				check(not Input.is_action_pressed(c.REGEN) and not c.fingers.has(1),"full tap blocked")
				c.set_regen_state(40,0)
				check(not Input.is_action_pressed(c.REGEN),"no inherited touch")
				touch(c,1,point,false)
				touch(c,2,c.button_center(Controls.BUTTONS[4]),true)
				drag(c,2,point)
				check(not Input.is_action_pressed(c.REGEN),"no inherited slide")
				touch(c,2,point,false)
				touch(c,3,c.button_center(Controls.BUTTONS.front()),true)
				touch(c,4,point,true)
				check(Input.is_action_pressed(c.REGEN) and Input.is_action_pressed("p1_left") and c.regen_seconds==0,"intent only; no speculative cooldown")
				c.set_regen_state(55,29.95)
				check(not Input.is_action_pressed(c.REGEN) and Input.is_action_pressed("p1_left") and c.regen_seconds==30,"server cooldown clears only own finger")
				c.set_regen_state(55,0.01)
				touch(c,4,point,true)
				check(not c.regen_ready and c.regen_seconds==1 and not Input.is_action_pressed(c.REGEN),"fractional cooldown blocked")
				c.set_regen_state(0,0)
				check(not c.regen_ready,"no revival")
				c.release_all()
	c.configure(c.BASE_VIEW,0,0,false)
	c.set_regen_state(100,0)
	c.set_editing(true)
	touch(c,7,c.button_center(regen),true)
	drag(c,7,Vector2(708,400))
	touch(c,7,Vector2(708,400),false)
	c.cycle_edit_style("size")
	c.cycle_edit_style("opacity")
	check(c.edit_action==c.REGEN and c.button_center(regen).distance_to(Vector2(708,400))<1,"edit while full")
	check(c.style_index(c.REGEN,"size")==1 and c.style_index(c.REGEN,"opacity")==1 and c.button_styles.size()==1,"independent styling")
	c.configure(c.BASE_VIEW,0,0,false,Controls.sanitize_positions(c.custom_positions),Rect2(),Controls.sanitize_styles(c.button_styles))
	check(c.style_index(c.REGEN,"size")==1 and c.style_index(c.REGEN,"opacity")==1 and c.button_center(regen).distance_to(Vector2(708,400))<1,"restored")
	c.reset_layout()
	check(c.button_styles.is_empty() and c.button_center(regen)==regen.center,"reset")
	var saved := {Controls.FINISH:regen.center/c.BASE_VIEW}
	c.configure(c.BASE_VIEW,1,1,false,saved)
	check(c.button_center(Controls.BUTTONS.back()).distance_to(c.projected_center(Controls.BUTTONS.back()))<1 and c.custom_positions==saved,"old FINISH config takes priority")
	check(c.button_center(regen).distance_to(regen.center)>134,"regen moves out of the way")
	c.free()
	print("REGEN_TOUCH checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
