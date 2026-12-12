extends RefCounted
## Transport only: no combat authority, public matchmaking or UI.
const PORT := 27842
signal message_received(data: PackedByteArray)
# v12 is the 11-fighter checkpoint. Each appended slot gets a distinct
# handshake; also bump the base when rules change at the same roster size.
const VERSION := 12 + (preload("res://scripts/roster_manifest.gd").COUNT - 11)
const HELLO := 1
const ACCEPT := 2
const INPUT_FRAME := 3
const REJECT := 4
const CATALOG := 5
const Manifest = preload("res://scripts/roster_manifest.gd")
const SESSION_MESSAGE_MIN := 16
const ACTION_MASK := 255
var peer := ENetMultiplayerPeer.new()
var hosting := false
var verified_catalog_peer := 0
var ready := false
var remote_id := 0
var last_tick := -1
var remote_tick := -1
var remote_mask := 0
var hello_sent := false
var incompatible := false
var incompatible_joiner := false

func host(port: int = PORT, bind_ip: String = "*") -> Error:
	close()
	if port < 1024 or port > 65535:
		return ERR_INVALID_PARAMETER
	hosting = true
	peer.set_bind_ip(bind_ip)
	var result := peer.create_server(port, 1)
	if result == OK:
		peer.peer_disconnected.connect(on_peer_disconnected)
	return result

func join(address: String, port: int = PORT) -> Error:
	close()
	if not address.is_valid_ip_address() or port < 1024 or port > 65535:
		return ERR_INVALID_PARAMETER
	return peer.create_client(address, port)

func close() -> void:
	if remote_id > 0 and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED:
		var enet := peer.get_peer(remote_id)
		if enet:
			enet.peer_disconnect_now()
	peer.close()
	peer = ENetMultiplayerPeer.new()
	hosting = false
	incompatible = false
	incompatible_joiner = false
	reset_remote()

func reset_remote() -> void:
	verified_catalog_peer = 0
	ready = false
	remote_id = 0
	last_tick = -1
	remote_tick = -1
	remote_mask = 0
	hello_sent = false

# Keep the two-byte HELLO intact so older transports explicitly reject
# mismatches. The reliable channel delivers the ID proof before HELLO.
static func catalog_packet() -> PackedByteArray:
	var key := Manifest.RULESET_REVISION + "|" + "|".join(Manifest.IDS)
	return PackedByteArray([CATALOG,VERSION]) + key.sha256_buffer()

func poll() -> void:
	if peer.get_connection_status() == MultiplayerPeer.CONNECTION_DISCONNECTED:
		reset_remote()
		return
	peer.poll()
	if not hosting and peer.get_connection_status() == MultiplayerPeer.CONNECTION_CONNECTED and not hello_sent and not incompatible:
		if Manifest.COUNT>11 and send_packet(1,catalog_packet(),true)!=OK:
			return
		hello_sent = send_packet(1, PackedByteArray([HELLO, VERSION]), true) == OK
	# Bounded work per tick; no object deserialization of remote packets.
	for i in range(mini(peer.get_available_packet_count(), 64)):
		var sender := peer.get_packet_peer()
		var data := peer.get_packet()
		handle_packet(sender, data)
	if not hosting and peer.get_connection_status() == MultiplayerPeer.CONNECTION_DISCONNECTED:
		reset_remote()

func on_peer_disconnected(id: int) -> void:
	if id == verified_catalog_peer:
		verified_catalog_peer = 0
	if id == remote_id:
		reset_remote()

func send_packet(target: int, data: PackedByteArray, reliable: bool) -> Error:
	peer.set_target_peer(target)
	peer.transfer_mode = MultiplayerPeer.TRANSFER_MODE_RELIABLE if reliable else MultiplayerPeer.TRANSFER_MODE_UNRELIABLE_ORDERED
	return peer.put_packet(data)

func handle_packet(sender: int, data: PackedByteArray) -> void:
	if data.size() < 2:
		return
	if hosting and not ready and sender>1 and data[0]==CATALOG and Manifest.COUNT>11:
		verified_catalog_peer = sender if data.size()==34 and data==catalog_packet() else 0
		return
	if hosting and not ready and data.size() == 2 and data[0] == HELLO and sender > 1 and (data[1] != VERSION or (Manifest.COUNT>11 and sender!=verified_catalog_peer)):
		incompatible_joiner = true
		send_packet(sender, PackedByteArray([REJECT, VERSION]), true)
		return
	if not hosting and not ready and data.size() == 2 and data[0] == REJECT and sender == 1:
		incompatible = true
		return
	if data[1] != VERSION:
		return
	if hosting and not ready and data.size() == 2 and data[0] == HELLO and sender > 1:
		if send_packet(sender, PackedByteArray([ACCEPT, VERSION]), true) == OK:
			remote_id = sender
			incompatible_joiner = false
			ready = true
	elif not hosting and not ready and sender == 1 and data.size() == 2 and data[0] == ACCEPT:
		remote_id = 1
		ready = true
	elif ready and sender == remote_id and data.size() == 7 and data[0] == INPUT_FRAME:
		var tick := int(data.decode_u32(2))
		if tick <= remote_tick:
			return
		remote_tick = tick
		remote_mask = int(data[6])
	elif ready and sender == remote_id and data[0] >= SESSION_MESSAGE_MIN:
		message_received.emit(data)

func send_message(data: PackedByteArray, reliable: bool) -> Error:
	if not ready or data.size() < 2 or data[0] < SESSION_MESSAGE_MIN or data[1] != VERSION:
		return ERR_INVALID_PARAMETER
	return send_packet(remote_id, data, reliable)

func send_input(tick: int, mask: int) -> Error:
	if not ready or tick <= last_tick or tick < 0 or tick > 0xffffffff or mask < 0 or mask > ACTION_MASK:
		return ERR_INVALID_PARAMETER
	var data := PackedByteArray([INPUT_FRAME, VERSION, 0, 0, 0, 0, mask])
	data.encode_u32(2, tick)
	var result := send_packet(remote_id, data, false)
	if result == OK:
		last_tick = tick
	return result
