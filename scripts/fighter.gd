extends CharacterBody2D
const Defence = preload("res://scripts/defence.gd")
## Physics and animation state machine. Origin is at the fighter's feet.
signal strike(attacker, heavy: bool)
signal command_cue(attacker)
signal command_contact(attacker, hit_box: Rect2, source: Vector2)
signal rush_contact(attacker)
signal movement_cue(action_name: StringName)
var fighter_name := "Fighter"
var player := 1
var cpu := false
var opponent
var spawn := Vector2.ZERO
var floor_y := 0.0
var stage_floor := Vector3(45,1235,470)
var damage := 0.0
# Invalidates in-flight attacks when a fighter respawns.
var respawn_epoch := 0
const Specials = preload("res://scripts/command_specials.gd")
const CommandInput = preload("res://scripts/command_input.gd")
const CommandFx = preload("res://scripts/command_special_fx.gd")
const CommandPose = preload("res://scripts/command_special_pose.gd")
const MAX_HP := 100.0
const REGEN_HP := 15.0
const REGEN_COOLDOWN := 30.0
var regen_cooldown := 0.0
var command_sequence := CommandInput.new()
var command_tick := 0
var command_move: Dictionary = {}
var command_cooldown := 0.0
var finisher_charge := 0.0
var finisher_spent := false
var finisher_active := false
var command_surfaces: Array = []
var command_fx: Node2D
var external_command := Callable()
var network_command_visual := 0
const FALL_DAMAGE := 25.0

func health() -> float:
	return clampf(MAX_HP-damage,0.0,MAX_HP)
var facing := 1
var active := true
var guard := false
var invuln := 0.0
var stun := 0.0
# Visual only: keep the braced pose during nonlethal blockstun.
# The shield still drops immediately and guard input is not extended.
var block_recoil := false
var dodge_left := 0.0
var attack_left := 0.0
var attack_elapsed := 0.0
var attack_heavy := false
var attack_fired := false
var strike_active_tick := false
var attack_cd := 0.0
var dodge_cd := 0.0
var drop_left := 0.0
var jumps := 2
var coyote := 0.0
var jump_buffer := 0.0
# A short, single-entry queue, measured on the authoritative physics clock.
const LINK_TICKS := 5
var queued_attack: StringName = &""
var queued_until := -1
var shadow: Polygon2D
const CpuDifficulty = preload("res://scripts/cpu_difficulty.gd")
var bot_difficulty := CpuDifficulty.Level.NORMAL
var bot_tick := 0.0
var bot_recovery_tick := 0.0
var bot_projectile_jump_cd := 0.0
var bot_guard_left := 0.0
var bot_jump := false
var bot_drop := false
var bot_light := false
var bot_heavy := false
var bot_guard := false
var move_speed := 310.0
var weight := 1.0
var art: AnimatedSprite2D
var shield: Polygon2D
const StatusEffects = preload("res://scripts/status_effects.gd")
const Geometry = preload("res://scripts/combat_geometry.gd")
const FighterKeyline = preload("res://shaders/fighter_keyline.tres")
const FighterMotion = preload("res://scripts/fighter_motion.gd")
var profile: Dictionary = {}
var fighter_id := ""
var statuses = StatusEffects.new()
var status_label: Label
var fighter_marker: Label
var reflect_left := 0.0
var reflect_cd := 0.0
var deflect_cd := 0.0
var charge_ready := false
var rush_ready := false
var bot_dodge := false
var status_fx: Node2D
var shadow_echo
var attack_timings: Array[Dictionary] = []

func setup(data: Dictionary, frames: SpriteFrames, number: int, is_cpu: bool, point: Vector2, ground: float, visual: Dictionary) -> void:
	fighter_name = data["name"]
	player = number
	cpu = is_cpu
	spawn = point
	floor_y = ground
	facing = 1 if player == 1 else -1
	fighter_id = str(data["id"])
	# Keep the fighter's effective stats local to its slot, not the catalog.
	profile = data["combat"].duplicate()
	profile["defence"] = Defence.rating(fighter_id)
	profile["damage_taken"] = Defence.multiplier(profile["defence"])
	weight = float(profile["weight"])
	move_speed = float(profile["speed"])
	collision_layer = 2
	collision_mask = 5
	floor_snap_length = 3.0
	var collision := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Geometry.BODY_SIZE
	collision.shape = rect
	collision.position = Geometry.BODY_CENTER
	add_child(collision)
	shadow = Polygon2D.new()
	var shadow_points := PackedVector2Array()
	for i in range(32):
		shadow_points.append(Vector2(cos(TAU*i/32.0)*29,sin(TAU*i/32.0)*7))
	shadow.polygon = shadow_points
	shadow.scale = Vector2.ONE*Geometry.FIGHTER_SCALE
	shadow.color = Color(0.02,0.03,0.06,0.36)
	shadow.position.y = -1
	shadow.z_index = -1
	add_child(shadow)
	art = AnimatedSprite2D.new()
	art.sprite_frames = frames
	for heavy in [false,true]:
		attack_timings.append(build_attack_timing(frames,heavy))
	art.offset = visual["offset"]
	art.scale = visual["scale"]
	art.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	art.material = FighterKeyline
	art.flip_h = facing < 0
	add_child(art)
	art.play(&"idle")
	preload("res://scripts/frost_focus.gd").bind_fighter(art,fighter_id)
	add_child(FighterMotion.new(art, fighter_id))
	if profile.heavy.has("silk_tip"):
		add_child(preload("res://scripts/silk_tip.gd").new(art,profile.heavy))
	if fighter_id=="rivet":
		add_child(preload("res://scripts/rivet_trail.gd").new(art))
	shield = Polygon2D.new()
	var points := PackedVector2Array()
	for i in range(32):
		points.append(Vector2(cos(TAU*i/32.0)*43,sin(TAU*i/32.0)*58-50))
	shield.polygon = points
	shield.scale = Vector2.ONE*Geometry.FIGHTER_SCALE
	var tint := Color(str(profile["tint"]))
	shield.color = Color(tint.r,tint.g,tint.b,0.27)
	shield.hide()
	add_child(shield)
	fighter_marker = Label.new()
	var marker := fighter_marker
	marker.text = "CPU" if cpu else "P%d" % player
	marker.position = Vector2(-30,-128*Geometry.FIGHTER_SCALE)
	var backing := StyleBoxFlat.new()
	backing.bg_color = Color("071220e8")
	backing.set_corner_radius_all(5)
	marker.add_theme_stylebox_override("normal",backing)
	marker.add_theme_font_size_override("font_size",21)
	marker.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	marker.size = Vector2(60,30)
	marker.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	marker.add_theme_color_override("font_color",Color("82dfff") if player == 1 else Color("ffab84"))
	marker.add_theme_color_override("font_outline_color",Color("101624"))
	marker.add_theme_constant_override("outline_size",6)
	add_child(marker)
	status_label = Label.new()
	status_label.position = Vector2(-100,-151*Geometry.FIGHTER_SCALE)
	status_label.add_theme_stylebox_override("normal",backing)
	status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status_label.size = Vector2(174,29)
	status_label.hide()
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size",19)
	status_label.add_theme_color_override("font_color",Color("fff5b8"))
	status_label.add_theme_color_override("font_outline_color",Color("101624"))
	status_label.add_theme_constant_override("outline_size",5)
	add_child(status_label)
	status_fx = preload("res://scripts/status_visual.gd").new()
	status_fx.scale = Vector2.ONE*Geometry.FIGHTER_SCALE
	add_child(status_fx)
	if profile.has("shadow_echo"):
		shadow_echo = preload("res://scripts/shadow_echo.gd").new()
		shadow_echo.settings = profile["shadow_echo"]
		add_child(shadow_echo)
	command_fx = CommandFx.new()
	command_fx.z_index = 10
	command_fx.hide()
	add_child(command_fx)
	position = spawn

func clip(name: StringName) -> void:
	if art.animation != name or (art.sprite_frames.get_animation_loop(name) and not art.is_playing()):
		art.play(name)

# Specialized fighters can defer CPU heavy commitment without changing input.
func cpu_heavy_ready() -> bool:
	return true

var external_input := Callable()
var held_edge_state := 0

func fresh_action(name: String, bit: int) -> bool:
	if external_input.is_valid():
		# The host already receives one ordered reliable edge from the guest.
		return action(name)
	# A touch hold can be seen before Godot's just-pressed flag reaches the
	# physics tick. Latch their union so one press cannot fire again next tick.
	var pressed := action(name,true) or action(name)
	var fresh := pressed and (held_edge_state & bit) == 0
	if pressed:
		held_edge_state |= bit
	else:
		held_edge_state &= ~bit
	return fresh

func action(name: String, held: bool = false) -> bool:
	if external_input.is_valid():
		return external_input.call(name, held)
	var key := "p%d_%s" % [player,name]
	return Input.is_action_pressed(key) if held else Input.is_action_just_pressed(key)

# The match drives this only on the authoritative simulation, never on a guest.
func can_regen() -> bool:
	return active and not cpu and regen_cooldown <= 0.0 and health() > 0.0 and health() < MAX_HP

func step_regen(delta: float, playable: bool = true) -> void:
	# Sample even when locked: a held button must not become a later press.
	var pressed := fresh_action("regen",64)
	if not playable:
		return
	regen_cooldown = maxf(0.0,regen_cooldown-delta)
	# Account for floating-point residue after 1800 physics frames.
	if regen_cooldown < 0.000001:
		regen_cooldown = 0.0
	if pressed and can_regen():
		damage = maxf(0.0,damage-REGEN_HP)
		regen_cooldown = REGEN_COOLDOWN

func finisher_ready() -> bool:
	return not finisher_spent and finisher_charge >= Specials.FINISHER_HP

# Opponent hits and damage-over-time use this path; falls and recovery do not.
func record_enemy_loss(previous: float) -> void:
	if not finisher_spent:
		finisher_charge = minf(Specials.FINISHER_HP,finisher_charge + maxf(0.0,damage-previous))

func finisher_state() -> int:
	if finisher_active:
		return 62
	return 61 if finisher_spent else floori(finisher_charge)

func project_finisher_state(value: int) -> void:
	finisher_active = value == 62
	finisher_spent = value >= 61
	finisher_charge = 0.0 if finisher_spent else float(value)

func clear_attack_link() -> void:
	queued_attack = &""
	queued_until = -1

func can_drop_through_platform() -> bool:
	return is_on_floor() and position.y < floor_y-35

func bot_controls() -> float:
	bot_jump = false
	bot_drop = false
	bot_light = false
	bot_heavy = false
	bot_guard = false
	bot_dodge = false
	if not is_instance_valid(opponent) or not opponent.active:
		return 0.0
	var dx: float = opponent.position.x-position.x
	var dy: float = opponent.position.y-position.y
	if position.x < stage_floor.x+70 or position.x > stage_floor.y-70 or position.y > floor_y+45:
		# A recent attack decision must not prevent using the remaining jump.
		if jumps > 0 and velocity.y > -80 and bot_recovery_tick <= 0 and stun <= 0 and not statuses.locked() and not statuses.has("root"):
			bot_jump = true
			bot_recovery_tick = 0.25
			bot_tick = maxf(bot_tick, bot_recovery_tick)
		return signf((stage_floor.x+stage_floor.y)*0.5-position.x)
	if attack_left <= 0 and dodge_left <= 0 and stun <= 0 and reflect_left <= 0 and absf(dx) > 4:
		facing = 1 if dx >= 0 else -1
	var preferred := float(profile["preferred_range"])
	var light: Dictionary = profile["light"]
	var heavy: Dictionary = profile["heavy"]
	var idle_cpu := attack_left<=0 and dodge_left<=0 and stun<=0 and not statuses.locked() and not statuses.has("root")
	# A hybrid can close with a non-projectile heavy instead of feeding
	# a bolt into a ready reflect. Dedicated ranged fighters still kite.
	var hybrid: bool = light["kind"]=="projectile" and heavy["kind"]!="projectile"
	var use_close_counter: bool = hybrid and opponent.profile.has("reflect_window") and (opponent.reflect_cd<=0.20 or opponent.reflect_left>0.0) and bot_difficulty!=CpuDifficulty.Level.EASY
	if use_close_counter:
		preferred = 0.0
	var decide_now := bot_tick <= 0.0
	var easy := bot_difficulty == CpuDifficulty.Level.EASY
	var rivet := fighter_id=="rivet" and not easy
	var pivvi := fighter_id=="pivvi" and not easy
	if decide_now:
		bot_tick = CpuDifficulty.think_interval(bot_difficulty, randf())
		# Reuse human platform drop when grounded on a ledge above a nearby rival.
		if dy>70 and absf(dx)<135 and can_drop_through_platform() and attack_left<=0 and dodge_left<=0 and stun<=0 and not statuses.locked() and not statuses.has("root"):
			bot_jump = true
			bot_drop = true
			return 0.0
		# Read a visible descent on a normal decision tick, not the opponent's input.
		if (heavy.has("rise_px") and idle_cpu and is_on_floor() and attack_cd<=0
				and dy<=-65 and dy>=-float(heavy.rise_px) and opponent.velocity.y>0
				and absf(dx)<float(heavy.reach)*Geometry.MELEE_REACH_SCALE):
			bot_heavy = true
		elif absf(dy)<65:
			var can_light := not use_close_counter and absf(dx)<float(light["reach"])*0.88*(Geometry.MELEE_REACH_SCALE if light["kind"]=="melee" else 1.0)
			var can_heavy := absf(dx)<float(heavy["reach"])*0.85*(Geometry.MELEE_REACH_SCALE if heavy["kind"]=="melee" else 1.0)
			if heavy.has("silk_tip"):
				can_heavy = can_heavy and absf(dx)>float(heavy.silk_tip)-Geometry.BODY_SIZE.x*0.5
			if heavy.has("lift_scale"):
				can_heavy = can_heavy and is_on_floor()
			if heavy.get("floor_sweep",false):
				can_heavy = can_heavy and is_on_floor() and opponent.is_on_floor() and absf(dy)<=6.0
			# Volt can cash in an opening rather than fire at point-blank range.
			var heavy_chance := 0.35
			if fighter_id=="volt" and not easy and (absf(dx)<90 or opponent.dodge_left>0.0):
				heavy_chance = 0.48
			bot_heavy = can_heavy and cpu_heavy_ready() and (not can_light or randf()<heavy_chance)
			bot_light = can_light and not bot_heavy
		elif dy < -70 and jumps > 0:
			bot_jump = true
	# An on-beat opening can be shorter than an AI decision interval.
	if fighter_id=="taal" and not easy and idle_cpu and attack_cd<=0 and cpu_heavy_ready() and absf(dy)<58 and absf(dx)<float(heavy["reach"])*0.85*Geometry.MELEE_REACH_SCALE:
		bot_heavy = true
		bot_light = false
	var guard_threat: bool = opponent.attack_left > 0 and absf(dx) < 100
	# Taal reads committed swings, not inputs. Allow at least four 60 Hz
	# ticks of windup before interrupting his choice, and only anticipate
	# a Tap Cut near the next decision. Timed Downbeat still takes priority.
	if fighter_id=="taal" and not easy and idle_cpu and is_on_floor() and absf(dy)<58 and opponent.attack_left>0:
		if guard_threat and not opponent.attack_fired and opponent.attack_elapsed>=4.0/60.0:
			bot_light = false
			bot_heavy = false
		elif (opponent.attack_fired and bot_tick<0.05 and attack_cd<=0
				and absf(dx)<float(light["reach"])*0.88*Geometry.MELEE_REACH_SCALE):
			bot_light = not bot_heavy
	# When Upstep is outranged, guard the exposed approach to Floor Split.
	# This only responds to a visible windup, never the opponent's inputs.
	if (pivvi and idle_cpu and is_on_floor() and absf(dy)<58 and absf(dx)>=100
			and absf(dx)<float(heavy.reach)*Geometry.MELEE_REACH_SCALE+30
			and opponent.attack_left>0 and not opponent.attack_fired and opponent.attack_elapsed>=4.0/60.0):
		bot_light = false
		bot_heavy = false
		guard_threat = true
	# Lift Jack's narrow catch window can fall between two decision ticks.
	# Read only visible airborne movement. Stay grounded under a close jumper.
	if rivet and idle_cpu and is_on_floor() and attack_cd<=0:
		var upper_reach := float(heavy["reach"])*Geometry.MELEE_REACH_SCALE
		if dy < -12 and dy>=-float(heavy["rise_px"]) and absf(dx)<upper_reach and not opponent.is_on_floor():
			bot_jump = false
			if opponent.velocity.y>0 or (opponent.velocity.y<0 and dy > -55):
				bot_heavy = true
				bot_light = false
		elif absf(dy)<58 and absf(dx)<float(light["reach"])*0.95*Geometry.MELEE_REACH_SCALE:
			# Don't swing into a committed windup. Step in with Bolt Check
			# after release, allowing a small grace around the normal decision.
			if opponent.attack_left>0 and not opponent.attack_fired and opponent.attack_elapsed>=4.0/60.0:
				bot_light = false
				bot_heavy = false
			elif bot_tick<0.033 and (opponent.attack_left<=0 or opponent.attack_fired):
				bot_light = true
				bot_heavy = false
	# Upstep recovers much sooner than Floor Split. Keep a committed
	# close-range windup guarded; jab at the next opening rather than
	# planting a long sweep in the opponent's face.
	if pivvi and idle_cpu and is_on_floor() and attack_cd<=0 and absf(dy)<58:
		if absf(dx)<float(light["reach"])*0.95*Geometry.MELEE_REACH_SCALE:
			if opponent.attack_left>0 and not opponent.attack_fired and opponent.attack_elapsed>=4.0/60.0:
				bot_light = false
				bot_heavy = false
			elif bot_tick<0.067 and (opponent.attack_left<=0 or opponent.attack_fired):
				bot_light = true
				bot_heavy = false
	if easy and decide_now and guard_threat and not (bot_light or bot_heavy):
		bot_guard_left = 0.16
	bot_guard = guard_threat and not (bot_light or bot_heavy) and (not easy or bot_guard_left > 0)
	var try_reaction := not easy or decide_now
	# Blaze's committed rush makes contact before the ordinary melee-windup
	# guard rule would see it. Read only the existing visible rush state.
	if hybrid and not bool(profile.get("approach_dash",false)) and not easy and idle_cpu and is_on_floor() and opponent.rush_ready and opponent.dodge_left>0.0 and absf(dx)<150 and absf(dy)<45 and opponent.facing==-signf(dx):
		bot_guard=true
		bot_light=false
		bot_heavy=false
		return 0.0

	# Keep a raised parry active for its full window; don't drop it merely
	# because the cooldown started on the preceding physics tick.
	if reflect_left>0 and guard and stun<=0 and not statuses.locked():
		bot_guard = true
		bot_light = false
		bot_heavy = false
		return 0.0
	if try_reaction and profile.has("reflect_window") and reflect_cd<=0 and attack_left<=0 and dodge_left<=0 and stun<=0:
		for shot in get_tree().get_nodes_in_group("match_projectile"):
			if shot.get_parent()!=get_parent() or not shot.valid_shot() or shot.target!=self or shot.reflected:
				continue
			var gap: float = (position.x-shot.position.x)*shot.direction
			if gap>=0 and gap<=float(shot.speed)*0.15+24 and absf(shot.position.y-(position.y+Geometry.BODY_CENTER.y))<=Geometry.BODY_SIZE.y*0.5+shot.radius:
				facing = -shot.direction
				bot_guard = true
				bot_light = false
				bot_heavy = false
				break
	if try_reaction and attack_left<=0 and dodge_left<=0 and stun<=0 and not statuses.locked() and not statuses.has("root"):
		for shot in get_tree().get_nodes_in_group("match_projectile"):
			if shot.get_parent()!=get_parent() or not shot.valid_shot() or shot.target!=self:
				continue
			var gap: float = (position.x-shot.position.x)*shot.direction
			if gap<0 or absf(shot.position.y-(position.y+Geometry.BODY_CENTER.y))>Geometry.BODY_SIZE.y*0.5+shot.radius:
				continue
			# Taal, Rivet and Pivvi can slip through a nearby shot instead of hanging in the air.
			# Keep the jump fallback during cooldown, at long range and near edges.
			if ((fighter_id=="taal" or rivet or pivvi) and not easy and is_on_floor() and dodge_cd<=0 and 75<absf(dx) and absf(dx)<300
					and gap<=float(shot.speed)*0.22+25
					and position.x>stage_floor.x+110 and position.x<stage_floor.y-110):
				facing = -shot.direction
				bot_dodge = true
				bot_light = false
				bot_heavy = false
				bot_guard = false
				return 0.0
			# Grounded melee CPU closes behind a single jump over an imminent
			# projectile instead of walking straight into repeated hitstun.
			# Against a dual-projectile keepaway fighter, matching the jump
			# to the shot avoids repeated no-contact rounds; retain cooldown.
			var kite: bool = opponent.profile["light"]["kind"]=="projectile" and opponent.profile["heavy"]["kind"]=="projectile"
			if (fighter_id=="taal" or rivet or pivvi or (fighter_id=="thorn" and (decide_now or (kite and bot_tick<0.06)) and bot_projectile_jump_cd<=0.0)) and is_on_floor() and jumps>0 and absf(dx)>135 and gap>38 and gap<=float(shot.speed)*0.22+25:
				bot_jump = true
				if fighter_id=="thorn":
					bot_projectile_jump_cd = 2.0
				bot_light = false
				bot_heavy = false
				bot_guard = false
				return signf(dx)
			if profile.has("deflect_range") and not shot.reflected and deflect_cd<=0 and attack_cd<=0 and gap<=minf(float(profile["deflect_range"]),float(shot.speed)*0.10+24):
				facing = -shot.direction
				bot_light = true
				bot_heavy = false
				bot_guard = false
				return 0.0
			if profile.has("charge_duration") and dodge_cd<=0 and gap<=float(shot.speed)*0.15+24:
				facing = -shot.direction
				bot_dodge = true
				bot_light = false
				bot_heavy = false
				bot_guard = false
				return 0.0
	# Blaze can spend his longer dodge cooldown to enter melee range.
	if try_reaction and (profile.has("rush") or bool(profile.get("approach_dash",false))) and dodge_cd<=0 and attack_left<=0 and dodge_left<=0 and stun<=0 and not statuses.locked() and not statuses.has("root") and absf(dy)<55 and absf(dx)>135 and absf(dx)<230 and position.x>stage_floor.x+110 and position.x<stage_floor.y-110:
		facing = 1 if dx>0 else -1
		bot_dodge = true
		bot_light = false
		bot_heavy = false
		bot_guard = false
		return 0.0
	if bot_light or bot_heavy or bot_guard:
		return 0.0
	if preferred > 0 and absf(dx)<preferred*0.62:
		return -signf(dx)
	return signf(dx) if absf(dx)>maxf(54,preferred) else 0.0

func _physics_process(delta: float) -> void:
	if not active:
		clear_attack_link()
		clear_command()
		return
	command_tick += 1
	command_cooldown = maxf(0.0,command_cooldown-delta)
	if is_instance_valid(shadow_echo):
		shadow_echo.tick(delta)
	var before_dot := damage
	damage = clampf(damage+statuses.tick(delta),0.0,MAX_HP)
	record_enemy_loss(before_dot)
	if health() <= 0.0:
		clear_attack_link()
		clear_command()
		return
	reflect_left = maxf(0.0,reflect_left-delta)
	reflect_cd = maxf(0.0,reflect_cd-delta)
	deflect_cd = maxf(0.0,deflect_cd-delta)
	var was_guarding := guard
	strike_active_tick = false
	var status_text: String = statuses.label_text()
	invuln = maxf(0,invuln-delta)
	stun = maxf(0,stun-delta)
	if stun<=0.0:
		block_recoil = false
	attack_cd = maxf(0,attack_cd-delta)
	dodge_cd = maxf(0,dodge_cd-delta)
	drop_left = maxf(0,drop_left-delta)
	bot_tick = maxf(0,bot_tick-delta)
	bot_recovery_tick = maxf(0,bot_recovery_tick-delta)
	bot_projectile_jump_cd = maxf(0,bot_projectile_jump_cd-delta)
	bot_guard_left = maxf(0,bot_guard_left-delta)
	set_collision_mask_value(3,drop_left <= 0)
	jump_buffer = maxf(0,jump_buffer-delta)
	coyote = maxf(0,coyote-delta)
	if is_on_floor() and velocity.y >= 0 and drop_left <= 0:
		jumps = 2
		coyote = 0.10
	elif coyote <= 0:
		jumps = mini(jumps,1)
	# Keep a downward contact velocity even while grounded.
	velocity.y = minf(velocity.y+1500*delta,1150)
	var axis := 0.0
	var jump_now := false
	var light_now := false
	var heavy_now := false
	var dodge_now := false
	var guard_now := false
	var down_now := false
	if cpu:
		axis = bot_controls()
		jump_now = bot_jump
		down_now = bot_drop
		light_now = bot_light
		heavy_now = bot_heavy
		guard_now = bot_guard
		dodge_now = bot_dodge
	else:
		axis = float(action("right", true)) - float(action("left", true)) if external_input.is_valid() else Input.get_axis("p%d_left" % player,"p%d_right" % player)
		jump_now = fresh_action("jump",1)
		light_now = fresh_action("light",2)
		heavy_now = fresh_action("heavy",4)
		dodge_now = fresh_action("dodge",8)
		guard_now = action("block",true)
		down_now = action("down",true)
	var command_now := false
	var finisher_now := false
	if not cpu:
		var down_pressed := fresh_action("down",16)
		var block_pressed := fresh_action("block",128)
		var finish_pressed := fresh_action("finisher",32)
		var grounded := is_on_floor() and stun<=0 and not statuses.locked() and not statuses.has("root") and invuln<=0 and dodge_left<=0 and attack_left<=0 and attack_cd<=0
		var ready := grounded and not (jump_now or jump_buffer>0 or heavy_now)
		finisher_now = finish_pressed and ready and finisher_ready() and not (light_now or dodge_now or guard_now) and Specials.MOVES.has(fighter_id)
		var available := ready and command_cooldown<=0 and not (finish_pressed or down_pressed or down_now or action("regen"))
		var result := CommandInput.PASS
		if external_command.is_valid():
			result = int(external_command.call(available))
		elif not available:
			command_sequence.reset()
		else:
			result = command_sequence.feed(command_tick,block_pressed,dodge_now,light_now,guard_now,action("dodge",true))
		if result==CommandInput.RESERVE:
			dodge_now = false
		elif result==CommandInput.EVADE:
			dodge_now = true
		elif result==CommandInput.CAST:
			command_now = true
			dodge_now = false
			guard_now = false
		# Buffer ordinary attacks only after command recognition so a queued jab
		# cannot finish a special. A fresh button supersedes an older intention.
		var interrupt := jump_now or jump_buffer>0 or down_now or down_pressed or dodge_now or guard_now
		if interrupt or not is_on_floor() or stun>0 or dodge_left>0 or statuses.locked() or statuses.has("root") or not command_move.is_empty() or command_now or finisher_now:
			clear_attack_link()
		elif light_now or heavy_now:
			clear_attack_link()
			if attack_cd>0 and attack_cd<=LINK_TICKS*delta and (attack_left<=0 or attack_fired):
				queued_attack = &"heavy" if heavy_now else &"light"
				queued_until = command_tick + LINK_TICKS
		elif command_tick>queued_until:
			if queued_until>=0:
				clear_attack_link()
		elif attack_cd<=0 and attack_left<=0:
			heavy_now = queued_attack == &"heavy"
			light_now = queued_attack == &"light"
			clear_attack_link()
	if statuses.has("root") or statuses.locked():
		jump_now = false
		jump_buffer = 0.0
		axis = 0.0
		dodge_now = false
	if jump_now:
		jump_buffer = 0.12
	guard = false
	if stun > 0 or statuses.locked():
		clear_command()
		attack_left = 0.0
		dodge_left = 0.0
		charge_ready = false
		rush_ready = false
		velocity.x = move_toward(velocity.x,0,180*delta)
		clip(&"block" if block_recoil else &"hit")
	elif dodge_left > 0:
		dodge_left = maxf(0,dodge_left-delta)
		if dodge_left<=0:
			charge_ready = false
			rush_ready = false
		velocity.x = 0.0 if profile.has("blink_distance") else facing*float(profile["dodge_speed"])
		clip(&"dodge")
	elif attack_left > 0 and not command_move.is_empty():
		step_command(delta)
	elif attack_left > 0:
		attack_left = maxf(0,attack_left-delta)
		attack_elapsed += delta
		velocity.x = move_toward(velocity.x,0,900*delta)
		update_attack_pose()
		if not attack_fired and art.frame>=attack_strike_frame(attack_heavy):
			attack_fired = true
			strike_active_tick = true
			if is_instance_valid(shadow_echo):
				if attack_heavy:
					shadow_echo.clear()
				else:
					shadow_echo.light_strike(art,facing)
			strike.emit(self,attack_heavy)
	else:
		if absf(axis) > 0.1:
			facing = 1 if axis > 0 else -1
		guard = guard_now and is_on_floor()
		if dodge_now and dodge_cd <= 0:
			guard = false
			var rush: Dictionary = profile.get("rush",{})
			dodge_left = float(rush.get("duration",profile.get("charge_duration",0.22)))
			dodge_cd = float(profile["dodge_cd"])
			charge_ready = profile.has("charge_duration")
			rush_ready = not rush.is_empty()
			invuln = maxf(invuln,float(rush.get("invuln",profile.get("charge_invuln",0.22))))
			if profile.has("blink_distance"):
				velocity.x = 0.0
				shadow_step()
			else:
				velocity.x = facing*float(profile["dodge_speed"])
			art.play(&"dodge")
			movement_cue.emit(&"dash")
		elif guard:
			velocity.x = move_toward(velocity.x,0,2200*delta)
			clip(&"block")
		elif finisher_now:
			start_command(true)
		elif command_now and light_now and Specials.MOVES.has(fighter_id):
			start_command()
		elif (light_now or heavy_now) and attack_cd <= 0:
			# bot_controls already chooses facing, including projectile responses.
			attack_heavy = heavy_now
			if heavy_now and (profile.heavy.has("rise_px") or profile.heavy.has("lift_scale") or profile.heavy.get("floor_sweep",false)) and is_on_floor():
				velocity.x = 0.0
			attack_left = attack_duration(heavy_now)
			attack_cd = attack_left+float(profile["recovery"])
			attack_elapsed = 0
			attack_fired = false
			# Assign the manual clip without briefly starting its automatic playback.
			art.stop()
			art.animation = attack_clip(heavy_now)
			art.set_frame_and_progress(0,0.0)
		else:
			# Plant the lead foot sooner when a grounded player changes direction.
			# Keep air control, top speed and CPU movement profiles unchanged.
			var plant := not cpu and is_on_floor() and axis*velocity.x<0.0
			velocity.x = move_toward(velocity.x,axis*move_speed*statuses.speed_factor(),(3200.0 if plant else 2200.0)*delta)
			if jump_buffer > 0 and down_now and can_drop_through_platform():
				jump_buffer = 0
				coyote = 0
				jumps = 1
				drop_left = 0.24
				set_collision_mask_value(3,false)
				position.y += 5
				velocity.y = 150
			elif jump_buffer > 0 and jumps > 0:
				jump_buffer = 0
				coyote = 0
				jumps -= 1
				velocity.y = -float(profile["jump"])
				movement_cue.emit(&"jump")
			if not is_on_floor() or velocity.y < 0:
				clip(&"jump" if velocity.y < 0 else &"fall")
			elif absf(velocity.x) > 30:
				clip(&"run")
			else:
				clip(&"idle")
	if guard and not was_guarding and profile.has("reflect_window") and reflect_cd<=0:
		reflect_left = float(profile["reflect_window"])
		reflect_cd = float(profile["reflect_cooldown"])
	if not guard:
		reflect_left = 0.0
	if profile.has("reflect_window"):
		shield.color = Color(0.82,0.94,1.0,0.65) if reflect_left>0 else Color(0.47,0.79,1.0,0.27)
		if status_text.is_empty():
			if guard and reflect_left>0:
				status_text = "REFLECT"
			elif guard:
				status_text = "GUARD"
			elif reflect_cd<=0:
				status_text = "PARRY READY"
	if status_text.is_empty():
		if profile.has("deflect_range") and deflect_cd<=0:
			status_text = "GALE READY"
		elif charge_ready and dodge_left>0:
			status_text = "STONE CHARGE"
	# Avoid clearing/reassigning readiness text every physics tick.
	if status_label.text!=status_text:
		status_label.text = status_text
	art.flip_h = facing < 0
	shield.visible = guard
	art.modulate.a = 0.5+0.5*absf(sin(invuln*35)) if invuln > 0 and not block_recoil and art.animation != &"hit" else 1.0
	move_and_slide()
	if rush_ready and dodge_left>0:
		rush_contact.emit(self)
	shadow.visible = is_on_floor()

# Physics is the authoritative attack clock. Frame index 1 is the strike pose
# in the existing three-pose clips (prep, strike, recovery); one-frame clips
# safely fire on their only pose. Weighted frame durations are honored.
func start_command(finisher := false) -> void:
	finisher_active = finisher
	if finisher:
		finisher_spent = true
		finisher_charge = 0.0
		command_move = Specials.finisher_for(fighter_id)
	else:
		command_move = Specials.MOVES[fighter_id]
		command_cooldown = Specials.COOLDOWN
	command_sequence.reset()
	attack_heavy = false # no standard heavy armor, drain or healing
	attack_elapsed = 0.0
	attack_left = Specials.total(command_move)
	attack_cd = attack_left
	attack_fired = false
	clear_shadow_echo()
	jump_buffer = 0.0
	velocity.x = 0.0
	command_cue.emit(self)
	show_command_pose()

func step_command(delta: float) -> void:
	var total := Specials.total(command_move)
	var old := attack_elapsed
	attack_elapsed = minf(total,attack_elapsed+delta)
	attack_left = maxf(0,total-attack_elapsed)
	var speed := Specials.movement(command_move,attack_elapsed)
	var step := speed*delta*facing
	# Never dash through the opponent or carry the fighter outside the authored floor.
	var left := stage_floor.x + Geometry.BODY_SIZE.x*0.5
	var right := stage_floor.y - Geometry.BODY_SIZE.x*0.5
	if (step < 0 and position.x < left) or (step > 0 and position.x > right):
		step = 0.0
	elif not is_zero_approx(step):
		var to_edge := (right-position.x) if step>0 else (position.x-left)
		step = signf(step)*minf(absf(step),maxf(0,to_edge))
		if is_instance_valid(opponent) and absf(opponent.position.y-position.y)<Geometry.BODY_SIZE.y:
			var gap: float = (opponent.position.x-position.x)*signf(step)
			if gap>=0:
				step = signf(step)*minf(absf(step),maxf(0,gap-Geometry.BODY_SIZE.x))
	velocity.x = step/maxf(delta,0.0001)
	var first := float(command_move.windup)
	var length := float(command_move.active)
	if not attack_fired and attack_elapsed >= first and old <= first+length:
		var low := clampf((old-first)/length,0.0,1.0)
		var high := clampf((attack_elapsed-first)/length,0.0,1.0)
		var reach := Specials.grounded_reach(position,facing,command_surfaces) if command_move.kind=="sand" else float(command_move.reach)
		var zone := Specials.hit_box(command_move,position,facing,low,high,reach)
		if zone.has_area():
			var source := Geometry.BODY_CENTER + position
			if command_move.kind in ["sand","shard"]:
				source.y = zone.get_center().y
			command_contact.emit(self,zone,source)
	if attack_left <= 0.0:
		clear_command()
	else:
		show_command_pose()

func show_command_pose() -> void:
	var elapsed := attack_elapsed
	var pose := CommandPose.sample(command_move,elapsed)
	if art.is_playing():
		art.stop()
	art.animation = pose.clip
	art.set_frame_and_progress(clampi(pose.frame,0,art.sprite_frames.get_frame_count(pose.clip)-1),0.0)
	command_fx.present(command_move,maxf(0.004,elapsed/Specials.total(command_move)),facing)

func clear_command() -> void:
	finisher_active = false
	command_move = {}
	command_sequence.reset()
	if is_instance_valid(command_fx):
		command_fx.hide()

func projected_command_flags() -> int:
	if command_move.is_empty():
		return 0
	return clampi(1+roundi(30.0*attack_elapsed/Specials.total(command_move)),1,31)

func project_command_flags(value: int) -> void:
	if value>0 and value<=12 and network_command_visual==0:
		command_cue.emit(self)
	network_command_visual = value
	if is_instance_valid(command_fx):
		var move := Specials.finisher_for(fighter_id) if finisher_active else Specials.MOVES.get(fighter_id,{}) as Dictionary
		command_fx.present(move,maxf(0.004,float(value-1)/30.0) if value>0 else 0.0,-1 if art.flip_h else 1)

func attack_clip(heavy: bool) -> StringName:
	return &"heavy_attack" if heavy else &"light_attack"

func build_attack_timing(frames: SpriteFrames,heavy: bool) -> Dictionary:
	var key := attack_clip(heavy)
	var weights: Array[float] = []
	var total := 0.0
	for i in range(frames.get_frame_count(key)):
		var weight_of_frame := frames.get_frame_duration(key,i)
		weights.append(weight_of_frame)
		total += weight_of_frame
	return {"weights":weights,"total":total,"duration":maxf(0.46 if heavy else 0.30,total/maxf(0.01,frames.get_animation_speed(key))),"strike":mini(1,weights.size()-1)}

func attack_strike_frame(heavy: bool) -> int:
	return int(attack_timings[int(heavy)]["strike"])

func attack_duration(heavy: bool) -> float:
	return float(attack_timings[int(heavy)]["duration"])

func update_attack_pose() -> void:
	var timing: Dictionary = attack_timings[int(attack_heavy)]
	var weights: Array = timing["weights"]
	var cursor := minf(attack_elapsed/float(timing["duration"]),0.999999)*float(timing["total"])+0.00001
	# An early Gale deflection intentionally consumes the strike. Do not rewind
	# to preparation after displaying the redirect pose.
	var minimum := attack_strike_frame(false) if attack_fired and not attack_heavy and profile.has("deflect_range") else 0
	for i in range(weights.size()):
		var weight_of_frame := float(weights[i])
		if cursor<weight_of_frame or i==weights.size()-1:
			var frame := maxi(i,minimum)
			# Identical pose writes every tick are unnecessary rendering work.
			if art.frame!=frame:
				art.set_frame_and_progress(frame,0.0)
			return
		cursor -= weight_of_frame

# Blink instantaneously; only the endpoint must be clear. It may cross an opponent.
func shadow_step() -> void:
	var origin := position
	var distance := float(profile.get("blink_distance",0.0))
	var shape := RectangleShape2D.new()
	# A small inset avoids treating ordinary floor contact as an overlap.
	shape.size = Geometry.BODY_SIZE-Vector2(2,2)
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.collision_mask = 5
	query.exclude = [get_rid()]
	query.margin = 0.0
	for i in range(16):
		var amount := distance*float(16-i)/16.0
		var candidate := origin+Vector2(facing*amount,0)
		# Never move backwards or farther than the blink range to clamp an edge.
		if candidate.x<stage_floor.x+Geometry.BODY_SIZE.x*0.5+2 or candidate.x>stage_floor.y-Geometry.BODY_SIZE.x*0.5-2:
			continue
		if is_instance_valid(opponent) and opponent.active and Geometry.hurtbox(candidate).grow(1).intersects(Geometry.hurtbox(opponent.position)):
			continue
		query.transform = Transform2D(0.0,global_position+(candidate-origin)+Geometry.BODY_CENTER)
		if not get_world_2d().direct_space_state.intersect_shape(query,1).is_empty():
			continue
		position = candidate
		break
	if origin.distance_to(position)<1.0:
		return
	var ghost := Sprite2D.new()
	ghost.texture = art.sprite_frames.get_frame_texture(&"dodge",0)
	ghost.offset = art.offset
	ghost.scale = art.scale
	ghost.flip_h = facing<0
	ghost.texture_filter = art.texture_filter
	ghost.position = origin
	ghost.modulate = Color(0.88,0.20,0.48,0.62)
	ghost.z_index = 4
	get_parent().add_child(ghost)
	var trail := Line2D.new()
	trail.points = PackedVector2Array([origin+Geometry.BODY_CENTER,position+Geometry.BODY_CENTER])
	trail.width = 8
	trail.default_color = Color(0.79,0.13,0.37,0.62)
	trail.z_index = 3
	get_parent().add_child(trail)
	var tween := ghost.create_tween().set_parallel(true)
	tween.tween_property(ghost,"modulate:a",0.0,0.24)
	tween.tween_property(trail,"modulate:a",0.0,0.18)
	tween.chain().tween_callback(trail.queue_free)
	tween.tween_callback(ghost.queue_free)

func can_reflect(direction: int) -> bool:
	return active and guard and facing == -direction and reflect_left>0 and not statuses.locked() and invuln<=0

func consume_reflect() -> void:
	reflect_left = 0.0

func can_deflect(direction: int,at_strike: bool = false) -> bool:
	return active and profile.has("deflect_range") and deflect_cd<=0 and facing == -direction and stun<=0 and not statuses.locked() and not guard and dodge_left<=0 and (at_strike or (attack_left>0 and not attack_heavy and not attack_fired and attack_elapsed>=float(profile["deflect_start"])))

func consume_deflect() -> void:
	deflect_cd = float(profile["deflect_cooldown"])
	attack_fired = true
	strike_active_tick = true
	if attack_left>0 and not attack_heavy and art.animation==&"light_attack" and art.frame<attack_strike_frame(false):
		art.set_frame_and_progress(attack_strike_frame(false),0.0)
	attack_cd = maxf(attack_cd,0.48)

func can_charge_through(direction: int) -> bool:
	return active and charge_ready and dodge_left>0 and facing == -direction and not statuses.locked()

func consume_charge() -> void:
	charge_ready = false
	# The one-shot armor does not grant a second immunity window.

func apply_status(kind: String,duration: float,dot: float = 0.0) -> bool:
	if not active or health() <= 0.0:
		return false
	var resist: Dictionary = profile.get("status_resist",{})
	var applied: bool = statuses.apply(kind,duration*float(resist.get(kind,1.0)),dot)
	if applied and kind=="root" and is_on_floor():
		velocity = Vector2.ZERO
	return applied

func receive_hit(amount: float, direction: int, heavy: bool, multiplier: float = 1.0, fixed_damage := false) -> bool:
	if not active or health() <= 0.0 or invuln > 0:
		return false
	clear_shadow_echo()
	var blocked := guard and facing == -direction
	if fixed_damage and blocked:
		return false
	var before_hit := damage
	damage = clampf(damage+amount*(1.0 if fixed_damage or blocked else float(profile["damage_taken"]))*(float(profile["guard"]) if blocked else 1.0),0.0,MAX_HP)
	record_enemy_loss(before_hit)
	var power := ((370.0 if heavy else 220.0)+damage*(4.0 if heavy else 2.7))/weight
	power *= multiplier
	if is_on_floor():
		power *= float(profile["ground_resist"])
	if blocked:
		power *= 0.30
	elif is_on_floor() and attack_left>0 and attack_heavy and not attack_fired and command_move.is_empty():
		# Titan's grounded heavy windup reduces knockback, not incoming damage.
		power *= float(profile.get("heavy_armor",1.0))
	velocity = Vector2(direction*power,-power*0.47)
	stun = 0.13 if blocked else clampf(0.21+damage*0.0015,0.21,0.65)
	clear_command()
	clear_attack_link()
	attack_left = 0
	strike_active_tick = false
	dodge_left = 0
	charge_ready = false
	rush_ready = false
	jump_buffer = 0
	coyote = 0
	guard = false
	shield.hide()
	reflect_left = 0.0
	invuln = 0.11
	block_recoil = blocked and health()>0.0
	art.play(&"block" if block_recoil else &"hit")
	art.set_frame_and_progress(0,0.0)
	return true

func clear_shadow_echo() -> void:
	if is_instance_valid(shadow_echo):
		shadow_echo.clear()

func fall_out() -> void:
	if not active or health() <= 0.0:
		return
	damage = minf(MAX_HP,damage+FALL_DAMAGE)
	if health() <= 0.0:
		return
	reset_after_fall(true)

func reset_after_fall(cross_arena: bool = false) -> void:
	var respawn_x := spawn.x
	var respawn_facing := 1 if player == 1 else -1
	if cross_arena:
		var mid := (stage_floor.x+stage_floor.y)*0.5
		var half_width := (stage_floor.y-stage_floor.x)*0.5
		# Test proximity before taking the sign: Float32 position rounding can
		# place a vertical center fall a fraction of a pixel to either side.
		var from_center := position.x-mid
		var exit_side := 0.0 if absf(from_center)<0.01 else signf(from_center)
		# Vertical center exits use travel direction, then the fighter's starting side.
		if is_zero_approx(exit_side):
			exit_side = signf(velocity.x)
		if is_zero_approx(exit_side):
			exit_side = -1.0 if player == 1 else 1.0
		var offset := clampf(absf(spawn.x-mid),half_width*0.25,half_width*0.65)
		respawn_x = mid-exit_side*offset
		respawn_facing = int(exit_side)
	respawn_epoch += 1
	clear_attack_link()
	clear_command()
	clear_shadow_echo()
	reflect_left = 0.0
	reflect_cd = 0.0
	deflect_cd = 0.0
	charge_ready = false
	rush_ready = false
	statuses.clear()
	status_label.text = ""
	position = Vector2(respawn_x,spawn.y-100)
	velocity = Vector2.ZERO
	facing = respawn_facing
	art.flip_h = facing < 0
	jump_buffer = 0
	coyote = 0
	attack_elapsed = 0
	attack_fired = false
	strike_active_tick = false
	bot_tick = 0
	bot_recovery_tick = 0
	bot_projectile_jump_cd = 0
	bot_guard_left = 0
	shield.hide()
	jumps = 2
	stun = 0
	block_recoil = false
	attack_left = 0
	attack_cd = 0
	dodge_left = 0
	dodge_cd = 0
	drop_left = 0
	guard = false
	invuln = 1.8
	art.play(&"fall")
