extends SceneTree
const Preview = preload("res://scripts/contact_preview.gd")
var checks := 0
var failures := 0
func _initialize() -> void:
	call_deferred("run")
func check(ok: bool, detail: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL ",detail)
func run() -> void:
	var stage := Node2D.new()
	root.add_child(stage)
	var roster: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/characters/roster.json"))
	var enabled := Preview.FLAG in OS.get_cmdline_user_args()
	var paths := {}
	check(Preview.STYLES.size()==roster.characters.size(),"covers the whole roster")
	for fighter in roster.characters:
		var id: String = fighter.id
		check(Preview.STYLES.has(id),"missing style: "+id)
		if not Preview.STYLES.has(id): continue
		var texture: Texture2D = Preview.STYLES[id][0]
		check(texture.get_size()==Vector2(52,52),"valid texture: "+id)
		paths[texture.resource_path] = true
		check(Preview.play(stage,Vector2.ZERO,id,false,-1)==enabled,"opt-in: "+id)
	check(paths.size()==10,"ten separate sprite resources")
	check(not Preview.play(stage,Vector2.ZERO,"not_a_fighter",false,1),"unknown style falls back")
	check(stage.get_child_count()==(10 if enabled else 0),"one visual per hit when enabled")
	await create_timer(0.30).timeout
	await process_frame
	check(stage.get_child_count()==0,"all visual nodes are cleaned up")
	stage.queue_free()
	await process_frame
	print("SMASHFRNDS_CONTACT_RESULT checks=%d failures=%d" % [checks,failures])
	quit(0 if failures==0 else 1)
