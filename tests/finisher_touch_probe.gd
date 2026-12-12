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
	var finish: Dictionary = Controls.BUTTONS.back()
	check(finish.action == "p1_finisher" and Controls.BUTTONS.size()==10,"one distinct finisher")
	for view in [Vector2(1280,720),Vector2(1600,720),Vector2(1280,960)]:
		for mirror in [false,true]:
			for scale_choice in [0,1,2]:
				var safe := Rect2(44,8,view.x-72,view.y-26)
				c.configure(view,scale_choice,1,mirror,{},safe)
				var p := c.button_center(finish)
				var r := c.button_radius(finish)
				var screen: Vector2 = p+(view-c.BASE_VIEW)*0.5
				check(safe.encloses(Rect2(screen-Vector2.ONE*r,2*Vector2.ONE*r)),"safe")
				for button in Controls.BUTTONS.slice(0,8):
					check(c.button_center(button).distance_to(p)>=r+c.button_radius(button),"separate "+button.action)
				c.set_finisher(59.99,false,false)
				touch(c,1,p,true)
				check(not Input.is_action_pressed(c.FINISH) and not c.fingers.has(1),"locked tap ignored")
				c.set_finisher(60,true,false)
				check(not Input.is_action_pressed(c.FINISH),"unlock cannot inherit touch")
				touch(c,1,p,false)
				touch(c,2,c.button_center(Controls.BUTTONS[4]),true)
				drag(c,2,p)
				check(not Input.is_action_pressed(c.FINISH),"cannot spend with a stray slide")
				touch(c,2,p,false)
				touch(c,3,c.button_center(Controls.BUTTONS.front()),true)
				touch(c,4,p,true)
				check(Input.is_action_pressed(c.FINISH) and Input.is_action_pressed("p1_left"),"deliberate simultaneous tap")
				c.set_finisher(60,false,true)
				check(not Input.is_action_pressed(c.FINISH) and Input.is_action_pressed("p1_left"),"spent clears only own finger")
				touch(c,4,p,true)
				check(not Input.is_action_pressed(c.FINISH),"spent blocked")
				c.release_all()
	c.configure(c.BASE_VIEW,0,0,false)
	c.set_finisher(0,false,false)
	c.set_editing(true)
	touch(c,7,c.button_center(finish),true)
	drag(c,7,Vector2(708,400))
	touch(c,7,Vector2(708,400),false)
	c.cycle_edit_style("size")
	c.cycle_edit_style("opacity")
	check(c.edit_action==c.FINISH and c.button_center(finish).distance_to(Vector2(708,400))<1,"edit while locked")
	check(c.style_index(c.FINISH,"size")==1 and c.style_index(c.FINISH,"opacity")==1 and c.button_styles.size()==1,"independent styling")
	c.configure(c.BASE_VIEW,0,0,false,Controls.sanitize_positions(c.custom_positions),Rect2(),Controls.sanitize_styles(c.button_styles))
	check(c.style_index(c.FINISH,"size")==1 and c.button_center(finish).distance_to(Vector2(708,400))<1,"restored")
	c.reset_layout()
	check(c.button_styles.is_empty() and c.button_center(finish)==finish.center,"reset")
	var saved := {"p1_jump":finish.center/c.BASE_VIEW}
	c.configure(c.BASE_VIEW,1,1,false,saved)
	check(c.button_center(Controls.BUTTONS[5]).distance_to(finish.center)<1 and c.custom_positions==saved,"old config takes priority")
	check(c.button_center(finish).distance_to(finish.center)>135,"ninth moves out of the way")
	c.free()
	print("FINISHER_TOUCH checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
