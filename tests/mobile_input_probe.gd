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
	controls.free()
	print("SMASHFRNDS_MOBILE_INPUT_RESULT checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)
