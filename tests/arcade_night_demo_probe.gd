extends SceneTree
const Bracket = preload("res://scripts/arcade_bracket.gd")
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func button_text(node: Node, value: String) -> Button:
	if node is Button and node.text == value:
		return node
	for child in node.get_children():
		var found := button_text(child, value)
		if found != null:
			return found
	return null

func press(node: Node, value: String) -> bool:
	var b := button_text(node, value)
	check(b != null, "button present: " + value)
	if b == null:
		return false
	b.pressed.emit()
	return true

func frames(n: int) -> void:
	for i in range(n):
		await physics_frame
		await process_frame

func run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	if not press(game.menu, "ARCADE NIGHT"):
		quit(1)
		return
	var arcade = game.arcade
	check(arcade.active and arcade.bracket.phase() == Bracket.Phase.EMPTY, "entry opens registration")
	press(game.menu, "START MATCH")
	check(arcade.bracket.player_name(3) == "Player 4", "four slots submit")
	press(game.menu, "START MATCH")
	await frames(6)
	check(game.running and not game.fighters[0].cpu and not game.fighters[1].cpu, "first pairing starts a standard local two-human match")
	game.toggle_pause()
	press(game.overlay, "LEAVE BRACKET MATCH")
	check(not game.running and not game.paused and arcade.bracket.current_pair() == Vector2i(0, 1), "leaving pause reschedules the same semifinal")

	press(game.menu, "START MATCH")
	await frames(6)
	game.time_left = 0
	await frames(70)
	check(not game.running and arcade.bracket.current_pair() == Vector2i(0, 1), "timer draw returns to same matchup")
	press(game.menu, "START MATCH")
	await frames(6)
	game.fighters[1].damage = 100
	await frames(70)
	check(arcade.bracket.current_pair() == Vector2i(2, 3), "first health KO advances to second semifinal")
	press(game.menu, "START MATCH")
	await frames(6)
	game.fighters[0].damage = 100
	await frames(70)
	check(arcade.bracket.current_pair() == Vector2i(0, 3), "final uses the two winners")
	press(game.menu, "START MATCH")
	await frames(6)
	game.fighters[0].damage = 100
	await frames(70)
	check(arcade.bracket.phase() == Bracket.Phase.COMPLETE and arcade.bracket.champion() == 3, "final health KO declares champion")
	press(game.menu, "RESTART BRACKET")
	check(arcade.bracket.current_pair() == Vector2i(0, 1) and arcade.bracket.champion() == -1, "restart keeps names, clears progress")
	press(game.menu, "MAIN MENU")
	check(not arcade.active and game.selection == [0, 0, 1, 0], "main menu restores normal match selection")
	game.queue_free()
	await process_frame
	print("SMASHFRNDS_ARCADE_DEMO_RESULT checks=%d failures=%d" % [checks, failures])
	quit(1 if failures else 0)
