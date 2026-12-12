extends Node2D
## Main menu, stage setup, match loop, combat resolution and HUD.
const Catalog = preload("res://scripts/catalog.gd")
const HeroCarousel = preload("res://scripts/hero_carousel.gd")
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
const ArenaWings = preload("res://scripts/arena_wings.gd")
const ResponsiveArena = preload("res://scripts/responsive_arena.gd")
var active_art_stage: Dictionary = {}
const StormRail = preload("res://scripts/storm_rail_platform.gd")
const STORM_RAIL_BACKGROUND := "res://extras/arena_lab/art/storm_observatory_motion.webp"
var storm_rail: StormRail
const ForestChain = preload("res://scripts/forest_chain_platform.gd")
const ForestSpan = preload("res://scripts/forest_chain_span.gd")
const FOREST_CHAIN_BACKGROUND := "res://assets/maps/forest_ruins_motion.webp"
var forest_chain: ForestChain
var forest_chain_right: ForestChain
var forest_visible_tick := 0
var storm_local_tick := 0
var storm_visible_tick := 0
var arena_wings: ArenaWings
var arena_feather: ArenaWings
const Marquee = preload("res://scripts/arena_marquee.gd")
const Ringside = preload("res://scripts/ringside_ui.gd")
const ArenaSwipe = preload("res://scripts/arena_swipe.gd")
const SetupBackdrop = preload("res://shaders/arena_marquee_backdrop.gdshader")
const ARENA_ACCENTS := {
	"neon":Color("#f17669"),"forest":Color("#77cf94"),"bazaar":Color("#ffb565"),
	"ferry_ghat":Color("#5bb3d8"),"storm_observatory":Color("#a394ff"),
}
var setup_decor: ColorRect
const ArenaEdgeFill = preload("res://shaders/arena_edge_fill.gdshader")
var mobile_size_button: Button
var mobile_opacity_button: Button
var mobile_hand_button: Button
var mobile_movement_button: Button
var mobile_joystick := false
var mobile_edit_overlay: Control
var mobile_settings_from_menu := false
var mobile_positions: Dictionary = {}
var mobile_button_styles: Dictionary = {}
var mobile_edit_hint: Label
var desktop_shortcuts: Control
var taught_finisher := false
var finisher_lesson: Tween
var fighter_hud_cards: Array[Control] = []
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
var regen_labels: Array[Label] = []
var finisher_labels: Array[Label] = []
var pick1: OptionButton
var pick2: OptionButton
var pickmap: OptionButton
var arena_pool: Array = Catalog.MAPS
var portrait1: TextureRect
var portrait2: TextureRect
var hero_preview_clock: Tween
var hero_preview_phase := 0.0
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
		arena_wings = ArenaWings.new()
		arena_wings.name = &"NativeArenaWings"
		arena_wings.hide()
		backdrop_layer.add_child(arena_wings)
		load_mobile_settings()
		get_viewport().size_changed.connect(update_mobile_layout)
		update_mobile_layout()
	else:
		get_viewport().size_changed.connect(update_arena_camera)
	fps_label = make_label("FPS --",16)
	fps_label.position = Vector2(1040,684)
	fps_label.size = Vector2(220,24)
	fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	fps_label.z_index = 100
	presentation_layer().add_child(fps_label)
	fps_label.hide()
	if catalog.initialize():
		arena_pool = catalog.maps_for_offline_lab(requests_arena_lab())
		if lan and (not Catalog.Manifest.matches(catalog.roster,Catalog.Manifest.IDS) or arena_pool.size()!=LanGame.Session.ARENA_COUNT):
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
			if get_tree().has_meta(&"smashfrnds_title_rect"):
				var title_rect: Rect2 = get_tree().get_meta(&"smashfrnds_title_rect")
				get_tree().remove_meta(&"smashfrnds_title_rect")
				if not finish_motion_reduced():
					_wipe_title(title_rect)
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
	if is_instance_valid(fighter_dialogue) and dialogue_preview_enabled() and not (lan and lan.is_lan_match()):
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

func update_arena_camera() -> void:
	var view := get_viewport().get_visible_rect().size
	if active_art_stage.has("world_frame"):
		get_viewport().canvas_transform = ResponsiveArena.camera(view,active_art_stage.world_frame,
			active_art_stage.play_frame,active_art_stage.image_rect)
	else:
		var origin := (view-VIEW)*0.5 if uses_touch_ui() else Vector2.ZERO
		get_viewport().canvas_transform = Transform2D(0.0,origin)

func update_mobile_layout() -> void:
	if not uses_touch_ui():
		return
	var visible_size := get_viewport().get_visible_rect().size
	var offset := (visible_size-VIEW)*0.5
	update_arena_camera()
	ui.offset = offset
	if is_instance_valid(mobile_backdrop):
		(mobile_backdrop.material as ShaderMaterial).set_shader_parameter("art_fraction",VIEW/visible_size.max(VIEW))
	if is_instance_valid(arena_wings):
		arena_wings.fit(visible_size)
	if is_instance_valid(arena_feather):
		arena_feather.fit(visible_size)
	var safe_area := Rect2(Vector2.ZERO,visible_size)
	if is_instance_valid(mobile_ui):
		safe_area = mobile_safe_area(visible_size)
		mobile_safe_rect = safe_area
		var fit := MobilePlatform.fit_ui_rect(VIEW,safe_area)
		mobile_ui.scale = fit.size / VIEW
		mobile_ui.offset = fit.position
		if is_instance_valid(setup_decor):
			setup_decor.position = -fit.position / mobile_ui.scale
			setup_decor.size = visible_size / mobile_ui.scale
		if reflow_picker.is_valid():
			reflow_picker.call(safe_area.size.x/maxf(mobile_ui.scale.x,0.001))
		if is_instance_valid(mobile_loading_cover):
			mobile_loading_cover.position = -offset
			mobile_loading_cover.size = visible_size
	if is_instance_valid(mobile_controls):
		var positions := mobile_controls.custom_positions if mobile_controls.editing else mobile_positions
		var styles := mobile_controls.button_styles if mobile_controls.editing else mobile_button_styles
		mobile_controls.configure(visible_size,mobile_size_index,mobile_opacity_index,mobile_mirrored,positions,safe_area,styles,mobile_joystick)

func mobile_settings_path() -> String:
	return MOBILE_SETTINGS_PATH

func load_mobile_settings() -> void:
	mobile_joystick = uses_touch_ui()
	var cfg := ConfigFile.new()
	if cfg.load(mobile_settings_path()) == OK:
		var saved_size: Variant = cfg.get_value("touch","size",1)
		var saved_opacity: Variant = cfg.get_value("touch","opacity",1)
		var saved_mirror: Variant = cfg.get_value("touch","mirrored",false)
		mobile_size_index = clampi(saved_size,0,2) if saved_size is int else 1
		mobile_opacity_index = clampi(saved_opacity,0,2) if saved_opacity is int else 1
		var stick: Variant = cfg.get_value("touch","joystick",mobile_joystick)
		if stick is bool:
			mobile_joystick = stick
		mobile_mirrored = saved_mirror if saved_mirror is bool else false
		mobile_positions = MobileControls.sanitize_positions(cfg.get_value("touch","positions",{}))
		mobile_button_styles = MobileControls.sanitize_styles(cfg.get_value("touch","button_styles",{}))

func change_mobile_setting(kind: String) -> void:
	match kind:
		"size": mobile_size_index = (mobile_size_index+1)%3
		"opacity": mobile_opacity_index = (mobile_opacity_index+1)%3
		"movement": mobile_joystick = not mobile_joystick
		"hand": mobile_mirrored = not mobile_mirrored
	save_mobile_settings()
	update_mobile_setting_labels()
	update_mobile_layout()

func save_mobile_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("touch","size",mobile_size_index)
	cfg.set_value("touch","opacity",mobile_opacity_index)
	cfg.set_value("touch","mirrored",mobile_mirrored)
	cfg.set_value("touch","joystick",mobile_joystick)
	cfg.set_value("touch","positions",mobile_positions)
	cfg.set_value("touch","button_styles",mobile_button_styles)
	if cfg.save(mobile_settings_path()) != OK:
		push_warning("Unable to save touch control preferences")

func update_mobile_setting_labels() -> void:
	if is_instance_valid(mobile_size_button):
		mobile_size_button.text = "DEFAULT SIZE: "+MobileControls.SIZE_NAMES[mobile_size_index]
	if is_instance_valid(mobile_opacity_button):
		mobile_opacity_button.text = "DEFAULT OPACITY: "+MobileControls.OPACITY_NAMES[mobile_opacity_index]
	if is_instance_valid(mobile_movement_button):
		mobile_movement_button.text = "MOVE: "+("JOYSTICK" if mobile_joystick else "BUTTONS")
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
	rule(card,Rect2(1,1,634,3),Color("a1754f"))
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
	var p := panel(overlay,Rect2(337,95,606,530),Color("0c1722"))
	text_at(p,"TOUCH CONTROLS",Vector2(34,27),33)
	muted_at(p,"SPECIAL: tap Block → Dodge → Light",Vector2(36,68),19)
	muted_at(p,"FINISH unlocks after taking 60 damage from hits.",Vector2(36,91),16)
	mobile_size_button = button_at(p,"",Rect2(34,120,538,52),change_mobile_setting.bind("size"))
	mobile_opacity_button = button_at(p,"",Rect2(34,180,538,52),change_mobile_setting.bind("opacity"))
	mobile_hand_button = button_at(p,"",Rect2(34,240,538,52),change_mobile_setting.bind("hand"))
	mobile_movement_button = button_at(p,"",Rect2(34,300,538,52),change_mobile_setting.bind("movement"))
	var edit := button_at(p,"EDIT TOUCH LAYOUT",Rect2(34,366,538,64),begin_mobile_layout_edit)
	edit.name = &"MenuEditTouchLayout"
	style_button(edit,true)
	var done := button_at(p,"BACK",Rect2(34,442,538,56),close_menu_touch_settings)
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
	var p1 := {"left":KEY_A,"right":KEY_D,"jump":KEY_W,"down":KEY_S,"light":KEY_F,"heavy":KEY_G,"block":KEY_H,"dodge":KEY_R,"finisher":KEY_T,"regen":KEY_Y}
	var p2 := {"left":KEY_LEFT,"right":KEY_RIGHT,"jump":KEY_UP,"down":KEY_DOWN,"light":KEY_J,"heavy":KEY_K,"block":KEY_L,"dodge":KEY_U,"finisher":KEY_O,"regen":KEY_I}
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

# Cycle options in place instead of opening a native popup over Start Match.
func picker_option_cycle(parent: Control,selector: OptionButton,node_name: StringName) -> Button:
	var action := button_at(parent,selector.get_item_text(selector.selected).replace(": ","\n")+"  ›",selector.get_rect(),func():
		var index := (selector.selected+1)%selector.item_count
		selector.select(index)
		selector.item_selected.emit(index))
	action.name = node_name
	action.disabled = selector.disabled
	action.tooltip_text = selector.tooltip_text
	action.add_theme_font_override("font",Marquee.DISPLAY)
	action.add_theme_font_size_override("font_size",28)
	action.add_theme_color_override("font_disabled_color",Color("a5b0bb"))
	action.add_theme_stylebox_override("normal",ui_style(Color("132a37"),Color("49717a")))
	rule(action,Rect2(0,12,4,66),Ringside.AQUA if not selector.disabled else Color("526575"))
	selector.hide()
	selector.item_selected.connect(func(index: int):
		action.text = selector.get_item_text(index).replace(": ","\n")+"  ›")
	return action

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
	stop_hero_previews()
	storm_rail = null
	forest_chain = null
	forest_chain_right = null
	forest_visible_tick = 0
	storm_local_tick = 0
	storm_visible_tick = 0
	if not active_art_stage.is_empty():
		active_art_stage.clear()
		update_arena_camera()
	if is_instance_valid(arena_wings):
		arena_wings.hide()
	if is_instance_valid(mobile_backdrop):
		mobile_backdrop.show()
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
	setup_decor = null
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
	finisher_labels.clear()
	regen_labels.clear()
	recovery_active = false
	finish_banner = null
	guide_open = false
	guide_button = null
	guide_left = null
	guide_right = null

# Carry the actual launch crop across the scene cut, in viewport space.
# The transient plate never takes focus or intercepts a setup tap.
func _wipe_title(rect: Rect2) -> void:
	var layer := CanvasLayer.new()
	layer.name = &"TitleHandoff"
	layer.layer = presentation_layer().layer + 1
	menu.add_child(layer)
	var mask := Control.new()
	mask.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mask.clip_contents = true
	mask.size = get_viewport().get_visible_rect().size
	layer.add_child(mask)
	var plate := TextureRect.new()
	plate.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	plate.texture = load(LOADING_ART)
	plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	plate.position = rect.position
	plate.size = rect.size
	mask.add_child(plate)
	var edge := ColorRect.new()
	edge.color = ACCENT
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mask.add_child(edge)
	edge.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	edge.offset_left = -5
	var wipe := layer.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	wipe.tween_property(mask,"size:x",0.0,0.22)
	wipe.tween_callback(layer.queue_free)

func show_match_setup() -> void:
	clear_match()
	menu = screen()
	menu.name = &"ModeMapSetup"
	setup_decor = ColorRect.new()
	setup_decor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.add_child(setup_decor)
	var lighting := ShaderMaterial.new()
	lighting.shader = SetupBackdrop
	setup_decor.material = lighting
	if uses_touch_ui():
		update_mobile_layout()
	else:
		setup_decor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	var card := panel(menu,Rect2(84,74,1112,572),Color(0.041,0.056,0.077,0.94))
	# Phone UI already lives in a fitted 1280x720 safe-area layer.
	if uses_touch_ui():
		card.pivot_offset = card.size*0.5
		card.scale = Vector2.ONE*1.125
	var trim := rule(card,Rect2(1,1,1110,3),Color("a1754f"))
	rule(card,Rect2(36,36,5,39),Color("b68956"))
	var audio := button_at(card,"AUDIO",Rect2(520,26,152,78),open_audio_settings.bind(menu))
	audio.name = &"SetupAudioSettings"
	audio.tooltip_text = "" if uses_touch_ui() else "Audio settings"
	Marquee.glyph(audio,Marquee.GEAR)
	if uses_touch_ui():
		var setup_controls := button_at(card,"CONTROLS",Rect2(688,26,222,78),show_menu_touch_settings)
		setup_controls.name = &"MenuTouchSettings"
		setup_controls.add_theme_font_size_override("font_size",22)
		setup_controls.add_theme_color_override("font_color",Ringside.AQUA)
		audio.add_theme_font_size_override("font_size",22)
	if runtime_platform() != "iOS":
		var setup_exit := button_at(card,"Exit",Rect2(926,26,150,78),func(): get_tree().quit())
		setup_exit.name = &"ExitApp"
		setup_exit.tooltip_text = "" if uses_touch_ui() else "Close SmashFrnds"
		Marquee.glyph(setup_exit,Marquee.CLOSE)
		setup_exit.add_theme_stylebox_override("hover",ui_style(Color("493137"),Color("d58f77")))

	var title := text_at(card,"MATCH SETUP",Vector2(54,21),58)
	Marquee.title(title,58)
	Ringside.mount(card,Ringside.Cut.HEADER,1)
	title.add_theme_color_override("font_color",Color("f4daab"))
	muted_at(card,"01  /  MODE & ARENA",Vector2(56,86),19)
	rule(card,Rect2(36,126,1040,1),Color("4b605f"))
	var preview_plate := panel(card,Rect2(490,139,598,424),Color("182831"))
	var swipe := ArenaSwipe.new()
	swipe.name = &"SetupArenaSwipe"
	swipe.position = Vector2(1,1)
	swipe.size = Vector2(596,335)
	swipe.clip_contents = true
	swipe.mouse_default_cursor_shape = Control.CURSOR_DRAG
	swipe.tooltip_text = "" if uses_touch_ui() else "Drag or swipe horizontally to browse arenas"
	preview_plate.add_child(swipe)
	var thumb := texture_at(swipe,Rect2(Vector2.ZERO,swipe.size))
	thumb.name = &"SetupArenaPreview"
	var horizon := rule(preview_plate,Rect2(1,336,596,2),Color("a1754f"))
	var selected_stage := text_at(preview_plate,"",Vector2(109,342),33)
	Marquee.title(selected_stage,33)
	selected_stage.add_theme_color_override("font_color",Color("f5ddb6"))
	var counter := muted_at(preview_plate,"",Vector2(111,382),21)
	counter.name = &"SetupArenaCounter"
	var hint := muted_at(preview_plate,"SWIPE OR TAP" if uses_touch_ui() else "DRAG OR TAP",Vector2(287,382),20)
	hint.size.x = 198
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint.add_theme_color_override("font_color",Color("d2dde2"))

	muted_at(card,"GAME MODE",Vector2(36,151),20)
	var modes: Array = ["Player vs CPU"] if uses_touch_ui() else ["Player vs CPU","Local 1 vs 1"]
	var wifi_index := -1
	if lan:
		wifi_index = modes.size()
		modes.append("Same Wi-Fi (1 vs 1)")
	var initial_mode: int = wifi_index if guided_wi_fi and lan else selection[0]
	# Keep the same selection models for match setup, network config and automation;
	# only the dedicated choices are visible and focusable.
	var setup_mode := option_at(card,Rect2(0,0,12,12),modes,initial_mode)
	setup_mode.name = &"SetupMode"
	setup_mode.hide()
	var maps: Array = []
	for stage in arena_pool:
		maps.append(stage["name"])
	var setup_map := option_at(card,Rect2(0,0,12,12),maps,selection[3])
	setup_map.name = &"SetupArena"
	setup_map.hide()

	var mode_group := ButtonGroup.new()
	var mode_choices: Array[Button] = []
	var mode_selected := ui_style(Color("12515a"),Ringside.AQUA)
	mode_selected.set_border_width_all(2)
	var mode_holder := Control.new()
	mode_holder.name = &"SetupModeChoices"
	mode_holder.position = Vector2(36,184)
	mode_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(mode_holder)
	for index in range(modes.size()):
		var choose := button_at(mode_holder,modes[index],Rect2(0,92*index,432,80) if uses_touch_ui() else Rect2(0,66*index,432,58),func():
			if setup_mode.selected != index:
				battle_audio.play_ui(&"focus")
			setup_mode.select(index)
			setup_mode.item_selected.emit(index))
		choose.name = StringName("SetupModeChoice%d" % index)
		choose.toggle_mode = true
		choose.button_group = mode_group
		choose.add_theme_font_size_override("font_size",26 if uses_touch_ui() else 22)
		choose.add_theme_stylebox_override("pressed",mode_selected)
		choose.add_theme_stylebox_override("hover_pressed",mode_selected)
		mode_choices.append(choose)
	var mark_mode := func(index: int):
		for j in range(mode_choices.size()):
			mode_choices[j].set_pressed_no_signal(index == j)
			mode_choices[j].text = ("✓  " if index == j else "") + str(modes[j])
	setup_mode.item_selected.connect(mark_mode)
	mark_mode.call(setup_mode.selected)

	var animation := [null]
	var direction := [0]
	var preview := func(index: int):
		var stage: Dictionary = arena_pool[index]
		thumb.texture = Catalog.map_preview_texture(stage)
		selected_stage.text = maps[index]
		counter.text = "%02d / %02d" % [index+1,maps.size()]
		var tone: Color = ARENA_ACCENTS.get(stage["id"],Color("eeb674"))
		lighting.set_shader_parameter("arena_accent",tone)
		trim.color = tone
		horizon.color = tone
		if is_instance_valid(animation[0]):
			animation[0].kill()
		thumb.position.x = 0.0
		thumb.modulate.a = 1.0
		if direction[0] != 0 and DisplayServer.get_name() != "headless":
			thumb.position.x = 14.0 * direction[0]
			thumb.modulate.a = 0.72
			var slide := thumb.create_tween().set_parallel(true)
			slide.tween_property(thumb,"position:x",0.0,0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			slide.tween_property(thumb,"modulate:a",1.0,0.14)
			animation[0] = slide
		direction[0] = 0
	setup_map.item_selected.connect(preview)
	var advance := func(step: int):
		battle_audio.play_ui(&"focus")
		direction[0] = step
		var index := posmod(setup_map.selected+step,maps.size())
		setup_map.select(index)
		setup_map.item_selected.emit(index)
	swipe.swiped.connect(advance)
	var previous := button_at(preview_plate,"",Rect2(5,342,91,76),advance.bind(-1))
	previous.name = &"SetupPreviousArena"
	previous.tooltip_text = "" if uses_touch_ui() else "Previous arena"
	Marquee.glyph(previous,Marquee.BACK,true)
	var next := button_at(preview_plate,"",Rect2(502,342,91,76),advance.bind(1))
	next.name = &"SetupNextArena"
	next.tooltip_text = "" if uses_touch_ui() else "Next arena"
	Marquee.glyph(next,Marquee.NEXT,true)
	for arrow in [previous,next]:
		arrow.add_theme_constant_override("icon_max_width",42)
		arrow.add_theme_stylebox_override("normal",ui_style(Color("123740"),Ringside.AQUA))
	preview.call(setup_map.selected)

	if uses_touch_ui():
		muted_at(card,"Tap CONTROLS to move or resize buttons.",Vector2(37,369),19)
	muted_at(card,"NEXT  /  CHOOSE YOUR FIGHTERS",Vector2(38,412),21)
	var ready := button_at(card,"READY  ›",Rect2(36,454,432,98),func():
		battle_audio.play_ui(&"confirm")
		guided_wi_fi = wifi_index >= 0 and setup_mode.selected == wifi_index
		selection[0] = 0 if guided_wi_fi else setup_mode.selected
		selection[3] = setup_map.selected
		show_menu()
		if OS.has_feature("android"):
			print("SMASHFRNDS_ANDROID_MENU_READY"))
	ready.name = &"SetupReady"
	Marquee.action(ready,37)
	for i in range(mode_choices.size()):
		var choice := mode_choices[i]
		choice.focus_neighbor_bottom = choice.get_path_to(mode_choices[i+1] if i+1 < mode_choices.size() else ready)
		choice.focus_neighbor_right = choice.get_path_to(previous)
	ready.focus_neighbor_right = ready.get_path_to(previous)
	ready.focus_neighbor_top = ready.get_path_to(mode_choices.back())
	previous.focus_neighbor_left = previous.get_path_to(ready)
	previous.focus_neighbor_right = previous.get_path_to(next)
	next.focus_neighbor_left = next.get_path_to(previous)
	if not uses_touch_ui():
		mode_choices[setup_mode.selected].grab_focus()

func show_menu() -> void:
	if arcade:
		arcade.exit_to_main()
	if lan:
		lan.clear_connection()
	clear_match()
	menu = screen()
	# Face-off: a single painted arena under both fighters; only the backdrop
	# expands past the safe rectangle and the hit targets stay inside it.
	setup_decor = ColorRect.new()
	setup_decor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	menu.add_child(setup_decor)
	if not is_instance_valid(mobile_ui):
		setup_decor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stage_preview = texture_at(setup_decor,Rect2())
	stage_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	stage_preview.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var scrim := rule(setup_decor,Rect2(),Color("07112255"))
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shell := panel(menu,Rect2(0,0,1280,720),Color.TRANSPARENT)
	shell.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	shell.name = &"PickerShell"
	rule(shell,Rect2(-1024,-768,3400,848),Color("071323ef"))
	rule(shell,Rect2(-1024,443,3400,990),Color("071323f4"))
	rule(shell,Rect2(-1024,443,3400,3),Color("ffbf57"))
	var picker_title := text_at(shell,"HERO SELECT",Vector2(28,12),44)
	Marquee.title(picker_title,44)
	var audio := button_at(shell,"AUDIO",Rect2(778,5,140,70),open_audio_settings.bind(menu))
	audio.name = &"MenuAudioSettings"
	audio.tooltip_text = "Audio settings"
	Marquee.glyph(audio,Marquee.GEAR)
	var show_exit := runtime_platform() != "iOS"
	if uses_touch_ui():
		var controls := button_at(shell,"CONTROLS",Rect2(930,5,188,70),show_menu_touch_settings)
		controls.name = &"MenuTouchSettings"
		controls.add_theme_color_override("font_color",Ringside.AQUA)
		controls.add_theme_font_size_override("font_size",23)
		controls.tooltip_text = "Set up and test your touch controls before playing"
	var poster := Control.new()
	shell.add_child(poster)
	poster.size = Vector2(1280,443)
	poster.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var p1_color := Color("43f3ed")
	var p2_color := Color("ff8467")
	portrait1 = texture_at(poster,Rect2(149,84,384,292))
	portrait2 = texture_at(poster,Rect2(747,84,384,292))
	portrait2.flip_h = true
	var vs := text_at(poster,"VS",Vector2(545,165),90)
	Marquee.title(vs,90)
	vs.size.x = 190
	vs.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vs.add_theme_color_override("font_color",Color("ffdc94"))
	vs.add_theme_constant_override("outline_size",10)
	var plates: Array[Panel] = []
	var tags: Array[Label] = []
	for i in 2:
		var plate := panel(poster,Rect2(158 if i==0 else 756,362,366,70),Color("061322ed"))
		var edge := p1_color if i==0 else p2_color
		var style := ui_style(Color("061322ed"),edge)
		style.skew.x = -0.14
		style.set_corner_radius_all(0)
		style.set_border_width_all(0)
		style.border_width_top = 4
		plate.add_theme_stylebox_override("panel",style)
		plates.append(plate)
		var tag := text_at(plate,"",Vector2(6,2),22)
		Marquee.title(tag,22)
		tag.size.x = 126
		tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tag.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		tag.size.y = 40
		tags.append(tag)
		var fighter_name := text_at(plate,"",Vector2(132,0),34)
		Marquee.title(fighter_name,34)
		fighter_name.add_theme_color_override("font_color",edge)
		var role := text_at(plate,"",Vector2(6,37),23)
		role.add_theme_font_size_override("font_size",22)
		role.size.x = 354
		role.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		if i==0:
			fighter_name1 = fighter_name
			fighter_role1 = role
		else:
			fighter_name2 = fighter_name
			fighter_role2 = role
	var story := panel(poster,Rect2(208,141,864,174),Color("091622fc"))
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
	story_copy.size = Vector2(623,75)
	story_copy.clip_text = true
	story.z_index = 4
	story_copy.size.y = 165
	story_copy.add_theme_font_size_override("font_size",24)
	story_slot.add_theme_font_size_override("font_size",18)
	story.hide()
	var about := button_at(shell,"+ STORY",Rect2(738,454,190,76),func(): story.visible = not story.visible)
	about.name = &"ToggleFighterStory"
	about.add_theme_font_size_override("font_size",23)
	about.add_theme_color_override("font_color",Ringside.AQUA)
	story.visibility_changed.connect(func():
		about.text = "− STORY" if story.visible else "+ STORY")
	var update_story := func(fighter: Dictionary, side: int):
		for i in 2:
			var who := ("P1" if i==0 else "P2") if guided_wi_fi or mode.selected!=0 else ("YOU" if i==0 else "CPU")
			tags[i].text = ("▶  " if i==side else "")+who
			tags[i].add_theme_color_override("font_color",ACCENT if i==side else PAPER)
		story_slot.text = "P1  /  STORY" if side == 0 else ("OPPONENT" if uses_touch_ui() else "OPPONENT  /  STORY")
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

	var setup := Control.new()
	setup.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shell.add_child(setup)
	setup.size = Vector2(1280,80)
	if uses_touch_ui():
		selection[0] = 0
	mode = option_at(setup,Rect2(260,6,222,68),["Player vs CPU"] if uses_touch_ui() else ["Player vs CPU","Local 1 vs 1"],selection[0])
	var map_names: Array = []
	for stage in arena_pool:
		map_names.append(stage["name"])
	pickmap = option_at(setup,Rect2(490,6,277,68),map_names,selection[3])
	if guided_setup:
		mode.hide()
		pickmap.hide()
		var summary := ("WI-FI 1V1" if guided_wi_fi else ("VS CPU" if mode.selected==0 else "LOCAL 1V1"))+"   /   "+pickmap.get_item_text(pickmap.selected)
		var change := button_at(setup,summary,Rect2(264,5,502,70),func():
			battle_audio.play_ui(&"cancel")
			selection = [mode.selected,pick1.selected,pick2.selected,pickmap.selected]
			show_match_setup())
		change.name = &"ChangeMatchSetup"
		change.add_theme_font_override("font",Marquee.DISPLAY)
		change.add_theme_font_size_override("font_size",27)
		change.tooltip_text = "Change game mode or arena"
		Marquee.glyph(change,Marquee.BACK)
	var details := panel(shell,Rect2(491,90,298,337),Color("071322f8"))
	details.name = &"MatchOptionsDetails"
	details.z_index = 5
	var drawer_title := text_at(details,"MATCH OPTIONS",Vector2(13,6),26)
	Marquee.title(drawer_title,26)
	drawer_title.add_theme_color_override("font_color",Color("ffdfa9"))
	var cpu_labels: Array = []
	for level in CpuDifficulty.NAMES:
		cpu_labels.append("CPU: " + level)
	cpu_difficulty_option = option_at(details,Rect2(13,42,272,90),cpu_labels,cpu_difficulty)
	cpu_difficulty_option.disabled = guided_wi_fi or mode.selected != 0
	cpu_difficulty_option.item_selected.connect(func(index: int): cpu_difficulty = index)
	mode.item_selected.connect(func(index: int): cpu_difficulty_option.disabled = guided_wi_fi or index != 0)
	var graphics_labels: Array = []
	for preset in Graphics.NAMES:
		graphics_labels.append("Graphics: " + preset)
	quality_option = option_at(details,Rect2(13,139,272,90),graphics_labels,Graphics.preset)
	quality_option.item_selected.connect(set_graphics_quality)
	quality_option.tooltip_text = "Performance: lighter effects. Balanced: default. High: full effects. F4 shows FPS."
	var recovery_option := option_at(details,Rect2(13,236,272,90),["Heal: Off","Heal: Heavy hits"],int(recovery_enabled))
	recovery_option.name = &"OfflineRecoveryOption"
	recovery_option.tooltip_text = "A clean heavy hit restores up to 8 HP, then recharges for 18 seconds. In Wi-Fi, the host sets this rule for both players."
	recovery_option.item_selected.connect(func(index: int): recovery_enabled = index == 1)
	var cpu_cycle := picker_option_cycle(details,cpu_difficulty_option,&"CPUDifficultyCycle")
	var graphics_cycle := picker_option_cycle(details,quality_option,&"GraphicsQualityCycle")
	picker_option_cycle(details,recovery_option,&"RecoveryCycle")
	mode.item_selected.connect(func(_index: int): cpu_cycle.disabled = cpu_difficulty_option.disabled)
	details.hide()
	var settings_toggle := button_at(shell,"+ MATCH OPTIONS",Rect2(940,454,318,76),func(): details.visible = not details.visible)
	settings_toggle.name = &"MatchOptionsToggle"
	settings_toggle.pressed.connect(func():
		if details.visible and not uses_touch_ui():
			(graphics_cycle if cpu_cycle.disabled else cpu_cycle).grab_focus())
	settings_toggle.add_theme_color_override("font_color",Ringside.AQUA)
	settings_toggle.add_theme_font_size_override("font_size",23)
	details.visibility_changed.connect(func():
		if details.visible:
			story.hide()
		settings_toggle.text = "DONE" if details.visible else "+ MATCH OPTIONS")
	about.pressed.connect(func(): details.hide())
	pick1.item_selected.connect(refresh_previews)
	pick2.item_selected.connect(refresh_previews)
	pickmap.item_selected.connect(refresh_previews)
	refresh_previews(0)
	# Device pixel counts aren't a proxy for touch target size on high-DPI phones.
	var compact_roster := uses_touch_ui() and get_window().size.y <= 420
	var fight_caption := "WI-FI LOBBY" if guided_wi_fi else ("START MATCH" if guided_setup else "FIGHT")
	var fight := button_at(shell,fight_caption,Rect2(940,549,318,102) if guided_setup else Rect2(940,549,318,80),func():
		battle_audio.play_ui(&"confirm")
		start_selected())
	fight.name = &"FightAction"
	Marquee.action(fight,35 if compact_roster else 31)
	var speech := preload("res://scripts/selection_bubble.gd").new()
	speech.attach(vs,fighter_dialogue)
	about.pressed.connect(speech.cancel)
	settings_toggle.pressed.connect(speech.cancel)
	_add_shared_roster(shell,fight,update_story,compact_roster,speech)
	if lan and not guided_setup:
		lan.add_menu_button(shell)
	if arcade:
		arcade.add_menu_button(shell)
	var rules := muted_at(shell,"100 HP   /   3 minutes   /   Falls cost 25 HP",Vector2(24,671),22)
	rules.name = &"HeroMatchRules"
	if compact_roster:
		rules.hide()
		drawer_title.text = "100 HP  /  3 MIN  /  FALL −25"
		Marquee.title(drawer_title,24)
		var rail := shell.get_node("SharedRoster") as HeroCarousel
		rail.position.y += 24
		fight.position.y += 24
		for utility in [about,settings_toggle,rail.get_node("EditPlayerOne"),rail.get_node("EditOpponent")]:
			utility.size.y = 102
			utility.add_theme_font_size_override("font_size",29)
		for slot in ["EditPlayerOne","EditOpponent"]:
			rail.get_node(slot).position.y -= 24
	Marquee.title(rules,22)
	rules.add_theme_color_override("font_color",Color("ffe5b8"))
	show_taal_lab_button(shell)
	if show_exit:
		var exit := button_at(shell,"Exit",Rect2(1130,5,128,70),func(): get_tree().quit())
		exit.name = &"ExitApp"
		Marquee.glyph(exit,Marquee.CLOSE)
		exit.add_theme_stylebox_override("hover",ui_style(Color("493137"),Color("d58f77")))
		exit.tooltip_text = "Exit SmashFrnds"

	if uses_touch_ui():
		var bench := shell.get_node("SharedRoster") as HeroCarousel
		reflow_picker = func(safe_width: float):
			var extra := clampf(safe_width-VIEW.x,0.0,300.0)
			shell.position.x = -extra*0.5
			shell.size.x = 1280.0+extra
			audio.position.x = 778.0+extra
			shell.get_node("MenuTouchSettings").position.x = 930.0+extra
			if show_exit:
				shell.get_node("ExitApp").position.x = 1130.0+extra
			if guided_setup:
				setup.get_node("ChangeMatchSetup").size.x = 502.0+extra
			about.position.x = 738.0+extra
			settings_toggle.position.x = 940.0+extra
			fight.position.x = 940.0+extra
			portrait1.position.x = 149+extra*0.23
			portrait2.position.x = 747+extra*0.77
			plates[0].position.x = 158+extra*0.23
			plates[1].position.x = 756+extra*0.77
			vs.position.x = 545+extra*0.5
			story.position.x = 208+extra*0.5
			details.position.x = 491+extra*0.5
			bench.get_node("NextFighter").position.x = 904+extra-bench.get_node("NextFighter").size.x
			bench.get_node("CarouselStatus").size.x = 323.0+extra
			bench.present(bench.active_index,904+extra)
		update_mobile_layout()
	start_hero_previews()

func fighter_card_style(accent: Color,featured: bool = false) -> StyleBoxFlat:
	var style := ui_style(Color("233446") if featured else Color("182530"),ACCENT if featured else accent.darkened(0.52))
	style.skew = Vector2(-0.056,0)
	style.set_corner_radius_all(0)
	style.set_border_width_all(2 if featured else 1)
	return style

# One continuous track edits either slot; hidden selectors still serve LAN and match start.
# Windows onto the live 512-square masters, not extra baked assets. Keep the
# wider shield, braid, drum strap and hat compositions distinct at thumb size.
const ROSTER_WINDOWS := {
	"nuri": Rect2(139,61,304,146),
	"kiln": Rect2(178,123,304,146),
	"jori": Rect2(119,18,316,152),
	"blaze": Rect2(158,35,241,116),
	"meilin": Rect2(163,32,243,117),
	"aegis": Rect2(93,57,350,169),
	"dune": Rect2(133,56,289,139),
	"titan": Rect2(148,55,251,121),
	"nyx": Rect2(162,62,298,144),
	"volt": Rect2(120,51,308,149),
	"frost": Rect2(130,47,259,125),
	"thorn": Rect2(125,57,242,117),
	"shade": Rect2(154,86,220,106),
	"taal": Rect2(143,33,273,132),
	"rivet": Rect2(126,43,304,146),
	"kheya": Rect2(156,12,304,146),
	"orrik": Rect2(87,14,342,164),
	"benu": Rect2(113,8,304,146),
	"ghum": Rect2(134,51,304,146),
	"pivvi": Rect2(144,25,304,146)
}

func roster_thumbnail(fighter: Dictionary) -> Texture2D:
	var source := roster_portrait(fighter)
	var id := str(fighter["id"])
	if not source or not ROSTER_WINDOWS.has(id):
		return source
	var framed := AtlasTexture.new()
	framed.atlas = source
	var crop: Rect2 = ROSTER_WINDOWS[id]
	var fit := source.get_size()/512.0
	framed.region = Rect2(crop.position*fit,crop.size*fit)
	framed.filter_clip = true
	return framed

func _add_shared_roster(shell: Control,fight: Button,update_story: Callable,_compact_roster: bool,speech: Panel) -> void:
	var bench := HeroCarousel.new()
	bench.name = &"SharedRoster"
	bench.compact = _compact_roster
	bench.position = Vector2(24,491)
	bench.size = Vector2(904,162)
	bench.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shell.add_child(bench)
	var editing := [0]
	var tabs: Array[Button] = []
	var owners: Array[Label] = []
	var status := muted_at(bench,"",Vector2(386,-19),22)
	status.name = &"CarouselStatus"
	status.size.x = 323.0
	Marquee.title(status,28 if uses_touch_ui() else 23)
	if uses_touch_ui():
		status.add_theme_color_override("font_color", Color("fff0ce"))
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var synchronized := func(animate: bool):
		var active := pick1 if editing[0]==0 else pick2
		update_story.call(catalog.roster[active.selected],editing[0])
		status.text = "%02d of %02d   /   %s" % [active.selected+1,bench.cards.size(),"SWIPE OR TAP" if uses_touch_ui() else "DRAG OR TAP"]
		status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bench.present(active.selected,bench.size.x,animate)
		if OS.has_feature("android") and (OS.has_feature("android_ui_qa") or "--smashfrnds-carousel-qa" in OS.get_cmdline_user_args()):
			print("SMASHFRNDS_ANDROID_HERO_CAROUSEL slot=%d index=%d count=%d fighter=%s" % [editing[0]+1,active.selected,bench.cards.size(),catalog.roster[active.selected]["id"]])
		var active_card := bench.cards[active.selected]
		fight.focus_neighbor_left = fight.get_path_to(active_card)
		for i in range(tabs.size()):
			tabs[i].set_pressed_no_signal(i==editing[0])
			tabs[i].focus_neighbor_bottom = tabs[i].get_path_to(active_card)
		for i in range(bench.cards.size()):
			var tile := bench.cards[i]
			tile.set_pressed_no_signal(i==active.selected)
			tile.focus_neighbor_top = tile.get_path_to(tabs[editing[0]])
			var left := bench.cards[posmod(i-1,bench.cards.size())]
			var right := bench.cards[posmod(i+1,bench.cards.size())]
			tile.focus_neighbor_left = tile.get_path_to(left if left.visible else bench.get_node("PreviousFighter"))
			tile.focus_neighbor_right = tile.get_path_to(right if right.visible else bench.get_node("NextFighter"))
			owners[i].text = (tabs[0].text+"+"+tabs[1].text if i==pick2.selected else tabs[0].text) if i==pick1.selected else (tabs[1].text if i==pick2.selected else "")
			owners[i].add_theme_color_override("font_color",Color("ffddbe") if owners[i].text==tabs[1].text else Color("c6ffff"))
	var choose := func(index: int,settle := false):
		var active := pick1 if editing[0]==0 else pick2
		var next_index := posmod(index,bench.cards.size())
		shell.find_child("FighterStory",true,false).hide()
		shell.find_child("MatchOptionsDetails",true,false).hide()
		speech.request(catalog.roster[next_index],editing[0],settle)
		if active.selected==next_index:
			bench.cards[next_index].set_pressed_no_signal(true)
			return
		var previous_card := bench.cards[active.selected]
		var selected_by_key := get_viewport().gui_get_focus_owner() in bench.cards
		active.select(next_index)
		battle_audio.play_ui(&"focus")
		refresh_previews(0)
		synchronized.call(true)
		if selected_by_key and not uses_touch_ui() and previous_card != bench.cards[next_index]:
			bench.cards[next_index].grab_focus()

	var change_slot := func(slot: int):
		speech.cancel()
		editing[0] = slot
		synchronized.call(true)
	tabs.assign([
		button_at(bench,"P1  •  PLAYER ONE",Rect2(0,-37,180,76),change_slot.bind(0)),
		button_at(bench,"P2  •  OPPONENT",Rect2(192,-37,180,76),change_slot.bind(1))])
	tabs[0].name = &"EditPlayerOne"
	tabs[1].name = &"EditOpponent"
	var tab_style := ui_style(Color("4b3d2d"),ACCENT)
	tab_style.set_border_width_all(2)
	for tab in tabs:
		tab.toggle_mode = true
		tab.add_theme_font_override("font",Marquee.DISPLAY)
		tab.add_theme_font_size_override("font_size",26)
		tab.text = ("P1" if tab==tabs[0] else "P2") if guided_wi_fi or mode.selected!=0 else ("YOU" if tab==tabs[0] else "CPU")
		var active_tab := tab_style.duplicate() as StyleBoxFlat
		active_tab.bg_color = Color("074241") if tab==tabs[0] else Color("5a1d17")
		active_tab.border_color = Ringside.AQUA if tab==tabs[0] else Ringside.RED
		tab.add_theme_stylebox_override("pressed",active_tab)
		tab.add_theme_stylebox_override("hover_pressed",active_tab)
	tabs[0].focus_neighbor_right = tabs[0].get_path_to(tabs[1])
	tabs[1].focus_neighbor_left = tabs[1].get_path_to(tabs[0])
	mode.item_selected.connect(func(_index:int):
		for i in 2:
			tabs[i].text = ("P1" if i==0 else "P2") if guided_wi_fi or mode.selected!=0 else ("YOU" if i==0 else "CPU")
		synchronized.call(false))
	var step := func(direction: int):
		var active := pick1 if editing[0]==0 else pick2
		choose.call(active.selected+direction)
	bench.step_requested.connect(func(direction: int):
		var active := pick1 if editing[0]==0 else pick2
		choose.call(active.selected+direction,true))
	bench.fighter_selected.connect(choose)
	var previous := button_at(bench,"‹",Rect2(0,59,72,98),step.bind(-1))
	var next := button_at(bench,"›",Rect2(832,59,72,98),step.bind(1))
	previous.name = &"PreviousFighter"
	next.name = &"NextFighter"
	previous.tooltip_text = "Previous fighter"
	next.tooltip_text = "Next fighter"
	Marquee.glyph(previous,Marquee.BACK,true)
	Marquee.glyph(next,Marquee.NEXT,true)
	for arrow in [previous,next]:
		if bench.compact:
			arrow.position.y = 56
			arrow.size = Vector2(102,103)
		arrow.add_theme_constant_override("icon_max_width",42)
		arrow.add_theme_stylebox_override("normal",ui_style(Color("123740"),Ringside.AQUA))
	for arrow in [previous,next]:
		arrow.add_theme_font_size_override("font_size",38)
		arrow.focus_neighbor_top = arrow.get_path_to(tabs[0])
		arrow.focus_neighbor_bottom = arrow.get_path_to(fight)
	for i in range(catalog.roster.size()):
		var fighter: Dictionary = catalog.roster[i]
		var fighter_name := str(fighter["name"])
		var accent := Color(str(fighter["combat"]["tint"]))
		var tile := button_at(bench,"",Rect2(100,62,160,96),choose.bind(i))
		tile.name = StringName("Roster%d" % i)
		tile.tooltip_text = fighter_name
		tile.toggle_mode = true
		var active := fighter_card_style(accent,true)
		tile.add_theme_stylebox_override("normal",fighter_card_style(accent))
		tile.add_theme_stylebox_override("hover",fighter_card_style(accent,true))
		tile.add_theme_stylebox_override("pressed",active)
		tile.add_theme_stylebox_override("hover_pressed",active)
		var portrait := texture_at(tile,Rect2(6,4,148,69),roster_thumbnail(fighter))
		portrait.name = &"CardPortrait"
		# An ink wash behind the transparent portrait separates dark
		# silhouettes from the button, while leaving player markers readable.
		var wash := ColorRect.new()
		wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wash.show_behind_parent = true
		wash.color = accent.lerp(Color("a8dcde"),0.35).darkened(0.48)
		portrait.add_child(wash)
		wash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var trim := rule(tile,Rect2(8,0,144,2),accent)
		trim.name = &"CardTrim"
		var caption := text_at(tile,fighter_name.to_upper(),Vector2(2,72),17)
		if bench.compact:
			caption.add_theme_font_size_override("font_size",22)
		else:
			Marquee.title(caption,23 if uses_touch_ui() else 19)
		caption.name = &"CardName"
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var owner_tag := text_at(tile,"",Vector2(8,1),15)
		Marquee.title(owner_tag,20)
		owner_tag.add_theme_constant_override("outline_size",5)
		owner_tag.add_theme_color_override("font_outline_color",Color("050d1a"))
		owners.append(owner_tag)
		tile.focus_neighbor_bottom = tile.get_path_to(fight)
		bench.cards.append(tile)
	synchronized.call(false)
	if not uses_touch_ui():
		tabs[0].grab_focus()

func update_idle_portrait(portrait: TextureRect, fighter: Dictionary) -> void:
	var id := str(fighter["id"])
	if portrait.get_meta(&"fighter_id","") == id:
		return # Map/other-slot changes must not reset the shared hop phase.
	portrait.set_meta(&"fighter_id",id)
	var idle := portrait.get_node_or_null("IdlePreview") as AnimatedSprite2D
	if not idle:
		idle = AnimatedSprite2D.new()
		idle.name = &"IdlePreview"
		idle.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		portrait.add_child(idle)
	preload("res://scripts/frost_focus.gd").bind_fighter(idle,id)

	var sheet := str(catalog.sheet_paths.get(id,""))
	if not sheet.is_empty() and ResourceLoader.exists(sheet) and catalog.clips_for(id).has("idle"):
		var frames: SpriteFrames = catalog.frames_for(id)
		if frames.get_frame_count(&"idle") > 1:
			var first := frames.get_frame_texture(&"idle",0)
			if first:
				var cell := first.get_size()
				# Authored opaque heights are 162px (Titan 199px) at rest.
				# Keep the full 33px hop plus a top margin within the arena.
				var fit := minf(portrait.size.x/cell.x,1.25 if id=="titan" else 1.52)
				var offset: Vector2 = catalog.visual_settings(id)["offset"]
				# Frame cells all share one origin. Scale the atlas cell, not each pose.
				idle.offset = offset
				idle.scale = Vector2.ONE*fit
				idle.position = Vector2(portrait.size.x*0.5,portrait.size.y-18.0)
				idle.flip_h = portrait.flip_h
				idle.sprite_frames = frames
				idle.show()
				idle.play(&"idle")
				if portrait.flip_h:
					idle.set_frame_and_progress(1,0.0)
				portrait.texture = null
				if hero_preview_clock and hero_preview_clock.is_valid():
					apply_hero_preview_phase(hero_preview_phase)
				return

	idle.stop()
	idle.hide()
	idle.sprite_frames = null
	portrait.texture = roster_portrait(fighter)

# One menu-owned clock keeps opposite travel locked to the same half-second
# beat, even when selecting a different fighter on just one side.
func start_hero_previews() -> void:
	hero_preview_phase = 0.0
	hero_preview_clock = menu.create_tween().set_loops()
	hero_preview_clock.tween_method(apply_hero_preview_phase,0.0,1.0,1.0)
	menu.visibility_changed.connect(sync_hero_preview_visibility.bind(menu))
	apply_hero_preview_phase(0.0)

func apply_hero_preview_phase(phase: float) -> void:
	hero_preview_phase = phase
	var half := phase*2.0
	var inward_beat := posmod(floori(half),2)==0
	var cycle := fposmod(half,1.0)
	# Each half-second reserves the final 100 ms for grounded anticipation.
	var air: float = minf(cycle/0.8,1.0)
	var travel := 0.5-0.5*cos(PI*air)
	var inward := travel if inward_beat else 1.0-travel
	for portrait in [portrait1,portrait2]:
		if not is_instance_valid(portrait):
			continue
		var sprite := portrait.get_node_or_null("IdlePreview") as AnimatedSprite2D
		if not sprite or not sprite.visible or not sprite.sprite_frames:
			continue
		var right: bool = portrait.flip_h
		var direction := -1.0 if right else 1.0
		var fraction := 1.0-inward if right else inward
		var desired: StringName = &"jump" if air<1.0 and sprite.sprite_frames.has_animation(&"jump") else &"idle"
		if sprite.animation!=desired or not sprite.is_playing():
			sprite.play(desired)
		var home := Vector2(portrait.size.x*0.5,portrait.size.y-18.0)
		sprite.position = home+Vector2(direction*27.0*fraction,-33.0*sin(PI*air))

func sync_hero_preview_visibility(owner: Control) -> void:
	if owner!=menu or not hero_preview_clock or not hero_preview_clock.is_valid():
		return
	if owner.is_visible_in_tree():
		hero_preview_clock.play()
		apply_hero_preview_phase(hero_preview_phase)
	else:
		hero_preview_clock.pause()
		for portrait in [portrait1,portrait2]:
			if not is_instance_valid(portrait):
				continue
			var sprite := portrait.get_node_or_null("IdlePreview") as AnimatedSprite2D
			if sprite:
				sprite.pause()

func stop_hero_previews() -> void:
	if not hero_preview_clock:
		return
	hero_preview_clock.kill()
	hero_preview_clock = null
	for portrait in [portrait1,portrait2]:
		if not is_instance_valid(portrait):
			continue
		var sprite := portrait.get_node_or_null("IdlePreview") as AnimatedSprite2D
		if sprite:
			sprite.pause()

func refresh_previews(_index: int) -> void:
	var a: Dictionary = catalog.roster[pick1.selected]
	var b: Dictionary = catalog.roster[pick2.selected]
	update_idle_portrait(portrait1,a)
	update_idle_portrait(portrait2,b)
	fighter_name1.text = str(a["name"]).to_upper()
	fighter_name2.text = str(b["name"]).to_upper()
	fighter_role1.text = str(a["role"])
	fighter_role2.text = str(b["role"])
	stage_preview.texture = Catalog.map_preview_texture(arena_pool[pickmap.selected])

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
	# Overscan is painted into the poster. Show the centered 16:9 safe
	# composition plus its natural extensions on wider and taller devices.
	var art := texture_at(composition,Rect2(-320,-180,1920,1080),load(LOADING_ART))
	art.stretch_mode = TextureRect.STRETCH_SCALE
	loading_portraits = Catalog.Manifest.COUNT
	var stage := text_at(composition,str(arena_pool[selection[3]]["name"]).to_upper(),Vector2(0,575),33)
	Marquee.title(stage,33)
	stage.size.x = VIEW.x
	stage.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var loading := muted_at(composition,"LOADING MATCH",Vector2(369,646),22)
	Marquee.title(loading,22)
	loading.add_theme_color_override("font_color",Color("fff2d9"))
	var lane := rule(composition,Rect2(535,618,339,62),Color.TRANSPARENT)
	lane.name = &"MatchLoadingLane"
	lane.clip_contents = true
	var dash := preload("res://scripts/loading_titan_dash.gd").new()
	dash.duration = 0.32
	dash.name = &"LoadingTitanDash"
	dash.size = lane.size
	lane.add_child(dash)

func start_selected() -> void:
	if match_loading:
		return
	selection = [mode.selected,pick1.selected,pick2.selected,pickmap.selected]
	stop_hero_previews()
	var speech := menu.find_child("SelectionSpeech",true,false)
	if speech:
		speech.cancel()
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
	var panorama := stage.has("world_frame")
	if panorama:
		active_art_stage = stage.duplicate()
		update_arena_camera()
	stage_root = Node2D.new()
	stage_root.process_mode = Node.PROCESS_MODE_PAUSABLE
	add_child(stage_root)
	var background := Sprite2D.new()
	var has_storm_rail: bool = stage["id"] == "storm_observatory" and ResourceLoader.exists(STORM_RAIL_BACKGROUND,"Texture2D")
	var has_forest_chain: bool = stage["id"] == "forest" and ResourceLoader.exists(FOREST_CHAIN_BACKGROUND,"Texture2D")
	var background_path := Catalog.map_texture_path(stage)
	if has_storm_rail:
		background_path = STORM_RAIL_BACKGROUND
	elif has_forest_chain:
		background_path = FOREST_CHAIN_BACKGROUND
	var scenery := preload("res://scripts/arena_stage_410.gd").art_path(str(stage.id))
	var redesigned := panorama and ResourceLoader.exists(scenery,"Texture2D")
	background.texture = load(scenery if redesigned else background_path)
	if is_instance_valid(arena_wings):
		# Match wings use native canvas drawing. The arena itself remains the only
		# Sprite2D in the collision-aligned central rectangle on every platform.
		mobile_backdrop.hide()
		if not panorama:
			arena_wings.show_arena(str(stage["id"]))
	background.centered = false
	background.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	if panorama:
		var placement: Rect2 = stage["image_rect"]
		background.position = placement.position
		background.scale = placement.size/background.texture.get_size()
	else:
		background.scale = VIEW/background.texture.get_size()
	background.z_index = -10
	stage_root.add_child(background)
	if redesigned:
		preload("res://scripts/arena_stage_410.gd").install(stage_root,stage)
	if is_instance_valid(arena_wings) and not panorama:
		# Alpha feathers cover only the outer non-playable art margin, below HUD and fighters.
		arena_feather = ArenaWings.new()
		arena_feather.feather_only = true
		arena_feather.z_index = background.z_index+1
		stage_root.add_child(arena_feather)
		arena_feather.fit(arena_wings.view_size)
		arena_feather.show_arena(str(stage["id"]))
	debug_lines = Node2D.new()
	debug_lines.z_index = 10
	stage_root.add_child(debug_lines)
	var combat_debug := preload("res://scripts/combat_debug.gd").new()
	combat_debug.game = self
	debug_lines.add_child(combat_debug)
	create_platform(stage["floor"],false)
	for i in range(stage["ledges"].size()):
		var ledge: Vector3 = stage["ledges"][i]
		if has_storm_rail and i == 0:
			stage_root.add_child(StormRail.rail_art(ledge))
			storm_rail = StormRail.new()
			if lan and lan.is_guest_match():
				storm_rail.sync_to_physics = false
			storm_rail.name = "StormMovingDeck"
			storm_rail.setup(ledge)
			stage_root.add_child(storm_rail)
			projectile_platforms.append(ledge)
		elif has_forest_chain:
			var east := i == 1
			stage_root.add_child(ForestChain.fixed_support(east))
			var chain := ForestChain.new()
			if lan and lan.is_guest_match():
				chain.sync_to_physics = false
			chain.name = "ForestEastSwingingDeck" if east else "ForestWestSwingingDeck"
			chain.setup(ledge,east)
			stage_root.add_child(chain)
			if east:
				forest_chain_right = chain
			else:
				forest_chain = chain
			projectile_platforms.append(ledge)
		else:
			create_platform(ledge,true)
	if is_instance_valid(forest_chain) and is_instance_valid(forest_chain_right):
		var span := ForestSpan.new()
		span.west = forest_chain
		span.east = forest_chain_right
		stage_root.add_child(span)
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
		fighter.command_contact.connect(resolve_command_contact)
		fighter.command_cue.connect(play_command_cue)
		fighter.command_surfaces = projectile_platforms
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

# The in-fight portraits favor faces, not the carousel's wide prop crops.
const HUD_FACE_X := {"nuri":290,"kiln":328,"jori":279,"blaze":324,"meilin":306,"aegis":289,"dune":289,"titan":282,
	"nyx":340,"volt":281,"frost":277,"thorn":280,"shade":296,"taal":305,"rivet":287,"kheya":324,"orrik":289,"benu":265,"ghum":338,"pivvi":293}

func hud_face(data: Dictionary) -> Texture2D:
	var portrait := roster_portrait(data)
	var id := str(data.id)
	if not portrait or not HUD_FACE_X.has(id):
		return portrait
	var face := AtlasTexture.new()
	face.atlas = portrait
	var crop: Rect2 = ROSTER_WINDOWS[id]
	var scale_factor := portrait.get_size()/512.0
	face.region = Rect2(Vector2(HUD_FACE_X[id]-81,crop.position.y-12)*scale_factor,Vector2(162,184)*scale_factor)
	face.filter_clip = true
	return face

# Fit actual type metrics; some font backends reserve much taller line boxes.
func _rail_title(label: Label, preferred: int, height: int) -> void:
	Marquee.title(label,preferred)
	var font := label.get_theme_font("font")
	while preferred > 8 and font.get_height(preferred) > height:
		preferred -= 1
	label.add_theme_font_size_override("font_size",preferred)
	label.reset_size()

func create_hud(stage_name: String) -> void:
	desktop_shortcuts = null
	fighter_hud_cards.clear()
	var touch_hud := uses_touch_ui()
	hud = screen()
	# Wider touch rails use the gaps reserved for desktop guide panels.
	var rail := 432 if touch_hud else 328
	for i in range(2):
		var x := 22 if i==0 else 1258-rail
		var card := panel(hud,Rect2(x,12,rail,108),Color(0.025,0.045,0.075,0.90))
		fighter_hud_cards.append(card)
		var tint := Color("4cfbf1") if i==0 else Color("ff9475")
		rule(card,Rect2(0,0,rail,3),tint)
		var data: Dictionary = catalog.roster[selection[i+1]]
		var face := texture_at(card,Rect2(1,5,87,99),hud_face(data))
		face.flip_h = i==1
		var identity := text_at(card,"",Vector2(94,4),21)
		identity.add_theme_color_override("font_color",tint)
		stats.append(identity)
		var hp_label := text_at(card,"",Vector2(rail-110,4),20)
		hp_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		health_values.append(hp_label)
		health_bars.append(make_health_bar(card,Rect2(94,45 if touch_hud else 36,rail-112,20 if touch_hud else 15)))
		Ringside.mount(card,Ringside.Cut.CORNER,i)
		Ringside.mount(health_bars[i],Ringside.Cut.TICKS)
		_rail_title(identity,30 if touch_hud else 24,40 if touch_hud else 32)
		_rail_title(hp_label,30 if touch_hud else 24,40 if touch_hud else 32)
		hp_label.size.x = 94
		if not touch_hud:
			var meter := text_at(card,"",Vector2(94,52),18)
			meter.name = &"FinisherStatus"
			_rail_title(meter,18,23)
			finisher_labels.append(meter)
		var regen := text_at(card,"",Vector2(94,68 if touch_hud else 76),14)
		regen.name = &"RegenStatus"
		_rail_title(regen,23 if touch_hud else 17,36 if touch_hud else 25)
		regen_labels.append(regen)
		if recovery_active:
			var recovery_status := text_at(card,"",Vector2(246 if touch_hud else 199,68 if touch_hud else 76),15)
			_rail_title(recovery_status,22 if touch_hud else 15,36 if touch_hud else 25)
			recovery_status.name = &"RecoveryStatus"
			recovery_status.add_theme_color_override("font_color",Color("ffdc96"))
			recovery_labels.append(recovery_status)
	var center := panel(hud,Rect2(500,16,280,112 if touch_hud else 104),Color(0.025,0.045,0.075,0.90))
	fighter_hud_cards.append(center)
	clock_label = text_at(center,"03:00",Vector2.ZERO,30 if touch_hud else 34)
	_rail_title(clock_label,30 if touch_hud else 37,37 if touch_hud else 46)
	clock_label.size.x = 280
	clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var name_label := text_at(center,stage_name,Vector2(0,37 if touch_hud else 46),18)
	_rail_title(name_label,18 if touch_hud else 20,22 if touch_hud else 26)
	name_label.size.x = 280
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Ringside.mount(center,Ringside.Cut.CLOCK)
	# First round: teach the charge rule in the existing arena caption slot.
	if not taught_finisher:
		taught_finisher = true
		name_label.name = &"FinisherTip"
		name_label.text = "TAKE 60 DMG TO UNLOCK FINISH"
		name_label.add_theme_color_override("font_color",Color("ffda87"))
		finisher_lesson = name_label.create_tween()
		finisher_lesson.tween_interval(7.0)
		finisher_lesson.tween_callback(func():
			name_label.text = stage_name
			name_label.remove_theme_color_override("font_color"))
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
		Marquee.title(pause_caption,26)
		pause_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		pause_caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		pause_caption.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	else:
		var caption := "P  Guide   /   ESC  Pause   /   F3  Collision overlay   /   F4  FPS"
		var shortcuts := text_at(hud,caption,Vector2(20,682),16)
		var padding := Vector2(7,4)
		desktop_shortcuts = panel(hud,Rect2(shortcuts.position-padding,shortcuts.get_combined_minimum_size()+2.0*padding),Color(0.02,0.034,0.055,0.74))
		desktop_shortcuts.name = &"DesktopShortcutsBacking"
		shortcuts.reparent(desktop_shortcuts,false)
		shortcuts.position = padding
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
		["R Dodge","H→R→F"]])
	var right_title := "P2 CONTROLS" if selection[0]==1 else "P2 / CPU"
	guide_right = make_guide_panel(Rect2(792,20,130,96),right_title,Color("ffab84"),[
		["←/→ Move","↑ Jump"],
		["↓+↑ Drop","J Light"],
		["K Heavy","L Block"],
		["U Dodge","L→U→J"]])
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
	if event.is_action_pressed("ui_cancel") and not running and is_instance_valid(menu) and menu.is_visible_in_tree() and not is_instance_valid(audio_panel) and not mobile_settings_from_menu:
		var shell := menu.get_node_or_null("PickerShell")
		if shell:
			for pair in [["MatchOptionsDetails","MatchOptionsToggle"],["FighterStory","ToggleFighterStory"]]:
				var pop := shell.find_child(pair[0],true,false) as Control
				if pop and pop.visible:
					pop.hide()
					(shell.find_child(pair[1],true,false) as Button).grab_focus()
					get_viewport().set_input_as_handled()
					return
			var change := shell.find_child("ChangeMatchSetup",true,false) as Button
			if change:
				get_viewport().set_input_as_handled()
				change.pressed.emit()
				return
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
				recovery_labels[i].add_theme_color_override("font_color",Color("bfccda") if remaining else Color("ffdc96"))
				recovery_labels[i].text = recovery_text
		if regen_labels.size() == 2:
			var regen := regen_labels[i]
			regen.visible = not f.cpu and hp > 0.0
			var online: bool = lan != null and lan.is_lan_match()
			var local_slot := 1 if online and lan.is_guest_match() else 0
			var key := "" if uses_touch_ui() or (online and i != local_slot) else ("[Y] " if online or i == 0 else "[I] ")
			var status := "%ds" % ceili(f.regen_cooldown) if f.regen_cooldown > 0.0 else ("FULL" if hp >= 100.0 else "+15")
			var caption := key + "REGEN " + status
			if regen.text != caption:
				regen.text = caption
				regen.add_theme_color_override("font_color", Color("72f1bd") if f.can_regen() else Color("bfccda"))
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

func play_command_cue(attacker) -> void:
	battle_audio.play_command(attacker.fighter_id)

func resolve_command_contact(attacker,target_box: Rect2,source: Vector2) -> void:
	if not running or paused or ended or not attacker.active or attacker.health()<=0.0:
		return
	var target = attacker.opponent
	if not is_instance_valid(target) or not target.active or target.health()<=0.0 or not target_box.intersects(Geometry.hurtbox(target.position),true):
		return
	var point: Vector2 = target.position+Geometry.BODY_CENTER
	if attacker.command_move.kind in ["sand","shard"]:
		point.y = target_box.get_center().y
	if not ProjectileSystem.path_clear(source,point,0.0,projectile_platforms):
		return
	# A guard or a dodge consumes this one contact, not a later repeated hit.
	attacker.attack_fired = true
	var direction: int = attacker.facing if not attacker.command_move.kind in ["ring","pulse","wingflash"] else (1 if target.position.x>=attacker.position.x else -1)
	var tint := Color(str(attacker.command_move.tint))
	if target.invuln > 0:
		return
	if target.guard and target.facing == -direction:
		impact(point,true,tint,true,direction)
		return
	var before: float = target.damage
	var amount := 60.0 if attacker.finisher_active else 40.0
	if target.receive_hit(amount,direction,true,0.85,true):
		impact(point,true,tint,false,direction,target.health()<=0.0)
		damage_popup(target.position+Vector2(0,-Geometry.BODY_SIZE.y),target.damage-before,true)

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
		if move.get("shape","") in ["lifeline","wick"]:
			# Reflections still count against the thrower's one active buoy or light.
			for shot in get_tree().get_nodes_in_group("match_projectile"):
				if shot.get_parent()==stage_root and shot.live and shot.launched_by==attacker.get_instance_id():
					return
		if not heavy and attacker.profile.has("deflect_range") and try_gale_deflect(attacker):
			return
		var muzzle := Geometry.muzzle(attacker.position,attacker.facing,move)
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
	elif move.has("lift_scale") and not attacker.is_on_floor():
		# The porter needs footing to transfer the pack’s weight.
		return
	elif move.get("floor_sweep",false) and (not attacker.is_on_floor() or not target.is_on_floor() or absf(dy)>6.0):
		# Even the first real lift-off tick must escape the shoe, and a high deck
		# never sweeps the floor beneath it. Ordinary attacks use shared logic.
		return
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
		# Pass Shove sends the defender across the deck, not into a high launch.
		if move.has("lift_scale"):
			target.velocity.y *= float(move.lift_scale)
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
	impact(target.position+Geometry.BODY_CENTER,heavy,hit_tint,blocked,direction,target.health()<=0.0)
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

func impact(point: Vector2, heavy: bool,tint: Color = Color.WHITE,blocked: bool = false,direction: int = 1,finishing: bool = false) -> void:
	battle_audio.play_hit(heavy,blocked)
	var flash := preload("res://scripts/contact_ink.gd").new()
	flash.position = point
	flash.setup(heavy,blocked,tint,direction,finishing,finish_motion_reduced())
	stage_root.add_child(flash)

func damage_popup(point: Vector2, amount: float, heavy: bool) -> void:
	var popup := make_label("-%d HP" % roundi(amount),26 if heavy else 19)
	# Float damage beside the impact, leaving the strike and tags visible.
	var side := 46.0 if point.x<640.0 else -140.0
	popup.position = Vector2(point.x+side,maxf(160.0,point.y-24.0))
	popup.add_theme_color_override("font_outline_color",Color("081325"))
	popup.add_theme_constant_override("outline_size",5)
	popup.z_index = 21
	popup.add_theme_color_override("font_color",Color("ffcf6b") if heavy else Color("f4f7fc"))
	stage_root.add_child(popup)
	var tween := popup.create_tween().set_parallel(true)
	tween.tween_property(popup,"position:y",popup.position.y-35,0.45)
	tween.tween_property(popup,"modulate:a",0.0,0.45)
	tween.chain().tween_callback(popup.queue_free)

func apply_storm_rail_tick(tick: int) -> void:
	if is_instance_valid(storm_rail):
		storm_visible_tick = tick
		projectile_platforms[1] = storm_rail.set_phase(tick)

func apply_dynamic_platform_tick(tick: int) -> void:
	apply_storm_rail_tick(tick)
	if is_instance_valid(forest_chain):
		forest_visible_tick = tick
		projectile_platforms[1] = forest_chain.set_phase(tick)
		projectile_platforms[2] = forest_chain_right.set_phase(tick)

func _physics_process(delta: float) -> void:
	if lan:
		lan.tick()
		if lan.is_guest_match():
			return
	if running and not ended and fighters.size() == 2:
		var playable: bool = not paused and not match_loading and time_left > 0.0 and fighters[0].health() > 0.0 and fighters[1].health() > 0.0
		for fighter in fighters:
			if not fighter.cpu:
				fighter.step_regen(delta,playable)
	if running and not paused and not ended and is_instance_valid(stage_root):
		if is_instance_valid(storm_rail) or is_instance_valid(forest_chain):
			if lan and lan.is_lan_match():
				apply_dynamic_platform_tick(lan.snapshot_tick)
			else:
				storm_local_tick += 1
				apply_dynamic_platform_tick(storm_local_tick)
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

# In a wider arena, fighters can reach the touch-button columns. Project
# their current animation frame into the control canvas without moving input.
func update_arena_control_visibility(delta: float) -> void:
	if not is_instance_valid(mobile_controls) or mobile_controls.editing or not mobile_controls.active:
		return
	if running and fighters.size()==2:
		# Guests still send p1 input locally but play the second fighter.
		var local_fighter = fighters[1 if lan and lan.is_guest_match() else 0]
		mobile_controls.set_regen_state(local_fighter.health(),local_fighter.regen_cooldown)
		mobile_controls.set_finisher(local_fighter.finisher_charge,local_fighter.finisher_ready(),local_fighter.finisher_spent)
	var rects: Array[Rect2] = []
	if running and not paused and active_art_stage.has("world_frame"):
		var local := mobile_controls.get_global_transform_with_canvas().affine_inverse()
		for fighter in fighters:
			var sprite: AnimatedSprite2D = fighter.art
			if not sprite.is_visible_in_tree():
				continue
			var texture := sprite.sprite_frames.get_frame_texture(sprite.animation,sprite.frame)
			if texture == null:
				continue
			var size := texture.get_size()
			var origin := sprite.offset-size*0.5 if sprite.centered else sprite.offset
			var projected := local*sprite.get_global_transform_with_canvas()
			rects.append(projected*Rect2(origin,size))
	mobile_controls.update_fighter_visibility(rects,delta)

# World-space tags retain their normal placement unless the projected HUD
# would obscure them (more common when a fighter rides an upper ledge).
func avoid_fighter_tag_overlap() -> void:
	if not running or ended or fighter_hud_cards.is_empty():
		return
	for fighter in fighters:
		var marker: Label = fighter.fighter_marker
		var status: Label = fighter.status_label
		if not is_instance_valid(marker) or not is_instance_valid(status):
			continue
		status.visible = not status.text.is_empty()
		marker.position = Vector2(-marker.size.x*0.5,-135*Geometry.FIGHTER_SCALE)
		if fighter.profile.heavy.has("rise_px") and fighter.art.animation==&"heavy_attack":
			marker.position.y = minf(marker.position.y,-fighter.profile.heavy.rise_px-marker.size.y-5)
		status.position = Vector2(-status.size.x*0.5,marker.position.y-status.size.y-3)
		# Ledges are drawn in the same world space as the fighter. Clear their trim.
		for badge in [marker,status]:
			if not badge.visible:
				continue
			for j in range(1,projectile_platforms.size()):
				var line: Vector3 = projectile_platforms[j]
				var y := line.z-float(fighter.position.y)
				if fighter.position.x+badge.position.x>line.y or fighter.position.x-badge.position.x<line.x:
					continue
				if badge.position.y<y+18.0 and badge.position.y+badge.size.y>y-6.0:
					badge.position.y = y-badge.size.y-6.0
					if badge == marker:
						status.position.y = marker.position.y-status.size.y-3
		var marker_bounds := marker.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,marker.size)
		var status_bounds := status.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,status.size)
		var pack: Rect2 = marker_bounds if status.text.is_empty() else marker_bounds.merge(status_bounds)
		var gap := 5.0
		var drop := maxf(0.0,gap-pack.position.y)
		for card in fighter_hud_cards:
			if not is_instance_valid(card):
				continue
			var occupied: Rect2 = card.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,card.size)
			if occupied.grow(gap).intersects(pack):
				drop = maxf(drop,occupied.end.y+gap-pack.position.y)
		if drop > 0.0:
			# When the HUD leaves no overhead room, tuck badges to the
			# inside shoulder rather than dropping the marker across the head.
			var offset: Vector2 = fighter.get_global_transform_with_canvas().affine_inverse().basis_xform(Vector2(0.0,drop))
			var clearance := maxf(124.0,float(fighter.profile.heavy.get("rise_px",0.0))+8.0)
			if marker.position.y+marker.size.y+offset.y > -clearance:
				var sign_x := 1.0 if fighter.position.x<640.0 else -1.0
				offset.x = sign_x*(65.0+(status.size.x if status.visible else marker.size.x)*0.5)
				var shifted: Vector2 = fighter.get_global_transform_with_canvas().basis_xform(Vector2(offset.x,0))
				var candidate := Rect2(pack.position+shifted,pack.size)
				for card in fighter_hud_cards:
					if is_instance_valid(card):
						var rect: Rect2 = card.get_global_transform_with_canvas()*Rect2(Vector2.ZERO,card.size)
						if rect.grow(gap).intersects(candidate):
							drop = maxf(drop,rect.end.y+gap-pack.position.y)
				offset.y = fighter.get_global_transform_with_canvas().affine_inverse().basis_xform(Vector2(0,drop)).y
			marker.position += offset
			status.position += offset

func update_finisher_labels() -> void:
	if not running or finisher_labels.size()!=2 or fighters.size()!=2:
		return
	var online: bool = lan != null and lan.is_lan_match()
	var local_slot := 1 if online and lan.is_guest_match() else 0
	for i in range(2):
		var label := finisher_labels[i]
		var fighter = fighters[i]
		label.visible = fighter.health() > 0.0
		var value: int = fighter.finisher_state()
		if label.get_meta(&"meter",-1) == value:
			continue
		label.set_meta(&"meter",value)
		var key := ""
		if online:
			key = "[T]  " if i==local_slot else ""
		elif not fighter.cpu:
			key = "[T]  " if i==0 else "[O]  "
		var status := "%d / 60" % value
		if fighter.finisher_spent:
			status = "USED"
			key = ""
		elif fighter.finisher_ready():
			status = "READY"
		label.text = key+"FINISH  •  "+status
		label.add_theme_color_override("font_color",Color("ffcf58") if fighter.finisher_ready() else Color("bfccda"))

func _process(delta: float) -> void:
	update_finisher_labels()
	update_arena_control_visibility(delta)
	avoid_fighter_tag_overlap()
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
	var horizontal_fall: Vector2 = active_art_stage.get("fall_x",Vector2(-120,1400))
	for f in fighters:
		if f.active and (f.position.x < horizontal_fall.x or f.position.x > horizontal_fall.y or f.position.y > 845 or f.position.y < -290):
			f.fall_out()
	update_hud()
	if fighters[0].health()<=0.0 or fighters[1].health()<=0.0 or time_left<=0:
		finish_match()

func finish_motion_reduced() -> bool:
	return Graphics.preset == Graphics.PERFORMANCE or "--smashfrnds-reduced-motion" in OS.get_cmdline_user_args()

func finish_landing(fighter, drift: float = 0.0) -> Vector2:
	var floor: Vector3 = arena_pool[selection[3]]["floor"]
	var landing := Vector2(clampf(fighter.position.x+drift,floor.x+25.0,floor.y-25.0),floor.z)
	# Use the last displayed moving surface, not the authored rest height.
	for ledge: Vector3 in projectile_platforms:
		if landing.x>=ledge.x and landing.x<=ledge.y and fighter.position.y<=ledge.z+2.0:
			landing.y = minf(landing.y,ledge.z)
	return landing

func settle_survivor(fighter, reduced_motion: bool) -> void:
	# Physics is off after the result. A projectile can win during a jump;
	# either survivor can also be airborne when the clock expires.
	var landing := finish_landing(fighter)
	if reduced_motion or fighter.position.distance_to(landing)<=2.0 or fighter.position.y>=landing.y:
		fighter.position = landing
		fighter.shadow.show()
		return
	fighter.shadow.hide()
	# Keep a lethal attack's contact and recovery frames intact.
	var body: AnimatedSprite2D = fighter.art
	var falling := body.animation == &"idle"
	if falling:
		body.play(&"fall")
	var descent: Tween = fighter.create_tween()
	descent.tween_property(fighter,"position",landing,0.27).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	descent.tween_callback(fighter.shadow.show)
	if falling:
		descent.tween_callback(func():
			body.play(&"idle")
			body.pause())

func show_ko_pose(fighter, reduced_motion: bool) -> void:
	# A lethal fall can leave the fighter below the camera. Use the nearest
	# visible stage edge for the presentation only; the match has already ended.
	fighter.show()
	fighter.art.show()
	var stage: Dictionary = arena_pool[selection[3]]
	var floor: Vector3 = stage["floor"]
	var floor_y := floor.z
	fighter.position = Vector2(clampf(fighter.position.x,floor.x+25.0,floor.y-25.0),clampf(fighter.position.y,190.0,floor_y))
	fighter.art.play(&"hit")
	var direction := -1.0 if fighter.position.x>floor.y-105.0 else (1.0 if fighter.position.x<floor.x+105.0 else -float(fighter.facing))
	var landing := finish_landing(fighter,0.0 if reduced_motion else direction*42.0)
	if reduced_motion:
		fighter.position = landing
		fighter.shadow.show()
		fighter.art.play(&"knockout")
		fighter.art.pause()
		return
	fighter.shadow.visible = absf(landing.y-fighter.position.y)<=2.0
	var collapse: Tween = fighter.create_tween()
	collapse.tween_property(fighter.art,"rotation",direction*0.14,0.10).set_trans(Tween.TRANS_QUAD)
	collapse.tween_callback(func(): fighter.art.play(&"knockout"))
	collapse.tween_property(fighter,"position",landing,0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	collapse.parallel().tween_property(fighter.art,"rotation",0.0,0.12)
	collapse.tween_callback(fighter.shadow.show)
	# The authored final pose stays visible through the results controls.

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
	if paused:
		for fighter in fighters:
			fighter.clear_attack_link()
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
		var pause_rect := Rect2(420,54,440,612) if uses_touch_ui() else Rect2(420,182,440,356)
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
			mobile_movement_button = button_at(p,"",Rect2(36,428,368,44),change_mobile_setting.bind("movement"))
			button_at(p,"EDIT TOUCH LAYOUT",Rect2(36,480,368,44),begin_mobile_layout_edit)
			update_mobile_setting_labels()
		var audio := button_at(p,"AUDIO",Rect2(36,540 if uses_touch_ui() else 272,368,48),open_audio_settings.bind(overlay))
		audio.name = &"PauseAudioSettings"
	elif is_instance_valid(overlay):
		overlay.hide()
		overlay.queue_free()
		overlay = null

func show_finish_banner(heading: String, knockout: bool, reduced_motion: bool) -> Label:
	var card := panel(hud,Rect2(378,133,524,124),Color(0.035,0.06,0.11,0.93))
	card.name = &"RoundFinishCard"
	card.z_index = 30
	rule(card,Rect2(40,106,444,3),ACCENT if knockout else Color("9ac0c3"))
	var banner := text_at(card,heading,Vector2(0,0),70)
	banner.name = &"RoundFinishTitle"
	banner.add_theme_color_override("font_color",ACCENT if knockout else PAPER)
	banner.add_theme_color_override("font_outline_color",Color("19131d"))
	banner.add_theme_constant_override("outline_size",5)
	banner.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	banner.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	banner.size = Vector2(524,104)
	Ringside.mount(card,Ringside.Cut.FINISH)
	Marquee.title(banner,78)
	if not reduced_motion:
		card.position.y -= 13.0
		card.modulate.a = 0.65
		var tween := card.create_tween().set_parallel(true)
		tween.tween_property(card,"position:y",133.0,0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tween.tween_property(card,"modulate:a",1.0,0.12)
	return banner

func finish_match(authority_winner: int = -2) -> void:
	if ended or not running:
		return
	ended = true
	running = false
	# A fast K.O. must restore the arena caption in the same frame.
	if finisher_lesson != null and finisher_lesson.is_valid():
		finisher_lesson.custom_step(8.0)
	for meter in regen_labels:
		meter.hide()
	for meter in finisher_labels:
		meter.hide()
	if is_instance_valid(fighter_dialogue):
		fighter_dialogue.clear_caption()
	if is_instance_valid(mobile_controls):
		mobile_controls.set_active(false)
	if is_instance_valid(mobile_pause):
		mobile_pause.hide()
	if is_instance_valid(desktop_shortcuts):
		desktop_shortcuts.hide()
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
	var knockout: bool = a.health()<=0.0 or b.health()<=0.0
	var reduced_motion := finish_motion_reduced()
	battle_audio.finish_round(knockout)
	if lan:
		lan.dismiss_leave_prompt()
		# Publish final HP on the reliable path before local pose motion. The guest
		# reads that snapshot before handling the existing authoritative result.
		lan.publish_finish(winner)
	for f in fighters:
		f.clear_shadow_echo()
		# The final command has no next physics tick to retire its drawing.
		f.command_fx.hide()
		f.active = false
		f.set_physics_process(false)
		f.shield.hide()
		f.status_label.hide()
		f.fighter_marker.hide()
		f.art.modulate.a = 1.0
		if f.health()<=0.0:
			show_ko_pose(f,reduced_motion)
		elif knockout and not reduced_motion and f.art.animation in [&"light_attack",&"heavy_attack"] and f.art.frame == 1:
			# Combat is over. Let the actual last contact register before
			# releasing to stance, even when that hit was the lethal frame.
			var sprite: AnimatedSprite2D = f.art
			sprite.pause()
			var settle := sprite.create_tween()
			settle.tween_interval(0.11)
			settle.tween_callback(func(): sprite.set_frame_and_progress(2,0.0))
			settle.tween_interval(0.10)
			settle.tween_callback(func():
				sprite.play(&"idle")
				sprite.pause())
		else:
			f.art.play(&"idle")
			f.art.pause()
		if f.health()>0.0:
			settle_survivor(f,reduced_motion)
	update_hud()

	var cause := ("DOUBLE K.O." if a.health()<=0.0 and b.health()<=0.0 else "K.O.") if knockout else "TIME UP"
	var banner := show_finish_banner(cause,knockout,reduced_motion)
	finish_banner = banner
	const KO_HOLD := 0.52
	await get_tree().create_timer(KO_HOLD).timeout
	if not is_instance_valid(banner) or finish_banner!=banner:
		return
	# An authored idle stance is the winner pose; no new fighter art is needed.
	var result: String = "DRAW" if winner<0 else "%s WINS" % fighters[winner].fighter_name.to_upper()
	banner.text = result
	banner.add_theme_font_size_override("font_size",43)
	if winner>=0:
		var victor = fighters[winner]
		victor.z_index = maxi(victor.z_index,3)
		if not reduced_motion:
			victor.art.play(&"idle")
	await get_tree().create_timer(FINISH_DURATION-KO_HOLD).timeout
	if not is_instance_valid(banner) or finish_banner!=banner:
		return
	banner.get_parent().queue_free()
	finish_banner = null
	if winner>=0:
		present_fighter_dialogue("victory",fighters[winner])
	if arcade and arcade.show_result(winner):
		return
	if winner>=0:
		battle_audio.play_ui(&"winner")
	# Lower third stays wholly inside the fitted mobile UI and leaves the fighters
	# on stage, unlike a full-height modal. Keep the existing result actions.
	overlay = screen()
	overlay.name = &"RoundResults"
	var p := panel(overlay,Rect2(96,548,1088,146),Color(0.035,0.06,0.11,0.98))
	rule(p,Rect2(24,20,4,104),ACCENT)
	var title := text_at(p,"%s  /  %s" % [result,cause],Vector2(43,19),28)
	title.add_theme_color_override("font_color",ACCENT)
	text_at(p,"%s  %d HP     •     %s  %d HP" % [a.fighter_name,ceili(a.health()),b.fighter_name,ceili(b.health())],Vector2(43,76),22)
	var rematch: Button
	if lan and lan.is_lan_match():
		rematch = button_at(p,"REMATCH",Rect2(532,31,302,84),func(): pass)
		rematch.pressed.connect(lan.request_rematch.bind(rematch))
	else:
		rematch = button_at(p,"REMATCH",Rect2(532,31,302,84),request_match)
	Marquee.action(rematch,34)
	var home := button_at(p,"MAIN MENU",Rect2(850,31,210,84),show_menu)
	home.add_theme_font_size_override("font_size",22)
	Ringside.mount(p,Ringside.Cut.RESULT)
	Marquee.title(title,35)
	if not uses_touch_ui():
		rematch.grab_focus()
