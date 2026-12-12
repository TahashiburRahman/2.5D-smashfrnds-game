extends SceneTree
## Simulated landscape windows and injected DisplayServer geometry, not iOS execution.

const Platform = preload("res://scripts/mobile_platform.gd")
const Controls = preload("res://scripts/mobile_controls.gd")

class Phone extends "res://scripts/standard_game.gd":
	var safe_ratio := Rect2(0.02,0.02,0.97,0.94)

	func runtime_platform() -> String:
		return "iOS"

	func mobile_safe_area(view_size: Vector2) -> Rect2:
		var physical := get_window().size
		var pixels := Rect2i(Vector2i(safe_ratio.position * Vector2(physical)),
			Vector2i(safe_ratio.size * Vector2(physical)))
		return Platform.safe_area_in_viewport(view_size,physical,pixels)

class Android extends Phone:
	func runtime_platform() -> String:
		return "Android"

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func verify(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(message)

func rect_on_screen(control: Control) -> Rect2:
	var t := control.get_global_transform_with_canvas()
	return Rect2(t * Vector2.ZERO, t * control.size - t * Vector2.ZERO)

func fits(area: Rect2, control: Control) -> bool:
	return area.grow(0.1).encloses(rect_on_screen(control))

func tap(button: Button) -> void:
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.position = rect_on_screen(button).get_center()
	mouse.pressed = true
	root.push_input(mouse,true)
	mouse.pressed = false
	root.push_input(mouse,true)

func verify_default_spacing(this_controls: Controls, view: Vector2, safe: Rect2, physical: Vector2i) -> void:
	for size in range(Controls.SIZES.size()):
		for mirrored in [false,true]:
			this_controls.configure(view,size,1,mirrored,{},safe)
			for first in range(Controls.BUTTONS.size()):
				var a: Dictionary = Controls.BUTTONS[first]
				var ac: Vector2 = this_controls.button_center(a)
				var ar: float = this_controls.button_radius(a)
				for second in range(first+1,Controls.BUTTONS.size()):
					var b: Dictionary = Controls.BUTTONS[second]
					verify(ac.distance_to(this_controls.button_center(b)) >= ar+this_controls.button_radius(b)-0.1,
						"default overlap: %s %s %s size=%s mirrored=%s" % [physical,a.action,b.action,size,mirrored])

func run() -> void:
	for physical in [Vector2i(568,320),Vector2i(667,375),Vector2i(844,390),
			Vector2i(932,430),Vector2i(1024,768),Vector2i(2556,1179)]:
		root.size = physical
		set_meta(&"smashfrnds_open_setup",true)
		var game := Phone.new()
		root.add_child(game)
		await process_frame
		tap(game.menu.find_child("SetupReady",true,false))
		await process_frame
		var view := root.get_visible_rect().size
		var safe := game.mobile_safe_area(view)
		var fit := Platform.fit_ui_rect(game.VIEW,safe)
		verify(Rect2(Vector2.ZERO,view).encloses(safe),"safe bounds in viewport %s" % physical)
		verify(fits(safe,game.menu) and rect_on_screen(game.menu).is_equal_approx(fit),"full menu fits %s" % physical)
		var roster := game.menu.find_child("SharedRoster",true,false) as Control
		var fight := game.menu.find_child("FightAction",true,false) as Button
		verify(fits(safe,roster) and fits(safe,fight),"picker and Fight fit %s" % physical)
		verify(roster.cards[0].visible and roster.cards.back().visible and not roster.cards[5].visible,
			"iPhone-sized carousel shows centered fighter and wraparound neighbors %s" % physical)
		tap(roster.cards.back())
		verify(game.pick1.selected == roster.cards.size()-1,"transformed roster accepts pointer input %s" % physical)
		game.show_loading()
		verify(fits(safe,game.loading_screen.find_child("MatchLoadingComposition",true,false)),"loading composition fits %s" % physical)
		verify(rect_on_screen(game.mobile_loading_cover).is_equal_approx(Rect2(Vector2.ZERO,view)),"loading covers full viewport %s" % physical)
		game.start_match()
		await process_frame
		verify(not is_instance_valid(game.mobile_loading_cover),"loading cover dismissed %s" % physical)
		verify(fits(safe,game.mobile_pause),"Pause fits %s" % physical)
		verify(fits(safe,game.health_bars[0]) and fits(safe,game.health_bars[1]),"both health bars fit %s" % physical)
		verify(game.mobile_controls.get_parent() == game.ui,"touch targets stay on unscaled layer %s" % physical)
		for btn in Controls.BUTTONS:
			var pad = game.mobile_controls
			var p: Vector2 = pad.get_global_transform_with_canvas() * pad.button_center(btn)
			var rr: float = pad.button_radius(btn)
			verify(safe.grow(0.1).encloses(Rect2(p-Vector2.ONE*rr,Vector2.ONE*2.0*rr)),
				"touch circle fits %s %s" % [btn.action,physical])
		verify_default_spacing(game.mobile_controls,view,safe,physical)
		var custom := {"p1_jump": Vector2(0.78,0.69)}
		game.mobile_controls.configure(view,1,1,false,custom,safe)
		var jump: Dictionary = Controls.BUTTONS[5]
		var expected := game.mobile_controls.keep_inside((Controls.BASE_VIEW-view)*0.5+custom["p1_jump"]*view,
			game.mobile_controls.button_radius(jump))
		verify(game.mobile_controls.custom_positions == custom and game.mobile_controls.button_center(jump).is_equal_approx(expected),
			"intentional custom position retains prior normalization %s" % physical)
		game.mobile_controls.reset_layout()
		var default_expected: Vector2 = game.mobile_controls.default_center(jump)+game.mobile_controls.ios_default_offsets[0]
		verify(game.mobile_controls.custom_positions.is_empty() and game.mobile_controls.button_center(jump).is_equal_approx(default_expected),
			"reset restores Jump to the spaced iOS movement defaults %s" % physical)
		# Swap the asymmetrical inset without changing the window size.
		var old_origin := game.mobile_ui.offset
		game.safe_ratio.position.x = 0.01
		game.mobile_inset_poll = 0.0
		await process_frame
		await process_frame
		var reversed_safe := game.mobile_safe_area(view)
		verify(game.mobile_safe_rect.is_equal_approx(reversed_safe) and game.mobile_ui.offset.x < old_origin.x,
			"landscape reverse reapplies asymmetric inset %s" % physical)
		verify_default_spacing(game.mobile_controls,view,reversed_safe,physical)
		verify(fits(reversed_safe,game.mobile_pause),"Pause remains reachable after inset flip %s" % physical)
		tap(game.mobile_pause)
		verify(game.paused and fits(reversed_safe,game.overlay),"Pause accepts input and overlay fits %s" % physical)
		game.begin_mobile_layout_edit()
		verify(fits(reversed_safe,game.mobile_edit_overlay) and game.mobile_controls.editing,
			"touch editor fits and remains enabled %s" % physical)
		game.finish_mobile_layout_edit()
		game.toggle_pause()
		game.show_menu()
		await process_frame
		verify(game.ui.get_child_count() == 0,"detached touch layer releases children on return %s" % physical)
		game.queue_free()
		await process_frame
	for physical in [Vector2i(568,320),Vector2i(932,430),Vector2i(2400,1080),Vector2i(1600,1200)]:
		root.size = physical
		set_meta(&"smashfrnds_open_setup",true)
		var android := Android.new()
		root.add_child(android)
		await process_frame
		tap(android.menu.find_child("SetupReady",true,false))
		await process_frame
		var view := root.get_visible_rect().size
		var safe := android.mobile_safe_area(view)
		verify(android.menu.get_parent() == android.mobile_ui and fits(safe,android.menu),
			"Android main menu fits the safe area %s" % physical)
		var picker := android.menu.find_child("PickerShell",true,false) as Control
		verify(fits(safe,picker),"Android expanded picker stays within safe area %s" % physical)
		if Vector2(physical).aspect() >= 2.0:
			verify(picker.size.x > android.VIEW.x,"Wide phones use extra space without shrinking type %s" % physical)
		var exit := android.menu.find_child("ExitApp",true,false) as Button
		verify(exit != null and fits(safe,exit) and rect_on_screen(exit).get_center().y < safe.get_center().y,
			"Android Exit remains reachable in the header %s" % physical)
		verify(fits(safe,android.menu.find_child("FightAction",true,false)), "Android Fight fits %s" % physical)
		verify(fits(safe,android.menu.find_child("ChangeMatchSetup",true,false)),"Android Arena button fits %s" % physical)
		var rail = android.menu.find_child("SharedRoster",true,false)
		var shown: int = rail.cards.filter(func(card):return card.visible).size()
		verify(shown == (3 if physical.y <= 420 else 5) and android.menu.find_child("FightAction",true,false).size.y >= 96.0,
			"Android picker uses the correct card count and guided match button %s" % physical)
		var control_settings := android.menu.find_child("MenuTouchSettings",true,false) as Button
		verify(control_settings != null and fits(safe,control_settings),"Android Controls settings are discoverable %s" % physical)
		tap(control_settings)
		verify(android.mobile_settings_from_menu and fits(safe,android.overlay) and not android.menu.visible,
			"Android Controls opens before a match %s" % physical)
		if android.mobile_settings_from_menu:
			tap(android.overlay.find_child("MenuEditTouchLayout",true,false))
			verify(android.mobile_controls.editing and fits(safe,android.mobile_edit_overlay),
				"Android Controls opens the real touch layout editor %s" % physical)
			android.finish_mobile_layout_edit()
			tap(android.overlay.find_child("CloseMenuTouchSettings",true,false))
			await process_frame
			verify(android.menu.visible and android.ui.get_child_count() == 0,
				"Android Settings returns to fighter select and cleans up the preview %s" % physical)
		verify(android.stage_preview.is_visible_in_tree() and android.stage_preview.texture != null
			and rect_on_screen(android.stage_preview).is_equal_approx(Rect2(Vector2.ZERO,view)),
			"Picker arena backdrop fills the viewport %s" % physical)
		verify(android.mobile_backdrop.size.is_equal_approx(view),"Backdrop fills the window %s" % physical)
		tap(android.menu.find_child("FightAction",true,false))
		await process_frame
		for attempt in range(75):
			if android.running: break
			await process_frame
		verify(android.running and android.mobile_controls.get_parent() == android.ui and android.ui.scale == Vector2.ONE,
			"Android Fight enters a live match with unscaled touch targets %s" % physical)
		if android.running:
			verify(fits(safe,android.mobile_pause),"Android Pause fits %s" % physical)
			var stage_art := android.stage_root.get_child(0) as Sprite2D
			var expected: Rect2 = android.arena_pool[0].image_rect
			verify(not android.mobile_backdrop.visible and not android.arena_wings.visible and stage_art != null
				and stage_art.visible and (stage_art.texture.get_size()*stage_art.scale).is_equal_approx(expected.size),
				"Android Neon uses the native original panorama instead of synthetic gutters %s" % physical)
			android.toggle_pause()
			verify(fits(safe,android.overlay),"Android pause menu fits %s" % physical)
		android.queue_free()
		await process_frame
	print("SMASHFRNDS_IPHONE_ADAPTIVE_LAYOUT_RESULT checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)
