extends SceneTree

const MobilePlatform = preload("res://scripts/mobile_platform.gd")
const Controls = preload("res://scripts/mobile_controls.gd")

class SimulatedPhone extends "res://scripts/main.gd":
	func mobile_settings_path() -> String:
		return "user://iphone_touch_styles_test.cfg"
	func runtime_platform() -> String:
		return "iOS"

class SimulatedAndroid extends "res://scripts/main.gd":
	func runtime_platform() -> String:
		return "Android"

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(condition: bool, label: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(label)

func tap_gui(button: Button) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = button.get_global_transform_with_canvas()*(button.size*0.5)
	event.pressed = true
	root.push_input(event,true)
	event.pressed = false
	root.push_input(event,true)

func run() -> void:
	check(MobilePlatform.uses_touch_ui("iOS"),"iPhone uses the shared action overlay")
	check(MobilePlatform.uses_touch_ui("Android"),"Existing Android mode is retained")
	check(not MobilePlatform.uses_touch_ui("macOS") and not MobilePlatform.uses_touch_ui("Windows"),"Desktop controls stay enabled")
	var view := Vector2(1600,720)
	var safe := MobilePlatform.safe_area_in_viewport(view,Vector2i(3200,1440),Rect2i(140,10,2900,1330))
	check(safe == Rect2(70,5,1450,665),"Physical insets map into the logical viewport")
	check(MobilePlatform.safe_area_in_viewport(view,Vector2i.ZERO,Rect2i()) == Rect2(Vector2.ZERO,view),"Unavailable native geometry uses the viewport")
	check(MobilePlatform.safe_area_in_viewport(view,Vector2i(3200,1440),Rect2i(0,0,1000,3000)) == Rect2(Vector2.ZERO,view),"Stale portrait geometry uses the viewport")

	var broken := ConfigFile.new()
	broken.set_value("touch","size",{"bad":true})
	broken.set_value("touch","opacity",["bad"])
	broken.set_value("touch","mirrored","false")
	broken.save("user://iphone_touch_styles_test.cfg")
	var game := SimulatedPhone.new()
	root.add_child(game)
	await process_frame
	check(game.mobile_size_index == 1 and game.mobile_opacity_index == 1 and not game.mobile_mirrored,"Ill-typed saved controls settings fall back safely")
	check(game.mode.item_count == 1 and game.mode.get_item_text(0) == "Player vs CPU","iPhone opens the touch-first menu")
	game.start_match()
	var controls = game.mobile_controls
	check(is_instance_valid(controls) and controls.visible and is_instance_valid(game.mobile_pause),"iPhone match has touch actions and Pause")
	var offset := (view-Controls.BASE_VIEW)*0.5
	controls.configure(view,2,1,true,{"p1_left":Vector2(1,1),"p1_heavy":Vector2(0,1)},safe)
	for button in Controls.BUTTONS:
		var center: Vector2 = controls.button_center(button)+offset
		var edges := Rect2(center-Vector2.ONE*controls.button_radius(button),Vector2.ONE*2.0*controls.button_radius(button))
		check(safe.encloses(edges),"Mirrored or saved button stays inside phone safe area")
		check(controls.action_at(center-offset) == button["action"],"Safe-area position uses the action hit target")
	var press := InputEventScreenTouch.new()
	press.position = controls.get_global_transform_with_canvas()*controls.button_center(Controls.BUTTONS[0])
	press.pressed = true
	controls._input(press)
	check(Input.is_action_pressed("p1_left"),"Simulated iPhone touch sends the shared P1 movement action")
	press.pressed = false
	controls._input(press)
	check(not Input.is_action_pressed("p1_left"),"Simulated iPhone release clears the action")
	game.toggle_pause()
	check(game.paused and not controls.active and is_instance_valid(game.mobile_hand_button),"Touch settings appear in the iPhone pause menu")
	game.begin_mobile_layout_edit()
	check(controls.editing and controls.visible,"Touch layout editing is available on iPhone")
	var next_size: int = (controls.style_index("p1_light","size")+1)%3
	var next_opacity: int = (controls.style_index("p1_light","opacity")+1)%3
	tap_gui(game.mobile_edit_size_button)
	tap_gui(game.mobile_edit_opacity_button)
	check(controls.style_index("p1_light","size") == next_size and controls.style_index("p1_light","opacity") == next_opacity,"iPhone editor toolbar adjusts the selected control")
	game.finish_mobile_layout_edit()
	var profile := ConfigFile.new()
	check(profile.load(game.mobile_settings_path()) == OK and profile.get_value("touch","button_styles",{}).has("p1_light"),"Done persists individual iPhone button styles")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.mobile_settings_path()))
	game.toggle_pause()
	check(not game.paused and controls.active,"Resuming iPhone play re-enables touch")
	game.queue_free()
	await process_frame

	var android := SimulatedAndroid.new()
	root.add_child(android)
	await process_frame
	android.start_match()
	await process_frame
	var pause := android.mobile_pause
	check(pause.size.x >= 188 and pause.size.y >= 48,"Android pause target is enlarged")
	var center: Vector2 = pause.get_global_transform_with_canvas()*(pause.size*0.5)
	var touch_point: Vector2 = android.mobile_controls.get_global_transform_with_canvas().affine_inverse()*center
	check(touch_point.y+pause.size.y*0.5 <= Controls.LAYOUT_TOP,"Pause target stays above movable action area")
	check(android.mobile_controls.action_at(touch_point) == "","Gameplay buttons do not intercept Pause")
	tap_gui(pause)
	check(android.paused and not android.mobile_controls.active,"GUI click pauses match and clears Android touch inputs")
	android.toggle_pause()
	check(not android.paused and android.mobile_controls.active,"Android Resume restores touch inputs")
	android.queue_free()
	await process_frame
	print("SMASHFRNDS_IPHONE_TOUCH_RESULT checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)
