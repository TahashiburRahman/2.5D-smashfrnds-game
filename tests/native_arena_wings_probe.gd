extends SceneTree
const Wings = preload("res://scripts/arena_wings.gd")

class Android extends "res://scripts/standard_game.gd":
	func runtime_platform() -> String: return "Android"

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(flag: bool,label: String) -> void:
	checks += 1
	if not flag:
		failures += 1
		push_error(label)

func run() -> void:
	for configured in [Vector2(1280,720),Vector2(1600,720),Vector2(1728,720),Vector2(1280,965)]:
		var view: Vector2 = configured
		var playfield := Rect2((view-Wings.ARENA)*0.5,Wings.ARENA)
		var extent := 0.0
		var pieces := Wings.margins(view)
		for piece in pieces:
			check(not piece.intersects(playfield),"Native margin never enters arena %s" % view)
			check(Rect2(Vector2.ZERO,view).encloses(piece),"Native margin never leaves the screen %s" % view)
			extent += piece.get_area()
		check(is_equal_approx(extent+playfield.get_area(),view.x*view.y),"Arena and native margin cover screen %s" % view)

	root.size = Vector2i(1133,510)
	var game := Android.new()
	root.add_child(game)
	await process_frame
	check(not game.arena_wings.visible,"No match wings on fighter picker")
	check(game.arena_pool.size()==5,"All five arenas in regular offline play")
	for i in range(game.arena_pool.size()):
		var arena: Dictionary = game.arena_pool[i]
		game.selection = [0,0,1,i]
		game.start_match()
		await process_frame
		var art := game.stage_root.get_child(0) as Sprite2D
		if arena.has("world_frame"):
			check(not game.arena_wings.visible and not game.mobile_backdrop.visible,
				"Authored panorama uses no synthetic wings")
			check(art.position.is_equal_approx(arena.image_rect.position)
				and (art.texture.get_size()*art.scale).is_equal_approx(arena.image_rect.size),
				"Wide art uses its registered single-image transform")
		else:
			check(game.arena_wings.visible and game.arena_wings.arena_id==arena["id"],"The correct native wings render for "+arena["name"])
			check(game.arena_wings.material==null and not game.mobile_backdrop.visible,"No match-side custom shader")
			check(art.position==Vector2.ZERO and not art.centered and not art.flip_h and not art.flip_v,
				"Arena art origin and orientation stay untouched")
			check((art.texture.get_size()*art.scale).is_equal_approx(Wings.ARENA),"Registered 1280×720 plane is unchanged")
			check(game.arena_feather.visible and game.arena_feather.feather_only
				and Wings.FEATHER_PX < arena["floor"].x and Wings.ARENA.x-Wings.FEATHER_PX > arena["floor"].y,
				"Native feather is outside the authored platform span")
		var left: Vector3 = game.projectile_platforms[1]
		var home: Vector3 = arena["ledges"][0]
		var dynamic: bool = is_instance_valid(game.storm_rail) or is_instance_valid(game.forest_chain)
		var left_ok: bool = left==home if not dynamic else (
			absf(left.z-home.z)<7.0 and is_equal_approx(left.y-left.x,home.y-home.x))
		var right: Vector3 = game.projectile_platforms[2]
		var right_home: Vector3 = arena["ledges"][1]
		var right_ok: bool = right==right_home if not is_instance_valid(game.forest_chain_right) else (
			absf(right.z-right_home.z)<7.0 and is_equal_approx(right.y-right.x,right_home.y-right_home.x))
		check(game.projectile_platforms[0]==arena["floor"] and left_ok and right_ok,"Floor and ledges retain registered extents")
	game.show_menu()
	await process_frame
	check(game.mobile_backdrop.visible and not game.arena_wings.visible,"Return restores the menu backdrop")
	game.queue_free()
	await process_frame
	print("NATIVE_ARENA_WINGS_RESULT checks=%d failures=%d" % [checks,failures])
	quit(0 if failures==0 else 1)
