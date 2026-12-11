extends SceneTree
## Real renderer lab screenshot, not a production build.
func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	if DisplayServer.get_name()=="headless":
		quit(2)
		return
	var game = load("res://tests/taal_lab/training.tscn").instantiate()
	root.add_child(game)
	for i in range(25):
		await physics_frame
	if not game.visual_bundle["approved"] or not game.taal.is_on_floor():
		quit(3)
		return
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image.save_png("user://Taal-V4-Training-Approved-Art.png")!=OK:
		quit(4)
		return
	print("TAAL_ART_CAPTURE stance=",game.taal.art.animation," frame=",game.taal.art.frame)
	game.fighters[1].position.x = game.taal.position.x+78.0
	game.fighters[1].external_input = func(_action: String,_held: bool): return false
	var press := {"heavy":true}
	game.taal.beat_phase = 0.0
	game.taal.external_input = func(action: String,_held: bool): return bool(press.get(action,false))
	for frame in range(30):
		await process_frame
		if game.taal.art.animation==&"heavy_attack" and game.taal.art.frame==1:
			await RenderingServer.frame_post_draw
			image = root.get_texture().get_image()
			if image.save_png("user://Taal-V4-Downbeat-Contact.png")!=OK:
				quit(4)
				return
			print("TAAL_ART_CAPTURE Downbeat contact frame=1 timing=",game.taal.last_heavy)
			game.queue_free()
			await process_frame
			quit(0)
			return
	push_error("Timed heavy contact frame was not reached")
	quit(5)
