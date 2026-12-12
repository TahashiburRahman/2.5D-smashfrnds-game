extends SceneTree
const Manifest = preload("res://scripts/roster_manifest.gd")
const Carousel = preload("res://scripts/hero_carousel.gd")
class Phone extends "res://scripts/standard_game.gd":
	func runtime_platform() -> String:
		return "Android"

var checks := 0
var failed := 0
func _initialize() -> void:
	call_deferred("run")
func check(ok: bool,label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		push_error(label)

func gesture(track: Control,points: Array[Vector2],canceled: bool = false) -> void:
	var transform := track.get_global_transform_with_canvas()
	var index := 3
	for i in range(points.size()):
		if i==0 or i==points.size()-1:
			var event := InputEventScreenTouch.new()
			event.index = index
			event.position = transform*points[i]
			event.pressed = i==0
			event.canceled = canceled and i==points.size()-1
			root.push_input(event,true)
		else:
			var event := InputEventScreenDrag.new()
			event.index = index
			event.position = transform*points[i]
			event.relative = transform.basis_xform(points[i]-points[i-1])
			root.push_input(event,true)
		await process_frame

func keyboard_action(c: Control,action: StringName) -> void:
	c.grab_focus()
	for pressed in [true,false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = pressed
		root.push_input(event,true)
		await process_frame

func layout_check(track: Carousel,index: int,prefix: String) -> void:
	var visible_cards := track.cards.filter(func(c: Button): return c.visible)
	var chosen := track.cards[index]
	check(visible_cards.size()==5 and chosen.visible and chosen.button_pressed,prefix+" centers one of five, never a spare last page")
	check(absf(chosen.get_rect().get_center().x-track.swipe_area().get_center().x)<0.5,prefix+" center alignment")
	check(chosen.size.x==184 and chosen.size.y==98 and visible_cards.all(func(c: Button): return c.size.x>=108 and c.size.y>=75),prefix+" card sizes preserve clear touch targets")

func capture(name: String) -> void:
	var dir := OS.get_environment("HERO_CAPTURE_DIR")
	if dir.is_empty() or DisplayServer.get_name()=="headless":
		return
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().save_png(dir+"/"+name+".png")==OK,"capture "+name)

func run() -> void:
	var phone := "--phone" in OS.get_cmdline_user_args()
	root.size = Vector2i(932,430) if phone else Vector2i(1280,720)
	var game
	if phone:
		set_meta(&"smashfrnds_open_setup",true)
		game = Phone.new()
		root.add_child(game)
	else:
		var startup: String = str(ProjectSettings.get_setting("application/run/main_scene"))
		var launch := (load(startup) as PackedScene).instantiate()
		root.add_child(launch)
		current_scene = launch
		await process_frame
		var start := launch.get_node_or_null("StartAction") as Button
		if not check_start(start):
			return
		start.pressed.emit()
		for i in range(10):
			await process_frame
			if is_instance_valid(current_scene) and current_scene.scene_file_path=="res://scenes/main.tscn":
				break
		game = current_scene
	await process_frame
	check(game.menu.name==&"ModeMapSetup","launch goes to setup before hero select")
	var select_arena := game.menu.find_child("SetupArena",true,false) as OptionButton
	select_arena.select(4)
	game.menu.find_child("SetupReady",true,false).pressed.emit()
	await process_frame
	var track := game.menu.find_child("SharedRoster",true,false) as Carousel
	var prev := track.get_node("PreviousFighter") as Button
	var next := track.get_node("NextFighter") as Button
	check(track.cards.size()==Manifest.COUNT and game.pickmap.selected==4,"all entries after Ready and chosen arena persists")
	var seen: Dictionary = {}
	for i in range(Manifest.COUNT):
		check(game.pick1.selected==i and game.pick2.selected==1,"arrow selects correct P1 slot without changing P2")
		var label: String = game.fighter_name1.text
		seen[label] = true
		if DisplayServer.get_name()!="headless":
			await create_timer(0.18).timeout
		layout_check(track,i,label)
		var animation := game.portrait1.get_node("IdlePreview") as AnimatedSprite2D
		check(animation.visible and animation.is_playing(),label+" large focal preview is animated")
		next.pressed.emit()
	check(seen.size()==Manifest.COUNT and game.pick1.selected==0,"every fighter appears once and wraps forward")
	await keyboard_action(prev,&"ui_accept")
	check(game.pick1.selected==Manifest.COUNT-1 and game.fighter_name1.text==game.catalog.roster.back().name.to_upper(),"keyboard/controller accept wraps backwards to final fighter")
	var center := track.swipe_area().get_center()
	await gesture(track,[center,center-Vector2(50,0),center-Vector2(115,0)])
	check(game.pick1.selected==0,"left swipe advances and wraps from final fighter")
	await gesture(track,[center,center+Vector2(50,0),center+Vector2(115,0)])
	check(game.pick1.selected==Manifest.COUNT-1,"right swipe reverses and wraps to final fighter")
	await gesture(track,[center,center+Vector2(115,0)],true)
	check(game.pick1.selected==Manifest.COUNT-1,"cancelled gesture does not choose")
	await gesture(track,[center,center+Vector2(3,85)])
	check(game.pick1.selected==Manifest.COUNT-1,"vertical gesture does not select")
	if DisplayServer.get_name()!="headless":
		await create_timer(0.18).timeout
	var near := track.cards[Manifest.COUNT-2].get_rect().get_center()
	await gesture(track,[near,near])
	check(game.pick1.selected==Manifest.COUNT-2,"short touch chooses the tapped card")
	track.get_node("EditOpponent").pressed.emit()
	check(game.pick1.selected==Manifest.COUNT-2 and game.pick2.selected==1 and track.active_index==1,"switching player role restores P2's own selection")
	next.pressed.emit()
	check(game.pick2.selected==2 and game.pick1.selected==Manifest.COUNT-2,"P2 change does not overwrite P1")
	track.get_node("EditPlayerOne").pressed.emit()
	next.pressed.emit()
	check(game.pick1.selected==Manifest.COUNT-1 and game.pick2.selected==2,"P1 final fighter and P2 Aegis remain distinct")
	if DisplayServer.get_name()!="headless":
		await create_timer(1.30).timeout
	await capture("hero-carousel-last")
	var fight := game.menu.find_child("FightAction",true,false) as Button
	var options := game.menu.find_child("MatchOptionsToggle",true,false) as Button
	options.pressed.emit()
	var heal := game.menu.find_child("RecoveryCycle",true,false) as Button
	for option_name in ["CPUDifficultyCycle","GraphicsQualityCycle","RecoveryCycle"]:
		var cycle := game.menu.find_child(option_name,true,false) as Button
		check(cycle.visible and not cycle.get_global_rect().intersects(fight.get_global_rect()),option_name+" remains inline and clear of Start Match")
	heal.pressed.emit()
	check(game.recovery_enabled and heal.text.contains("Heavy hits"),"tapping the heal cycle changes the rule without overlay")
	await capture("hero-carousel-options")
	fight.pressed.emit()
	for i in range(100):
		if game.running:
			break
		await process_frame
	check(game.running and game.fighters[0].fighter_id==Manifest.IDS.back() and game.fighters[1].fighter_id=="aegis" and game.recovery_active,"Start Match opens the chosen fighters and heal rule")
	check(game.arena_pool[game.selection[3]]["id"]=="storm_observatory" and game.stage_root.get_child(0).texture.resource_path=="res://assets/maps/v410/storm_observatory.webp" and is_instance_valid(game.storm_rail),"Start Match opens the selected Storm arena with packaged moving artwork")
	game.queue_free()
	await process_frame
	print("HERO_CAROUSEL_RESULT phone=%s checks=%d failures=%d" % [phone,checks,failed])
	quit(0 if failed==0 else 1)

func check_start(start: Button) -> bool:
	check(start!=null and start.visible,"real project title reveals Start")
	if not start:
		quit(1)
		return false
	return true
