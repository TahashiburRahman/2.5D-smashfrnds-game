extends SceneTree
const Transport = preload("res://scripts/network/lan_transport.gd")
var host := Transport.new()
var client := Transport.new()
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(value: bool, label: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(label)

func pump() -> void:
	for i in range(100):
		host.poll()
		client.poll()
		await create_timer(0.01).timeout

func run() -> void:
	check(client.join("not-an-ip") == ERR_INVALID_PARAMETER, "Invalid IP rejected")
	var server_port := Transport.PORT
	check(host.host(server_port, "127.0.0.1") == OK, "Host starts")
	check(client.join("127.0.0.1", server_port) == OK, "Client starts")
	await pump()
	check(host.ready and client.ready, "Version handshake completes")
	check(host.send_input(1, 5) == OK, "Host sends input")
	check(client.send_input(1, 18) == OK, "Client sends input")
	await pump()
	check(host.remote_tick == 1 and host.remote_mask == 18, "Host receives input")
	check(client.remote_tick == 1 and client.remote_mask == 5, "Client receives input")
	check(client.send_input(1, 99) == ERR_INVALID_PARAMETER, "Duplicate tick rejected")
	check(client.send_input(2, 256) == ERR_INVALID_PARAMETER, "Invalid mask rejected")
	host.handle_packet(host.remote_id, PackedByteArray([3,99,2,0,0,0,255]))
	check(host.remote_tick == 1 and host.remote_mask == 18, "Wrong protocol rejected")
	host.handle_packet(host.remote_id, PackedByteArray([Transport.INPUT_FRAME,Transport.VERSION,0,0,0,0,255]))
	check(host.remote_tick == 1 and host.remote_mask == 18, "Stale input rejected")
	client.close()
	host.close()
	check(not host.ready and not client.ready and host.remote_mask == 0, "Close clears held input")
	check(host.host(server_port, "127.0.0.1") == OK and client.join("127.0.0.1", server_port) == OK,"reopen transport for version mismatch probe")
	client.hello_sent = true
	await pump()
	check(client.send_packet(1,PackedByteArray([Transport.HELLO,Transport.VERSION-1]),true)==OK,"old peer submits earlier HELLO")
	await pump()
	check(not host.ready and not client.ready and client.incompatible and host.incompatible_joiner,"different versions reject handshake and report mismatch on both sides")
	client.close()
	host.close()
	if Transport.Manifest.COUNT>11:
		var packet := Transport.catalog_packet()
		check(packet.size()==34,"SHA-256 catalog handshake has fixed length")
		for scenario in ["wrong key","short","long","missing"]:
			check(host.host(server_port, "127.0.0.1") == OK and client.join("127.0.0.1", server_port) == OK,"reopen for "+scenario)
			client.hello_sent = true
			await pump()
			var bad := packet.duplicate()
			match scenario:
				"wrong key": bad[3] ^= 1
				"short": bad.resize(33)
				"long": bad.append(0)
			if scenario!="missing":
				check(client.send_packet(1,bad,true)==OK,scenario+" proof sent")
			check(client.send_packet(1,PackedByteArray([Transport.HELLO,Transport.VERSION]),true)==OK,"unchanged version hello")
			await pump()
			check(not host.ready and not client.ready and client.incompatible and host.incompatible_joiner,scenario+" rejected on both sides")
			client.close()
			host.close()
	print("SMASHFRNDS_LAN_TRANSPORT_RESULT checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)
