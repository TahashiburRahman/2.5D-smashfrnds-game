extends SceneTree
const Manifest = preload("res://scripts/roster_manifest.gd")
class Phone extends "res://scripts/standard_game.gd":
	func runtime_platform() -> String: return "Android"
	func mobile_safe_area(view_size: Vector2) -> Rect2:
		return Rect2(53,6,view_size.x-63,view_size.y-16)
var checks := 0
var fails := 0
var game
func _initialize() -> void: call_deferred("run")
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		fails += 1
		push_error(label)
func tap(control: Control) -> void:
	assert(is_instance_valid(control) and control.is_visible_in_tree())
	var pointer := InputEventMouseButton.new()
	pointer.button_index = MOUSE_BUTTON_LEFT
	pointer.position = control.get_global_transform_with_canvas()*(control.size*0.5)
	pointer.pressed = true
	root.push_input(pointer,true)
	pointer.pressed = false
	root.push_input(pointer,true)
func touch_swipe(track: Control) -> void:
	var start: Vector2 = track.swipe_area().get_center()
	var transform := track.get_global_transform_with_canvas()
	var down := InputEventScreenTouch.new()
	down.index = 2
	down.pressed = true
	down.position = transform*start
	root.push_input(down,true)
	var drag := InputEventScreenDrag.new()
	drag.index = 2
	drag.position = transform*(start-Vector2(108,0))
	root.push_input(drag,true)
	var up := InputEventScreenTouch.new()
	up.index = 2
	up.position = drag.position
	up.pressed = false
	root.push_input(up,true)
func wait_secs(seconds: float) -> void:
	await create_timer(seconds).timeout
func run() -> void:
	var phone := "--phone" in OS.get_cmdline_user_args()
	root.size=Vector2i(1216,548) if phone else Vector2i(1280,720)
	if phone:
		# Same production gameplay tree with an injected Android safe area;
		# the unmodified launch screen routes to this same Mode & Arena menu.
		set_meta(&"smashfrnds_open_setup",true)
		game=Phone.new()
		root.add_child(game)
	else:
		var launch := (load("res://scenes/launch.tscn") as PackedScene).instantiate()
		root.add_child(launch)
		current_scene=launch
		await process_frame
		var start: Button = launch.get_node("StartAction")
		for i in range(90):
			if start.visible: break
			await wait_secs(.025)
		tap(start)
		for i in range(90):
			if is_instance_valid(current_scene) and current_scene.scene_file_path=="res://scenes/main.tscn": break
			await wait_secs(.025)
		game=current_scene
	await process_frame
	check(game.menu.name==&"ModeMapSetup","real Mode & Arena opens first")
	tap(game.menu.find_child("SetupReady",true,false))
	await process_frame
	var track: Control = game.menu.find_child("SharedRoster",true,false)
	var left: AnimatedSprite2D = game.portrait1.get_node("IdlePreview")
	var right: AnimatedSprite2D = game.portrait2.get_node("IdlePreview")
	check(game.uses_touch_ui()==phone and track!=null,"correct desktop or Android-sized picker")
	check(not left.flip_h and right.flip_h,"fighters face inward")
	var home: Array[Vector2] = [
		Vector2(game.portrait1.size.x*0.5,game.portrait1.size.y-18.0),
		Vector2(game.portrait2.size.x*0.5,game.portrait2.size.y-18.0)]
	var max_in := [0.0,0.0]
	var max_up := [0.0,0.0]
	var launch_frames: Array = [[],[]]
	var launch_starts: Array = [[],[]]
	var previous: Array[StringName] = [left.animation,right.animation]
	var elapsed := 0.0
	var previous_inward: Array[float] = [
		left.position.x-home[0].x, home[1].x-right.position.x]
	var opposite_frames := 0
	# Record the actual jump clip transitions against Godot's frame clock.
	for i in range(299):
		await process_frame
		elapsed += root.get_process_delta_time()
		var steps_now: Array[float] = [left.position.x-home[0].x,home[1].x-right.position.x]
		var dl := steps_now[0]-previous_inward[0]
		var dr := steps_now[1]-previous_inward[1]
		check(absf(steps_now[0]+steps_now[1]-27.0)<0.01,"P1 advances while P2 gives ground on the very same beat")
		if absf(dl)>0.1:
			check(dl*dr<0.0,"both moving fighters travel in opposite directions relative to opponents")
			opposite_frames += 1
		previous_inward=steps_now
		for n in range(2):
			var sprite := left if n==0 else right
			var d := sprite.position-home[n]
			var inward := d.x*(1.0 if n==0 else -1.0)
			if sprite.animation==&"jump" and previous[n]!=&"jump":
				launch_frames[n].append(elapsed)
				launch_starts[n].append(inward)
			previous[n] = sprite.animation
			max_in[n]=maxf(max_in[n],inward)
			max_up[n]=maxf(max_up[n],-d.y)
			check(inward>=-0.01 and inward<=27.01 and d.y>=-35.0 and d.y<=0.01,"loop stays inside authored portrait bounds")
	for n in range(2):
		check(launch_frames[n].size()>=8 and max_in[n]>25.0 and max_up[n]>30.0,"P%d sustains the forward and backward hops" % (n+1))
		for i in range(1,launch_frames[n].size()):
			var interval: float = launch_frames[n][i]-launch_frames[n][i-1]
			check(absf(interval-0.5)<=0.034,"P%d starts each next hop after half a second (observed %.3f)" % [n+1,interval])
			check(absf(launch_starts[n][i]-launch_starts[n][i-1])>24.0,
				"P%d alternates between the inside and outside takeoff points" % (n+1))
		print("HERO_PREVIEW_HOP_TIMES slot=%d times=%s"%[n+1,launch_frames[n]])
	check(opposite_frames>160,"opposite travel persists across many beats")
	var loop: Tween = game.hero_preview_clock
	var phase_before: float = game.hero_preview_phase
	if phone: touch_swipe(track)
	else: tap(track.get_node("NextFighter"))
	await process_frame
	check(game.pick1.selected==1 and game.fighter_name1.text=="MEILIN","actual roster gesture changes P1")
	var delta_phase: float = fposmod(game.hero_preview_phase-phase_before,1.0)
	check(game.hero_preview_clock==loop and loop.is_running() and delta_phase<0.055
		and absf(left.position.x-home[0].x+home[1].x-right.position.x-27.0)<0.01,
		"changing one fighter preserves the shared phase and opposite travel")
	for i in range(Manifest.COUNT):
		check(left.visible and left.is_playing() and game.hero_preview_clock==loop,"Roster entry %d retains shared motion"%i)
		tap(track.get_node("NextFighter"))
		await process_frame
	tap(game.menu.find_child("MenuAudioSettings",true,false))
	await process_frame
	var hold := left.position
	await wait_secs(.4)
	check(not loop.is_running() and not left.is_playing() and left.position==hold,"invisible audio-covered picker stops animating")
	tap(game.audio_panel.find_child("CloseAudioSettings",true,false))
	await process_frame
	check(loop.is_running() and left.is_playing(),"return to picker resumes")
	tap(game.menu.find_child("FightAction",true,false))
	await process_frame
	check(not loop.is_valid() and game.hero_preview_clock==null,"confirming matchup cancels the shared clock")
	for i in range(90):
		if game.running: break
		await wait_secs(.025)
	check(game.running and game.fighters.size()==2,"same Start Match action still reaches live gameplay")
	game.queue_free()
	await process_frame
	print("HERO_PREVIEW_MOTION_RESULT phone=%s checks=%d failures=%d" % [phone,checks,fails])
	quit(0 if fails==0 else 1)
