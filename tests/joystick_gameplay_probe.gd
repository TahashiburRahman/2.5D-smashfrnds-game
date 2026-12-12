extends "res://tests/command_special_probe.gd"

func stick(offset: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = 8
	event.pressed = pressed
	event.position = controls.get_global_transform_with_canvas() * (controls.button_center(Mobile.JOYSTICK) + offset*controls.button_radius(Mobile.JOYSTICK))
	controls._input(event)

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await ticks(4)
	controls = Mobile.new()
	root.add_child(controls)
	controls.configure(Vector2(1280,720),1,1,false,{},Rect2(),{},true)
	controls.set_active(true)
	await reset_round(0)
	var f=game.fighters[0]
	stick(Vector2.RIGHT*0.6,true)
	await ticks(3)
	check(f.velocity.x>0,"steering")
	await touch_tap("p1_light")
	check(f.art.animation==&"light_attack" and Input.is_action_pressed("p1_right"),"attack does not release stick")
	stick(Vector2.ZERO,false)
	await reset_round(0)
	f=game.fighters[0]
	f.damage=40
	controls.set_regen_state(f.health(),0)
	stick(Vector2.RIGHT*0.6,true)
	await touch_tap("p1_regen")
	check(f.health()==75 and Input.is_action_pressed("p1_right"),"regen while steering")
	stick(Vector2.ZERO,false)
	await reset_round(0)
	var ledge: Vector3 = game.arena_pool[0].ledges[0]
	f=game.fighters[0]
	f.position=Vector2((ledge.x+ledge.y)*0.5,ledge.z-1)
	await ticks(8)
	check(f.can_drop_through_platform(),"real one-way ledge")
	stick(Vector2.DOWN*0.65,true)
	touch("p1_jump",0,true)
	await ticks(2)
	check(f.drop_left>0 and f.command_move.is_empty(),"stick down + dedicated jump drops")
	stick(Vector2.ZERO,false)
	touch("p1_jump",0,false)
	await reset_round(0)
	await touch_tap("p1_block")
	await touch_tap("p1_dodge")
	await touch_tap("p1_light")
	check(not game.fighters[0].command_move.is_empty(),"touch special in joystick mode")
	await ticks(58)
	check(game.fighters[1].health()==60.0,"special deals normal damage")
	controls.queue_free()
	game.queue_free()
	await ticks(3)
	print("JOYSTICK_GAMEPLAY checks=",checks," failures=",failures)
	quit(1 if failures else 0)
