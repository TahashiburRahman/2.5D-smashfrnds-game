extends Node2D
## Main menu, stage setup, match loop, combat resolution and HUD.
const Catalog = preload("res://scripts/catalog.gd")
const Fighter = preload("res://scripts/fighter.gd")
const Projectile = preload("res://scripts/projectile.gd")
const ProjectileSystem = preload("res://scripts/projectile_system.gd")
const Geometry = preload("res://scripts/combat_geometry.gd")
const Graphics = preload("res://scripts/graphics_quality.gd")
const RuntimeProbe = preload("res://scripts/runtime_probe.gd")
const MobileControls = preload("res://scripts/mobile_controls.gd")
const MobilePlatform = preload("res://scripts/mobile_platform.gd")
const LanGame = preload("res://scripts/network/lan_game.gd")
var lan: RefCounted
const VIEW := Vector2(1280,720)
const ACCENT := Color("dfb975")
const INK := Color("10171f")
const PAPER := Color("f3eee4")
const MUTED := Color("aab7bf")
const LOADING_ART := "res://assets/ui/loading_roster.webp"
var loading_screen: Control
var match_loading := false
var loading_portraits := 0
var fighter_name1: Label
var fighter_name2: Label
var fighter_role1: Label
var fighter_role2: Label
var catalog = Catalog.new()
var stage_root: Node2D
var projectile_platforms: Array = []
var ui: CanvasLayer
var menu: Control
var hud: Control
var mobile_controls: MobileControls
var mobile_pause: Button
var mobile_backdrop: TextureRect
var mobile_size_button: Button
var mobile_opacity_button: Button
var mobile_hand_button: Button
var mobile_edit_overlay: Control
var mobile_positions: Dictionary = {}
var mobile_size_index := 1
var mobile_opacity_index := 1
var mobile_mirrored := false
const MOBILE_SETTINGS_PATH := "user://mobile_controls.cfg"
var overlay: Control
var debug_lines: Node2D
var fighters: Array = []
var stats: Array[Label] = []
var health_values: Array[Label] = []
var health_bars: Array[ProgressBar] = []
var finish_banner: Label
const FINISH_DURATION := 0.9
var clock_label: Label
var mode: OptionButton
const CpuDifficulty = preload("res://scripts/cpu_difficulty.gd")
var cpu_difficulty := CpuDifficulty.Level.NORMAL
var cpu_difficulty_option: OptionButton
var pick1: OptionButton
var pick2: OptionButton
var pickmap: OptionButton
var portrait1: TextureRect
var portrait2: TextureRect
var stage_preview: TextureRect
var selection := [0,0,1,0]
var time_left := 180.0
var running := false
var paused := false
var ended := false
var stage_debug := false
var guide_button: Button
var guide_left: Panel
var guide_right: Panel
var guide_open := false
var fps_label: Label
var fps_visible := false
var fps_elapsed := 0.0
var quality_option: OptionButton
var graphics_config := ConfigFile.new()
const GRAPHICS_PATH := "user://graphics.cfg"

const ArcadeNightMenu = preload("res://scripts/arcade_night_menu.gd")
var arcade: ArcadeNightMenu

func _ready() -> void:
	if "--smashfrnds-arcade-night" in OS.get_cmdline_user_args() and not OS.has_feature("mobile"):
		arcade = ArcadeNightMenu.new(self)
	if OS.has_feature("lan_preview") or "--smashfrnds-lan-preview" in OS.get_cmdline_user_args():
		lan = LanGame.new(self)
	process_mode = Node.PROCESS_MODE_ALWAYS
	install_inputs()
	load_graphics_settings()
	ui = CanvasLayer.new()
	add_child(ui)
	if uses_touch_ui():
		get_tree().debug_collisions_hint = false
		get_tree().root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
		var backdrop_layer := CanvasLayer.new()
		backdrop_layer.layer = -1
		add_child(backdrop_layer)
		mobile_backdrop = TextureRect.new()
		mobile_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mobile_backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		mobile_backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		mobile_backdrop.modulate = Color(0.32,0.36,0.44)
		backdrop_layer.add_child(mobile_backdrop)
		mobile_backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		load_mobile_settings()
		get_viewport().size_changed.connect(update_mobile_layout)
		update_mobile_layout()
	fps_label = make_label("FPS --",16)
	fps_label.position = Vector2(1040,684)
	fps_label.size = Vector2(220,24)
	fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	fps_label.z_index = 100
	ui.add_child(fps_label)
	fps_label.hide()
	if catalog.initialize():
		show_menu()
		if OS.has_feature("android"):
			print("SMASHFRNDS_ANDROID_MENU_READY")
		if "--smashfrnds-smoke" in OS.get_cmdline_user_args():
			call_deferred("run_export_probe")
	else:
		menu = screen()
		var box := VBoxContainer.new()
		box.position = Vector2(40,40)
		menu.add_child(box)
		box.add_child(make_label("ASSET CHECK FAILED",32))
		for problem in catalog.problems:
			box.add_child(make_label(problem,18))
		if "--smashfrnds-smoke" in OS.get_cmdline_user_args():
			get_tree().quit(1)

func runtime_platform() -> String:
	return OS.get_name()

func uses_touch_ui() -> bool:
	return MobilePlatform.uses_touch_ui(runtime_platform())

func update_mobile_layout() -> void:
	if not uses_touch_ui():
		return
	var visible_size := get_viewport().get_visible_rect().size
	var offset := (visible_size-VIEW)*0.5
	get_viewport().canvas_transform = Transform2D(0.0,offset)
	ui.offset = offset
	if is_instance_valid(mobile_backdrop):
		mobile_backdrop.size = visible_size
	if is_instance_valid(mobile_controls):
		var safe_area := Rect2(Vector2.ZERO,visible_size)
		if runtime_platform() == "iOS":
			safe_area = MobilePlatform.safe_area_in_viewport(visible_size,DisplayServer.screen_get_size(),DisplayServer.get_display_safe_area())
		var positions := mobile_controls.custom_positions if mobile_controls.editing else mobile_positions
		mobile_controls.configure(visible_size,mobile_size_index,mobile_opacity_index,mobile_mirrored,positions,safe_area)

func load_mobile_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(MOBILE_SETTINGS_PATH) == OK:
		mobile_size_index = clampi(int(cfg.get_value("touch","size",1)),0,2)
		mobile_opacity_index = clampi(int(cfg.get_value("touch","opacity",1)),0,2)
		mobile_mirrored = bool(cfg.get_value("touch","mirrored",false))
		mobile_positions = MobileControls.sanitize_positions(cfg.get_value("touch","positions",{}))

func change_mobile_setting(kind: String) -> void:
	match kind:
		"size": mobile_size_index = (mobile_size_index+1)%3
		"opacity": mobile_opacity_index = (mobile_opacity_index+1)%3
		"hand": mobile_mirrored = not mobile_mirrored
	save_mobile_settings()
	update_mobile_setting_labels()
	update_mobile_layout()

func save_mobile_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("touch","size",mobile_size_index)
	cfg.set_value("touch","opacity",mobile_opacity_index)
	cfg.set_value("touch","mirrored",mobile_mirrored)
	cfg.set_value("touch","positions",mobile_positions)
	if cfg.save(MOBILE_SETTINGS_PATH) != OK:
		push_warning("Unable to save touch control preferences")

func update_mobile_setting_labels() -> void:
	if is_instance_valid(mobile_size_button):
		mobile_size_button.text = "BUTTON SIZE: "+MobileControls.SIZE_NAMES[mobile_size_index]
	if is_instance_valid(mobile_opacity_button):
		mobile_opacity_button.text = "OPACITY: "+MobileControls.OPACITY_NAMES[mobile_opacity_index]
	if is_instance_valid(mobile_hand_button):
		mobile_hand_button.text = "LAYOUT: "+("LEFT-HANDED" if mobile_mirrored else "RIGHT-HANDED")

func begin_mobile_layout_edit() -> void:
	if not paused or not is_instance_valid(mobile_controls) or is_instance_valid(mobile_edit_overlay):
		return
	overlay.hide()
	mobile_controls.set_editing(true)
	mobile_edit_overlay = screen()
	var toolbar := panel(mobile_edit_overlay,Rect2(390,12,500,108),Color(0.035,0.06,0.11,0.98))
	text_at(toolbar,"DRAG TOUCH BUTTONS TO MOVE THEM",Vector2(32,10),21)
	button_at(toolbar,"RESET",Rect2(32,48,202,46),mobile_controls.reset_layout)
	button_at(toolbar,"DONE",Rect2(266,48,202,46),finish_mobile_layout_edit)

func finish_mobile_layout_edit() -> void:
	if not is_instance_valid(mobile_edit_overlay):
		return
	mobile_positions = mobile_controls.custom_positions.duplicate()
	mobile_controls.set_editing(false)
	mobile_edit_overlay.hide()
	mobile_edit_overlay.queue_free()
	mobile_edit_overlay = null
	overlay.show()
	save_mobile_settings()

func run_export_probe() -> void:
	var probe = RuntimeProbe.new()
	var code: int = await probe.run(self)
	get_tree().quit(code)

func bind_key(action: String, key: Key) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event := InputEventKey.new()
	event.physical_keycode = key
	if not InputMap.action_has_event(action,event):
		InputMap.action_add_event(action,event)

func install_inputs() -> void:
	var p1 := {"left":KEY_A,"right":KEY_D,"jump":KEY_W,"down":KEY_S,"light":KEY_F,"heavy":KEY_G,"block":KEY_H,"dodge":KEY_R}
	var p2 := {"left":KEY_LEFT,"right":KEY_RIGHT,"jump":KEY_UP,"down":KEY_DOWN,"light":KEY_J,"heavy":KEY_K,"block":KEY_L,"dodge":KEY_U}
	for action in p1:
		bind_key("p1_"+action,p1[action])
	for action in p2:
		bind_key("p2_"+action,p2[action])
	bind_key("match_guide",KEY_P)
	bind_key("match_pause",KEY_ESCAPE)
	bind_key("debug_platforms",KEY_F3)
	bind_key("graphics_fps",KEY_F4)

func load_graphics_settings() -> void:
	Graphics.set_preset(Graphics.BALANCED)
	if DisplayServer.get_name()=="headless":
		return
	if graphics_config.load(GRAPHICS_PATH)==OK:
		Graphics.set_preset(int(graphics_config.get_value("graphics","quality",Graphics.BALANCED)))
	# Limit real gameplay rendering, not the fixed physics tick or headless benchmarks.
	if not OS.get_cmdline_args().has("--fixed-fps"):
		Engine.max_fps = 60

func set_graphics_quality(value: int) -> void:
	Graphics.set_preset(value)
	if DisplayServer.get_name()!="headless" and not OS.get_cmdline_args().has("--fixed-fps"):
		graphics_config.set_value("graphics","quality",Graphics.preset)
		var result := graphics_config.save(GRAPHICS_PATH)
		if result!=OK:
			push_warning("Unable to save graphics preference")
	if is_instance_valid(quality_option):
		quality_option.select(Graphics.preset)

func screen() -> Control:
	var node := Control.new()
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(node)
	node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return node

func make_label(value: String, font_size: int = 20) -> Label:
	var node := Label.new()
	node.text = value
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.add_theme_font_size_override("font_size",font_size)
	node.add_theme_color_override("font_color",PAPER)
	node.add_theme_color_override("font_outline_color",Color("121622"))
	node.add_theme_constant_override("outline_size",2)
	return node

func panel(parent: Control, rect: Rect2, color: Color = Color("172435")) -> Panel:
	var node := Panel.new()
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = Color(0.57,0.60,0.63,0.20)
	style.set_border_width_all(1)
	style.set_corner_radius_all(6)
	node.add_theme_stylebox_override("panel",style)
	node.position = rect.position
	node.size = rect.size
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(node)
	return node

func text_at(parent: Control, value: String, point: Vector2, font_size: int = 20) -> Label:
	var node := make_label(value,font_size)
	node.position = point
	parent.add_child(node)
	return node

func ui_style(fill: Color,border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	return style

func style_button(node: Button,primary: bool = false) -> void:
	node.add_theme_stylebox_override("normal",ui_style(ACCENT if primary else Color("27313b"),Color("806c4f") if primary else Color("84909b")))
	node.add_theme_stylebox_override("hover",ui_style(Color("f2cd91") if primary else Color("364450"),ACCENT))
	node.add_theme_stylebox_override("pressed",ui_style(Color("b89760") if primary else Color("1a232c"),ACCENT))
	var focus := ui_style(Color.TRANSPARENT,ACCENT)
	focus.set_border_width_all(2)
	node.add_theme_stylebox_override("focus",focus)
	node.add_theme_color_override("font_color",INK if primary else PAPER)
	node.add_theme_color_override("font_hover_color",INK if primary else PAPER)
	node.add_theme_color_override("font_pressed_color",INK if primary else PAPER)
	node.add_theme_color_override("font_focus_color",INK if primary else PAPER)

func rule(parent: Control,rect: Rect2,tint: Color) -> void:
	var line := ColorRect.new()
	line.position = rect.position
	line.size = rect.size
	line.color = tint
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(line)

func muted_at(parent: Control,value: String,point: Vector2,size: int = 15) -> Label:
	var label := text_at(parent,value,point,size)
	label.add_theme_color_override("font_color",MUTED)
	label.add_theme_constant_override("outline_size",0)
	return label

func button_at(parent: Control, value: String, rect: Rect2, callback: Callable) -> Button:
	var node := Button.new()
	node.text = value
	node.position = rect.position
	node.size = rect.size
	node.add_theme_font_size_override("font_size",19)
	style_button(node,value in ["START MATCH","FIGHT","RESUME","REMATCH"])
	node.pressed.connect(callback)
	parent.add_child(node)
	return node

func option_at(parent: Control, rect: Rect2, entries: Array, selected: int) -> OptionButton:
	var node := OptionButton.new()
	node.add_theme_font_size_override("font_size",17)
	style_button(node)
	for entry in entries:
		node.add_item(str(entry))
	node.select(clampi(selected,0,entries.size()-1))
	node.position = rect.position
	node.size = rect.size
	parent.add_child(node)
	return node

func texture_at(parent: Control, rect: Rect2, texture: Texture2D = null) -> TextureRect:
	var node := TextureRect.new()
	node.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	node.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	node.texture = texture
	node.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	node.position = rect.position
	node.size = rect.size
	parent.add_child(node)
	return node

func clear_match() -> void:
	if is_instance_valid(mobile_controls):
		mobile_controls.set_editing(false)
		mobile_controls.set_active(false)
	mobile_controls = null
	mobile_pause = null
	get_tree().paused = false
	running = false
	paused = false
	ended = false
	if is_instance_valid(stage_root):
		stage_root.hide()
		stage_root.process_mode = Node.PROCESS_MODE_DISABLED
		stage_root.queue_free()
		stage_root = null
	for control in [hud,overlay,menu,loading_screen,mobile_edit_overlay]:
		if is_instance_valid(control):
			control.hide()
			control.queue_free()
	hud = null
	overlay = null
	menu = null
	mobile_edit_overlay = null
	loading_screen = null
	match_loading = false
	quality_option = null
	projectile_platforms.clear()
	fighters.clear()
	stats.clear()
	health_values.clear()
	health_bars.clear()
	finish_banner = null
	guide_open = false
	guide_button = null
	guide_left = null
	guide_right = null

func show_menu() -> void:
	if arcade:
		arcade.exit_to_main()
	if lan:
		lan.clear_connection()
	clear_match()
	menu = screen()
	var bg := texture_at(menu,Rect2(Vector2.ZERO,VIEW),load(Catalog.MAP_ROOT+"sunset_neon_rooftop_arena.png"))
	bg.stretch_mode = TextureRect.STRETCH_SCALE
	if is_instance_valid(mobile_backdrop):
		mobile_backdrop.texture = bg.texture
	bg.modulate = Color(0.25,0.27,0.29)
	rule(menu,Rect2(0,0,1280,720),Color(0.035,0.055,0.078,0.62))
	var shell := panel(menu,Rect2(30,24,1220,672),Color(0.045,0.065,0.085,0.95))
	rule(shell,Rect2(24,22,5,63),ACCENT)
	text_at(shell,"SMASHFRNDS",Vector2(42,12),40)
	muted_at(shell,"SELECT YOUR FIGHTER",Vector2(44,65),16)
	var version := muted_at(shell,"VERSION  "+str(ProjectSettings.get_setting("application/config/version")),Vector2(920,28),15)
	version.size.x = 272
	version.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	rule(shell,Rect2(24,98,1172,1),Color("414a50"))
	var names: Array = []
	for fighter in catalog.roster:
		names.append(str(fighter["name"]))
	# Two spacious portrait cards, color-coded by player, with clean selectors.
	var left := panel(shell,Rect2(24,118,371,425),Color("19242e"))
	var right := panel(shell,Rect2(420,118,371,425),Color("221f25"))
	rule(left,Rect2(0,0,371,3),Color("79bfc1"))
	rule(right,Rect2(0,0,371,3),Color("d58f77"))
	var ltag := muted_at(left,"01  /  PLAYER ONE",Vector2(15,13),14)
	ltag.add_theme_color_override("font_color",Color("9bd0d1"))
	var rtag := muted_at(right,"02  /  OPPONENT",Vector2(15,13),14)
	rtag.add_theme_color_override("font_color",Color("dfac98"))
	pick1 = option_at(left,Rect2(15,41,341,36),names,selection[1])
	pick2 = option_at(right,Rect2(15,41,341,36),names,selection[2])
	portrait1 = texture_at(left,Rect2(17,89,337,256))
	portrait2 = texture_at(right,Rect2(17,89,337,256))
	fighter_name1 = text_at(left,"",Vector2(16,349),28)
	fighter_name2 = text_at(right,"",Vector2(16,349),28)
	fighter_role1 = muted_at(left,"",Vector2(18,389),15)
	fighter_role2 = muted_at(right,"",Vector2(18,389),15)
	var vs := text_at(shell,"VS",Vector2(397,310),16)
	vs.add_theme_color_override("font_color",ACCENT)
	# Match setup: consistent label/control alignment and stage preview.
	var setup := panel(shell,Rect2(811,118,385,425),Color("192128"))
	muted_at(setup,"MATCH SETTINGS",Vector2(16,12),14)
	if uses_touch_ui():
		selection[0] = 0
		mode = option_at(setup,Rect2(16,36,353,36),["Player vs CPU"],0)
	else:
		mode = option_at(setup,Rect2(16,36,353,36),["Player vs CPU","Local 1 vs 1"],selection[0])
	muted_at(setup,"ARENA",Vector2(16,83),14)
	var map_names: Array = []
	for stage in Catalog.MAPS:
		map_names.append(stage["name"])
	pickmap = option_at(setup,Rect2(16,108,353,36),map_names,selection[3])
	stage_preview = texture_at(setup,Rect2(16,154,353,199))
	muted_at(setup,"GRAPHICS QUALITY",Vector2(16,362),14)
	quality_option = option_at(setup,Rect2(16,384,353,32),Graphics.NAMES,Graphics.preset)
	quality_option.item_selected.connect(set_graphics_quality)
	quality_option.tooltip_text = "Performance: lighter effects. Balanced: default. High: full effects. F4 shows FPS."
	pick1.item_selected.connect(refresh_previews)
	pick2.item_selected.connect(refresh_previews)
	pickmap.item_selected.connect(refresh_previews)
	refresh_previews(0)
	muted_at(shell,"100 HP   /   3 MINUTES   /   FALLS COST 25 HP",Vector2(24,555),15)
	if uses_touch_ui():
		muted_at(shell,"TOUCH CONTROLS  /  OFFLINE CPU BATTLES",Vector2(24,579),14)
	else:
		muted_at(shell,"P1  A/D  W/S  F/G/H/R      P2  ARROWS  J/K/L/U",Vector2(24,579),14)
	muted_at(shell,"CPU DIFFICULTY",Vector2(480,557),14)
	cpu_difficulty_option = option_at(shell,Rect2(480,580,305,35),CpuDifficulty.NAMES,cpu_difficulty)
	cpu_difficulty_option.disabled = mode.selected != 0
	cpu_difficulty_option.item_selected.connect(func(index: int): cpu_difficulty = index)
	mode.item_selected.connect(func(index: int): cpu_difficulty_option.disabled = index != 0)
	button_at(shell,"FIGHT",Rect2(811,559,267,55),start_selected)
	if runtime_platform() != "iOS":
		button_at(shell,"EXIT",Rect2(1088,559,108,55),func(): get_tree().quit())
	if lan:
		lan.add_menu_button(shell)
	if arcade:
		arcade.add_menu_button(shell)
	rule(shell,Rect2(24,629,1172,1),Color("414a50"))
	if uses_touch_ui():
		muted_at(shell,"Pause to customize controls. Wi-Fi / online 1v1 are in development.",Vector2(24,640),13)
	else:
		muted_at(shell,"P  Controls       ESC  Pause       F3  Collision       F4  FPS",Vector2(24,640),13)

func refresh_previews(_index: int) -> void:
	var a: Dictionary = catalog.roster[pick1.selected]
	var b: Dictionary = catalog.roster[pick2.selected]
	portrait1.texture = load(Catalog.ROOT+str(a["sprite"]))
	portrait2.texture = load(Catalog.ROOT+str(b["sprite"]))
	fighter_name1.text = str(a["name"]).to_upper()
	fighter_name2.text = str(b["name"]).to_upper()
	fighter_role1.text = str(a["role"])
	fighter_role2.text = str(b["role"])
	stage_preview.texture = load(Catalog.MAP_ROOT+str(Catalog.MAPS[pickmap.selected]["file"]))

func show_loading() -> void:
	if is_instance_valid(loading_screen):
		return
	loading_screen = screen()
	loading_screen.z_index = 80
	loading_screen.mouse_filter = Control.MOUSE_FILTER_STOP
	rule(loading_screen,Rect2(0,0,1280,720),INK)
	loading_portraits = 0
	if ResourceLoader.exists(LOADING_ART):
		var art := texture_at(loading_screen,Rect2(Vector2.ZERO,VIEW),load(LOADING_ART))
		art.stretch_mode = TextureRect.STRETCH_SCALE
		loading_portraits = 10
	else:
		# Development fallback reuses existing portraits. Stable release requires the composed image.
		var order := ["aegis","frost","titan","thorn","dune","shade","nyx","blaze","meilin","volt"]
		for i in range(order.size()):
			var x := 18.0+(i%5)*248.0
			var y := 132.0+floori(i/5.0)*252.0
			texture_at(loading_screen,Rect2(x,y,236,244),load(Catalog.ROOT+order[i]+".png"))
			loading_portraits += 1
	# Cinematic key art has no baked labels; keep all live text readable.
	rule(loading_screen,Rect2(0,562,1280,158),Color(0.025,0.04,0.055,0.91))
	rule(loading_screen,Rect2(36,578,5,65),ACCENT)
	text_at(loading_screen,"SMASHFRNDS",Vector2(54,574),43)
	muted_at(loading_screen,"PREPARE FOR BATTLE",Vector2(57,628),15)
	var v := muted_at(loading_screen,"V"+str(ProjectSettings.get_setting("application/config/version")),Vector2(1080,585),15)
	v.size.x = 160
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var arena := muted_at(loading_screen,str(Catalog.MAPS[selection[3]]["name"]).to_upper(),Vector2(740,629),15)
	arena.size.x = 500
	arena.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	rule(loading_screen,Rect2(36,662,1208,1),Color("51565c"))
	muted_at(loading_screen,"LOADING MATCH",Vector2(36,674),13)
	# Indeterminate indicator, not a fake percentage.
	rule(loading_screen,Rect2(938,684,306,3),Color("3b4148"))
	var indicator := ColorRect.new()
	indicator.color = ACCENT
	indicator.position = Vector2(938,684)
	indicator.size = Vector2(88,3)
	indicator.mouse_filter = Control.MOUSE_FILTER_IGNORE
	loading_screen.add_child(indicator)
	var motion := indicator.create_tween().set_loops()
	motion.tween_property(indicator,"position:x",1156.0,0.5).set_trans(Tween.TRANS_SINE)
	motion.tween_property(indicator,"position:x",938.0,0.5).set_trans(Tween.TRANS_SINE)

func start_selected() -> void:
	if match_loading:
		return
	selection = [mode.selected,pick1.selected,pick2.selected,pickmap.selected]
	request_match()

func request_match() -> void:
	if match_loading:
		return
	match_loading = true
	show_loading()
	if is_instance_valid(stage_root):
		stage_root.process_mode = Node.PROCESS_MODE_DISABLED
	# Let the loading composition render before loading the match.
	if DisplayServer.get_name()!="headless":
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		await get_tree().create_timer(0.35,true).timeout
	if match_loading and is_instance_valid(loading_screen):
		start_match()

func start_match() -> void:
	clear_match()
	# Release old atlas references before loading a different match.
	catalog.cache.clear()
	var stage: Dictionary = Catalog.MAPS[selection[3]]
	stage_root = Node2D.new()
	stage_root.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(stage_root)
	var background := Sprite2D.new()
	background.texture = load(Catalog.MAP_ROOT+str(stage["file"]))
	if is_instance_valid(mobile_backdrop):
		mobile_backdrop.texture = background.texture
	background.centered = false
	background.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	background.scale = VIEW/background.texture.get_size()
	background.z_index = -10
	stage_root.add_child(background)
	debug_lines = Node2D.new()
	debug_lines.z_index = 10
	stage_root.add_child(debug_lines)
	var combat_debug := preload("res://scripts/combat_debug.gd").new()
	combat_debug.game = self
	debug_lines.add_child(combat_debug)
	create_platform(stage["floor"],false)
	for ledge in stage["ledges"]:
		create_platform(ledge,true)
	debug_lines.visible = stage_debug
	var floor_line: Vector3 = stage["floor"]
	for i in range(2):
		var data: Dictionary = catalog.roster[selection[i+1]]
		var fighter = Fighter.new()
		fighter.setup(data,catalog.frames_for(data["id"]),i+1,i==1 and selection[0]==0,Vector2(365 if i==0 else 915,floor_line.z-8),floor_line.z,catalog.visual_settings(data["id"]))
		fighter.stage_floor = floor_line
		if fighter.cpu:
			fighter.bot_difficulty = cpu_difficulty
		fighter.strike.connect(resolve_strike)
		fighter.rush_contact.connect(resolve_rush)
		stage_root.add_child(fighter)
		fighters.append(fighter)
	fighters[0].opponent = fighters[1]
	fighters[1].opponent = fighters[0]
	create_hud(stage["name"])
	time_left = 180
	running = true
	update_hud()
	if OS.has_feature("android"):
		print("SMASHFRNDS_ANDROID_MATCH_READY")

func create_platform(line: Vector3, ledge: bool) -> void:
	projectile_platforms.append(line)
	var body := StaticBody2D.new()
	body.collision_layer = 4 if ledge else 1
	body.collision_mask = 0
	body.position = Vector2((line.x+line.y)*0.5,line.z+6)
	var shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(line.y-line.x,12)
	shape.shape = rect
	shape.one_way_collision = ledge
	shape.one_way_collision_margin = 3.0
	body.add_child(shape)
	stage_root.add_child(body)
	var marker := Line2D.new()
	marker.points = PackedVector2Array([Vector2(line.x,line.z),Vector2(line.y,line.z)])
	marker.width = 3
	marker.default_color = Color("00ffb7")
	debug_lines.add_child(marker)

func create_hud(stage_name: String) -> void:
	hud = screen()
	for i in range(2):
		var x := 22 if i==0 else 930
		var card := panel(hud,Rect2(x,16,328,104),Color(0.025,0.045,0.075,0.90))
		rule(card,Rect2(0,0,328,3),Color("79bfc1") if i==0 else Color("d58f77"))
		var data: Dictionary = catalog.roster[selection[i+1]]
		texture_at(card,Rect2(8,6,78,90),load(Catalog.ROOT+str(data["sprite"])))
		stats.append(text_at(card,"",Vector2(94,9),21))
		var hp_label := text_at(card,"",Vector2(224,9),20)
		hp_label.size.x = 84
		hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		health_values.append(hp_label)
		health_bars.append(make_health_bar(card,Rect2(94,76,214,16)))
	var center := panel(hud,Rect2(500,16,280,104),Color(0.025,0.045,0.075,0.90))
	clock_label = text_at(center,"03:00",Vector2(0,3),34)
	clock_label.size.x = 280
	clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var name_label := text_at(center,stage_name,Vector2(0,43),18)
	name_label.size.x = 280
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if uses_touch_ui():
		mobile_controls = MobileControls.new()
		hud.add_child(mobile_controls)
		update_mobile_layout()
		mobile_controls.set_active(true)
		mobile_pause = button_at(center,"PAUSE",Rect2(74,73,132,32),toggle_pause)
		mobile_pause.focus_mode = Control.FOCUS_NONE
	else:
		text_at(hud,"P  Guide   /   ESC  Pause   /   F3  Collision overlay   /   F4  FPS",Vector2(20,682),16)
		create_guide(center)

func make_health_bar(parent: Control, rect: Rect2) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.min_value = 0
	bar.max_value = 100
	bar.step = 0.01
	bar.value = 100
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var track := StyleBoxFlat.new()
	track.bg_color = Color("263244")
	track.set_corner_radius_all(2)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("58d46b")
	fill.set_corner_radius_all(2)
	bar.add_theme_stylebox_override("background",track)
	bar.add_theme_stylebox_override("fill",fill)
	parent.add_child(bar)
	bar.position = rect.position
	bar.size = rect.size
	return bar

func create_guide(center: Panel) -> void:
	# Keep the original wide timer and place each guide in the marked side gap.
	guide_button = button_at(center,"[P] GUIDE",Rect2(74,73,132,24),toggle_guide)
	guide_button.focus_mode = Control.FOCUS_NONE
	guide_button.add_theme_font_size_override("font_size",13)
	guide_button.tooltip_text = "Show or hide both players' controls"
	guide_button.add_theme_color_override("font_color",ACCENT)
	guide_left = make_guide_panel(Rect2(356,20,128,96),"P1 CONTROLS",Color("82dfff"),[
		["A/D Move","W Jump"],
		["S+W Drop","F Light"],
		["G Heavy","H Block"],
		["R Dodge",""]])
	var right_title := "P2 CONTROLS" if selection[0]==1 else "P2 / CPU"
	guide_right = make_guide_panel(Rect2(792,20,130,96),right_title,Color("ffab84"),[
		["←/→ Move","↑ Jump"],
		["↓+↑ Drop","J Light"],
		["K Heavy","L Block"],
		["U Dodge",""]])
	set_guide(false)

func make_guide_panel(rect: Rect2, heading: String, tint: Color, rows: Array) -> Panel:
	var card := panel(hud,rect,Color(0.025,0.045,0.075,0.88))
	var title := text_at(card,heading,Vector2(7,5),12)
	title.add_theme_color_override("font_color",tint)
	var line := ColorRect.new()
	line.color = Color(tint.r,tint.g,tint.b,0.35)
	line.position = Vector2(7,23)
	line.size = Vector2(rect.size.x-14,1)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(line)
	for i in range(rows.size()):
		var y := 27+i*15
		var left := text_at(card,str(rows[i][0]),Vector2(7,y),11)
		left.add_theme_constant_override("outline_size",1)
		var right := text_at(card,str(rows[i][1]),Vector2(69,y),11)
		right.add_theme_constant_override("outline_size",1)
	return card

func set_guide(open: bool) -> void:
	guide_open = open
	if is_instance_valid(guide_left):
		guide_left.visible = open
	if is_instance_valid(guide_right):
		guide_right.visible = open
	if is_instance_valid(guide_button):
		guide_button.text = "[P] HIDE" if open else "[P] GUIDE"

func toggle_guide() -> void:
	if running and not paused and not ended and is_instance_valid(guide_button):
		set_guide(not guide_open)

func _input(event: InputEvent) -> void:
	if running and not paused and not ended and event.is_action_pressed("match_guide"):
		toggle_guide()
		get_viewport().set_input_as_handled()

func update_hud() -> void:
	if not is_instance_valid(clock_label) or fighters.size()!=2:
		return
	var secs := ceili(maxf(0,time_left))
	var clock_text := "%02d:%02d" % [floori(secs/60.0),secs%60]
	if clock_label.text!=clock_text:
		clock_label.text = clock_text
	for i in range(2):
		var f = fighters[i]
		var hp: float = f.health()
		var stat_text := "%s  %s" % ["CPU" if f.cpu else "P%d" % (i+1),f.fighter_name]
		if stats[i].text!=stat_text:
			stats[i].text = stat_text
		var health_text := "%d HP" % ceili(hp)
		if health_values[i].text!=health_text:
			health_values[i].text = health_text
		var health_color := Color("ff987d") if hp<=30 else Color("f4f7fc")
		if health_values[i].get_theme_color("font_color")!=health_color:
			health_values[i].add_theme_color_override("font_color",health_color)
		if absf(health_bars[i].value-hp)>=0.005:
			health_bars[i].value = hp
		var fill := health_bars[i].get_theme_stylebox("fill") as StyleBoxFlat
		var fill_color := Color("58d46b") if hp>60 else (Color("f0c34f") if hp>30 else Color("eb5d5d"))
		if fill.bg_color!=fill_color:
			fill.bg_color = fill_color

# Ember Rush consumes its hit on first frontal contact, even if guarded/dodged.
func resolve_rush(attacker) -> void:
	if not running or paused or ended or not attacker.active or attacker.health()<=0.0 or not attacker.rush_ready:
		return
	var target = attacker.opponent
	if not is_instance_valid(target) or not target.active:
		return
	var rush: Dictionary = attacker.profile["rush"]
	var dx: float = (target.position.x-attacker.position.x)*attacker.facing
	if dx<0 or dx>float(rush["reach"]) or absf(target.position.y-attacker.position.y)>float(rush["vertical"]):
		return
	if not ProjectileSystem.path_clear(attacker.position+Geometry.BODY_CENTER,target.position+Geometry.BODY_CENTER,0.0,projectile_platforms):
		return
	attacker.rush_ready = false
	var move := rush.duplicate()
	move["duration"] = float(rush["duration_status"])
	defense_flash(target.position+Geometry.BODY_CENTER,"EMBER RUSH")
	apply_combat_hit(attacker,target,move,false,attacker.facing)

func resolve_strike(attacker, heavy: bool) -> void:
	if not running or paused or ended or not attacker.active or attacker.health()<=0.0:
		return
	var target = attacker.opponent
	if not is_instance_valid(target) or not target.active:
		return
	var move: Dictionary = attacker.profile["heavy" if heavy else "light"]
	var dx: float = target.position.x-attacker.position.x
	var dy: float = target.position.y-attacker.position.y
	var kind := str(move["kind"])
	var reach := float(move["reach"])
	if kind=="projectile":
		if not heavy and attacker.profile.has("deflect_range") and try_gale_deflect(attacker):
			return
		var muzzle := Geometry.muzzle(attacker.position,attacker.facing)
		var origin: Vector2 = attacker.position+Vector2(0,Geometry.MUZZLE.y)
		if not ProjectileSystem.path_clear(origin,muzzle,Geometry.shot_radius(heavy),projectile_platforms):
			projectile_flash(origin,Color(str(attacker.profile["tint"])),false)
			return
		var projectile = Projectile.new()
		projectile.setup(attacker,target,move,heavy,apply_combat_hit)
		stage_root.add_child(projectile)
		return
	if kind=="area":
		area_flash(attacker.position,reach,Color(str(attacker.profile["tint"])))
		if absf(dx)<=reach and absf(dy)<=float(move["vertical"]) and ProjectileSystem.path_clear(attacker.position+Geometry.BODY_CENTER,target.position+Geometry.BODY_CENTER,0.0,projectile_platforms):
			apply_combat_hit(attacker,target,move,heavy,1 if dx>=0 else -1)
	elif Geometry.melee_hits(attacker.position,attacker.facing,target.position,move):
		if ProjectileSystem.path_clear(attacker.position+Geometry.BODY_CENTER,target.position+Geometry.BODY_CENTER,0.0,projectile_platforms):
			apply_combat_hit(attacker,target,move,heavy,attacker.facing)

# At the light strike, redirect the nearest incoming shot in the palm's reach instead
# of spawning a wind projectile. The regular contact sweep handles very late timing.
func try_gale_deflect(attacker) -> bool:
	var nearest = null
	var best := INF
	for shot in get_tree().get_nodes_in_group("match_projectile"):
		if shot.get_parent()!=stage_root or not shot.valid_shot() or shot.reflected or shot.target!=attacker:
			continue
		if not attacker.can_deflect(shot.direction,true):
			continue
		var gap: float = (shot.position.x-attacker.position.x)*attacker.facing
		if gap<0 or gap>float(attacker.profile["deflect_range"]) or absf(shot.position.y-(attacker.position.y+Geometry.BODY_CENTER.y))>Geometry.BODY_SIZE.y*0.5+shot.radius:
			continue
		if not ProjectileSystem.path_clear(shot.position,attacker.position+Geometry.BODY_CENTER,float(shot.radius),projectile_platforms):
			continue
		if gap<best:
			nearest = shot
			best = gap
	if nearest==null:
		return false
	var point: Vector2 = nearest.position
	attacker.consume_deflect()
	nearest.reflect_at(point,float(attacker.profile["deflect_damage"]))
	defense_flash(point,"DEFLECT!")
	return true

func apply_combat_hit(attacker,target,move: Dictionary,heavy: bool,direction: int) -> void:
	if not running or paused or ended or not is_instance_valid(attacker) or not is_instance_valid(target) or not attacker.active or not target.active or attacker.health()<=0.0:
		return
	var blocked: bool = target.guard and target.facing == -direction
	var before: float = target.damage
	var amount := float(move["damage"])
	if target.statuses.has("burn") and not blocked:
		amount += float(move.get("burning_bonus",0.0))
	if target.statuses.has("root") and not blocked:
		amount += float(move.get("bound_bonus",0.0))
	if not target.receive_hit(amount,direction,heavy,float(move.get("knockback",1.0))):
		return
	if not blocked:
		var effect := str(move.get("effect",""))
		if not effect.is_empty():
			var applied: bool = target.apply_status(effect,float(move.get("duration",0)),float(move.get("dot",0)))
			if applied and effect in ["root","stun"]:
				defense_flash(target.position+Geometry.BODY_CENTER,"BOUND!" if effect=="root" else "PARALYZED!")
		attacker.damage = maxf(0,float(attacker.damage)-float(attacker.profile.get("drain",0)))
	var hit_tint := Color.WHITE
	if heavy and not blocked and attacker.fighter_id in ["blaze","meilin"]:
		hit_tint = Color(str(attacker.profile["tint"]))
	impact(target.position+Geometry.BODY_CENTER,heavy,hit_tint)
	damage_popup(target.position+Vector2(0,-Geometry.BODY_SIZE.y),target.damage-before,heavy)

func area_flash(point: Vector2,reach: float,tint: Color) -> void:
	var ring := Line2D.new()
	var points := PackedVector2Array()
	var segments := Graphics.detail_count(48)
	for i in range(segments+1):
		var angle := TAU*i/float(segments)
		points.append(Vector2(cos(angle)*reach,sin(angle)*18))
	ring.points = points
	ring.width = 4
	ring.default_color = tint
	ring.position = point
	ring.z_index = 16
	stage_root.add_child(ring)
	ring.scale = Vector2(0.35,0.35)
	var tween := ring.create_tween().set_parallel(true)
	tween.tween_property(ring,"scale",Vector2.ONE,0.24)
	tween.tween_property(ring,"modulate:a",0.0,0.30)
	tween.chain().tween_callback(ring.queue_free)

func impact(point: Vector2, heavy: bool,tint: Color = Color.WHITE) -> void:
	var flash := Polygon2D.new()
	var vertices := PackedVector2Array()
	for i in range(16):
		var radius := (32.0 if heavy else 20.0) if i%2==0 else 7.0
		vertices.append(Vector2.from_angle(i*TAU/16.0)*radius)
	flash.polygon = vertices
	flash.position = point
	flash.color = (Color("ffdb76") if heavy else Color("e5faff")) if tint==Color.WHITE else tint.lerp(Color.WHITE,0.28)
	flash.z_index = 20
	stage_root.add_child(flash)
	var tween := flash.create_tween()
	tween.set_parallel(true)
	tween.tween_property(flash,"scale",Vector2(1.8,1.8),0.16)
	tween.tween_property(flash,"modulate:a",0.0,0.16)
	tween.chain().tween_callback(flash.queue_free)

func damage_popup(point: Vector2, amount: float, heavy: bool) -> void:
	var popup := make_label("-%d HP" % roundi(amount),26 if heavy else 19)
	popup.position = point-Vector2(25,0)
	popup.z_index = 21
	popup.add_theme_color_override("font_color",Color("ffcf6b") if heavy else Color("f4f7fc"))
	stage_root.add_child(popup)
	var tween := popup.create_tween().set_parallel(true)
	tween.tween_property(popup,"position:y",popup.position.y-35,0.45)
	tween.tween_property(popup,"modulate:a",0.0,0.45)
	tween.chain().tween_callback(popup.queue_free)

func _physics_process(delta: float) -> void:
	if lan:
		lan.tick()
		if lan.is_guest_match():
			return
	if running and not paused and not ended and is_instance_valid(stage_root):
		ProjectileSystem.step(stage_root,delta,projectile_platforms,projectile_flash,reflect_flash,defense_flash)

func defense_flash(point: Vector2,kind: String) -> void:
	var tint := Color("62f2d0")
	match kind:
		"SHATTER": tint = Color("e2aa65")
		"REFLECT!": tint = Color("d6eeff")
		"EMBER RUSH": tint = Color("ff7138")
		"BOUND!": tint = Color("8ed666")
		"PARALYZED!": tint = Color("ffe45f")
	projectile_flash(point,tint,false)
	var label := make_label(kind,17)
	label.add_theme_color_override("font_color",tint)
	label.position = point+Vector2(-48,-45)
	label.z_index = 23
	stage_root.add_child(label)
	var fade := label.create_tween().set_parallel(true)
	fade.tween_property(label,"position:y",label.position.y-16,0.45)
	fade.tween_property(label,"modulate:a",0.0,0.45)
	fade.chain().tween_callback(label.queue_free)

func reflect_flash(point: Vector2) -> void:
	defense_flash(point,"REFLECT!")

func projectile_flash(point: Vector2,tint: Color,clash: bool) -> void:
	var flash := Polygon2D.new()
	var points := PackedVector2Array()
	for i in range(24):
		var r := (22.0 if clash else 12.0) if i%2==0 else 4.0
		points.append(Vector2.from_angle(i*TAU/24.0)*r)
	flash.polygon = points
	flash.color = tint.lerp(Color.WHITE,0.55)
	flash.position = point
	flash.z_index = 22
	stage_root.add_child(flash)
	var tween := flash.create_tween().set_parallel(true)
	tween.tween_property(flash,"scale",Vector2(2.1,2.1),0.18)
	tween.tween_property(flash,"modulate:a",0.0,0.22)
	tween.chain().tween_callback(flash.queue_free)
	if clash:
		var label := make_label("CLASH",16)
		label.position = point+Vector2(-32,-42)
		label.z_index = 23
		stage_root.add_child(label)
		var fade := label.create_tween().set_parallel(true)
		fade.tween_property(label,"position:y",label.position.y-14,0.4)
		fade.tween_property(label,"modulate:a",0.0,0.4)
		fade.chain().tween_callback(label.queue_free)

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("graphics_fps"):
		fps_visible = not fps_visible
		fps_label.visible = fps_visible
		fps_elapsed = 0.5
	if fps_visible:
		fps_elapsed += delta
		if fps_elapsed>=0.5:
			fps_elapsed = 0.0
			fps_label.text = "%d FPS | %s" % [Engine.get_frames_per_second(),Graphics.NAMES[Graphics.preset]]
	if not running or ended or match_loading:
		return
	if Input.is_action_just_pressed("match_pause"):
		toggle_pause()
	if not uses_touch_ui() and Input.is_action_just_pressed("debug_platforms"):
		stage_debug = not stage_debug
		debug_lines.visible = stage_debug
	if paused or (lan and lan.is_guest_match()):
		return
	time_left = maxf(0,time_left-delta)
	for f in fighters:
		if f.active and (f.position.x < -120 or f.position.x > 1400 or f.position.y > 845 or f.position.y < -290):
			f.fall_out()
	update_hud()
	if fighters[0].health()<=0.0 or fighters[1].health()<=0.0 or time_left<=0:
		finish_match()

func show_ko_pose(fighter) -> void:
	var pose := AnimatedSprite2D.new()
	pose.sprite_frames = fighter.art.sprite_frames
	pose.flip_h = fighter.art.flip_h
	pose.offset = fighter.art.offset
	pose.scale = fighter.art.scale
	pose.texture_filter = fighter.art.texture_filter
	pose.position = Vector2(clampf(fighter.position.x,55,1225),clampf(fighter.position.y,170,665))
	stage_root.add_child(pose)
	pose.play(&"knockout")
	var tween := pose.create_tween()
	tween.tween_property(pose,"modulate:a",0.0,0.65)
	tween.tween_callback(pose.queue_free)

func toggle_pause() -> void:
	if is_instance_valid(mobile_edit_overlay):
		finish_mobile_layout_edit()
		return
	if lan and lan.is_lan_match():
		lan.toggle_leave_prompt()
		return
	if ended:
		return
	paused = not paused
	if is_instance_valid(mobile_controls):
		mobile_controls.set_active(not paused)
	if is_instance_valid(mobile_pause):
		mobile_pause.visible = not paused
	set_guide(false)
	if is_instance_valid(guide_button):
		guide_button.visible = not paused
	get_tree().paused = paused
	if paused:
		overlay = screen()
		var pause_rect := Rect2(420,113,440,494) if uses_touch_ui() else Rect2(420,206,440,300)
		var p := panel(overlay,pause_rect,Color(0.035,0.06,0.11,0.98))
		text_at(p,"MATCH PAUSED",Vector2(50,28),34)
		button_at(p,"RESUME",Rect2(36,98,368,48),toggle_pause)
		if arcade and arcade.match_ticket > 0:
			button_at(p,"LEAVE BRACKET MATCH",Rect2(36,156,368,48),arcade.leave_pair)
		else:
			button_at(p,"RESTART",Rect2(36,156,368,48),request_match)
			button_at(p,"MAIN MENU",Rect2(36,214,368,48),show_menu)
		if uses_touch_ui():
			mobile_size_button = button_at(p,"",Rect2(36,272,368,44),change_mobile_setting.bind("size"))
			mobile_opacity_button = button_at(p,"",Rect2(36,324,368,44),change_mobile_setting.bind("opacity"))
			mobile_hand_button = button_at(p,"",Rect2(36,376,368,44),change_mobile_setting.bind("hand"))
			button_at(p,"EDIT TOUCH LAYOUT",Rect2(36,428,368,44),begin_mobile_layout_edit)
			update_mobile_setting_labels()
	elif is_instance_valid(overlay):
		overlay.hide()
		overlay.queue_free()
		overlay = null

func show_finish_banner() -> Label:
	var banner := make_label("FINISH!",78)
	banner.add_theme_color_override("font_color",Color("ffd369"))
	banner.add_theme_color_override("font_outline_color",Color("361a0e"))
	banner.add_theme_constant_override("outline_size",10)
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	banner.z_index = 30
	hud.add_child(banner)
	banner.position = Vector2(0,270)
	banner.size = Vector2(1280,112)
	banner.pivot_offset = banner.size*0.5
	banner.scale = Vector2(0.78,0.78)
	banner.modulate.a = 0.0
	var tween := banner.create_tween().set_parallel(true)
	tween.tween_property(banner,"scale",Vector2.ONE,0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(banner,"modulate:a",1.0,0.12)
	return banner

func finish_match(authority_winner: int = -2) -> void:
	if ended or not running:
		return
	ended = true
	running = false
	if is_instance_valid(mobile_controls):
		mobile_controls.set_active(false)
	if is_instance_valid(mobile_pause):
		mobile_pause.hide()
	for projectile in get_tree().get_nodes_in_group("match_projectile"):
		projectile.set_physics_process(false)
		projectile.hide()
		projectile.queue_free()
	set_guide(false)
	if is_instance_valid(guide_button):
		guide_button.hide()
	var winner := -1
	var a = fighters[0]
	var b = fighters[1]
	if not is_equal_approx(a.health(),b.health()):
		winner = 0 if a.health()>b.health() else 1
	if authority_winner != -2:
		winner = authority_winner
	if lan:
		lan.publish_finish(winner)
	for f in fighters:
		f.clear_shadow_echo()
		f.active = false
		f.set_physics_process(false)
		f.shield.hide()
		f.art.modulate.a = 1.0
		if f.health()>0.0:
			f.clip(&"idle")
		else:
			show_ko_pose(f)
			f.hide()
	# Freeze both fighters immediately, then show FINISH before results.
	update_hud()
	var banner := show_finish_banner()
	finish_banner = banner
	await get_tree().create_timer(FINISH_DURATION).timeout
	if not is_instance_valid(banner) or finish_banner!=banner:
		return
	banner.hide()
	banner.queue_free()
	finish_banner = null
	if arcade and arcade.show_result(winner):
		return
	overlay = screen()
	var p := panel(overlay,Rect2(350,150,580,410),Color(0.035,0.06,0.11,0.98))
	text_at(p,"MATCH COMPLETE",Vector2(35,24),30)
	var result: String = "DRAW" if winner<0 else ("CPU" if fighters[winner].cpu else "PLAYER %d" % (winner+1))+" WINS"
	var title := text_at(p,result,Vector2(35,87),42)
	title.add_theme_color_override("font_color",ACCENT)
	text_at(p,"%s: %d / 100 HP\n%s: %d / 100 HP" % [a.fighter_name,ceili(a.health()),b.fighter_name,ceili(b.health())],Vector2(35,161),24)
	if lan and lan.is_lan_match():
		var rematch := button_at(p,"REMATCH",Rect2(35,272,510,48),func(): pass)
		rematch.pressed.connect(lan.request_rematch.bind(rematch))
	else:
		button_at(p,"REMATCH",Rect2(35,272,510,48),request_match)
	button_at(p,"MAIN MENU",Rect2(35,332,510,48),show_menu)
