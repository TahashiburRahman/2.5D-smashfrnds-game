extends SceneTree
## Run rendered, e.g. --script res://tests/title_handoff_probe.gd -- --touch
var failed := 0
var checks := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(label)

func tap(pressed: bool, canceled := false) -> void:
	var ev := InputEventScreenTouch.new()
	ev.index = 1
	ev.position = Vector2(330,330)
	ev.pressed = pressed
	ev.canceled = canceled
	root.push_input(ev,true)

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var reduced := "--smashfrnds-reduced-motion" in args
	var launch = load("res://scenes/launch.tscn").instantiate()
	root.add_child(launch)
	current_scene = launch
	var start := launch.get_node("StartAction") as Button
	var deadline := Time.get_ticks_msec()+30000
	while not is_instance_valid(launch._preloaded_game) and Time.get_ticks_msec()<deadline:
		tap(true)
		tap(false)
		check(not launch._opening,"genuine load ignores input")
		await process_frame
	check(is_instance_valid(launch._preloaded_game),"scene ready")
	if not reduced and not start.visible:
		tap(true)
		tap(false,true)
		check(not launch._opening,"cancelled touch discarded")
		tap(true)
		launch._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		tap(false)
		check(not launch._opening,"interrupted touch discarded")
	if "--normal" in args or reduced:
		while not start.visible and Time.get_ticks_msec()<deadline:
			await process_frame
		check(start.visible and root.gui_get_focus_owner()==start,"keyboard focus restored")
	else:
		check(not start.visible,"skip during cosmetic dash")
	if "--touch" in args:
		tap(true)
		tap(false)
	else:
		for state in [true,false]:
			var key := InputEventKey.new()
			key.keycode = KEY_ENTER
			key.pressed = state
			root.push_input(key,true)
			if state:
				await process_frame
	for i in range(12):
		await process_frame
		if is_instance_valid(current_scene) and current_scene != launch:
			break
	if not is_instance_valid(current_scene) or current_scene == launch:
		push_error("No handoff")
		quit(1)
		return
	var setup = current_scene.menu
	check(setup.name==&"ModeMapSetup","Start opens Mode & Arena")
	check(not has_meta(&"smashfrnds_title_rect"),"no stale handoff")
	check(setup.has_node("TitleHandoff")!=reduced,"fade respects reduced motion")
	await create_timer(0.32).timeout
	check(not setup.has_node("TitleHandoff"),"transient layer removed")
	check(root.gui_get_focus_owner()==setup.find_child("SetupModeChoice0",true,false),"mode keyboard focus")
	print("TITLE_HANDOFF ",args," checks=",checks," failed=",failed)
	quit(int(failed>0))
