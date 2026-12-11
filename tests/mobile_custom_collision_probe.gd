extends SceneTree
const Controls = preload("res://scripts/mobile_controls.gd")
var checks := 0
var failures := 0

func check(value: bool, description: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(description)
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var controls := Controls.new()
	root.add_child(controls)
	for entry in Controls.BUTTONS:
		InputMap.add_action(entry["action"])
	controls.preserve_ios_default_spacing = true
	var view := Vector2(1600,720)
	var original_safe := Rect2(0,0,1600,720)
	controls.configure(view,1,1,false,{},original_safe)
	controls.set_editing(true)
	var a: Dictionary = Controls.BUTTONS[3]
	var b: Dictionary = Controls.BUTTONS[4]
	controls.move_button(a.action,Vector2(1358,260))
	controls.move_button(b.action,Vector2(1248,260))
	var before_a := controls.button_center(a)
	var before_b := controls.button_center(b)
	check(controls.custom_positions.size() == 2, "Both custom moves accepted")
	check(controls.action_at(before_a) == a.action and controls.action_at(before_b) == b.action, "Initial centers select their respective actions")
	var cfg := ConfigFile.new()
	cfg.set_value("touch","positions",controls.custom_positions)
	check(cfg.save("user://mobile-collision-review.cfg") == OK, "Save succeeds")
	var restored := ConfigFile.new()
	check(restored.load("user://mobile-collision-review.cfg") == OK, "Reload succeeds")
	controls.set_editing(false)
	controls.configure(view,1,1,false,restored.get_value("touch","positions"),Rect2(0,0,1480,720))
	var after_a := controls.button_center(a)
	var after_b := controls.button_center(b)
	print("AUDIT_CUSTOM_COLLISION safe inset=120px original centers=",before_a," ",before_b," restored centers=",after_a," ",after_b," hit results=",controls.action_at(after_a)," ",controls.action_at(after_b))
	check(after_a.distance_to(after_b) >= 35.0, "Reflow visibly separates restored centers")
	check(controls.action_at(after_a) == a.action and controls.action_at(after_b) == b.action, "Both saved actions remain selectable")
	check(controls.custom_positions == restored.get_value("touch","positions"), "Reflow does not overwrite saved positions")
	controls.configure(view,1,1,false,restored.get_value("touch","positions"),original_safe)
	check(controls.button_center(a).distance_to(before_a) < 0.1, "Original space restores the Light location")
	check(controls.button_center(b).distance_to(before_b) < 0.1, "Original space restores the Heavy location")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://mobile-collision-review.cfg"))
	controls.free()
	print("SMASHFRNDS_CUSTOM_TOUCH_COLLISION_RESULT checks=",checks," failures=",failures)
	quit(0 if failures == 0 else 1)
