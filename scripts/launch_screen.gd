extends Control
## The ensemble plate includes 320px horizontal and 180px vertical overscan
## at design resolution. Keep its central 1280x720 visible on all devices.
const MAIN := "res://scenes/main.tscn"
const BANNER := preload("res://assets/ui/loading_roster.webp")
const TitanDash := preload("res://scripts/loading_titan_dash.gd")
const MobilePlatform := preload("res://scripts/mobile_platform.gd")
const Marquee := preload("res://scripts/arena_marquee.gd")
var _preloaded_game: PackedScene
var _title_art: TextureRect
var _touch_id := -1
var _mouse_down := false
var _opening := false
var _skip_sprint := false

func _ready() -> void:
	if "--smashfrnds-smoke" in OS.get_cmdline_user_args():
		_open_game.call_deferred(false)
		return
	if OS.has_feature("mobile"):
		get_tree().root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	var backdrop := ColorRect.new()
	backdrop.color = Color("061221")
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var art := TextureRect.new()
	_title_art = art
	art.texture = BANNER
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(art)
	var start := Button.new()
	start.name = &"StartAction"
	start.text = "START"
	Marquee.action(start,42)
	start.hide()
	add_child(start)
	start.pressed.connect(_open_game.bind(true))
	var lane := ColorRect.new()
	lane.name = &"LaunchLoadingLane"
	lane.color = Color.TRANSPARENT
	lane.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lane.clip_contents = true
	add_child(lane)
	var status := Label.new()
	status.text = "LOADING"
	status.position = Vector2(4,27)
	Marquee.title(status,30)
	status.add_theme_color_override("font_color",Color("fff2d9"))
	status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lane.add_child(status)
	var dash := TitanDash.new()
	dash.duration = 3.0
	dash.title_run = true
	dash.name = &"LoadingTitanDash"
	dash.position = Vector2(111,0)
	dash.size = Vector2(275,76)
	lane.add_child(dash)
	resized.connect(_layout.bind(art,start))
	_layout(art,start)
	if DisplayServer.get_name() != "headless":
		var request := ResourceLoader.load_threaded_request(MAIN)
		# The sprint is a presentation clock, not a fictitious loading percentage.
		# If preload is slow, Titan keeps running short of the finish stripe.
		while request == OK and _load_status() == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			dash.waiting_for_scene = true
			await get_tree().process_frame
		if request == OK and _load_status() == ResourceLoader.THREAD_LOAD_LOADED:
			_preloaded_game = ResourceLoader.load_threaded_get(MAIN) as PackedScene
	if not is_instance_valid(_preloaded_game):
		_preloaded_game = load(MAIN) as PackedScene
	if not is_instance_valid(_preloaded_game):
		dash.hide()
		status.text = "LOAD FAILED • RESTART THE GAME"
		push_error("Could not preload SmashFrnds")
		return
	# Leave the original sprint intact for spectators, but accept input as
	# soon as the scene exists. Never queue a tap during genuine loading.
	dash.waiting_for_scene = false
	if DisplayServer.get_name() != "headless" and not "--smashfrnds-reduced-motion" in OS.get_cmdline_user_args():
		status.text = "TAP TO PLAY" if OS.has_feature("mobile") else "PRESS ENTER"
		Marquee.title(status,21)
		status.add_theme_color_override("font_color",Color("ffd88e"))
		while dash.elapsed < dash.duration:
			await get_tree().process_frame
			if _skip_sprint:
				_open_game(true)
				return
	lane.hide()
	remove_child(lane)
	lane.queue_free()
	start.show()
	start.grab_focus()
	print("SMASHFRNDS_LAUNCH_START_READY")

func _load_status() -> int:
	return ResourceLoader.load_threaded_get_status(MAIN)

func _layout(art: TextureRect, start: Button) -> void:
	var safe := Rect2(Vector2.ZERO,size)
	if OS.has_feature("mobile"):
		safe = MobilePlatform.safe_area_in_viewport(size,DisplayServer.screen_get_size(),DisplayServer.get_display_safe_area())
	var ratio := minf(1.0,minf(safe.size.x/1280.0,safe.size.y/720.0))
	var middle := safe.get_center()
	art.size = Vector2(1920,1080)*ratio
	art.position = middle-art.size*0.5
	start.size = Vector2(342,86)
	start.position = middle+Vector2(-171,260*ratio-43)
	var lane := get_node_or_null("LaunchLoadingLane") as Control
	if is_instance_valid(lane):
		lane.size = Vector2(386,76)
		lane.position = middle+Vector2(-193,260*ratio-38)

func _input(event: InputEvent) -> void:
	if not is_instance_valid(_preloaded_game) or _opening:
		return
	var accept := false
	if event is InputEventScreenTouch:
		if event.pressed and _touch_id < 0:
			_touch_id = event.index
		elif not event.pressed and _touch_id == event.index:
			_touch_id = -1
			accept = not event.canceled
		get_viewport().set_input_as_handled()
	elif not $StartAction.visible:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			accept = _mouse_down and not event.pressed and not event.canceled
			_mouse_down = event.pressed
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed(&"ui_accept"):
			get_viewport().set_input_as_handled()
			accept = true
	if accept:
		if $StartAction.visible:
			_open_game(true)
		else:
			_skip_sprint = true

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		_touch_id = -1
		_mouse_down = false

func _open_game(select_mode: bool) -> void:
	if _opening:
		return
	_opening = true
	if select_mode:
		get_tree().set_meta(&"smashfrnds_open_setup", true)
		get_tree().set_meta(&"smashfrnds_title_rect", _title_art.get_rect())
	var result := get_tree().change_scene_to_packed(_preloaded_game) if is_instance_valid(_preloaded_game) else get_tree().change_scene_to_file(MAIN)
	if result != OK:
		_opening = false
		if get_tree().has_meta(&"smashfrnds_title_rect"):
			get_tree().remove_meta(&"smashfrnds_title_rect")
		if get_tree().has_meta(&"smashfrnds_open_setup"):
			get_tree().remove_meta(&"smashfrnds_open_setup")
		push_error("Could not open SmashFrnds main scene: %d" % result)
