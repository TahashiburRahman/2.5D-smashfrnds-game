extends SceneTree

class Phone extends "res://scripts/main.gd":
	func runtime_platform() -> String:
		return "iOS"

var failed := 0
var capture := "--capture" in OS.get_cmdline_user_args()
func verify(value: bool, why: String) -> void:
	if not value:
		push_error(why)
		failed += 1

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	root.size = Vector2i(740,333)
	var game := Phone.new()
	root.add_child(game)
	await process_frame
	game.show_menu()
	await process_frame
	if capture:
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://compact-first.png")
	var bench := game.menu.find_child("SharedRoster",true,false)
	var prev := bench.get_node("PreviousFighter") as Button
	var next := bench.get_node("NextFighter") as Button
	var left := bench.get_node("EditPlayerOne") as Button
	var right := bench.get_node("EditOpponent") as Button
	verify(prev.size.x >= 96 and prev.size.y >= 96,"compact arrows reach phone minimum")
	var fight := game.menu.find_child("FightAction",true,false) as Button
	verify(fight != null and fight.size.y >= 96,"compact Fight has at least 96 logical pixels of height")
	game.menu.find_child("MatchOptionsToggle",true,false).pressed.emit()
	verify(not fight.get_global_rect().intersects(game.quality_option.get_global_rect()),"Fight does not cover expanded options")
	game.menu.find_child("MatchOptionsToggle",true,false).pressed.emit()
	for i in range(10):
		var tile := bench.get_node("Roster%d" % i) as Button
		verify(tile.visible == (i < 5),"initial page visibility %d" % i)
		verify(tile.size.x >= 96 and tile.size.y >= 96,"compact tile minimum %d" % i)
	prev.pressed.emit()
	verify(game.pick1.selected == 9 and game.pick2.selected == 1,"previous wraps P1 alone")
	verify(bench.get_node("Roster9").visible and not bench.get_node("Roster0").visible,"wrap updates page")
	if capture:
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://compact-second.png")
	bench.get_node("Roster7").pressed.emit()
	verify(game.pick1.selected == 7,"second-page Fighter button chooses P1")
	right.pressed.emit()
	verify(bench.get_node("Roster1").visible and not bench.get_node("Roster7").visible,"opponent restores own page")
	for i in range(4):
		next.pressed.emit()
	verify(game.pick2.selected == 5 and game.pick1.selected == 7,"next crosses opponent page seam only")
	verify(bench.get_node("Roster5").visible and not bench.get_node("Roster1").visible,"opponent next page displayed")
	left.pressed.emit()
	verify(game.pick1.selected == 7 and bench.get_node("Roster7").visible,"P1 page and selection preserved")
	var original_view := root.get_visible_rect().size
	verify(game.mobile_backdrop.size.is_equal_approx(original_view),
		"mobile backdrop fills the initial viewport via its full-rect anchors")
	root.size = Vector2i(790,340)
	await process_frame
	verify(not root.get_visible_rect().size.is_equal_approx(original_view),
		"resize changes logical viewport size")
	verify(game.mobile_backdrop.size.is_equal_approx(root.get_visible_rect().size),
		"mobile backdrop tracks a resized viewport")
	print("Compact roster probe failures: ",failed)
	quit(failed)
