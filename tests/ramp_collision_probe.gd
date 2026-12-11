extends SceneTree
const Catalog = preload("res://scripts/catalog.gd")
var game
var checks := 0
var failed := 0
func _initialize() -> void:
	call_deferred("run")
func frames(n: int) -> void:
	for _i in range(n):
		await physics_frame
		await process_frame
func ck(ok: bool,label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		print("FAIL ",label)
func set_pose(f,p: Vector2,v: Vector2 = Vector2.ZERO) -> void:
	f.position = p
	f.velocity = v
	f.drop_left = 0.0
	f.coyote = 0.0
	f.jump_buffer = 0.0
	f.set_collision_mask_value(3,true)
func landed(f,y: float) -> bool:
	return f.is_on_floor() and absf(f.position.y-y)<=2.0
func run() -> void:
	var lab_only := "--arena-lab-only" in OS.get_cmdline_user_args()
	if lab_only:
		# Exercise opt-in selection independently of any flags passed to the lab.
		var standard = load("res://scenes/main.tscn").instantiate()
		root.add_child(standard)
		await frames(2)
		ck(standard.pickmap != null and standard.pickmap.item_count==5,"normal offline picker offers all five arenas")
		standard.queue_free()
		await frames(1)
	var scene := "res://extras/taal/offline_roster.tscn" if lab_only else "res://scenes/main.tscn"
	game = load(scene).instantiate()
	root.add_child(game)
	await frames(2)
	if lab_only:
		ck(game.lan==null, "Arena Lab manager is offline")
		ck(game.arena_pool.size()==5 and game.pickmap!=null and game.pickmap.item_count==5,"Arena Lab offers exactly two additional maps")
		ck(game.catalog.roster.size()==11, "Arena Lab includes Taal")
		if failed:
			quit(1)
			return
	for si in range(Catalog.MAPS.size() if lab_only else 0,game.arena_pool.size()):
		var stage: Dictionary = game.arena_pool[si]
		if lab_only:
			game.show_menu()
			await frames(2)
			game.pickmap.select(si)
			game.refresh_previews(si)
			var expected_tex := Catalog.map_texture_path(stage)
			var preview: Texture2D = game.stage_preview.texture
			var source: Texture2D = preview.atlas if preview is AtlasTexture else preview
			ck(source.resource_path==expected_tex,"picker previews "+str(stage["name"]))
			var size: Vector2 = preview.get_size()
			var wanted: float = stage.preview_crop.size.aspect() if stage.has("preview_crop") else 16.0/9.0
			ck(absf(size.aspect()-wanted)<0.06,"arena preview keeps its configured crop ratio")
		var floor_seg: Vector3 = stage["floor"]
		for fi in range(game.catalog.roster.size()):
			game.selection = [1,fi,(fi+1)%game.catalog.roster.size(),si]
			game.start_match()
			await frames(3)
			var f = game.fighters[0]
			game.fighters[1].set_physics_process(false)
			var prefix: String = str(stage["id"])+"/"+f.fighter_name+" "
			for li in range(2):
				var ledge: Vector3 = game.projectile_platforms[li+1]
				var x := (ledge.x+ledge.y)*0.5
				var tag := prefix+"ledge"+str(li)+" "
				if lab_only:
					set_pose(f,Vector2(x,floor_seg.z-12.0))
					await frames(22)
					Input.action_press("p1_jump")
					await frames(2)
					Input.action_release("p1_jump")
					for _tick in range(45):
						if f.position.y < float(game.projectile_platforms[li+1].z)-6.0 or f.velocity.y >= 0.0:
							break
						await frames(1)
					if f.position.y >= float(game.projectile_platforms[li+1].z)-6.0:
						Input.action_press("p1_jump")
						await frames(2)
						Input.action_release("p1_jump")
					await frames(75)
					ck(landed(f,float(game.projectile_platforms[li+1].z)) and f.health()==100.0,tag+"reachable from lower floor within double jump")
				ledge = game.projectile_platforms[li+1]
				x = (ledge.x+ledge.y)*0.5
				set_pose(f,Vector2(x,ledge.z-70.0))
				await frames(32)
				ck(landed(f,float(game.projectile_platforms[li+1].z)) and f.health()==100.0,tag+"center landing")
				Input.action_press("p1_down")
				Input.action_press("p1_jump")
				await frames(2)
				Input.action_release("p1_jump")
				Input.action_release("p1_down")
				await frames(45)
				ck(landed(f,floor_seg.z) and f.health()==100.0,tag+"drop lands on solid lower floor")
				ledge = game.projectile_platforms[li+1]
				x = (ledge.x+ledge.y)*0.5
				set_pose(f,Vector2(x,ledge.z+50.0),Vector2(0,-500))
				var passed := false
				for _tick in range(55):
					await frames(1)
					passed = passed or f.position.y < float(game.projectile_platforms[li+1].z)-6.0
				ck(passed and landed(f,float(game.projectile_platforms[li+1].z)) and f.health()==100.0,tag+"pass through upwards and land")
				ledge = game.projectile_platforms[li+1]
				x = (ledge.x+ledge.y)*0.5
				set_pose(f,Vector2(x,ledge.z-18.0))
				await frames(22)
				var action := "p1_left" if li==0 else "p1_right"
				Input.action_press(action)
				for _tick in range(90):
					await frames(1)
					if f.position.y>float(game.projectile_platforms[li+1].z)+5.0: break
				Input.action_release(action)
				await frames(40)
				ck(landed(f,floor_seg.z) and f.health()==100.0,tag+"walk off reaches solid floor")
			var floor_center := (floor_seg.x+floor_seg.y)*0.5
			for edge in [-1,1]:
				var start_x := floor_seg.x+25.0 if edge<0 else floor_seg.y-25.0
				set_pose(f,Vector2(start_x,floor_seg.z-14.0))
				await frames(20)
				var old_epoch: int = f.respawn_epoch
				var old_hp: float = f.health()
				var action := "p1_left" if edge<0 else "p1_right"
				Input.action_press(action)
				for _tick in range(145):
					await frames(1)
					if f.respawn_epoch!=old_epoch: break
				Input.action_release(action)
				var expected_x: float = floor_center+absf(f.spawn.x-floor_center)*-edge
				var where := "left" if edge<0 else "right"
				ck(f.health()==old_hp-25.0 and f.respawn_epoch==old_epoch+1,prefix+where+" lower edge deducts 25 HP once")
				ck(absf(f.position.x-expected_x)<24.0 and signf(f.position.x-floor_center)==-edge and f.facing==edge,prefix+where+" lower edge respawns opposite and faces in")
				await frames(24)
				ck(landed(f,floor_seg.z) and not game.ended,prefix+where+" respawn lands safely")
			print("AUDITED ",prefix)
	print("SMASHFRNDS_RAMP_RESULT checks=%d failures=%d" % [checks,failed])
	game.queue_free()
	await process_frame
	quit(0 if failed==0 else 1)
