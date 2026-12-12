extends RefCounted
## Protocol only. Combat still runs once, on the future host game adapter.
const Transport = preload("res://scripts/network/lan_transport.gd")
const CommandInput = preload("res://scripts/command_input.gd")
const COMMAND_BLOCK := 1 << 6
const COMMAND_DODGE := 1 << 7
const COMMAND_LIGHT := 1 << 4
const COMMAND_INTERRUPTS := (1 << 2) | (1 << 3) | (1 << 5) | (1 << 8) | (1 << 9)
const START := 16
const SNAPSHOT := 17
const FINISH := 18
const REMATCH := 19
const PLAYER_INPUT := 20
const PLAYER_EDGE := 21
const CLIPS := [&"idle",&"run",&"jump",&"fall",&"light_attack",&"heavy_attack",&"block",&"dodge",&"hit",&"knockout"]
const MAX_PROJECTILES := 16
const MAX_U32 := 0xffffffff
const ACTIONS := ["left", "right", "jump", "down", "light", "heavy", "block", "dodge", "finisher", "regen"]
const SESSION_MASK := 0x3ff
const MAX_HP := 100.0
const MAX_SECONDS := 180.0
const COORD_LIMIT := 16384.0
# Append new content IDs without changing the indices used by the original roster.
const FIGHTER_COUNT := preload("res://scripts/roster_manifest.gd").COUNT
const ARENA_COUNT := 5
const RECOVERY_MAX_MS := 18000
const TAAL_PHASE_MS := 1200
const TAAL_PHASE_MASK := 2047
const TAAL_OPEN_FLAG := 1 << 11
const TAAL_HEAVY_SHIFT := 12
const REGEN_MAX_MS := 30000
const SNAPSHOT_HEADER_BYTES := 59
const PROJECTILE_BYTES := 12

enum Phase { LOBBY, MATCH, RESULTS, DISCONNECTED }

var transport: RefCounted
var phase := Phase.LOBBY
var epoch := 0
var config := Vector3i.ZERO
var recovery_enabled := false
var latest_snapshot := {}
var last_snapshot_tick := -1
var result := -1
var remote_wants_rematch := false
var local_wants_rematch := false
var sent_input_tick := -1
var last_input_at_ms := -1
var last_remote_input_tick := -1
var last_remote_mask := 0
var remote_edges := 0
var last_edge_tick := -1
var command_clock := 0
var remote_command := CommandInput.new()
var command_edges: Array[Vector3i] = []

func _init() -> void:
	transport = Transport.new()
	transport.message_received.connect(_on_message)

func poll() -> void:
	var had_remote: bool = transport.ready
	transport.poll()
	if not transport.ready and (had_remote or phase in [Phase.MATCH, Phase.RESULTS]):
		_on_disconnected()

func _on_disconnected() -> void:
	phase = Phase.DISCONNECTED
	epoch = 0
	recovery_enabled = false
	_reset_match_fields()

func _reset_match_fields() -> void:
	latest_snapshot = {}
	last_snapshot_tick = -1
	result = -1
	remote_wants_rematch = false
	local_wants_rematch = false
	sent_input_tick = -1
	last_remote_input_tick = -1
	last_remote_mask = 0
	remote_edges = 0
	last_edge_tick = -1
	command_edges.clear()
	remote_command.reset()
	last_input_at_ms = -1

func close() -> void:
	transport.close()
	_on_disconnected()

static func local_input(prefix: String = "p1_") -> int:
	var mask := 0
	for i in range(ACTIONS.size()):
		if Input.is_action_pressed(prefix + ACTIONS[i]):
			mask |= 1 << i
	return mask

func submit_input(mask: int, edges: int = 0) -> Error:
	if transport.hosting or not transport.ready or phase != Phase.MATCH:
		return ERR_UNAUTHORIZED
	if mask < 0 or mask > SESSION_MASK or edges < 0 or edges > SESSION_MASK or sent_input_tick >= MAX_U32:
		return ERR_INVALID_PARAMETER
	var packet := _new_packet(PLAYER_INPUT, 12, epoch)
	packet.encode_u32(6, sent_input_tick + 1)
	packet.encode_u16(10,mask)
	var error: Error = transport.send_message(packet, false)
	if error == OK:
		sent_input_tick += 1
		if edges != 0:
			packet[0] = PLAYER_EDGE
			packet.encode_u16(10,edges)
			return transport.send_message(packet, true)
	return error

func take_remote_edges() -> int:
	var value := remote_edges if phase == Phase.MATCH and transport.ready else 0
	remote_edges = 0
	return value

func take_remote_command(available: bool) -> int:
	command_clock += 1
	if not available or phase != Phase.MATCH or not transport.ready:
		command_edges.clear()
		remote_command.reset()
		return CommandInput.PASS
	# Validate both client edge spacing and elapsed host simulation ticks.
	var result := remote_command.expire(command_clock)
	var now := Time.get_ticks_msec()
	var held := remote_input()
	for event in command_edges:
		if result==CommandInput.EVADE:
			break
		var buttons := event.y
		if now-event.z>250 or (buttons & COMMAND_INTERRUPTS)!=0:
			remote_command.reset()
			result = CommandInput.PASS
			break
		result = remote_command.feed(event.x,(buttons & COMMAND_BLOCK)!=0,(buttons & COMMAND_DODGE)!=0,
			(buttons & COMMAND_LIGHT)!=0,(held & COMMAND_BLOCK)!=0,(held & COMMAND_DODGE)!=0,command_clock)
	command_edges.clear()
	return result

func remote_input() -> int:
	if not transport.hosting or phase != Phase.MATCH:
		return 0
	# If traffic stalls, don't hold a direction or defensive action forever.
	if last_input_at_ms < 0 or Time.get_ticks_msec() - last_input_at_ms > 250:
		return 0
	return last_remote_mask

func start_match(fighter_one: int, fighter_two: int, arena: int, allow_recovery: bool = false) -> Error:
	if not transport.hosting or not transport.ready:
		return ERR_UNAUTHORIZED
	if phase == Phase.MATCH or (phase == Phase.RESULTS and not (remote_wants_rematch and local_wants_rematch)):
		return ERR_BUSY
	if not valid_config(fighter_one, fighter_two, arena) or epoch >= MAX_U32:
		return ERR_INVALID_PARAMETER
	var next_epoch := epoch + 1
	var packet := _new_packet(START, 10, next_epoch)
	packet[6] = fighter_one
	packet[7] = fighter_two
	packet[8] = arena
	packet[9] = int(allow_recovery)
	var error: Error = transport.send_message(packet, true)
	if error == OK:
		_apply_start(next_epoch, fighter_one, fighter_two, arena, allow_recovery)
	return error

func send_snapshot(tick: int, position_one: Vector2, position_two: Vector2, hp_one: float, hp_two: float, seconds: float, poses: PackedByteArray = PackedByteArray([0,0,0,0,0,1]), shots: Array = [], reliable: bool = false, hud_state: PackedInt32Array = PackedInt32Array([0,0,0,0]), finishers: PackedByteArray = PackedByteArray([0,0]), regen_ms: PackedInt32Array = PackedInt32Array([0,0])) -> Error:
	if not transport.hosting or not transport.ready or phase != Phase.MATCH:
		return ERR_UNAUTHORIZED
	if tick <= last_snapshot_tick or tick < 0 or tick > MAX_U32 or not _valid_snapshot(position_one, position_two, hp_one, hp_two, seconds):
		return ERR_INVALID_PARAMETER
	if regen_ms.size() != 2 or regen_ms[0] < 0 or regen_ms[1] < 0 or regen_ms[0] > REGEN_MAX_MS or regen_ms[1] > REGEN_MAX_MS:
		return ERR_INVALID_PARAMETER
	if finishers.size()!=2 or not _valid_finishers(finishers,poses):
		return ERR_INVALID_PARAMETER
	if not _valid_poses(poses) or shots.size() > MAX_PROJECTILES or not valid_hud_state(hud_state,recovery_enabled):
		return ERR_INVALID_PARAMETER
	var packet := _new_packet(SNAPSHOT, SNAPSHOT_HEADER_BYTES + PROJECTILE_BYTES * shots.size(), epoch)
	packet.encode_u32(6, tick)
	# Fixed-width fields; never deserialize Variants or objects from a peer.
	var values := [position_one.x, position_one.y, position_two.x, position_two.y, hp_one, hp_two, seconds]
	for i in range(values.size()):
		packet.encode_float(10 + i * 4, values[i])
	for i in range(6):
		packet[38 + i] = poses[i]
	packet[44] = shots.size()
	packet[53] = finishers[0]
	packet[54] = finishers[1]
	packet.encode_u16(55,regen_ms[0])
	packet.encode_u16(57,regen_ms[1])
	for i in range(4):
		packet.encode_u16(45 + i * 2,hud_state[i])
	for i in range(shots.size()):
		var point: Vector2 = shots[i][0]
		if not _valid_point(point):
			return ERR_INVALID_PARAMETER
		var offset := SNAPSHOT_HEADER_BYTES + i * PROJECTILE_BYTES
		packet.encode_float(offset, point.x)
		packet.encode_float(offset + 4, point.y)
		packet.encode_u32(offset + 8, int(shots[i][1]))
	var error: Error = transport.send_message(packet, reliable)
	if error == OK:
		last_snapshot_tick = tick
	return error

func finish_match(winner: int) -> Error:
	if not transport.hosting or not transport.ready or phase != Phase.MATCH:
		return ERR_UNAUTHORIZED
	if winner < 0 or winner > 2:
		return ERR_INVALID_PARAMETER
	var packet := _new_packet(FINISH, 7, epoch)
	packet[6] = winner # 0 draw, 1 first fighter, 2 second fighter
	var error: Error = transport.send_message(packet, true)
	if error == OK:
		_apply_finish(winner)
	return error

func request_rematch() -> Error:
	if not transport.ready or phase != Phase.RESULTS:
		return ERR_UNAUTHORIZED
	if local_wants_rematch:
		return OK
	var error: Error = transport.send_message(_new_packet(REMATCH, 6, epoch), true)
	if error == OK:
		local_wants_rematch = true
	return error

func _on_message(data: PackedByteArray) -> void:
	if data.size() < 6:
		return
	var packet_epoch := int(data.decode_u32(2))
	if not transport.hosting and data[0] == START and data.size() == 10 and packet_epoch == epoch + 1 and data[9] <= 1 and valid_config(data[6], data[7], data[8]):
		if phase != Phase.MATCH:
			_apply_start(packet_epoch, data[6], data[7], data[8], data[9] == 1)
		return
	if packet_epoch != epoch or epoch <= 0:
		return
	if transport.hosting and data[0] == PLAYER_INPUT and data.size() == 12 and data.decode_u16(10)<=SESSION_MASK and phase == Phase.MATCH:
		var tick := int(data.decode_u32(6))
		if tick > last_remote_input_tick:
			last_remote_input_tick = tick
			last_remote_mask = int(data.decode_u16(10))
			last_input_at_ms = Time.get_ticks_msec()
	elif transport.hosting and data[0] == PLAYER_EDGE and data.size() == 12 and data.decode_u16(10)<=SESSION_MASK and phase == Phase.MATCH:
		var tick := int(data.decode_u32(6))
		if tick > last_edge_tick:
			last_edge_tick = tick
			remote_edges |= data.decode_u16(10)
			var buttons := int(data.decode_u16(10))
			if (buttons & (COMMAND_BLOCK | COMMAND_DODGE | COMMAND_LIGHT | COMMAND_INTERRUPTS)) != 0:
				if command_edges.size()>=24:
					command_edges.clear()
					remote_command.reset()
				command_edges.append(Vector3i(tick,buttons,Time.get_ticks_msec()))
	elif data[0] == REMATCH and data.size() == 6 and phase == Phase.RESULTS:
		remote_wants_rematch = true
	elif not transport.hosting and data[0] == FINISH and data.size() == 7 and phase == Phase.MATCH and data[6] <= 2:
		_apply_finish(data[6])
	elif not transport.hosting and data[0] == SNAPSHOT and data.size() >= SNAPSHOT_HEADER_BYTES and phase == Phase.MATCH:
		var tick := int(data.decode_u32(6))
		var one := Vector2(data.decode_float(10), data.decode_float(14))
		var two := Vector2(data.decode_float(18), data.decode_float(22))
		var hp_one := data.decode_float(26)
		var hp_two := data.decode_float(30)
		var seconds := data.decode_float(34)
		var poses := data.slice(38,44)
		var shot_count := int(data[44])
		var regen_ms := PackedInt32Array([data.decode_u16(55),data.decode_u16(57)])
		if regen_ms[0] > REGEN_MAX_MS or regen_ms[1] > REGEN_MAX_MS:
			return
		var finishers := data.slice(53,55)
		if not _valid_finishers(finishers,poses):
			return
		var hud_state := PackedInt32Array([data.decode_u16(45),data.decode_u16(47),data.decode_u16(49),data.decode_u16(51)])
		if tick <= last_snapshot_tick or not _valid_snapshot(one, two, hp_one, hp_two, seconds) or not _valid_poses(poses) or shot_count > MAX_PROJECTILES or data.size() != SNAPSHOT_HEADER_BYTES + shot_count * PROJECTILE_BYTES or not valid_hud_state(hud_state,recovery_enabled):
			return
		var shots: Array = []
		for i in range(shot_count):
			var offset := SNAPSHOT_HEADER_BYTES + i * PROJECTILE_BYTES
			var point := Vector2(data.decode_float(offset), data.decode_float(offset + 4))
			if not _valid_point(point):
				return
			shots.append([point, Color.hex(data.decode_u32(offset + 8))])
		last_snapshot_tick = tick
		latest_snapshot = {"tick": tick, "positions": [one, two], "hp": [hp_one, hp_two], "seconds": seconds, "poses": poses, "shots": shots, "hud_state": hud_state, "finishers":finishers, "regen_ms":regen_ms}

func _apply_start(match_epoch: int, fighter_one: int, fighter_two: int, arena: int, allow_recovery: bool) -> void:
	_reset_match_fields()
	epoch = match_epoch
	config = Vector3i(fighter_one, fighter_two, arena)
	recovery_enabled = allow_recovery
	phase = Phase.MATCH

func _apply_finish(winner: int) -> void:
	result = winner
	phase = Phase.RESULTS

static func _new_packet(kind: int, length: int, match_epoch: int) -> PackedByteArray:
	var packet := PackedByteArray()
	packet.resize(length)
	packet[0] = kind
	packet[1] = Transport.VERSION
	packet.encode_u32(2, match_epoch)
	return packet

static func valid_config(fighter_one: int, fighter_two: int, arena: int) -> bool:
	return fighter_one >= 0 and fighter_one < FIGHTER_COUNT and fighter_two >= 0 and fighter_two < FIGHTER_COUNT and arena >= 0 and arena < ARENA_COUNT

static func valid_hud_state(state: PackedInt32Array, allow_recovery: bool) -> bool:
	if state.size() != 4:
		return false
	for i in range(2):
		if state[i] < 0 or state[i] > RECOVERY_MAX_MS or (not allow_recovery and state[i] != 0):
			return false
		var taal_state := state[i+2]
		if taal_state < 0 or (taal_state & TAAL_PHASE_MASK) >= TAAL_PHASE_MS or (taal_state >> TAAL_HEAVY_SHIFT) > 2:
			return false
	return true

static func _valid_point(value: Vector2) -> bool:
	return value.is_finite() and absf(value.x) <= COORD_LIMIT and absf(value.y) <= COORD_LIMIT

# 0..60 = whole HP charged, 61 = spent, 62 = spent and currently striking.
static func _valid_finishers(states: PackedByteArray, poses: PackedByteArray) -> bool:
	if states.size()!=2 or poses.size()!=6:
		return false
	for i in range(2):
		if states[i]>62 or (states[i]==62 and (poses[i*3+2]>>3)==0):
			return false
	return true

static func _valid_poses(poses: PackedByteArray) -> bool:
	return poses.size() == 6 and poses[0] < CLIPS.size() and poses[3] < CLIPS.size() and poses[1] < 32 and poses[4] < 32

static func _valid_snapshot(one: Vector2, two: Vector2, hp_one: float, hp_two: float, seconds: float) -> bool:
	return _valid_point(one) and _valid_point(two) and is_finite(hp_one) and is_finite(hp_two) and is_finite(seconds) and hp_one >= 0.0 and hp_one <= MAX_HP and hp_two >= 0.0 and hp_two <= MAX_HP and seconds >= 0.0 and seconds <= MAX_SECONDS
