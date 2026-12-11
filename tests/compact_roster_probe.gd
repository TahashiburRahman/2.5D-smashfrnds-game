extends SceneTree

class Phone extends "res://scripts/standard_game.gd":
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
	verify(prev.size.x >= 72 and prev.size.y >= 96,"compact arrows reach phone minimum")
	var fight := game.menu.find_child("FightAction",true,false) as Button
	verify(fight != null and fight.size.y >= 96,"compact Fight has at least 96 logical pixels of height")
	game.menu.find_child("MatchOptionsToggle",true,false).pressed.emit()
	verify(not fight.get_global_rect().intersects(game.menu.find_child("RecoveryCycle",true,false).get_global_rect()),"Fight does not cover expanded options")
	game.menu.find_child("MatchOptionsToggle",true,false).pressed.emit()
	for i in range(11):
		var tile := bench.get_node("Roster%d" % i) as Button
		verify(tile.visible == (i in [9,10,0,1,2]),"initial carousel visibility %d" % i)
		if tile.visible:
			verify(tile.size.x >= 108 and tile.size.y >= 75,"compact card touch target %d" % i)
	prev.pressed.emit()
	verify(game.pick1.selected == 10 and game.pick2.selected == 1,"previous wraps to Taal on P1 only")
	verify(bench.get_node("Roster10").visible and bench.get_node("Roster0").visible,"Taal is not isolated from neighboring cards")
	if capture:
		await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("user://compact-wrap.png")
	bench.get_node("Roster8").pressed.emit()
	verify(game.pick1.selected == 8,"neighboring fighter card chooses P1")
	right.pressed.emit()
	verify(bench.get_node("Roster1").visible and not bench.get_node("Roster8").visible,"opponent restores own center")
	for i in range(4):
		next.pressed.emit()
	verify(game.pick2.selected == 5 and game.pick1.selected == 8,"next moves opponent only")
	verify(bench.get_node("Roster5").visible and not bench.get_node("Roster1").visible,"opponent's new center appears, with two cards on each side")
	left.pressed.emit()
	verify(game.pick1.selected == 8 and bench.get_node("Roster8").visible,"P1 card and selection preserved")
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
