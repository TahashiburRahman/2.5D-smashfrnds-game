extends SceneTree
const Manifest = preload("res://scripts/roster_manifest.gd")
## Rendered UI smoke: click through the same controllers the user sees.
## The optional phone mode injects landscape geometry; it is not a native device test.

class Phone extends "res://scripts/standard_game.gd":
	func runtime_platform() -> String:
		return "Android"
	func mobile_safe_area(view_size: Vector2) -> Rect2:
		return Rect2(48.0,12.0,view_size.x-65.0,view_size.y-27.0)

class PhoneLaunch extends "res://scripts/launch_screen.gd":
	var enter_phone: Callable
	func _open_game(select_mode: bool) -> void:
		enter_phone.call(select_mode)

var capture_dir := ""
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("run")

func verify(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func tap(button: Control) -> bool:
	if not is_instance_valid(button) or not button.is_visible_in_tree():
		verify(false,"action not visible before tap")
		return false
	var action := InputEventMouseButton.new()
	action.button_index = MOUSE_BUTTON_LEFT
	action.position = button.get_global_transform_with_canvas()*(button.size*0.5)
	action.pressed = true
	root.push_input(action,true)
	action.pressed = false
	root.push_input(action,true)
	return true

func wait_until(predicate: Callable, seconds: float) -> bool:
	var deadline := Time.get_ticks_msec()+int(1000.0*seconds)
	while not predicate.call() and Time.get_ticks_msec()<deadline:
		await process_frame
	return bool(predicate.call())

func shot(filename: String) -> void:
	if capture_dir.is_empty():
		return
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var populated := img != null and img.get_pixel(0,0) != img.get_pixel(img.get_width()/2,img.get_height()/2)
	verify(populated and img.save_png(capture_dir.path_join(filename+".png"))==OK,"rendered "+filename)

func actual_button(node: Node, caption: String) -> Button:
	for child in node.find_children("*","Button",true,false):
		var b := child as Button
		if b.text==caption and b.is_visible_in_tree():
			return b
	return null

func wait_game(game) -> bool:
	return await wait_until(func(): return game.running,5.0)

func press_key(k: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.physical_keycode = k
	e.pressed = true
	root.push_input(e,true)
	e.pressed = false
	root.push_input(e,true)
	await process_frame

func run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("A real render display is required for redesign_playthrough.gd")
		quit(2)
		return
	var phone := "--phone" in OS.get_cmdline_user_args()
	capture_dir = OS.get_environment("SMASHFRNDS_REDESIGN_CAPTURE_DIR")
	root.size = Vector2i(1100,496) if phone else Vector2i(1280,720)
	if phone:
		root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	var launch: Control
	if phone:
		var fixture := PhoneLaunch.new()
		fixture.enter_phone = func(select_mode: bool):
			if select_mode:
				set_meta(&"smashfrnds_open_setup",true)
			fixture.queue_free()
			var actual := Phone.new()
			root.add_child(actual)
			current_scene = actual
		launch = fixture
	else:
		launch = load("res://scenes/launch.tscn").instantiate() as Control
	root.add_child(launch)
	launch.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	current_scene = launch
	await process_frame
	await shot("01-loading")
	var start := launch.get_node_or_null("StartAction") as Button
	verify(await wait_until(func(): return is_instance_valid(start) and start.visible,45.0),"Start appears after loading")
	verify(launch.find_child("LaunchLoadingLane",true,false)==null,"Titan's loading strip is gone before Start")
	await shot("02-start")
	var launch_id := launch.get_instance_id()
	if not tap(start):
		quit(1)
		return
	verify(await wait_until(func(): return is_instance_valid(current_scene) and current_scene.get_instance_id()!=launch_id,4.0),"real Start tap transitions")
	var game = current_scene
	if not is_instance_valid(game) or game.get_instance_id()==launch_id:
		quit(1)
		return
	await process_frame
	verify(game.menu.name==&"ModeMapSetup","Start opens Mode & Arena")
	if game.menu.has_node("TitleHandoff"):
		await create_timer(0.30).timeout
	await shot("03-setup")
	var prev := game.menu.find_child("SetupPreviousArena",true,false) as Button
	tap(prev)
	await process_frame
	tap(prev)
	await create_timer(0.21).timeout
	var setup_arena := game.menu.find_child("SetupArena",true,false) as OptionButton
	verify(setup_arena.selected==3,"two real taps choose Ferry Ghat without a popup")
	await shot("04-arena")
	tap(game.menu.find_child("SetupReady",true,false))
	await process_frame
	var track := game.menu.find_child("SharedRoster",true,false) as Control
	var previous := track.get_node("PreviousFighter") as Button
	var next := track.get_node("NextFighter") as Button
	tap(previous)
	await create_timer(0.22).timeout
	verify(game.pick1.selected==Manifest.COUNT-1 and game.pick2.selected==1 and track.cards.size()==Manifest.COUNT,"continuous roster reaches last entry while revealing opponent")
	await shot("05-hero-select")
	var options := game.menu.find_child("MatchOptionsToggle",true,false) as Button
	tap(options)
	await process_frame
	var fight := game.menu.find_child("FightAction",true,false) as Button
	var heal := game.menu.find_child("RecoveryCycle",true,false) as Button
	verify(heal.visible and not heal.get_global_rect().intersects(fight.get_global_rect()),"settings leave Start Match visible")
	await shot("06-options")
	if not phone:
		verify(root.gui_get_focus_owner()==game.menu.find_child("CPUDifficultyCycle",true,false),"CPU focus")
		await press_key(KEY_TAB)
		verify(root.gui_get_focus_owner()==game.menu.find_child("GraphicsQualityCycle",true,false),"Graphics focus")
		await press_key(KEY_TAB)
		verify(root.gui_get_focus_owner()==heal,"Heal focus")
		await press_key(KEY_ESCAPE)
		verify(root.gui_get_focus_owner()==options and not heal.is_visible_in_tree(),"Escape restores toggle")
	else:
		tap(options)
	for i in range(4):
		tap(next)
		await process_frame
	verify(game.pick1.selected==3,"select Dune via the visible carousel")
	tap(fight)
	verify(await wait_game(game),"actual Start Match tap opens the game")
	if not game.running:
		quit(1)
		return
	verify(game.stage_root.get_child(0).visible and game.stage_root.get_child(0).texture.resource_path=="res://assets/maps/v410/ferry_ghat.webp","native stage sprite remains visible")
	await shot("07-arena-art")
	# Reproducible visual fixture: set the opponent at low HP; the authored
	# Dune input, projectile, damage resolver, and finish run normally.
	var a = game.fighters[0]
	var b = game.fighters[1]
	b.cpu = false
	a.position.x = 413.0
	b.position.x = 865.0
	b.damage = 97.0
	await physics_frame
	Input.action_press("p1_light")
	await physics_frame
	await physics_frame
	Input.action_release("p1_light")
	verify(await wait_until(func(): return game.ended,4.0),"real Dune attack delivers K.O.")
	verify(is_instance_valid(game.finish_banner) and game.finish_banner.text=="K.O." and game.overlay==null,"K.O. is shown before results buttons")
	await shot("08-knockout")
	verify(await wait_until(func(): return is_instance_valid(game.overlay) and game.overlay.name==&"RoundResults",3.0),"results follow the finish")
	if not is_instance_valid(game.overlay):
		quit(1)
		return
	await shot("09-results")
	if phone:
		verify(tap(actual_button(game.overlay,"REMATCH")),"tap the actual Rematch button")
	else:
		verify(root.gui_get_focus_owner()==actual_button(game.overlay,"REMATCH"),"automatic Rematch focus")
		await press_key(KEY_TAB)
		verify(root.gui_get_focus_owner()==actual_button(game.overlay,"MAIN MENU"),"Tab to Main Menu")
		await press_key(KEY_TAB)
		verify(root.gui_get_focus_owner()==actual_button(game.overlay,"REMATCH"),"Tab back to Rematch")
		await press_key(KEY_ENTER)
		verify(await wait_game(game) and not game.ended,"Enter rematch")
	verify(await wait_game(game) and not game.ended and game.fighters[0].health()==100.0 and game.fighters[1].health()==100.0,"Rematch resets both fighters and clears result")
	await shot("10-rematch")
	game.clear_match()
	game.queue_free()
	await process_frame
	await process_frame
	print("SMASHFRNDS_RENDERED_PLAYTHROUGH phone=%s checks=%d failures=%d" % [phone,checks,failures])
	quit(int(failures>0))
