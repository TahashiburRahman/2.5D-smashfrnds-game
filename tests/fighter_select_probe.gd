extends SceneTree

class AndroidMenu extends "res://scripts/standard_game.gd":
	func runtime_platform() -> String:
		return "Android"

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func activate(control: Control, action: StringName) -> void:
	control.grab_focus()
	for pressed in [true,false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = pressed
		root.push_input(event,true)
		await process_frame

func click(control: Control) -> void:
	if str(control.name).begins_with("Roster"):
		var carousel = control.get_parent()
		var want := int(str(control.name).substr(6))
		for i in range(carousel.cards.size()):
			if control.visible:
				break
			var use_next := posmod(want-carousel.active_index,carousel.cards.size()) <= floori(carousel.cards.size()*0.5)
			carousel.get_node("NextFighter" if use_next else "PreviousFighter").pressed.emit()
		if DisplayServer.get_name()!="headless":
			await create_timer(0.17).timeout
	for pressed in [true,false]:
		var event := InputEventMouseButton.new()
		event.position = control.get_global_transform_with_canvas()*(control.size*0.5)
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		root.push_input(event,true)
		await process_frame

func touch(control: Control) -> void:
	Input.emulate_mouse_from_touch = true
	for pressed in [true,false]:
		var event := InputEventScreenTouch.new()
		event.position = root.get_final_transform()*(control.get_global_transform_with_canvas()*(control.size*0.5))
		event.pressed = pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await process_frame

func capture(name: String) -> void:
	var dir := OS.get_environment("FIGHTER_SELECT_CAPTURE_DIR")
	if dir.is_empty() or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var picture := root.get_texture().get_image()
	check(picture!=null and not picture.is_empty() and picture.save_png(dir+"/"+name+".png")==OK,"rendered "+name)

func run() -> void:
	var mobile := "--phone" in OS.get_cmdline_user_args()
	root.size = Vector2i(1200,540) if mobile else Vector2i(1280,720)
	var game = AndroidMenu.new() if mobile else load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	var bench: Control = game.menu.find_child("SharedRoster",true,false)
	var fight: Button = game.menu.find_child("FightAction",true,false)
	check(bench!=null and fight!=null,"shared roster and Fight exist")
	if not bench or not fight:
		quit(1)
		return
	var tab1: Button = bench.get_node("EditPlayerOne")
	var tab2: Button = bench.get_node("EditOpponent")
	var prev: Button = bench.get_node("PreviousFighter")
	var next: Button = bench.get_node("NextFighter")
	check(not game.pick1.visible and not game.pick2.visible,"the two fighter dropdowns are not rendered")
	var options: Button = game.menu.find_child("MatchOptionsToggle",true,false)
	var cpu_cycle := game.menu.find_child("CPUDifficultyCycle",true,false) as Button
	var graphics_cycle := game.menu.find_child("GraphicsQualityCycle",true,false) as Button
	check(not cpu_cycle.is_visible_in_tree() and not graphics_cycle.is_visible_in_tree(),"advanced controls start hidden")
	check(not game.portrait1.flip_h and game.portrait2.flip_h,"poster mirrors only the right-side opponent")
	check(tab1.button_pressed and not tab2.button_pressed,"P1 is the explicit initial edit slot")
	if not mobile:
		check(root.gui_get_focus_owner()==tab1,"focus starts on P1 before any input")
	var story: Control = game.menu.find_child("FighterStory",true,false)
	check(story!=null,"fighter story card exists")
	if not story:
		quit(1)
		return
	var story_slot: Label = story.get_node("StorySlot")
	var story_name: Label = story.get_node("StoryName")
	var story_copy: Label = story.get_node("StoryCopy")
	check(story_slot.text.begins_with("P1"),"story starts on player one")
	for fighter in game.catalog.roster:
		check(not str(fighter.get("bio","")).strip_edges().is_empty(),"every shipped roster entry has a story")
	var initial: int = game.pick1.selected
	var other: int = game.pick2.selected
	await activate(prev,&"ui_accept")
	check(game.pick1.selected==posmod(initial-1,game.catalog.roster.size()),"focused previous wraps")
	await activate(next,&"ui_accept")
	check(game.pick1.selected==initial,"focused next wraps")
	check(story_copy.text==game.catalog.roster[initial]["bio"],"arrow navigation updates player story")
	await activate(tab1,&"ui_right")
	check(root.gui_get_focus_owner()==tab2,"directional action follows tab focus")
	check(game.pick2.selected==other and tab1.button_pressed,"moving focus does not edit or change fighters")
	await activate(tab2,&"ui_accept")
	check(tab2.button_pressed and not tab1.button_pressed,"accept switches editing to opponent")
	check(story_slot.text.begins_with("OPPONENT") and story_copy.text==game.catalog.roster[other]["bio"],"opponent tab shows the current opponent story")
	await activate(tab2,&"ui_down")
	check(root.gui_get_focus_owner()==bench.get_node("Roster%d" % other),"down focuses opponent’s current fighter")
	for side in range(2):
		await click(tab1 if side==0 else tab2)
		var own: OptionButton = game.pick1 if side==0 else game.pick2
		var inactive: OptionButton = game.pick2 if side==0 else game.pick1
		var saved: int = inactive.selected
		var preview: Label = game.fighter_name1 if side==0 else game.fighter_name2
		var portrait: TextureRect = game.portrait1 if side==0 else game.portrait2
		for i in range(game.catalog.roster.size()):
			var tile: Button = bench.get_node("Roster%d" % i)
			await click(tile)
			check(own.selected==i and preview.text==str(game.catalog.roster[i]["name"]).to_upper(),"tile click updates chosen slot %d index %d" % [side,i])
			check(inactive.selected==saved,"inactive selection remains unchanged")
			var fighter: Dictionary = game.catalog.roster[i]
			var idle := portrait.get_node_or_null("IdlePreview") as AnimatedSprite2D
			check(idle!=null and idle.visible and idle.flip_h==(side==1) and portrait.texture==null,"atlas idle portrait active and facing correctly")
			if idle:
				var frames: SpriteFrames = game.catalog.frames_for(fighter["id"])
				check(idle.sprite_frames==frames and idle.animation in [&"idle",&"run",&"jump"] and idle.is_playing() and frames.get_frame_count(&"idle")==2, "selected idle uses the cached two-frame roster animation")
				var offset: Vector2 = game.catalog.visual_settings(fighter["id"])["offset"]
				var displacement := idle.position-Vector2(portrait.size.x*0.5,portrait.size.y-10.0)
				check(idle.offset==offset and absf(displacement.x)<=31.01 and displacement.y<=0.01 and displacement.y>=-17.01,"preview uses a stable atlas origin and stays in its motion bounds")
			check(story_name.text==fighter["name"] and story_copy.text==fighter["bio"],"story follows the selected fighter in slot %d/%d" % [side,i])
			check(story_copy.get_line_count()<=story_copy.get_visible_line_count() and story_copy.position.y+story_copy.size.y<=story.size.y,"wrapped bio fits %s: %d lines / %d visible, rect %.1f / %.1f" % [fighter["id"],story_copy.get_line_count(),story_copy.get_visible_line_count(),story_copy.position.y+story_copy.size.y,story.size.y])
			for j in range(game.catalog.roster.size()):
				check(bench.get_node("Roster%d" % j).button_pressed==(j==i),"selection highlight matches active fighter")
	await click(options)
	check(cpu_cycle.is_visible_in_tree() and graphics_cycle.is_visible_in_tree(),"match options reveals both controls")
	await click(options)
	check(not graphics_cycle.is_visible_in_tree(),"match options can close without changing the selected fighters")
	if mobile:
		for i in range(3):
			next.pressed.emit()
		if DisplayServer.get_name()!="headless":
			await create_timer(0.17).timeout
		await touch(bench.get_node("Roster3"))
		check(game.pick2.selected==3,"simulated touchscreen reaches roster tile")
		check(story_copy.text==game.catalog.roster[3]["bio"],"touch selection updates opponent story")
	await click(tab1)
	await click(bench.get_node("Roster0"))
	await click(tab2)
	await click(bench.get_node("Roster1"))
	await click(tab1)
	var idle1 := game.portrait1.get_node("IdlePreview") as AnimatedSprite2D
	var idle2 := game.portrait2.get_node("IdlePreview") as AnimatedSprite2D
	var home1 := Vector2(game.portrait1.size.x*0.5,game.portrait1.size.y-10.0)
	var home2 := Vector2(game.portrait2.size.x*0.5,game.portrait2.size.y-10.0)
	var tween1 := idle1.get_meta(&"entrance") as Tween
	var tween2 := idle2.get_meta(&"entrance") as Tween
	game.pickmap.item_selected.emit(game.pickmap.selected)
	check(idle1.get_meta(&"entrance")==tween1 and idle2.get_meta(&"entrance")==tween2,"changing arena does not restart entrance motion")
	await click(options)
	check(idle1.get_meta(&"entrance")==tween1 and idle2.get_meta(&"entrance")==tween2,"changing settings visibility does not restart entrance motion")
	await click(options)
	var frame_events := [0,0]
	idle1.frame_changed.connect(func(): frame_events[0] += 1)
	idle2.frame_changed.connect(func(): frame_events[1] += 1)
	var furthest := Vector2.ZERO
	var lift := Vector2.ZERO
	var poses := [{},{}]
	var capture_hop := "--entrance-captures" in OS.get_cmdline_user_args()
	var captured := [false,false]
	var deadline := Time.get_ticks_msec()+4000
	while (idle1.has_meta(&"entrance") or idle2.has_meta(&"entrance")) and Time.get_ticks_msec()<deadline:
		furthest.x = maxf(furthest.x,idle1.position.x-home1.x)
		furthest.y = maxf(furthest.y,home2.x-idle2.position.x)
		lift.x = maxf(lift.x,home1.y-idle1.position.y)
		lift.y = maxf(lift.y,home2.y-idle2.position.y)
		if capture_hop:
			for i in range(2):
				var sprite := idle1 if i==0 else idle2
				var home := home1 if i==0 else home2
				if not captured[i] and sprite.animation==&"jump" and home.y-sprite.position.y>12.0:
					captured[i] = true
					await capture("entrance-hop-%d" % (i+1))
		poses[0][idle1.animation] = true
		poses[1][idle2.animation] = true
		await process_frame
	check(furthest.x>25 and furthest.y>25 and lift.x>12 and lift.y>12,"both fighters advance inward and hop")
	check(poses[0].has(&"run") and poses[0].has(&"jump") and poses[1].has(&"run") and poses[1].has(&"jump"),"both fighters use their original run and jump poses")
	check(idle1.position.is_equal_approx(home1) and idle2.position.is_equal_approx(home2),"both fighters return exactly to their foot anchors")
	check(idle1.animation==&"idle" and idle2.animation==&"idle" and not idle1.has_meta(&"entrance") and not idle2.has_meta(&"entrance"),"entrance settles into normal idle without repeating")
	await create_timer(0.8).timeout
	check(frame_events[0]>=2 and frame_events[1]>=2,"both selected portraits animate without menu input")
	idle1.set_frame_and_progress(1,0.3)
	idle2.set_frame_and_progress(1,0.4)
	game.pickmap.item_selected.emit(game.pickmap.selected)
	check(idle1.frame==1 and is_equal_approx(idle1.frame_progress,0.3) and idle2.frame==1 and is_equal_approx(idle2.frame_progress,0.4),"map refresh does not restart either idle")
	var titan_id: String = game.catalog.roster[4]["id"]
	var titan_sheet: String = game.catalog.sheet_paths[titan_id]
	await click(bench.get_node("Roster2"))
	var old_entrance := idle1.get_meta(&"entrance") as Tween
	game.catalog.sheet_paths.erase(titan_id)
	await click(bench.get_node("Roster4"))
	check(game.portrait1.texture!=null and not idle1.visible and not idle1.is_playing(),"unavailable idle sheet falls back to the static portrait")
	check(not old_entrance.is_valid() and not idle1.has_meta(&"entrance"),"reselection kills the old animation even on static fallback")
	game.catalog.sheet_paths[titan_id] = titan_sheet
	await click(bench.get_node("Roster0"))
	check(game.portrait1.texture==null and idle1.visible and idle1.is_playing(),"selecting an animated fighter clears the fallback")
	await capture("fighter-select")
	if "--idle-frames" in OS.get_cmdline_user_args():
		await create_timer(1.2).timeout
		idle1.pause()
		idle2.pause()
		for i in range(2):
			idle1.set_frame_and_progress(i,0.0)
			idle2.set_frame_and_progress(i,0.0)
			await capture("idle-pose-%d" % i)
		idle1.play()
		idle2.play()
	if "--titan-story" in OS.get_cmdline_user_args():
		await click(bench.get_node("Roster4"))
		await capture("titan-story")
		await click(bench.get_node("Roster0"))
	# Force a fresh entrance, then close the chooser while still in its first phase.
	await click(bench.get_node("Roster2"))
	await click(bench.get_node("Roster0"))
	var leaving_entrance := idle1.get_meta(&"entrance") as Tween
	await click(fight)
	check(game.selection[1]==0 and game.selection[2]==1,"Fight retains both selected fighters")
	for i in range(100):
		if game.running:
			break
		await process_frame
	check(game.running,"Fight opens a match")
	await process_frame
	await process_frame
	check(not is_instance_valid(idle1) and not leaving_entrance.is_valid(),"closing the chooser frees the sprite and its pending animation")
	game.queue_free()
	await process_frame
	print("FIGHTER_SELECT_RESULT mobile=%s checks=%d failures=%d" % [mobile,checks,failures])
	quit(0 if failures==0 else 1)
