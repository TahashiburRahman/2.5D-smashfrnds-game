extends SceneTree
## Exercises the actual project entrypoint and its START button.

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var startup := str(ProjectSettings.get_setting("application/run/main_scene"))
	var launch := (load(startup) as PackedScene).instantiate()
	root.add_child(launch)
	current_scene = launch
	await process_frame
	var start := launch.get_node_or_null("StartAction") as Button
	if start == null:
		push_error("Project entrypoint must contain START")
		quit(1)
		return
	while not start.visible:
		var lane := launch.find_child("LaunchLoadingLane", true, false) as Control
		if lane == null or not lane.clip_contents or not lane.has_node("LoadingTitanDash"):
			push_error("Loading must keep Titan in its own clipped lane")
			quit(1)
			return
		await process_frame
	if launch.find_child("LoadingTitanDash", true, false) != null or root.gui_get_focus_owner() != start:
		push_error("Project entrypoint must reveal a focused START button")
		quit(1)
		return
	start.pressed.emit()
	for i in range(240):
		if is_instance_valid(current_scene) and current_scene.scene_file_path == "res://scenes/main.tscn" and current_scene.has_method("show_menu"):
			print("SMASHFRNDS_LAUNCH_START_RESULT checks=3 failures=0")
			quit()
			return
		await process_frame
	push_error("START did not open SmashFrnds main scene")
	quit(1)
