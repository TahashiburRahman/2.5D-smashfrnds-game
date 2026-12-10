extends SceneTree
## Runs the existing game with a graphical renderer and captures real viewport pixels.
const OUT := "res://docs/screenshots"
var failed := false

func _initialize() -> void:
	call_deferred("run")

func frames(count: int) -> void:
	for i in range(count):
		await process_frame

func capture(name: String) -> void:
	await frames(3)
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	if image == null or image.is_empty():
		push_error("No rendered image for "+name)
		failed = true
		return
	if image.get_width()!=1280 or image.get_height()!=720:
		image.resize(1280,720,Image.INTERPOLATE_LANCZOS)
	var colors := {}
	for y in range(0,image.get_height(),24):
		for x in range(0,image.get_width(),24):
			colors[image.get_pixel(x,y).to_html(false)] = true
	if colors.size()<40:
		push_error("Blank or invalid frame: "+name)
		failed = true
		return
	var path := ProjectSettings.globalize_path(OUT+"/"+name+".png")
	var result := image.save_png(path)
	if result!=OK:
		push_error("Cannot save screenshot: "+path)
		failed = true
	else:
		print("CAPTURED ",path," (",colors.size()," sampled colors)")

func approach(game, both: bool) -> void:
	Input.action_press("p1_right")
	if both:
		Input.action_press("p2_left")
	for i in range(100):
		await physics_frame
		if absf(game.fighters[0].position.x-game.fighters[1].position.x)<95:
			break
	Input.action_release("p1_right")
	Input.action_release("p2_left")

func run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("Screenshot capture needs a graphical display")
		quit(1)
		return
	seed(71)
	root.size = Vector2i(1280,720)
	var err := DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	if err!=OK and err!=ERR_ALREADY_EXISTS:
		quit(1)
		return
	var scene: PackedScene = load("res://scenes/main.tscn")
	var game = scene.instantiate()
	root.add_child(game)
	await frames(15)
	if not game.catalog.problems.is_empty():
		push_error("Game asset initialization failed")
		quit(1)
		return
	await capture("01-character-selection")
	game.show_loading()
	await capture("00-loading-screen")
	game.selection = [0,0,2,1]
	game.start_match()
	await frames(30)
	await approach(game,false)
	Input.action_press("p1_heavy")
	await frames(2)
	Input.action_release("p1_heavy")
	await frames(13)
	await capture("02-player-vs-cpu")
	game.selection = [1,5,7,2]
	game.start_match()
	await frames(30)
	await approach(game,true)
	Input.action_press("p1_light")
	await frames(2)
	Input.action_release("p1_light")
	await frames(7)
	# Refresh gallery with the narrow side-gap guide and new health indicators.
	game.set_guide(true)
	await capture("03-local-multiplayer")
	game.queue_free()
	await frames(2)
	print("SCREENSHOT_CAPTURE_RESULT success=",not failed)
	quit(1 if failed else 0)
