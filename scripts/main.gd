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
const FighterDialogue = preload("res://scripts/fighter_dialogue.gd")
const AudioMix = preload("res://scripts/audio_mix.gd")
const BattleAudio = preload("res://scripts/battle_audio.gd")
var fighter_dialogue: FighterDialogue
const MENU_MUSIC_PATH := "res://assets/audio/menu/smashfrnds-coinlight.ogg"
const MENU_MUSIC_DUCK_DB := -14.0
var menu_music: AudioStreamPlayer
var audio_mix := AudioMix.new()
var battle_audio: BattleAudio
var audio_panel: Control
var audio_origin: Control
var audio_focus: Control
var audio_save_timer: Timer
var audio_restore_focus := false
var lan: RefCounted
const VIEW := Vector2(1280,720)
const ACCENT := Color("dfb975")
const INK := Color("10171f")
const PAPER := Color("f3eee4")
const MUTED := Color("aab7bf")
const LOADING_ART := "res://assets/ui/loading_roster_11.png"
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
# Fit authored phone panels inside the safe area; gameplay controls use the full safe area.
var mobile_ui: CanvasLayer
var mobile_safe_rect := Rect2()
var mobile_inset_poll := 0.0
var mobile_loading_cover: ColorRect
var menu: Control
var guided_setup := false
var guided_wi_fi := false
var reflow_picker: Callable
var hud: Control
var mobile_controls: MobileControls
var mobile_pause: Button
var mobile_backdrop: TextureRect
const ArenaEdgeFill = preload("res://shaders/arena_edge_fill.gdshader")
var mobile_size_button: Button
var mobile_opacity_button: Button
var mobile_hand_button: Button
var mobile_edit_overlay: Control
var mobile_settings_from_menu := false
var mobile_positions: Dictionary = {}
var mobile_button_styles: Dictionary = {}
var mobile_edit_hint: Label
var mobile_edit_size_button: Button
var mobile_edit_opacity_button: Button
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
const RECOVERY_AMOUNT := 8.0
const RECOVERY_COOLDOWN := 18.0
var recovery_enabled := false
var recovery_active := false
var recovery_ready_at: Array[float] = [180.0,180.0]
var recovery_labels: Array[Label] = []
var pick1: OptionButton
var pick2: OptionButton
var pickmap: OptionButton
var arena_pool: Array = Catalog.MAPS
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

func enable_optional_modes() -> bool:
	return true

func requests_arena_lab() -> bool:
	return "--smashfrnds-arena-lab" in OS.get_cmdline_user_args()

func make_fighter(_data: Dictionary) -> Fighter:
	return Fighter.new()

func roster_portrait(data: Dictionary) -> Texture2D:
	return load(Catalog.ROOT+str(data["sprite"])) as Texture2D

func show_taal_lab_button(_shell: Control) -> void:
	pass

func _ready() -> void:
	if enable_optional_modes() and "--smashfrnds-arcade-night" in OS.get_cmdline_user_args() and not OS.has_feature("mobile"):
		arcade = ArcadeNightMenu.new(self)
	if enable_optional_modes() and (OS.has_feature("lan_preview") or "--smashfrnds-lan-preview" in OS.get_cmdline_user_args()):
		lan = LanGame.new(self)
	process_mode = Node.PROCESS_MODE_ALWAYS
	install_inputs()
	load_graphics_settings()
	audio_mix.load_preferences()
	if "--smashfrnds-menu-music" in OS.get_cmdline_user_args():
		audio_mix.menu_music_enabled = true
	battle_audio = BattleAudio.new()
	add_child(battle_audio)
	audio_save_timer = Timer.new()
	audio_save_timer.one_shot = true
	audio_save_timer.wait_time = 0.25
	audio_save_timer.timeout.connect(save_audio_settings)
	add_child(audio_save_timer)
	ui = CanvasLayer.new()
	add_child(ui)
	if uses_touch_ui():
		mobile_ui = CanvasLayer.new()
		mobile_ui.layer = ui.layer + 1
		add_child(mobile_ui)
	if dialogue_preview_enabled():
		fighter_dialogue = FighterDialogue.new()
		add_child(fighter_dialogue)
		fighter_dialogue.setup(presentation_layer(),{})
	if uses_touch_ui():
		get_tree().debug_collisions_hint = false
		get_tree().root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
		var backdrop_layer := CanvasLayer.new()
		backdrop_layer.layer = -1
		add_child(backdrop_layer)
		mobile_backdrop = TextureRect.new()
		mobile_backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
		mobile_backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		mobile_backdrop.stretch_mode = TextureRect.STRETCH_SCALE
		mobile_backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		var fill := ShaderMaterial.new()
		fill.shader = ArenaEdgeFill
		mobile_backdrop.material = fill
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
	presentation_layer().add_child(fps_label)
	fps_label.hide()
	if catalog.initialize():
		arena_pool = catalog.maps_for_offline_lab(requests_arena_lab())
		if lan and requests_arena_lab() and (catalog.roster.size()!=11 or arena_pool.size()!=5):
			# A partial asset pack remains playable offline, but cannot join the full roster protocol.
			lan = null
		if audio_mix.menu_music_enabled:
			setup_menu_music()
		if is_instance_valid(fighter_dialogue):
			fighter_dialogue.lines = FighterDialogue.lines_from_roster(catalog.roster)
		if get_tree().has_meta(&"smashfrnds_open_setup"):
			get_tree().remove_meta(&"smashfrnds_open_setup")
			guided_setup = true
			show_match_setup()
		else:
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

func setup_menu_music() -> void:
	if is_instance_valid(menu_music):
		return
	if not ResourceLoader.exists(MENU_MUSIC_PATH,"AudioStreamOggVorbis"):
		return
	var stream := load(MENU_MUSIC_PATH) as AudioStreamOggVorbis
	if stream == null:
		return
	stream.loop = true
	menu_music = AudioStreamPlayer.new()
	menu_music.stream = stream
	menu_music.bus = &"Music"
	add_child(menu_music)

func stop_menu_music() -> void:
	if is_instance_valid(menu_music) and menu_music.playing:
		menu_music.stop()

func update_menu_music() -> void:
	if not is_instance_valid(menu_music):
		return
	var menu_open := is_instance_valid(menu) and (menu.is_visible_in_tree() or (is_instance_valid(audio_panel) and audio_origin == menu))
	if not audio_mix.menu_music_enabled or match_loading or running or ended or (arcade and arcade.active) or not menu_open:
		stop_menu_music()
		return
	var caption_visible := is_instance_valid(fighter_dialogue) and fighter_dialogue.active_kind != ""
	menu_music.volume_db = MENU_MUSIC_DUCK_DB if caption_visible else 0.0
	if not menu_music.playing:
		menu_music.play()

func dialogue_preview_enabled() -> bool:
	return OS.has_feature("fighter_dialogue_preview") or "--smashfrnds-fighter-dialogue" in OS.get_cmdline_user_args()

func present_fighter_dialogue(kind: String, fighter) -> void:
	if is_instance_valid(fighter_dialogue) and not (lan and lan.is_lan_match()):
		fighter_dialogue.present(kind,fighter.fighter_id,fighter.fighter_name)

func runtime_platform() -> String:
	return OS.get_name()

func uses_touch_ui() -> bool:
	return MobilePlatform.uses_touch_ui(runtime_platform())

func presentation_layer() -> CanvasLayer:
	return mobile_ui if is_instance_valid(mobile_ui) else ui

func mobile_safe_area(view_size: Vector2) -> Rect2:
	return MobilePlatform.safe_area_in_viewport(view_size,
		DisplayServer.screen_get_size(), DisplayServer.get_display_safe_area())

func update_mobile_layout() -> void:
	if not uses_touch_ui():
		return
	var visible_size := get_viewport().get_visible_rect().size
	var offset := (visible_size-VIEW)*0.5
	get_viewport().canvas_transform = Transform2D(0.0,offset)
	ui.offset = offset
	if is_instance_valid(mobile_backdrop):
		(mobile_backdrop.material as ShaderMaterial).set_shader_parameter("art_fraction",VIEW/visible_size.max(VIEW))
	var safe_area := Rect2(Vector2.ZERO,visible_size)
	if is_instance_valid(mobile_ui):
		safe_area = mobile_safe_area(visible_size)
		mobile_safe_rect = safe_area
		var fit := MobilePlatform.fit_ui_rect(VIEW,safe_area)
		mobile_ui.scale = fit.size / VIEW
		mobile_ui.offset = fit.position
		if reflow_picker.is_valid():
			reflow_picker.call(safe_area.size.x/maxf(mobile_ui.scale.x,0.001))
		if is_instance_valid(mobile_loading_cover):
			mobile_loading_cover.position = -offset
			mobile_loading_cover.size = visible_size
	if is_instance_valid(mobile_controls):
		var positions := mobile_controls.custom_positions if mobile_controls.editing else mobile_positions
		var styles := mobile_controls.button_styles if mobile_controls.editing else mobile_button_styles
		mobile_controls.configure(visible_size,mobile_size_index,mobile_opacity_index,mobile_mirrored,positions,safe_area,styles)

func mobile_settings_path() -> String:
	return MOBILE_SETTINGS_PATH

func load_mobile_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(mobile_settings_path()) == OK:
		var saved_size: Variant = cfg.get_value("touch","size",1)
		var saved_opacity: Variant = cfg.get_value("touch","opacity",1)
		var saved_mirror: Variant = cfg.get_value("touch","mirrored",false)
		mobile_size_index = clampi(saved_size,0,2) if saved_size is int else 1
		mobile_opacity_index = clampi(saved_opacity,0,2) if saved_opacity is int else 1
		mobile_mirrored = saved_mirror if saved_mirror is bool else false
		mobile_positions = MobileControls.sanitize_positions(cfg.get_value("touch","positions",{}))
		mobile_button_styles = MobileControls.sanitize_styles(cfg.get_value("touch","button_styles",{}))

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
	cfg.set_value("touch","button_styles",mobile_button_styles)
	if cfg.save(mobile_settings_path()) != OK:
		push_warning("Unable to save touch control preferences")

func update_mobile_setting_labels() -> void:
	if is_instance_valid(mobile_size_button):
		mobile_size_button.text = "DEFAULT SIZE: "+MobileControls.SIZE_NAMES[mobile_size_index]
	if is_instance_valid(mobile_opacity_button):
		mobile_opacity_button.text = "DEFAULT OPACITY: "+MobileControls.OPACITY_NAMES[mobile_opacity_index]
	if is_instance_valid(mobile_hand_button):
		mobile_hand_button.text = "LAYOUT: "+("LEFT-HANDED" if mobile_mirrored else "RIGHT-HANDED")

func save_audio_settings() -> void:
	if audio_mix.save_preferences() != OK:
		push_warning("Unable to save audio preferences")

func flush_audio_settings() -> void:
	if is_instance_valid(audio_save_timer) and not audio_save_timer.is_stopped():
		audio_save_timer.stop()
		save_audio_settings()

func open_audio_settings(origin: Control) -> void:
	if is_instance_valid(audio_panel) or not is_instance_valid(origin):
		return
	audio_origin = origin
	audio_focus = get_viewport().gui_get_focus_owner()
	audio_restore_focus = not uses_touch_ui() and is_instance_valid(audio_focus)
	origin.hide()
	audio_panel = screen()
	audio_panel.name = &"AudioSettings"
	var card := panel(audio_panel,Rect2(322,100,636,520),Color("0c1722"))
	text_at(card,"AUDIO SETTINGS",Vector2(36,24),34)
	muted_at(card,"Music includes menu and battle tracks.",Vector2(36,70),19)
	for i in range(AudioMix.BUSES.size()):
		var bus: StringName = AudioMix.BUSES[i]
		var y := 112+float(i)*80
		text_at(card,String(bus),Vector2(36,y),23)
		var amount := muted_at(card,"%d%%" % audio_mix.levels[bus],Vector2(500,y),21)
		amount.size.x = 100
		amount.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		var slider := HSlider.new()
		slider.name = StringName("%sVolume" % bus)
		slider.position = Vector2(36,y+30)
		slider.size = Vector2(564,48)
		slider.max_value = 100
		slider.step = 1
		slider.tick_count = 0
		slider.value = audio_mix.levels[bus]
		slider.tooltip_text = "%s volume" % bus
		card.add_child(slider)
		slider.value_changed.connect(func(value: float):
			audio_mix.set_level(bus,roundi(value))
			amount.text = "%d%%" % roundi(value)
			audio_save_timer.start())
	var toggle := button_at(card,"",Rect2(36,362,564,56),func(): pass)
	toggle.name = &"MenuMusicToggle"
	toggle.toggle_mode = true
	toggle.set_pressed_no_signal(audio_mix.menu_music_enabled)
	toggle.text = "MENU MUSIC: ON" if toggle.button_pressed else "MENU MUSIC: OFF"
	toggle.toggled.connect(func(enabled: bool):
		audio_mix.menu_music_enabled = enabled
		toggle.text = "MENU MUSIC: ON" if enabled else "MENU MUSIC: OFF"
		if enabled:
			setup_menu_music()
		audio_save_timer.start())
	var done := button_at(card,"DONE",Rect2(36,438,564,56),close_audio_settings)
	done.name = &"CloseAudioSettings"
	style_button(done,true)
	if not uses_touch_ui():
		audio_panel.find_child("MasterVolume",true,false).grab_focus()

func close_audio_settings() -> void:
	if not is_instance_valid(audio_panel):
		return
	flush_audio_settings()
	audio_panel.hide()
	audio_panel.queue_free()
	audio_panel = null
	if is_instance_valid(audio_origin):
		audio_origin.show()
		if audio_restore_focus and is_instance_valid(audio_focus):
			audio_focus.grab_focus()
	audio_origin = null
	audio_focus = null

func show_menu_touch_settings() -> void:
	if not uses_touch_ui() or not is_instance_valid(menu) or is_instance_valid(overlay):
		return
	mobile_settings_from_menu = true
	menu.hide()
	mobile_controls = MobileControls.new()
	mobile_controls.preserve_ios_default_spacing = runtime_platform() == "iOS"
	ui.add_child(mobile_controls)
	update_mobile_layout()
	overlay = screen()
	var p := panel(overlay,Rect2(337,125,606,470),Color("0c1722"))
	text_at(p,"TOUCH CONTROLS",Vector2(34,27),33)
	muted_at(p,"Set your defaults or tune every button.",Vector2(36,77),20)
	mobile_size_button = button_at(p,"",Rect2(34,120,538,52),change_mobile_setting.bind("size"))
	mobile_opacity_button = button_at(p,"",Rect2(34,180,538,52),change_mobile_setting.bind("opacity"))
	mobile_hand_button = button_at(p,"",Rect2(34,240,538,52),change_mobile_setting.bind("hand"))
	var edit := button_at(p,"EDIT TOUCH LAYOUT",Rect2(34,306,538,64),begin_mobile_layout_edit)
	edit.name = &"MenuEditTouchLayout"
	style_button(edit,true)
	var done := button_at(p,"BACK",Rect2(34,382,538,56),close_menu_touch_settings)
	done.name = &"CloseMenuTouchSettings"
	update_mobile_setting_labels()

func close_menu_touch_settings() -> void:
	if not mobile_settings_from_menu:
		return
	if is_instance_valid(mobile_edit_overlay):
		finish_mobile_layout_edit()
	mobile_settings_from_menu = false
	overlay.hide()
	overlay.queue_free()
	overlay = null
	mobile_controls.set_active(false)
	mobile_controls.queue_free()
	mobile_controls = null
	menu.show()
	menu.find_child("MenuTouchSettings",true,false).grab_focus()

func begin_mobile_layout_edit() -> void:
	if (not paused and not mobile_settings_from_menu) or not is_instance_valid(mobile_controls) or is_instance_valid(mobile_edit_overlay):
		return
	overlay.hide()
	mobile_controls.set_editing(true)
	mobile_edit_overlay = screen()
	var toolbar := panel(mobile_edit_overlay,Rect2(148,12,984,108),Color(0.035,0.06,0.11,0.98))
	mobile_edit_hint = text_at(toolbar,"",Vector2(22,10),21)
	mobile_edit_size_button = button_at(toolbar,"",Rect2(22,48,220,46),mobile_controls.cycle_edit_style.bind("size"))
	mobile_edit_opacity_button = button_at(toolbar,"",Rect2(258,48,230,46),mobile_controls.cycle_edit_style.bind("opacity"))
	button_at(toolbar,"RESET ALL",Rect2(510,48,206,46),mobile_controls.reset_layout)
	button_at(toolbar,"DONE",Rect2(738,48,224,46),finish_mobile_layout_edit)
	if not mobile_controls.edit_selection_changed.is_connected(update_mobile_edit_labels):
		mobile_controls.edit_selection_changed.connect(update_mobile_edit_labels)
	update_mobile_edit_labels()

func update_mobile_edit_labels() -> void:
	if not is_instance_valid(mobile_edit_overlay) or not is_instance_valid(mobile_edit_hint):
		return
	var action := mobile_controls.edit_action
	mobile_edit_hint.text = "TAP TO SELECT · DRAG TO MOVE     |     "+mobile_controls.edit_action_label()
	mobile_edit_size_button.text = "SIZE: "+MobileControls.SIZE_NAMES[mobile_controls.style_index(action,"size")]
	mobile_edit_opacity_button.text = "OPACITY: "+MobileControls.OPACITY_NAMES[mobile_controls.style_index(action,"opacity")]

func finish_mobile_layout_edit() -> void:
	if not is_instance_valid(mobile_edit_overlay):
		return
	mobile_positions = mobile_controls.custom_positions.duplicate()
	mobile_button_styles = mobile_controls.button_styles.duplicate(true)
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
	presentation_layer().add_child(node)
	if is_instance_valid(mobile_ui):
		node.size = VIEW
	else:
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

func rule(parent: Control,rect: Rect2,tint: Color) -> ColorRect:
	var line := ColorRect.new()
	line.position = rect.position
	line.size = rect.size
	line.color = tint
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(line)
	return line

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
	close_audio_settings()
	battle_audio.stop_round()
	stop_menu_music()
	if is_instance_valid(fighter_dialogue):
		fighter_dialogue.clear_context()
	if is_instance_valid(mobile_controls):
		mobile_controls.set_editing(false)
		mobile_controls.set_active(false)
		if is_instance_valid(mobile_ui):
			mobile_controls.queue_free()
	if is_instance_valid(mobile_loading_cover):
		mobile_loading_cover.hide()
		mobile_loading_cover.queue_free()
		mobile_loading_cover = null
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
	reflow_picker = Callable()
	mobile_edit_overlay = null
	mobile_settings_from_menu = false
	loading_screen = null
	match_loading = false
	quality_option = null
	projectile_platforms.clear()
	fighters.clear()
	stats.clear()
	health_values.clear()
	health_bars.clear()
	recovery_labels.clear()
	recovery_active = false
	finish_banner = null
	guide_open = false
	guide_button = null
	guide_left = null
	guide_right = null

func show_match_setup() -> void:
	clear_match()
	menu = screen()
	menu.name = &"ModeMapSetup"
	if is_instance_valid(mobile_backdrop):
		mobile_backdrop.texture = load(Catalog.MAP_ROOT+"sunset_neon_rooftop_arena.png")
		var backdrop_fill := mobile_backdrop.material as ShaderMaterial
		backdrop_fill.set_shader_parameter("is_menu",true)
	else:
		rule(menu,Rect2(Vector2.ZERO,VIEW),Color("101923"))
	var card := panel(menu,Rect2(84,74,1112,572),Color("111b25"))
	var audio := button_at(card,"AUDIO",Rect2(590,26,146,64),open_audio_settings.bind(menu))
	audio.name = &"SetupAudioSettings"
	if uses_touch_ui():
		var setup_controls := button_at(card,"CONTROLS",Rect2(762,26,152,64),show_menu_touch_settings)
		setup_controls.name = &"MenuTouchSettings"
	if runtime_platform() != "iOS":
		var setup_exit := button_at(card,"×  Exit",Rect2(938,26,138,64),func(): get_tree().quit())
		setup_exit.name = &"ExitApp"
	var title := text_at(card,"MATCH SETUP",Vector2(34,24),42)
	title.add_theme_color_override("font_color",ACCENT)
	muted_at(card,"01  /  MODE & ARENA",Vector2(36,84),19)
	rule(card,Rect2(36,126,1040,1),Color("4b605f"))
	var thumb := texture_at(card,Rect2(514,154,562,314))
	thumb.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var selected_stage := text_at(card,"",Vector2(522,482),26)
	muted_at(card,"Game mode",Vector2(36,153),20)
	var modes: Array = ["Player vs CPU"] if uses_touch_ui() else ["Player vs CPU","Local 1 vs 1"]
	var wifi_index := -1
	if lan:
		wifi_index = modes.size()
		modes.append("Same Wi-Fi (1 vs 1)")
	var initial_mode: int = wifi_index if guided_wi_fi and lan else selection[0]
	var setup_mode := option_at(card,Rect2(36,184,432,66),modes,initial_mode)
	setup_mode.name = &"SetupMode"
	setup_mode.add_theme_font_size_override("font_size",24)
	muted_at(card,"Arena",Vector2(36,276),20)
	var maps: Array = []
	for stage in arena_pool:
		maps.append(stage["name"])
	var setup_map := option_at(card,Rect2(36,306,432,66),maps,selection[3])
	setup_map.name = &"SetupArena"
	setup_map.add_theme_font_size_override("font_size",24)
	var preview := func(index: int):
		var path := Catalog.map_texture_path(arena_pool[index])
		thumb.texture = load(path) as Texture2D
		selected_stage.text = maps[index]
	setup_map.item_selected.connect(preview)
	preview.call(setup_map.selected)
	muted_at(card,"Next: Choose your fighters",Vector2(36,398),20)
	var ready := button_at(card,"READY  ›",Rect2(36,458,432,76),func():
		guided_wi_fi = wifi_index >= 0 and setup_mode.selected == wifi_index
		selection[0] = 0 if guided_wi_fi else setup_mode.selected
		selection[3] = setup_map.selected
		show_menu()
		if OS.has_feature("android"):
			print("SMASHFRNDS_ANDROID_MENU_READY"))
	ready.name = &"SetupReady"
	ready.add_theme_font_size_override("font_size",26)
	style_button(ready,true)
	if not uses_touch_ui():
		setup_mode.grab_focus()

func show_menu() -> void:
	if arcade:
		arcade.exit_to_main()
	if lan:
		lan.clear_connection()
	clear_match()
	menu = screen()
	# The stage belongs in the central preview only. A quiet backdrop lets the art read.
	var fill: ShaderMaterial
	if is_instance_valid(mobile_backdrop):
		fill = mobile_backdrop.material as ShaderMaterial
		# A TextureRect needs a texture even though the menu branch doesn't sample it.
		mobile_backdrop.texture = load(Catalog.MAP_ROOT+"sunset_neon_rooftop_arena.png")
	else:
		var bg := ColorRect.new()
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		menu.add_child(bg)
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		fill = ShaderMaterial.new()
		fill.shader = ArenaEdgeFill
		bg.material = fill
	fill.set_shader_parameter("is_menu",true)
	var shell := panel(menu,Rect2(30,24,1220,672),Color(0.038,0.048,0.052,0.95))
	shell.name = &"PickerShell"
	text_at(shell,"SMASHFRNDS",Vector2(24,8),41)
	muted_at(shell,"Choose your fighters",Vector2(27,57),19)
	var audio := button_at(shell,"AUDIO",Rect2(696,18,76,64) if uses_touch_ui() else Rect2(890,18,144,64),open_audio_settings.bind(menu))
	audio.name = &"MenuAudioSettings"
	var show_exit := runtime_platform() != "iOS"
	if uses_touch_ui():
		var controls := button_at(shell,"CONTROLS",Rect2(782,18,152,64),show_menu_touch_settings)
		controls.name = &"MenuTouchSettings"
		controls.tooltip_text = "Set up and test your touch controls before playing"
	var header_line := rule(shell,Rect2(24,91,1172,1),Color("494e4c"))

	var poster := panel(shell,Rect2(24,105,865,376),Color("202a2a"))
	poster.clip_contents = true
	stage_preview = texture_at(poster,Rect2(0,0,865,376))
	stage_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var preview_scrim := rule(poster,Rect2(0,0,865,376),Color(0.025,0.044,0.053,0.29))
	var names_backing := rule(poster,Rect2(0,222,865,56),Color(0.035,0.046,0.047,0.91))
	var p1_color := Color("a1d6d1")
	var p2_color := Color("edb09e")
	rule(poster,Rect2(24,223,48,2),p1_color)
	var p2_rule := rule(poster,Rect2(793,223,48,2),p2_color)
	portrait1 = texture_at(poster,Rect2(36,4,333,222))
	portrait2 = texture_at(poster,Rect2(499,4,326,222))
	# The two menu portraits should face one another; roster and combat stay unchanged.
	portrait2.flip_h = true
	fighter_name1 = text_at(poster,"",Vector2(24,224),29)
	fighter_name2 = text_at(poster,"",Vector2(440,224),29)
	fighter_name1.add_theme_color_override("font_color",p1_color)
	fighter_name2.add_theme_color_override("font_color",p2_color)
	fighter_name2.size.x = 401
	fighter_name2.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	fighter_role1 = muted_at(poster,"",Vector2(27,255),16)
	fighter_role2 = muted_at(poster,"",Vector2(440,255),16)
	fighter_role2.size.x = 400
	fighter_role2.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var vs := text_at(poster,"VS",Vector2(390,86),56)
	vs.add_theme_color_override("font_color",Color("f4d39a"))
	vs.add_theme_constant_override("outline_size",4)
	var story := panel(poster,Rect2(0,279,865,97),Color("131e25"))
	story.name = &"FighterStory"
	var story_slot := muted_at(story,"",Vector2(23,15),16)
	story_slot.name = &"StorySlot"
	var story_name := text_at(story,"",Vector2(23,39),24)
	story_name.name = &"StoryName"
	rule(story,Rect2(198,15,1,67),Color("535852"))
	var story_copy := muted_at(story,"",Vector2(218,3),22)
	story_copy.name = &"StoryCopy"
	story_copy.add_theme_color_override("font_color",PAPER)
	story_copy.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story_copy.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	story_copy.size = Vector2(623,91)
	story_copy.clip_text = true
	var update_story := func(fighter: Dictionary, side: int):
		story_slot.text = "P1  /  STORY" if side == 0 else "OPPONENT  /  STORY"
		story_slot.add_theme_color_override("font_color",p1_color if side == 0 else p2_color)
		story_name.text = str(fighter["name"])
		story_copy.text = str(fighter.get("bio","")).strip_edges()
		if story_copy.text.is_empty():
			story_copy.text = "This fighter’s story is not available yet."
	var names: Array = []
	for fighter in catalog.roster:
		names.append(str(fighter["name"]))
	pick1 = option_at(poster,Rect2(0,0,12,12),names,selection[1])
	pick2 = option_at(poster,Rect2(0,0,12,12),names,selection[2])
	pick1.hide()
	pick2.hide()

	var setup := panel(shell,Rect2(908,105,288,438),Color("202423"))
	text_at(setup,"Match setup",Vector2(18,12),24)
	rule(setup,Rect2(18,50,252,1),Color("535852"))
	muted_at(setup,"Mode",Vector2(18,65),16)
	if uses_touch_ui():
		selection[0] = 0
		mode = option_at(setup,Rect2(18,86,252,52),["Player vs CPU"],0)
		mode.hide()
		text_at(setup,"Same Wi-Fi (1 vs 1)" if guided_wi_fi else "Player vs CPU",Vector2(18,88),22)
	else:
		mode = option_at(setup,Rect2(18,86,252,52),["Player vs CPU","Local 1 vs 1"],selection[0])
	muted_at(setup,"Arena",Vector2(18,155),16)
	var map_names: Array = []
	for stage in arena_pool:
		map_names.append(stage["name"])
	pickmap = option_at(setup,Rect2(18,176,252,56),map_names,selection[3])
	if guided_setup:
		mode.hide()
		pickmap.hide()
		if not uses_touch_ui():
			text_at(setup,"Same Wi-Fi (1 vs 1)" if guided_wi_fi else mode.get_item_text(mode.selected),Vector2(18,88),22)
		text_at(setup,pickmap.get_item_text(pickmap.selected),Vector2(18,181),18)
		var change := button_at(setup,"CHANGE MODE / ARENA",Rect2(18,203,252,40),func():
			selection = [mode.selected,pick1.selected,pick2.selected,pickmap.selected]
			show_match_setup())
		change.name = &"ChangeMatchSetup"
		change.add_theme_font_size_override("font_size",15)

	var details := Control.new()
	details.name = &"MatchOptionsDetails"
	details.position = Vector2(18,299)
	details.size = Vector2(252,135)
	details.mouse_filter = Control.MOUSE_FILTER_IGNORE
	setup.add_child(details)
	var cpu_labels: Array = []
	for level in CpuDifficulty.NAMES:
		cpu_labels.append("CPU: " + level)
	cpu_difficulty_option = option_at(details,Rect2(0,0,252,43),cpu_labels,cpu_difficulty)
	cpu_difficulty_option.disabled = guided_wi_fi or mode.selected != 0
	cpu_difficulty_option.item_selected.connect(func(index: int): cpu_difficulty = index)
	mode.item_selected.connect(func(index: int): cpu_difficulty_option.disabled = guided_wi_fi or index != 0)
	var graphics_labels: Array = []
	for preset in Graphics.NAMES:
		graphics_labels.append("Graphics: " + preset)
	quality_option = option_at(details,Rect2(0,46,252,43),graphics_labels,Graphics.preset)
	quality_option.item_selected.connect(set_graphics_quality)
	quality_option.tooltip_text = "Performance: lighter effects. Balanced: default. High: full effects. F4 shows FPS."
	var recovery_option := option_at(details,Rect2(0,92,252,43),["Heal: Off","Heal: Heavy hits"],int(recovery_enabled))
	recovery_option.name = &"OfflineRecoveryOption"
	recovery_option.tooltip_text = "A clean heavy hit restores up to 8 HP, then recharges for 18 seconds. In Wi-Fi, the host sets this rule for both players."
	recovery_option.item_selected.connect(func(index: int): recovery_enabled = index == 1)
	details.hide()
	var settings_toggle := button_at(setup,"+  Match options",Rect2(18,244,252,48),func(): details.visible = not details.visible)
	settings_toggle.name = &"MatchOptionsToggle"
	details.visibility_changed.connect(func():
		settings_toggle.text = "−  Match options" if details.visible else "+  Match options")
	pick1.item_selected.connect(refresh_previews)
	pick2.item_selected.connect(refresh_previews)
	pickmap.item_selected.connect(refresh_previews)
	refresh_previews(0)
	# Device pixel counts aren't a proxy for touch target size on high-DPI phones.
	var compact_roster := uses_touch_ui() and (get_window().size.y <= 420 or Vector2(get_window().size).aspect() >= 1.7)
	var fight_caption := "WI-FI LOBBY" if guided_wi_fi else ("START MATCH" if guided_setup else "FIGHT")
	var fight := button_at(shell,fight_caption,Rect2(908,540,288,96) if compact_roster else Rect2(908,551,288,63),start_selected)
	fight.name = &"FightAction"
	if guided_wi_fi:
		style_button(fight,true)
	if compact_roster:
		fight.add_theme_font_size_override("font_size",25)
	_add_shared_roster(shell,fight,update_story,compact_roster)
	if lan and not guided_setup:
		lan.add_menu_button(shell)
	if arcade:
		arcade.add_menu_button(shell)
	var footer_y := 650 if compact_roster else 626
	var footer_line := rule(shell,Rect2(24,footer_y,840 if compact_roster else 1172,1),Color("494e4c"))
	if not compact_roster:
		muted_at(shell,"100 HP   /   3 minutes   /   Falls cost 25 HP",Vector2(24,642),15)
	show_taal_lab_button(shell)
	if show_exit:
		var exit := button_at(shell,"×  Exit",Rect2(1060,18,136,64),func(): get_tree().quit())
		exit.name = &"ExitApp"
		exit.add_theme_stylebox_override("hover",ui_style(Color("493137"),Color("d58f77")))
		exit.tooltip_text = "Exit SmashFrnds"

	if uses_touch_ui():
		var bench := shell.get_node("SharedRoster") as Control
		var bench_controls: Array[Dictionary] = []
		for item in bench.get_children():
			if item is Control:
				bench_controls.append({"item":item,"x":item.position.x,"width":item.size.x})
		var rail_buttons: Array[Dictionary] = []
		for item in shell.get_children():
			if item is Button and item.position.x >= 760.0:
				rail_buttons.append({"item":item,"x":item.position.x})
		# Widen the authored layout without stretching fonts, shrinking touch
		# targets, or placing required buttons outside the device's safe area.
		reflow_picker = func(safe_width: float):
			var extra := clampf(safe_width-VIEW.x,0.0,272.0)
			var bench_ratio := (865.0+extra)/865.0
			shell.position.x = 30.0-extra*0.5
			shell.size.x = 1220.0+extra
			header_line.size.x = 1172.0+extra
			footer_line.size.x = (840.0 if compact_roster else 1172.0)+extra
			setup.position.x = 908.0+extra
			for entry in rail_buttons:
				entry.item.position.x = entry.x+extra
			for item in [poster,stage_preview,preview_scrim,names_backing,story]:
				item.size.x = 865.0+extra
			story_copy.size.x = 623.0+extra
			portrait1.position.x = 36.0+extra*0.18
			portrait2.position.x = 499.0+extra*0.82
			vs.position.x = 390.0+extra*0.5
			p2_rule.position.x = 793.0+extra
			fighter_name2.position.x = 440.0+extra
			fighter_role2.position.x = 440.0+extra
			bench.size.x = 865.0+extra
			for entry in bench_controls:
				var item: Control = entry.item
				item.position.x = entry.x*bench_ratio
				if not item is Button:
					continue
				var width := float(entry.width)*bench_ratio
				item.size.x = width
				for child in item.get_children():
					if child is TextureRect:
						child.position.x = (width-child.size.x)*0.5
					elif child is Label and child.horizontal_alignment == HORIZONTAL_ALIGNMENT_CENTER:
						child.size.x = width-2.0
		update_mobile_layout()

# One common roster edits either slot; the hidden selectors still serve LAN and match start.
func _add_shared_roster(shell: Control, fight: Button, update_story: Callable, compact_roster: bool) -> void:
	var page_capacity := 5 if compact_roster else 11
	var paged: bool = catalog.roster.size()>page_capacity
	var pages := ceili(float(catalog.roster.size())/page_capacity)
	var bench := Control.new()
	bench.name = &"SharedRoster"
	bench.position = Vector2(24,487)
	bench.size = Vector2(865,160 if compact_roster else 128)
	bench.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shell.add_child(bench)
	var tabs: Array[Button] = []
	var arrows: Array[Button] = []
	var tiles: Array[Button] = []
	var owners: Array[Label] = []
	var editing := [0]
	var status := muted_at(bench,"",Vector2(384,19),17)
	var synchronize := func():
		var active := pick1 if editing[0] == 0 else pick2
		update_story.call(catalog.roster[active.selected],editing[0])
		status.text = "Choose a fighter for %s" % ("P1" if editing[0] == 0 else "the opponent")
		var current_page := floori(float(active.selected)/page_capacity)
		if paged:
			fight.focus_neighbor_left = fight.get_path_to(arrows[1])
			for arrow in arrows:
				arrow.focus_neighbor_top = arrow.get_path_to(tabs[editing[0]])
				arrow.focus_neighbor_bottom = arrow.get_path_to(fight)
			status.text = "%s  /  Roster %d of %d" % ["P1" if editing[0] == 0 else "Opponent",current_page+1,pages]
		for i in range(tabs.size()):
			tabs[i].set_pressed_no_signal(i == editing[0])
			tabs[i].focus_neighbor_bottom = tabs[i].get_path_to(tiles[active.selected])
		for i in range(tiles.size()):
			tiles[i].set_pressed_no_signal(i == active.selected)
			if paged:
				tiles[i].visible = floori(float(i)/page_capacity) == current_page
			tiles[i].focus_neighbor_top = tiles[i].get_path_to(tabs[editing[0]])
			owners[i].text = ("1+2" if i == pick2.selected else "P1") if i == pick1.selected else ("P2" if i == pick2.selected else "")
			owners[i].add_theme_color_override("font_color",Color("edb09e") if i == pick2.selected and i != pick1.selected else Color("a1d6d1"))
	var choose := func(index: int):
		var active := pick1 if editing[0] == 0 else pick2
		active.select(posmod(index,catalog.roster.size()))
		refresh_previews(0)
		synchronize.call()
		if is_instance_valid(fighter_dialogue):
			var data: Dictionary = catalog.roster[active.selected]
			fighter_dialogue.arm_audio()
			fighter_dialogue.present("select",str(data["id"]),str(data["name"]))
	var change_slot := func(slot: int):
		editing[0] = slot
		synchronize.call()
	var p1 := button_at(bench,"Player one",Rect2(0,2,158,55),change_slot.bind(0))
	var p2 := button_at(bench,"Opponent",Rect2(165,2,158,55),change_slot.bind(1))
	p1.name = &"EditPlayerOne"
	p2.name = &"EditOpponent"
	tabs.assign([p1,p2])
	var active_style := ui_style(Color("4b3d2d"),ACCENT)
	active_style.set_border_width_all(2)
	for tab in tabs:
		tab.toggle_mode = true
		tab.add_theme_stylebox_override("pressed",active_style)
		tab.add_theme_stylebox_override("hover_pressed",active_style)
	p1.focus_neighbor_right = p1.get_path_to(p2)
	p2.focus_neighbor_left = p2.get_path_to(p1)
	var previous := button_at(bench,"‹",(Rect2(638,63,105,96) if compact_roster else Rect2(731,2,63,55)),func():
		var active := pick1 if editing[0] == 0 else pick2
		choose.call(active.selected-1))
	var next := button_at(bench,"›",(Rect2(753,63,105,96) if compact_roster else Rect2(801,2,63,55)),func():
		var active := pick1 if editing[0] == 0 else pick2
		choose.call(active.selected+1))
	previous.name = &"PreviousFighter"
	next.name = &"NextFighter"
	arrows.assign([previous,next])
	previous.tooltip_text = "Previous fighter"
	next.tooltip_text = "Next fighter"
	previous.add_theme_font_size_override("font_size",30)
	next.add_theme_font_size_override("font_size",30)
	previous.focus_neighbor_right = previous.get_path_to(next)
	next.focus_neighbor_left = next.get_path_to(previous)
	var step := 124.0 if compact_roster else (78.75 if catalog.roster.size()>10 else 87.0)
	for i in range(catalog.roster.size()):
		var fighter: Dictionary = catalog.roster[i]
		var fighter_name := str(fighter["name"])
		var column := i % page_capacity
		var tile_width: float = 118.0 if compact_roster else step-5.0
		var tile := button_at(bench,"",Rect2(column*step,63,tile_width,96 if compact_roster else 64),choose.bind(i))
		tile.name = StringName("Roster%d" % i)
		tile.tooltip_text = fighter_name
		tile.toggle_mode = true
		tile.add_theme_stylebox_override("pressed",active_style)
		tile.add_theme_stylebox_override("hover_pressed",active_style)
		var icon_rect := Rect2(15,4,88,53) if compact_roster else Rect2((tile_width-64)*0.5,3,64,36)
		var tile_portrait: Texture2D = roster_portrait(fighter)
		if uses_touch_ui():
			tile_portrait = mobile_roster_thumbnail(tile_portrait,str(fighter["id"]))
		texture_at(tile,icon_rect,tile_portrait)
		var caption := text_at(tile,fighter_name,Vector2(1,60 if compact_roster else 41),25 if compact_roster else 16)
		caption.size.x = tile_width - 2
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		owners.append(text_at(tile,"",Vector2(5,2),17 if compact_roster else 11))
		tiles.append(tile)
	for i in range(tiles.size()):
		if i>0:
			tiles[i].focus_neighbor_left = tiles[i].get_path_to(tiles[i-1])
		tiles[i].focus_neighbor_right = tiles[i].get_path_to(tiles[i+1] if i<tiles.size()-1 else fight)
		if paged and i % page_capacity == 0:
			tiles[i].focus_neighbor_left = tiles[i].get_path_to(previous)
		if paged and (i % page_capacity == page_capacity-1 or i==tiles.size()-1):
			tiles[i].focus_neighbor_right = tiles[i].get_path_to(next)
		tiles[i].focus_neighbor_bottom = tiles[i].get_path_to(fight)
	previous.focus_neighbor_bottom = previous.get_path_to(tiles[tiles.size()-2])
	next.focus_neighbor_bottom = next.get_path_to(tiles.back())
	fight.focus_neighbor_left = fight.get_path_to(tiles.back())
	synchronize.call()
	if not uses_touch_ui():
		p1.grab_focus()

# Mobile roster buttons preview the original face/shoulders, not the whole pose.
# Coordinates are art-directed for the existing square fighter textures so hair,
# hoods and armor remain legible without introducing another set of assets.
const MOBILE_ROSTER_CROP_ORIGIN := {
	"aegis": Vector2(255,37), "blaze": Vector2(276,20),
	"dune": Vector2(279,42), "frost": Vector2(246,39),
	"meilin": Vector2(245,20), "nyx": Vector2(260,25),
	"shade": Vector2(270,22), "thorn": Vector2(263,28),
	"titan": Vector2(275,23), "volt": Vector2(252,28),
}

func mobile_roster_thumbnail(portrait: Texture2D, fighter_id: String) -> Texture2D:
	if not portrait or portrait.get_size() != Vector2(1024,1024) or not MOBILE_ROSTER_CROP_ORIGIN.has(fighter_id):
		return portrait
	var crop := AtlasTexture.new()
	crop.atlas = portrait
	crop.region = Rect2(MOBILE_ROSTER_CROP_ORIGIN[fighter_id],Vector2(550,333))
	crop.filter_clip = true
	return crop

func update_idle_portrait(portrait: TextureRect, fighter: Dictionary) -> void:
	var id := str(fighter["id"])
	if portrait.get_meta(&"fighter_id","") == id:
		return # Map/other-slot changes must not reset the current idle loop.
	portrait.set_meta(&"fighter_id",id)
	var idle := portrait.get_node_or_null("IdlePreview") as AnimatedSprite2D
	if not idle:
		idle = AnimatedSprite2D.new()
		idle.name = &"IdlePreview"
		idle.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		portrait.add_child(idle)
	if idle.has_meta(&"entrance"):
		var previous: Tween = idle.get_meta(&"entrance")
		previous.kill()
		idle.remove_meta(&"entrance")

	var sheet := str(catalog.sheet_paths.get(id,""))
	if not sheet.is_empty() and ResourceLoader.exists(sheet) and catalog.clips_for(id).has("idle"):
		var frames: SpriteFrames = catalog.frames_for(id)
		if frames.get_frame_count(&"idle") > 1:
			var first := frames.get_frame_texture(&"idle",0)
			if first:
				var cell := first.get_size()
				var fit := minf(portrait.size.x/cell.x,(portrait.size.y+28.0)/cell.y)
				var offset: Vector2 = catalog.visual_settings(id)["offset"]
				# Frame cells all share one origin. Scale the atlas cell, not each pose.
				idle.offset = offset
				idle.scale = Vector2.ONE*fit
				idle.position = Vector2(portrait.size.x*0.5,portrait.size.y-10.0)
				idle.flip_h = portrait.flip_h
				idle.sprite_frames = frames
				idle.show()
				idle.play(&"idle")
				if portrait.flip_h:
					idle.set_frame_and_progress(1,0.0)
				portrait.texture = null
				play_portrait_entrance(idle)
				return

	idle.stop()
	idle.hide()
	idle.sprite_frames = null
	portrait.texture = roster_portrait(fighter)

# A single entrance on fighter change. The tween is bound to this menu sprite,
# so closing the menu also destroys its callbacks.
func play_portrait_entrance(sprite: AnimatedSprite2D) -> void:
	var frames := sprite.sprite_frames
	if not frames.has_animation(&"run") or not frames.has_animation(&"jump"):
		return
	if frames.get_frame_count(&"run")==0 or frames.get_frame_count(&"jump")==0:
		return
	var home := sprite.position
	var direction := -1.0 if sprite.flip_h else 1.0
	var step := home+Vector2(direction*21.0,0)
	var landed := home+Vector2(direction*31.0,0)
	var tween := sprite.create_tween()
	sprite.set_meta(&"entrance",tween)
	tween.tween_interval(0.32 if sprite.flip_h else 0.12)
	tween.tween_callback(func(): sprite.play(&"run"))
	tween.tween_property(sprite,"position",step,0.29).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(func(): sprite.play(&"jump"))
	tween.tween_method(func(t: float):
		sprite.position = step.lerp(landed,t)+Vector2(0,-17.0*sin(PI*t))
	,0.0,1.0,0.28)
	tween.tween_callback(func(): sprite.play_backwards(&"run"))
	tween.tween_property(sprite,"position",home,0.36).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(func():
		sprite.play(&"idle")
		sprite.remove_meta(&"entrance"))

func refresh_previews(_index: int) -> void:
	var a: Dictionary = catalog.roster[pick1.selected]
	var b: Dictionary = catalog.roster[pick2.selected]
	update_idle_portrait(portrait1,a)
	update_idle_portrait(portrait2,b)
	fighter_name1.text = str(a["name"]).to_upper()
	fighter_name2.text = str(b["name"]).to_upper()
	fighter_role1.text = str(a["role"])
	fighter_role2.text = str(b["role"])
	stage_preview.texture = load(Catalog.map_texture_path(arena_pool[pickmap.selected]))

func show_loading() -> void:
	if is_instance_valid(loading_screen):
		return
	loading_screen = screen()
	loading_screen.z_index = 80
	loading_screen.mouse_filter = Control.MOUSE_FILTER_STOP
	# Covered controls must leave the keyboard focus chain as well as mouse hit-testing.
	for covered in [menu,overlay]:
		if is_instance_valid(covered):
			covered.hide()
	# Cover the expanded viewport, independently of the fitted phone composition.
	var backdrop := ColorRect.new()
	backdrop.color = INK
	if is_instance_valid(mobile_ui):
		mobile_loading_cover = backdrop
		ui.add_child(backdrop)
		update_mobile_layout()
	else:
		backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
		loading_screen.add_child(backdrop)
		backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Keep the composed 16:9 art and labels centered, without stretching text.
	var composition := Control.new()
	composition.name = "MatchLoadingComposition"
	composition.mouse_filter = Control.MOUSE_FILTER_IGNORE
	loading_screen.add_child(composition)
	composition.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	composition.offset_left = -VIEW.x * 0.5
	composition.offset_right = VIEW.x * 0.5
	composition.offset_top = -VIEW.y * 0.5
	composition.offset_bottom = VIEW.y * 0.5
	loading_portraits = 0
	if ResourceLoader.exists(LOADING_ART):
		var art := texture_at(composition,Rect2(Vector2.ZERO,VIEW),load(LOADING_ART))
		art.stretch_mode = TextureRect.STRETCH_SCALE
		loading_portraits = 11
	else:
		# Development fallback reuses existing portraits. Stable release requires the composed image.
		var order := ["aegis","frost","titan","thorn","dune","shade","nyx","blaze","meilin","volt"]
		for i in range(order.size()):
			var x := 18.0+(i%5)*248.0
			var y := 132.0+floori(i/5.0)*252.0
			texture_at(composition,Rect2(x,y,236,244),load(Catalog.ROOT+order[i]+".png"))
			loading_portraits += 1
	# A solid footer replaces the baked title-screen footer with match-specific details.
	rule(composition,Rect2(0,555,1280,165),Color("#0c151f"))
	rule(composition,Rect2(36,578,5,65),ACCENT)
	text_at(composition,"ENTER THE ARENA",Vector2(54,577),36)
	muted_at(composition,"PREPARE FOR BATTLE",Vector2(57,628),15)
	var v := muted_at(composition,"V"+str(ProjectSettings.get_setting("application/config/version")),Vector2(1080,585),15)
	v.size.x = 160
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var arena := muted_at(composition,str(arena_pool[selection[3]]["name"]).to_upper(),Vector2(740,629),15)
	arena.size.x = 500
	arena.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	rule(composition,Rect2(36,662,1208,1),Color("51565c"))
	muted_at(composition,"LOADING MATCH",Vector2(36,674),13)
	var dash := preload("res://scripts/loading_titan_dash.gd").new()
	dash.duration = 0.32
	dash.name = &"LoadingTitanDash"
	dash.position = Vector2(698,648)
	dash.size = Vector2(190,62)
	composition.add_child(dash)
	# Indeterminate indicator, not a fake percentage.
	rule(composition,Rect2(938,684,306,3),Color("3b4148"))
	var indicator := ColorRect.new()
	indicator.color = ACCENT
	indicator.position = Vector2(938,684)
	indicator.size = Vector2(88,3)
	indicator.mouse_filter = Control.MOUSE_FILTER_IGNORE
	composition.add_child(indicator)
	var motion := indicator.create_tween().set_loops()
	motion.tween_property(indicator,"position:x",1156.0,0.5).set_trans(Tween.TRANS_SINE)
	motion.tween_property(indicator,"position:x",938.0,0.5).set_trans(Tween.TRANS_SINE)

func start_selected() -> void:
	if match_loading:
		return
	selection = [mode.selected,pick1.selected,pick2.selected,pickmap.selected]
	if guided_wi_fi and lan:
		lan.open_lobby()
		return
	if is_instance_valid(fighter_dialogue):
		fighter_dialogue.arm_audio()
		fighter_dialogue.clear_caption()
	request_match()

func request_match() -> void:
	if match_loading:
		return
	match_loading = true
	stop_menu_music()
	battle_audio.stop_round()
	show_loading()
	var pending_screen := loading_screen
	if is_instance_valid(stage_root):
		stage_root.process_mode = Node.PROCESS_MODE_DISABLED
	# Let the loading composition render before loading the match.
	if DisplayServer.get_name()!="headless":
		await get_tree().process_frame
		await RenderingServer.frame_post_draw
		await get_tree().create_timer(0.35,true).timeout
	# A cancelled transition must not start a newer match after the await.
	if match_loading and is_instance_valid(pending_screen) and pending_screen == loading_screen:
		start_match()

func start_match() -> void:
	clear_match()
	# Release old atlas references before loading a different match.
	catalog.cache.clear()
	var stage: Dictionary = arena_pool[selection[3]]
	stage_root = Node2D.new()
	stage_root.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(stage_root)
	var background := Sprite2D.new()
	background.texture = load(Catalog.map_texture_path(stage))
	if is_instance_valid(mobile_backdrop):
		mobile_backdrop.texture = background.texture
		(mobile_backdrop.material as ShaderMaterial).set_shader_parameter("is_menu",false)
		# The shader is decorative behind the native arena sprite. The collision-aligned
		# artwork must still render even when a phone cannot draw the edge shader.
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
		var fighter = make_fighter(data)
		fighter.setup(data,catalog.frames_for(data["id"]),i+1,i==1 and selection[0]==0,Vector2(365 if i==0 else 915,floor_line.z-8),floor_line.z,catalog.visual_settings(data["id"]))
		fighter.stage_floor = floor_line
		if fighter.cpu:
			fighter.bot_difficulty = cpu_difficulty
		fighter.strike.connect(resolve_strike)
		fighter.rush_contact.connect(resolve_rush)
		fighter.movement_cue.connect(battle_audio.play_movement)
		stage_root.add_child(fighter)
		fighters.append(fighter)
	fighters[0].opponent = fighters[1]
	fighters[1].opponent = fighters[0]
	time_left = 180
	recovery_active = lan.session.recovery_enabled if lan and lan.is_lan_match() else (recovery_enabled and not (arcade and arcade.match_ticket > 0))
	recovery_ready_at = [time_left,time_left]
	create_hud(stage["name"])
	running = true
	battle_audio.start_round()
	update_hud()
	present_fighter_dialogue("intro",fighters[0])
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
	var touch_hud := uses_touch_ui()
	hud = screen()
	for i in range(2):
		var x := 22 if i==0 else 930
		var card := panel(hud,Rect2(x,16,328,104),Color(0.025,0.045,0.075,0.90))
		rule(card,Rect2(0,0,328,3),Color("79bfc1") if i==0 else Color("d58f77"))
		var data: Dictionary = catalog.roster[selection[i+1]]
		texture_at(card,Rect2(8,6,78,90),roster_portrait(data))
		stats.append(text_at(card,"",Vector2(94,9),21))
		var hp_label := text_at(card,"",Vector2(224,9),20)
		hp_label.size.x = 84
		hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		health_values.append(hp_label)
		health_bars.append(make_health_bar(card,Rect2(94,76,214,16)))
		if recovery_active:
			var recovery_status := text_at(card,"",Vector2(94,48),15)
			recovery_status.name = &"RecoveryStatus"
			recovery_status.add_theme_color_override("font_color",Color("a7ead0"))
			recovery_status.mouse_filter = Control.MOUSE_FILTER_IGNORE
			recovery_labels.append(recovery_status)
	var center := panel(hud,Rect2(500,16,280,112 if touch_hud else 104),Color(0.025,0.045,0.075,0.90))
	clock_label = text_at(center,"03:00",Vector2(0,3),30 if touch_hud else 34)
	clock_label.size.x = 280
	clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var name_label := text_at(center,stage_name,Vector2(0,38 if touch_hud else 43),16 if touch_hud else 18)
	name_label.size.x = 280
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if touch_hud:
		mobile_controls = MobileControls.new()
		if is_instance_valid(mobile_ui):
			mobile_controls.preserve_ios_default_spacing = runtime_platform() == "iOS"
			ui.add_child(mobile_controls)
		else:
			hud.add_child(mobile_controls)
		update_mobile_layout()
		mobile_controls.set_active(true)
		# Keep the enlarged touch target above the action editor's gameplay boundary.
		mobile_pause = button_at(center,"",Rect2(46,59,188,48),toggle_pause)
		mobile_pause.name = "MobilePause"
		var online: bool = lan != null and lan.is_lan_match()
		mobile_pause.tooltip_text = "Leave Wi-Fi match" if online else "Pause match"
		mobile_pause.clip_contents = true
		mobile_pause.add_theme_stylebox_override("normal",ui_style(Color("263c4c"),Color("85bac1")))
		mobile_pause.focus_mode = Control.FOCUS_NONE
		var pause_caption := text_at(mobile_pause,"LEAVE" if online else "PAUSE",Vector2.ZERO,20)
		pause_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pause_caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		pause_caption.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	else:
		var shortcuts := text_at(hud,"P  Guide   /   ESC  Pause   /   F3  Collision overlay   /   F4  FPS",Vector2(20,682),16)
		var padding := Vector2(7,4)
		var backing := panel(hud,Rect2(shortcuts.position-padding,shortcuts.get_combined_minimum_size()+2.0*padding),Color(0.02,0.034,0.055,0.74))
		backing.name = &"DesktopShortcutsBacking"
		hud.move_child(backing,shortcuts.get_index())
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
		if recovery_active and recovery_labels.size() == 2:
			var remaining := ceili(maxf(0.0,time_left-recovery_ready_at[i]))
			var recovery_text := "HEAL: %ds" % remaining if remaining>0 else "HEAL: LAND HEAVY"
			if recovery_labels[i].text!=recovery_text:
				recovery_labels[i].text = recovery_text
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
	# This callback comes from the existing physics strike frame, not button press/windup.
	if heavy:
		present_fighter_dialogue("signature",attacker)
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
		if heavy and target.damage > before:
			try_offline_recovery(attacker)
	var hit_tint := Color.WHITE
	if heavy and not blocked and attacker.fighter_id in ["blaze","meilin"]:
		hit_tint = Color(str(attacker.profile["tint"]))
	impact(target.position+Geometry.BODY_CENTER,heavy,hit_tint,blocked)
	damage_popup(target.position+Vector2(0,-Geometry.BODY_SIZE.y),target.damage-before,heavy)

func network_taal_hud_state(_slot: int) -> int:
	return 0

func apply_network_taal_hud(_slot: int,_state: int) -> void:
	pass

func try_offline_recovery(fighter) -> void:
	if lan and lan.is_guest_match():
		return
	if not recovery_active or not running or paused or ended or fighter.health() <= 0 or fighter.damage <= 0:
		return
	var slot := fighters.find(fighter)
	if slot < 0 or time_left > recovery_ready_at[slot]:
		return
	var amount := minf(RECOVERY_AMOUNT,float(fighter.damage))
	fighter.damage -= amount
	recovery_ready_at[slot] = time_left - RECOVERY_COOLDOWN
	defense_flash(fighter.position+Geometry.BODY_CENTER,"+%.1f HP" % amount)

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

func impact(point: Vector2, heavy: bool,tint: Color = Color.WHITE,blocked: bool = false) -> void:
	battle_audio.play_hit(heavy,blocked)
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
	if is_instance_valid(mobile_ui):
		mobile_inset_poll -= delta
		if mobile_inset_poll <= 0.0:
			mobile_inset_poll = 0.2
			# The notch can move when landscape is flipped without a resize signal.
			if mobile_safe_rect != mobile_safe_area(get_viewport().get_visible_rect().size):
				update_mobile_layout()
	update_menu_music()
	if is_instance_valid(audio_panel):
		if Input.is_action_just_pressed("match_pause"):
			close_audio_settings()
		return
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
		if mobile_settings_from_menu and Input.is_action_just_pressed("match_pause"):
			if is_instance_valid(mobile_edit_overlay):
				finish_mobile_layout_edit()
			else:
				close_menu_touch_settings()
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
	battle_audio.pause_round(paused)
	if paused and is_instance_valid(fighter_dialogue):
		fighter_dialogue.clear_caption()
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
		var pause_rect := Rect2(420,80,440,560) if uses_touch_ui() else Rect2(420,182,440,356)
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
		var audio := button_at(p,"AUDIO",Rect2(36,488 if uses_touch_ui() else 272,368,48),open_audio_settings.bind(overlay))
		audio.name = &"PauseAudioSettings"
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
	if is_instance_valid(fighter_dialogue):
		fighter_dialogue.clear_caption()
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
	battle_audio.finish_round(a.health()<=0.0 or b.health()<=0.0)
	if lan:
		lan.dismiss_leave_prompt()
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
	if winner >= 0:
		present_fighter_dialogue("victory",fighters[winner])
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
