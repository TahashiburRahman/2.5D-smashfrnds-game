extends SceneTree

const Taal = preload("res://extras/taal/taal.gd")
const TaalVisuals = preload("res://extras/taal/taal_visuals.gd")
var game
var tests := 0
var failures := 0
var input := {}
var partner_input := {}

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	tests += 1
	if not ok:
		failures += 1
		push_error(message)

func settle(ticks: int) -> void:
	for i in range(ticks):
		await physics_frame
		await process_frame

func reset_and_position() -> void:
	input.clear()
	partner_input.clear()
	game.start_match()
	game.taal.external_input = func(action: String,_held: bool): return bool(input.get(action,false))
	game.fighters[1].external_input = func(action: String,_held: bool): return bool(partner_input.get(action,false))
	game.taal.position.x = 590.0
	game.fighters[1].position.x = 646.0
	await settle(12)

func run() -> void:
	var scene := load("res://tests/taal_lab/training.tscn") as PackedScene
	game = scene.instantiate()
	root.add_child(game)
	await settle(12)
	var require_approved := "--taal-require-approved-art" in OS.get_cmdline_user_args()
	check(not require_approved or game.visual_bundle["approved"],"approved art is required for this run")
	check(game.lan==null,"LAN is disabled even when the normal preview is requested")
	if game.visual_bundle["approved"]:
		var frames: SpriteFrames = game.visual_bundle["frames"]
		var idle := frames.get_frame_texture(&"idle",0) as AtlasTexture
		var heavy := frames.get_frame_texture(&"heavy_attack",1) as AtlasTexture
		check(idle!=null and idle.filter_clip and idle.region==Rect2(0,0,256,256),"idle loads exact 256 px atlas cell")
		check(heavy!=null and heavy.filter_clip and heavy.region==Rect2(768,512,256,256),"Downbeat contact loads standard cell eleven")
		check(game.visual_bundle["portrait"].resource_path==TaalVisuals.PORTRAIT,"HUD uses the approved portrait")
		check(game.visual_bundle["visual"]["offset"]==Vector2(0,-96),"approved art follows standard centered foot anchor")
	check(game.running and game.taal.fighter_id=="taal" and game.fighters[0]==game.taal,"training entry starts the real local match with Taal")
	check(game.catalog.roster.size()==10 and game.catalog.roster.all(func(entry): return entry["id"]!="taal"),"production roster count and identities unchanged")
	check(game.taal.is_on_floor() and game.stats[0].text.contains("Taal") and game.beat_meter.visible,"training has grounded player and onscreen timing HUD")
	check(Taal.in_beat_window(0.12,true) and Taal.in_beat_window(1.08,true),"both beat window boundaries inclusive")
	check(Taal.in_beat_window(1.2,true) and Taal.in_beat_window(-0.01,true),"window wraps across the beat")
	check(not Taal.in_beat_window(0.121,true) and not Taal.in_beat_window(1.079,true),"just beyond either window is off beat")
	check(not Taal.in_beat_window(0.0,false),"airborne at the pulse is not on beat")
	if "--taal-beat-audio" in OS.get_cmdline_user_args():
		check(game.beat_click.stream.get_length()>0.08,"optional drum cue has a short real audio sample")
		game.taal.beat_phase = Taal.BEAT_PERIOD-0.015
		game.last_beat_phase = game.taal.beat_phase
		await settle(2)
		check(game.beat_click.playing,"the wrap triggers the optional beat cue")
		game.beat_click.stop()
	else:
		check(game.beat_click==null,"default lab does not add a sound player")
	await reset_and_position()
	input["right"] = true
	var old_x: float = game.taal.position.x
	await settle(8)
	check(game.taal.position.x>old_x+6.0,"base fighter movement can be used from the lab")
	await reset_and_position()
	game.taal.beat_phase = 0.0
	input["heavy"] = true
	await settle(1)
	input.clear()
	var timed_recovery: float = game.taal.attack_left
	check(game.taal.last_heavy=="ON BEAT" and game.taal.heavy_uses==1,"one grounded timed heavy commits")
	await settle(6)
	input["heavy"] = true
	await settle(1)
	input.clear()
	check(game.taal.heavy_uses==1 and game.taal.last_heavy=="ON BEAT","busy repeated input cannot change the committed timing")
	await settle(14)
	check(is_equal_approx(game.fighters[1].health(),85.0),"real combat resolver applies one 15 HP on-beat hit")
	await reset_and_position()
	game.taal.beat_phase = 0.0
	partner_input["block"] = true
	input["heavy"] = true
	await settle(1)
	input.clear()
	await settle(20)
	var blocked_damage := Taal.TIMED_DAMAGE*float(game.fighters[1].profile["guard"])
	check(is_equal_approx(game.fighters[1].health(),100.0-blocked_damage),"timed heavy respects ordinary opponent guard")
	await reset_and_position()
	game.taal.beat_phase = 0.6
	input["heavy"] = true
	await settle(1)
	input.clear()
	check(game.taal.last_heavy=="OFF BEAT" and game.taal.attack_left>=timed_recovery+0.32,"off beat commits to added recovery")
	await settle(20)
	check(is_equal_approx(game.fighters[1].health(),94.0),"real resolver applies 6 HP for the mistimed hit")
	await reset_and_position()
	game.fighters[1].position.x = 645.0
	game.taal.facing = -1
	game.taal.beat_phase = 0.6
	input["heavy"] = true
	await settle(1)
	input = {"block":true}
	# Wait until the ordinary heavy would already have recovered before punishing.
	await settle(29)
	check(is_equal_approx(game.fighters[1].health(),100.0) and game.taal.attack_left>0.0 and not game.taal.guard,"mistimed whiff leaves Taal unable to guard during extra recovery")
	partner_input["light"] = true
	await settle(1)
	partner_input.clear()
	await settle(10)
	check(game.taal.health()<100.0,"the normal opposing light punishes the extended opening")
	await reset_and_position()
	input["jump"] = true
	await settle(3)
	input.clear()
	game.taal.beat_phase = 0.0
	input["heavy"] = true
	await settle(1)
	input.clear()
	check(not game.taal.is_on_floor() and game.taal.last_heavy=="OFF BEAT","airborne heavy remains mistimed at the pulse")
	await reset_and_position()
	var before_pause: float = game.taal.beat_phase
	game.toggle_pause()
	await settle(4)
	check(is_equal_approx(game.taal.beat_phase,before_pause),"pause freezes the beat clock")
	game.toggle_pause()
	game.taal.position = Vector2(-130.0,900.0)
	await settle(3)
	check(is_equal_approx(game.taal.health(),75.0) and game.taal.respawn_epoch==1 and game.taal.position.x>640.0,"real fall costs 25 HP and respawns across arena")
	check(absf(game.taal.beat_phase-Taal.BEAT_PERIOD*0.5)<0.1 and game.taal.last_heavy.is_empty(),"fall resets beat/readout without leaking prior timing")
	await reset_and_position()
	game.show_menu()
	await process_frame
	check(not game.running and game.catalog.roster.size()==10,"leaving training returns to an unmodified ten-fighter picker")
	game.queue_free()
	await process_frame
	print("TAAL_LAB_RESULT checks=%d failures=%d" % [tests,failures])
	quit(0 if failures==0 else 1)
