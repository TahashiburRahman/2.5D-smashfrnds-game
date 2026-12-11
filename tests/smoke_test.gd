extends SceneTree
const Probe = preload("res://scripts/runtime_probe.gd")

func _initialize() -> void:
	call_deferred("run_tests")

func run_tests() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	var probe = Probe.new()
	var status: int = await probe.run(game)
	# The last KO deliberately returns to the menu before FINISH expires.
	# Let the canceled transition unwind while game is still in the tree.
	await create_timer(game.FINISH_DURATION).timeout
	await process_frame
	game.queue_free()
	await process_frame
	quit(status)
