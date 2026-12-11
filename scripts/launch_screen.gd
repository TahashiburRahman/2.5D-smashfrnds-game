extends Control

const MAIN := "res://scenes/main.tscn"
const BANNER := preload("res://assets/ui/loading_roster.webp")
const TitanDash := preload("res://scripts/loading_titan_dash.gd")
const MobilePlatform := preload("res://scripts/mobile_platform.gd")
var _preloaded_game: PackedScene

func _ready() -> void:
	if "--smashfrnds-smoke" in OS.get_cmdline_user_args():
		_open_game.call_deferred(false)
		return
	if OS.has_feature("mobile"):
		get_tree().root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	var backdrop := ColorRect.new()
	backdrop.color = Color("#111b27")
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# A single full-bleed illustration, not the fighter picker or repeated edge panels.
	var art := TextureRect.new()
	art.texture = BANNER
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(art)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var footer := ColorRect.new()
	footer.color = Color("#0c141eee")
	footer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(footer)
	footer.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	footer.offset_top = -150
	footer.offset_bottom = 0

	var title := Label.new()
	title.text = "SMASHFRNDS"
	title.add_theme_font_size_override("font_size", 40)
	title.add_theme_color_override("font_color", Color("#fff4df"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	footer.add_child(title)
	title.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	title.offset_top = 10
	title.offset_bottom = 62

	var start := Button.new()
	start.name = &"StartAction"
	start.text = "START"
	start.add_theme_font_size_override("font_size", 24)
	for style_name in ["normal", "hover", "pressed", "focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#e5b86d") if style_name == "normal" else Color("#ffdfa5")
		if style_name == "focus":
			style.draw_center = false
			style.border_color = Color("#ffffff")
			style.set_border_width_all(3)
		style.set_corner_radius_all(12)
		start.add_theme_stylebox_override(style_name, style)
	for color_name in ["font_color","font_focus_color","font_hover_color","font_pressed_color"]:
		start.add_theme_color_override(color_name, Color("#161c24"))
	add_child(start)
	start.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	start.offset_left = -122
	start.offset_right = 122
	get_viewport().size_changed.connect(_apply_safe_footer.bind(footer, start))
	_apply_safe_footer(footer, start)
	start.pressed.connect(_open_game.bind(true))
	if DisplayServer.get_name() != "headless":
		start.hide()
		var lane := ColorRect.new()
		lane.name = &"LaunchLoadingLane"
		lane.color = Color("#192b3b")
		lane.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lane.clip_contents = true
		footer.add_child(lane)
		lane.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
		lane.offset_left = -178
		lane.offset_right = 178
		lane.offset_top = -78
		lane.offset_bottom = -22
		var status := Label.new()
		status.text = "LOADING"
		status.position = Vector2(12, 3)
		status.add_theme_font_size_override("font_size", 12)
		status.mouse_filter = Control.MOUSE_FILTER_IGNORE
		lane.add_child(status)
		var dash := TitanDash.new()
		dash.name = &"LoadingTitanDash"
		dash.position = Vector2(86, 0)
		dash.size = Vector2(264, 56)
		lane.add_child(dash)
		_apply_safe_footer(footer, start)
		var request := ResourceLoader.load_threaded_request(MAIN)
		await get_tree().create_timer(dash.duration).timeout
		if request == OK:
			while ResourceLoader.load_threaded_get_status(MAIN) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
				await get_tree().process_frame
			if ResourceLoader.load_threaded_get_status(MAIN) == ResourceLoader.THREAD_LOAD_LOADED:
				_preloaded_game = ResourceLoader.load_threaded_get(MAIN) as PackedScene
		# No animation or loading UI remains while START is visible or focusable.
		lane.hide()
		footer.remove_child(lane)
		lane.queue_free()
		start.show()
	start.grab_focus()
	print("SMASHFRNDS_LAUNCH_START_READY")

func _apply_safe_footer(footer: ColorRect, start: Button) -> void:
	var bottom_gap := 0.0
	if OS.has_feature("mobile"):
		var view := get_viewport_rect().size
		var safe := MobilePlatform.safe_area_in_viewport(view, DisplayServer.screen_get_size(), DisplayServer.get_display_safe_area())
		bottom_gap = maxf(0.0, view.y - safe.end.y)
	footer.offset_top = -150.0 - bottom_gap
	start.offset_top = -84.0 - bottom_gap
	start.offset_bottom = -30.0 - bottom_gap
	var lane := footer.get_node_or_null("LaunchLoadingLane") as Control
	if lane != null:
		lane.offset_top = -84.0 - bottom_gap
		lane.offset_bottom = -28.0 - bottom_gap

func _open_game(select_mode: bool) -> void:
	if select_mode:
		get_tree().set_meta(&"smashfrnds_open_setup", true)
	var result := get_tree().change_scene_to_packed(_preloaded_game) if is_instance_valid(_preloaded_game) else get_tree().change_scene_to_file(MAIN)
	if result != OK:
		if get_tree().has_meta(&"smashfrnds_open_setup"):
			get_tree().remove_meta(&"smashfrnds_open_setup")
		push_error("Could not open SmashFrnds main scene: %d" % result)
