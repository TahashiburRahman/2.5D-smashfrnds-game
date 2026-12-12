extends SceneTree
## Uses actual GUI input through the guided entry, with injected notch geometry.
class Phone extends "res://scripts/standard_game.gd":
	var platform := "Android"
	func runtime_platform() -> String:
		return platform
	func mobile_safe_area(view_size: Vector2) -> Rect2:
		return Rect2(Vector2(44,12),view_size-Vector2(56,27))

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func expect(ok: bool, title: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(title)

func area(control: Control) -> Rect2:
	var t := control.get_global_transform_with_canvas()
	return Rect2(t*Vector2.ZERO, t*control.size-t*Vector2.ZERO)

func tap(control: Control) -> void:
	var event := InputEventMouseButton.new()
	event.button_index = MOUSE_BUTTON_LEFT
	event.position = area(control).get_center()
	event.pressed = true
	root.push_input(event,true)
	event.pressed = false
	root.push_input(event,true)

func gesture(surface: Control, delta: Vector2, use_touch: bool, canceled := false) -> void:
	var from := area(surface).get_center()
	var offset := surface.get_global_transform_with_canvas().basis_xform(delta)
	if use_touch:
		var touch := InputEventScreenTouch.new()
		touch.index = 2
		touch.position = from
		touch.pressed = true
		root.push_input(touch,true)
		var drag := InputEventScreenDrag.new()
		drag.index = 2
		drag.position = from+offset
		drag.relative = offset
		root.push_input(drag,true)
		touch.position = from+offset
		touch.pressed = false
		touch.canceled = canceled
		root.push_input(touch,true)
	else:
		var button := InputEventMouseButton.new()
		button.button_index = MOUSE_BUTTON_LEFT
		button.position = from
		button.pressed = true
		root.push_input(button,true)
		button.position = from+offset
		button.pressed = false
		button.canceled = canceled
		root.push_input(button,true)

func run() -> void:
	for platform in ["Android","iOS"]:
		root.size = Vector2i(932,430) if platform == "Android" else Vector2i(568,320)
		set_meta(&"smashfrnds_open_setup",true)
		var game := Phone.new()
		game.platform = platform
		root.add_child(game)
		await process_frame
		var setup := game.menu
		var mode := setup.find_child("SetupMode",true,false) as OptionButton
		var arenas := setup.find_child("SetupArena",true,false) as OptionButton
		var ready := setup.find_child("SetupReady",true,false) as Button
		var previous := setup.find_child("SetupPreviousArena",true,false) as Button
		var next := setup.find_child("SetupNextArena",true,false) as Button
		var swipe := setup.find_child("SetupArenaSwipe",true,false) as Control
		var artwork := swipe.get_node("SetupArenaPreview") as TextureRect
		var safe := game.mobile_safe_area(root.get_visible_rect().size)
		expect(not mode.visible and not arenas.visible,"No visible dropdowns")
		expect(arenas.item_count==5,"All five arenas are selectable")
		expect(setup.find_child("ExitApp",true,false)!=null if platform=="Android" else setup.find_child("ExitApp",true,false)==null,
			"Exit is Android-only among phone builds")
		for button in [ready,previous,next,setup.find_child("SetupAudioSettings",true,false),
			setup.find_child("MenuTouchSettings",true,false)]:
			expect(safe.grow(1).encloses(area(button)),"Interactive controls fit the safe area")
			if button != ready:
				expect(not area(button).intersects(area(ready)),"Controls do not cover Ready")
		for i in range(mode.item_count):
			var mode_button := setup.find_child("SetupModeChoice%d" % i,true,false) as Button
			expect(mode_button.visible and safe.grow(1).encloses(area(mode_button)),"Every mode is visible and fits")
			expect(not area(mode_button).intersects(area(ready)),"Mode choice does not cover Ready")
			tap(mode_button)
			expect(mode.selected==i and mode_button.button_pressed,"Tap selects that mode")
		tap(setup.find_child("SetupModeChoice0",true,false))
		expect(artwork.stretch_mode==TextureRect.STRETCH_KEEP_ASPECT_CENTERED,"Arena art is not stretched or cropped")
		tap(previous)
		expect(arenas.selected==4,"Left arrow wraps to last arena")
		tap(next)
		expect(arenas.selected==0,"Right arrow wraps to first arena")
		gesture(swipe,Vector2(-100,4),true)
		expect(arenas.selected==1,"Native swipe left advances exactly once")
		gesture(swipe,Vector2(100,3),false)
		expect(arenas.selected==0,"Mouse drag right goes back")
		gesture(swipe,Vector2(65,-100),true)
		expect(arenas.selected==0,"Mostly vertical gesture does not change arena")
		gesture(swipe,Vector2(-20,0),true)
		expect(arenas.selected==0,"Short swipe does not change arena")
		for touch in [true,false]:
			var before := arenas.selected
			gesture(swipe,Vector2(-150,0),touch,true)
			expect(arenas.selected==before,"Cancelled %s must not commit" % ("touch" if touch else "mouse drag"))
		for interrupt in ["focus","pause","audio"]:
			var orphan := InputEventScreenTouch.new()
			orphan.index = 5
			orphan.position = area(swipe).get_center()
			orphan.pressed = true
			root.push_input(orphan,true)
			expect(swipe.get("finger")==5,"Preview captured original finger before "+interrupt)
			match interrupt:
				"focus": swipe.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
				"pause": swipe.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
				"audio":
					tap(setup.find_child("SetupAudioSettings",true,false))
					tap(game.audio_panel.find_child("CloseAudioSettings",true,false))
			var target := (arenas.selected+1)%arenas.item_count
			gesture(swipe,Vector2(-100,0),true)
			expect(arenas.selected==target,"New finger accepted after "+interrupt)
			orphan.pressed = false
			orphan.position.x -= 125
			root.push_input(orphan,true)
			expect(arenas.selected==target,"Stale release ignored after "+interrupt)
			tap(previous)
		tap(next)
		expect(setup.find_child("SetupArenaCounter",true,false).text=="02 / 05","Count follows selected arena")
		tap(ready)
		await process_frame
		expect(game.pickmap.selected==1 and game.selection[3]==1,"Ready preserves current arena and opens fighter select")
		game.queue_free()
		await process_frame
	print("SETUP_CAROUSEL_RESULT checks=%d failures=%d" % [checks,failures])
	quit(0 if failures==0 else 1)
