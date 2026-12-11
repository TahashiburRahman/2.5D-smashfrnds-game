extends Control

const MAIN := "res://scenes/main.tscn"
const BANNER := preload("res://assets/ui/loading_roster_11.png")
const TitanDash := preload("res://scripts/loading_titan_dash.gd")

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

	# Fit the complete roster, including Taal, without distortion or repeat tiles.
	var art := TextureRect.new()
	art.texture = BANNER
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(art)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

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
	start.offset_top = -111
	start.offset_bottom = -56
	start.pressed.connect(_open_game.bind(true))
	if DisplayServer.get_name() != "headless":
		start.hide()
		var dash := TitanDash.new()
		dash.name = &"LoadingTitanDash"
		add_child(dash)
		dash.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
		dash.offset_left = -153
		dash.offset_right = 153
		dash.offset_top = -137
		dash.offset_bottom = -66
		await get_tree().create_timer(dash.duration).timeout
		dash.queue_free()
		start.show()
	start.grab_focus()
	print("SMASHFRNDS_LAUNCH_START_READY")

func _open_game(select_mode: bool) -> void:
	if select_mode:
		get_tree().set_meta(&"smashfrnds_open_setup", true)
	var result := get_tree().change_scene_to_file(MAIN)
	if result != OK:
		if get_tree().has_meta(&"smashfrnds_open_setup"):
			get_tree().remove_meta(&"smashfrnds_open_setup")
		push_error("Could not open SmashFrnds main scene: %d" % result)
