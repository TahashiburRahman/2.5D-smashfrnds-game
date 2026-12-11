extends SceneTree
const LanGame = preload("res://scripts/network/lan_game.gd")
const Session = preload("res://scripts/network/lan_session.gd")
const Arcade = preload("res://scripts/arcade_night_menu.gd")
const MOVE := {"damage":5.0}
class Phone extends "res://scripts/main.gd":
	func runtime_platform() -> String:
		return "Android"
var game
var checks := 0
var failures := 0
func _initialize() -> void:
	call_deferred("run")
func check(ok: bool, why: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(why)
func hit(a, b, heavy: bool = true, blocked: bool = false) -> void:
	b.invuln = 0
	b.guard = blocked
	b.facing = -1
	game.apply_combat_hit(a,b,MOVE,heavy,1)
func run() -> void:
	root.size = Vector2i(740,333)
	game = Phone.new()
	root.add_child(game)
	await process_frame
	var options := game.menu.find_child("OfflineRecoveryOption",true,false) as OptionButton
	var toggle := game.menu.find_child("MatchOptionsToggle",true,false) as Button
	var fight := game.menu.find_child("FightAction",true,false) as Button
	check(options != null and toggle != null and fight != null,"normal Android-size picker contains recovery option")
	check(options.selected == 0 and not game.recovery_enabled,"starts disabled")
	toggle.pressed.emit()
	check(options.is_visible_in_tree() and not fight.get_global_rect().intersects(options.get_global_rect()),"recovery option visible and does not cover Fight")
	fight.pressed.emit()
	check(game.running and not game.recovery_active and game.recovery_labels.is_empty(),"ordinary Fight starts without heal or HUD")
	var a = game.fighters[0]
	var b = game.fighters[1]
	a.damage = 20
	hit(a,b)
	check(is_equal_approx(a.health(),80.0),"default clean heavy does not heal")
	game.show_menu()
	await process_frame
	options = game.menu.find_child("OfflineRecoveryOption",true,false) as OptionButton
	options.select(1)
	options.item_selected.emit(1)
	game.menu.find_child("FightAction",true,false).pressed.emit()
	a = game.fighters[0]
	b = game.fighters[1]
	check(game.recovery_active and game.recovery_labels.size()==2 and b.cpu,"offline CPU match activates both heal meters")
	hit(a,b)
	check(is_equal_approx(a.health(),100.0) and is_equal_approx(game.recovery_ready_at[0],180.0),"full HP does not spend heal")
	a.damage=20
	hit(a,b,false)
	hit(a,b,true,true)
	check(is_equal_approx(a.health(),80.0),"light or blocked heavy never heals")
	hit(a,b)
	check(is_equal_approx(a.health(),88.0) and is_equal_approx(game.recovery_ready_at[0],162.0),"accepted unblocked heavy restores 8 and begins 18-second timer")
	game.update_hud()
	check(game.recovery_labels[0].text=="HEAL: 18s" and game.recovery_labels[1].text=="HEAL: LAND HEAVY","countdown and opponent readiness shown independently")
	hit(a,b)
	check(is_equal_approx(a.health(),88.0),"immediate heavy is locked out")
	var before: float = game.time_left
	game.toggle_pause()
	for i in range(8):
		await process_frame
	check(is_equal_approx(game.time_left,before),"pause freezes match clock and heal countdown")
	game.toggle_pause()
	game.time_left=162.01
	hit(a,b)
	check(is_equal_approx(a.health(),88.0),"no early trigger just before expiry")
	game.time_left=162.0
	hit(a,b)
	check(is_equal_approx(a.health(),96.0),"can heal again exactly on expiry")
	b.damage=3.0
	hit(b,a)
	check(is_equal_approx(b.health(),100.0),"CPU obeys same rule and cannot exceed 100 HP")
	var ready: float=game.recovery_ready_at[0]
	var before_fall: float=a.health()
	a.position.x=-130
	a.fall_out()
	check(is_equal_approx(a.health(),before_fall-25.0) and is_equal_approx(game.recovery_ready_at[0],ready),"fall still costs 25 HP and does not reset cooldown")
	a.damage=100
	game.try_offline_recovery(a)
	check(is_equal_approx(a.health(),0.0),"heal never revives")
	game.start_match()
	check(game.recovery_active and is_equal_approx(game.recovery_ready_at[0],180.0),"fresh round resets both cooldowns")
	a = game.fighters[0]
	b = game.fighters[1]
	a.position=Vector2(590,a.floor_y-2)
	b.position=Vector2(665,b.floor_y-2)
	b.set_physics_process(false)
	a.damage=20.0
	for i in range(16):
		await physics_frame
		await process_frame
	Input.action_press("p1_heavy")
	await physics_frame
	await process_frame
	Input.action_release("p1_heavy")
	for i in range(24):
		await physics_frame
		await process_frame
	check(is_equal_approx(a.health(),88.0) and b.health()<100.0,"real Heavy input heals only after its strike frame hits")
	game.arcade=Arcade.new(game)
	game.arcade.match_ticket=1
	game.start_match()
	check(not game.recovery_active and game.recovery_labels.is_empty(),"arcade rounds ignore option")
	game.arcade=null
	game.lan=LanGame.new(game)
	game.lan.session=Session.new()
	game.lan.active_epoch=1
	game.start_match()
	check(not game.recovery_active and game.recovery_labels.is_empty(),"LAN host or guest ignores option")
	game.lan=null
	game.queue_free()
	await process_frame
	print("OFFLINE_HEAL_RESULT checks=%d failures=%d" % [checks,failures])
	quit(failures)
