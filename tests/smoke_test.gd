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
	game.queue_free()
	await process_frame
	quit(status)
