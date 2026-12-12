extends SceneTree
const Manifest = preload("res://scripts/roster_manifest.gd")
const Special = preload("res://scripts/command_specials.gd")
const Pose = preload("res://scripts/command_special_pose.gd")
var checks := 0
var failed := 0
var out := ""
func _initialize() -> void: call_deferred("run")
func check(ok: bool, why: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(why)
func ticks(n: int) -> void:
	for i in range(n):
		await physics_frame
		await process_frame
func key(code: int, pressed: bool) -> void:
	var e := InputEventKey.new()
	e.physical_keycode=code
	e.pressed=pressed
	Input.parse_input_event(e)
func tap(code: int) -> void:
	key(code,true)
	await ticks(2)
	key(code,false)
	await ticks(2)
func screenshot(id: String, phase: String) -> void:
	if out.is_empty() or DisplayServer.get_name()=="headless":
		return
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(out+"/"+id+"-"+phase+".png")==OK,id+" "+phase+" screenshot")
func run() -> void:
	out=OS.get_environment("COMMAND_POSE_CAPTURES")
	root.size=Vector2i(864,486)
	var game = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	root.add_child(game)
	await ticks(3)
	check(game.catalog.roster.size()==Manifest.COUNT and Pose.TRACKS.size()==Manifest.COUNT,"all roster fighters have choreographed command tracks")
	var fingerprints: Dictionary = {}
	for i in range(game.catalog.roster.size()):
		var id: String = game.catalog.roster[i].id
		var move: Dictionary = Special.MOVES[id]
		var signature := str(Pose.TRACKS[move.kind])
		check(not fingerprints.has(signature),id+" has its own pose sequence")
		fingerprints[signature] = true
		var rival := posmod(i+3,game.catalog.roster.size())
		game.selection=[1,i,rival,0]
		game.start_match()
		var f = game.fighters[0]
		var target = game.fighters[1]
		f.position.x=540.0
		target.position.x=632.0
		await ticks(10)
		await tap(KEY_H)
		await tap(KEY_R)
		await tap(KEY_F)
		check(f.command_move.get("name","")==move.name,id+" activates through actual Block Dodge Light input")
		var observed: Dictionary = {}
		var elapsed_previous := -1.0
		for step in range(120):
			var t: float = f.attack_elapsed
			if f.command_move.is_empty():
				break
			var expectation := Pose.sample(move,t)
			var clip: StringName = expectation.clip
			check(f.art.sprite_frames.has_animation(clip) and expectation.frame < f.art.sprite_frames.get_frame_count(clip),id+" referenced atlas pose exists")
			check(f.art.animation==clip and f.art.frame==expectation.frame,id+" rendered body follows the actual combat clock, dt "+str(t))
			var phase := "windup" if t<move.windup else ("active" if t<move.windup+move.active else "recovery")
			var window := {"windup":float(move.windup)-0.035,"active":float(move.windup),"recovery":float(move.windup+move.active)+0.04}
			if not observed.has(phase) and t>=float(window[phase]):
				observed[phase] = [clip,expectation.frame]
				await screenshot(id,phase)
			if t<move.windup:
				check(target.health()==100.0,id+" body telegraph precedes damage")
			if elapsed_previous>=0.0 and elapsed_previous<move.windup and t>=move.windup:
				var first := Pose.sample(move,float(move.windup))
				check(clip==first.clip and expectation.frame==first.frame,id+" authored strike pose begins on active boundary")
			elapsed_previous=t
			await ticks(1)
		check(observed.size()==3 and observed.windup!=observed.active and observed.active!=observed.recovery,
			id+" has distinct windup, impact and recovery")
		check(target.health()==60.0,id+" visual phase timing still permits exactly one 40 HP hit")
		check(f.command_move.is_empty(),id+" returns to native pose handling at recovery end")
		await ticks(4)
	game.queue_free()
	await process_frame
	print("COMMAND_SPECIAL_POSE_RESULT fighters=%d checks=%d failures=%d" % [fingerprints.size(),checks,failed])
	quit(0 if failed==0 else 1)
