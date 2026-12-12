extends SceneTree
## Run twice: -- host <port> --smashfrnds-lan-preview and -- guest <port> --smashfrnds-lan-preview.
## Guest presses actual shared touch controls inside the standard Android game setup.
const Mobile = preload("res://scripts/mobile_controls.gd")

class AndroidMenu extends "res://scripts/standard_game.gd":
	func runtime_platform() -> String:
		return "Android"

var game
var adapter
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func expect(ok: bool, why: String) -> bool:
	checks += 1
	if not ok:
		failures += 1
		push_error(why)
	return ok

func wait_for(probe: Callable) -> bool:
	var ends := Time.get_ticks_msec()+5000
	while Time.get_ticks_msec()<ends:
		if probe.call():
			return true
		await process_frame
	return false

func tap(action: String) -> void:
	var controls: Node2D = game.mobile_controls
	for button in Mobile.BUTTONS:
		if button.action != action:
			continue
		for state in [true,false]:
			var event := InputEventScreenTouch.new()
			event.index = 0
			event.pressed = state
			event.position = controls.get_global_transform_with_canvas()*controls.button_center(button)
			controls._input(event)
			await create_timer(0.065).timeout
		return

func run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()<3 or args[0] not in ["host","guest"]:
		quit(2)
		return
	var host := args[0]=="host"
	game = (load("res://scenes/main.tscn") as PackedScene).instantiate() if host else AndroidMenu.new()
	root.add_child(game)
	adapter = game.lan
	if expect(adapter!=null,"actual guided game scene has Wi-Fi adapter"):
		if host:
			await run_host(int(args[1]))
		else:
			await run_guest(int(args[1]))
	game.show_menu()
	game.queue_free()
	await process_frame
	print("SMASHFRNDS_LAN_COMMAND_RESULT role=%s checks=%d failures=%d" % [args[0],checks,failures])
	quit(1 if failures else 0)

func run_host(port: int) -> void:
	game.pick1.select(2)
	game.pick2.select(preload("res://scripts/roster_manifest.gd").TAAL_SLOT)
	adapter.open_lobby()
	if not expect(adapter.open_connection(true,"127.0.0.1",port)==OK,"host opens loopback Wi-Fi lobby"):
		return
	print("SMASHFRNDS_LAN_COMMAND_LISTENING")
	if not expect(await wait_for(func(): return not adapter.start_button.disabled),"two compatible peers handshake"):
		return
	adapter.start_button.pressed.emit()
	if not expect(await wait_for(func(): return game.running and game.fighters.size()==2),"host loads actual match"):
		return
	var one = game.fighters[0]
	var two = game.fighters[1]
	one.position = Vector2(550,one.floor_y-2)
	two.position = Vector2(639,two.floor_y-2)
	expect(two.fighter_id=="taal" and two.external_command.is_valid(),"Taal receives authoritative guest input")
	expect(await wait_for(func(): return two.projected_command_flags()>0),"guest real touch edges activate special on host")
	expect(await wait_for(func(): return is_equal_approx(one.health(),60.0)),"40 HP is applied on host exactly once")
	await create_timer(0.70).timeout
	expect(is_instance_valid(one) and is_equal_approx(one.health(),60.0),"no repeated hits during committed recovery")
	await create_timer(0.25).timeout

func run_guest(port: int) -> void:
	adapter.open_lobby()
	if not expect(adapter.open_connection(false,"127.0.0.1",port)==OK,"Android-shaped guest opens loopback Wi-Fi lobby"):
		return
	if not expect(await wait_for(func():
		return game.running and game.fighters.size()==2 and absf(game.fighters[1].position.x-639.0)<2.0
	),"guest receives authoritative player positions"):
		return
	await create_timer(0.13).timeout
	expect(game.mobile_controls.active and not game.fighters[1].is_physics_processing(),"guest can touch controls but can't simulate its own combat")
	await tap("p1_block")
	await tap("p1_dodge")
	await tap("p1_light")
	expect(await wait_for(func(): return game.fighters[1].network_command_visual>0),"guest renders host's special phase")
	expect(await wait_for(func(): return is_equal_approx(game.fighters[0].health(),60.0)),"guest projects authoritative 40 HP loss")
	await create_timer(1.45).timeout
