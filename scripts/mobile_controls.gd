extends Node2D
## Shared handheld action overlay. No combat logic lives here.
signal edit_selection_changed
const FINISH := "p1_finisher"
const REGEN := "p1_regen"
var regen_ready := false
var regen_seconds := 0
var finisher_charge := 0
var finisher_ready := false
var finisher_spent := false
const BUTTONS := [
	{"action":"p1_left","label":"<","center":Vector2(86,512),"radius":64.0},
	{"action":"p1_right","label":">","center":Vector2(250,512),"radius":64.0},
	{"action":"p1_down","label":"DOWN","center":Vector2(168,644),"radius":56.0},
	# Two thumb diamonds; keep the primary attack closest to the outer edge.
	{"action":"p1_light","label":"LIGHT","center":Vector2(1194,512),"radius":64.0},
	{"action":"p1_heavy","label":"HEAVY","center":Vector2(1030,512),"radius":64.0},
	{"action":"p1_jump","label":"JUMP","center":Vector2(168,380),"radius":64.0},
	{"action":"p1_block","label":"BLOCK","center":Vector2(1112,380),"radius":60.0},
	{"action":"p1_dodge","label":"DODGE","center":Vector2(1112,644),"radius":60.0},
	{"action":REGEN,"label":"REGEN","center":Vector2(944,644),"radius":60.0},
	{"action":FINISH,"label":"FINISH","center":Vector2(944,380),"radius":60.0},
]
# The stick is a layout target only; its outputs are the ordinary P1 actions.
const STICK := "move_stick"
const JOYSTICK := {"action":STICK,"label":"JOYSTICK","center":Vector2(168,574),"radius":100.0}
const STICK_BUTTONS := [JOYSTICK,BUTTONS[3],BUTTONS[4],BUTTONS[5],BUTTONS[6],BUTTONS[7],BUTTONS[8],BUTTONS[9]]
var joystick := false
var targets := BUTTONS
var stick_id := -1
var stick_offset := Vector2.ZERO
var stick_axes := Vector2i.ZERO

const ARCADE_SKIN := preload("res://assets/ui/touch_arcade.svg")
const ARCADE_CELL := 128.0
const BASE_VIEW := Vector2(1280,720)
const LAYOUT_TOP := 128.0
const EDGE_PAD := 10.0
const SIZES := [1.0, 1.12, 1.2]
const SIZE_NAMES := ["Large", "XL", "XXL"]
const OPACITIES := [0.48, 0.70, 0.92]
const OPACITY_NAMES := ["Low", "Medium", "High"]
var size_index := 1
var opacity_index := 1
var mirrored := false
var layout_view := BASE_VIEW
var layout_safe_area := Rect2(Vector2.ZERO,BASE_VIEW)
var preserve_ios_default_spacing := false
var ios_default_offsets := [Vector2.ZERO,Vector2.ZERO]
# Positions are normalized to the viewport, in right-handed orientation.
var custom_positions: Dictionary = {}
var button_styles: Dictionary = {}
var edit_action := "p1_light"
# Transient correction for distinct saved buttons clamped onto the same pixel.
var projected_custom_centers: Dictionary = {}
var editing := false
var drag_fingers: Dictionary = {}
var drag_offsets: Dictionary = {}

func configure(view_size: Vector2, size_choice: int, opacity_choice: int, left_handed: bool, positions: Dictionary = {}, safe_area: Rect2 = Rect2(), styles: Dictionary = {}, use_joystick: bool = false) -> void:
	release_all()
	joystick = use_joystick
	targets = STICK_BUTTONS if joystick else BUTTONS
	if (edit_action == STICK and not joystick) or (joystick and edit_action in ["p1_left","p1_right","p1_down"]):
		edit_action = "p1_light"
	layout_view = view_size
	var visible := Rect2(Vector2.ZERO,view_size)
	layout_safe_area = visible.intersection(safe_area) if safe_area.has_area() else visible
	if not layout_safe_area.has_area():
		layout_safe_area = visible
	size_index = clampi(size_choice,0,SIZES.size()-1)
	opacity_index = clampi(opacity_choice,0,OPACITIES.size()-1)
	mirrored = left_handed
	custom_positions = sanitize_positions(positions)
	button_styles = sanitize_styles(styles)
	if preserve_ios_default_spacing:
		update_ios_default_offsets()
	reflow_custom_collisions()
	queue_redraw()

static func sanitize_positions(value: Variant) -> Dictionary:
	var clean: Dictionary = {}
	if value is Dictionary:
		for button in BUTTONS + [JOYSTICK]:
			var action: String = button["action"]
			var point: Variant = value.get(action)
			if point is Vector2 and point.is_finite():
				clean[action] = point.clamp(Vector2.ZERO,Vector2.ONE)
	return clean

static func sanitize_styles(value: Variant) -> Dictionary:
	var clean: Dictionary = {}
	if value is Dictionary:
		for button in BUTTONS + [JOYSTICK]:
			var action: String = button["action"]
			var entry: Variant = value.get(action)
			if entry is Dictionary:
				var style: Dictionary = {}
				for key in ["size","opacity"]:
					var option: Variant = entry.get(key)
					if option is int:
						style[key] = clampi(option,0,2)
				if not style.is_empty():
					clean[action] = style
	return clean

func style_index(action: String, kind: String) -> int:
	var defaults := size_index if kind == "size" else opacity_index
	var style: Dictionary = button_styles.get(action,{})
	return int(style.get(kind,defaults))

func cycle_edit_style(kind: String) -> void:
	if not editing or kind not in ["size","opacity"]:
		return
	var style: Dictionary = button_styles.get(edit_action,{}).duplicate()
	style[kind] = (style_index(edit_action,kind)+1)%3
	button_styles[edit_action] = style
	if kind == "size":
		if preserve_ios_default_spacing:
			update_ios_default_offsets()
		reflow_custom_collisions()
	queue_redraw()
	edit_selection_changed.emit()

func edit_action_label() -> String:
	for button in targets:
		if button["action"] == edit_action:
			return "LEFT" if edit_action == "p1_left" else ("RIGHT" if edit_action == "p1_right" else button["label"])
	return ""

func default_center(button: Dictionary) -> Vector2:
	var center: Vector2 = button["center"]
	if mirrored:
		center.x = 1280.0-center.x
	var extra := (layout_view-BASE_VIEW)*0.5
	var shift := maxf(0.0,extra.x-32.0)
	center.x += -shift if center.x < 640.0 else shift
	center.y += maxf(0.0,extra.y-20.0)
	return center

func default_group(button: Dictionary) -> int:
	return 0 if button["center"].x < BASE_VIEW.x * 0.5 else 1

func update_ios_default_offsets() -> void:
	# Move each hand's authored circle cluster together. Per-circle clamping
	# alone collapses its spacing alongside an iPhone's asymmetric insets.
	var origin := (BASE_VIEW-layout_view)*0.5
	var lo := origin+layout_safe_area.position+Vector2.ONE*EDGE_PAD
	lo.y = maxf(lo.y,LAYOUT_TOP)
	var hi := origin+layout_safe_area.end-Vector2.ONE*EDGE_PAD
	for group in range(2):
		var extent_min := Vector2(INF,INF)
		var extent_max := Vector2(-INF,-INF)
		for button in targets:
			if default_group(button) != group:
				continue
			var center := default_center(button)
			var radius := Vector2.ONE*button_radius(button)
			extent_min = extent_min.min(center-radius)
			extent_max = extent_max.max(center+radius)
		var offset_min := lo-extent_min
		var offset_max := hi-extent_max
		ios_default_offsets[group] = Vector2.ZERO.clamp(offset_min,offset_max.max(offset_min))

func keep_inside(center: Vector2, radius: float) -> Vector2:
	var origin := (BASE_VIEW-layout_view)*0.5
	var inset := Vector2.ONE*(radius+EDGE_PAD)
	var hi := origin+layout_safe_area.end-inset
	var lo := origin+layout_safe_area.position+inset
	lo.y = maxf(lo.y,LAYOUT_TOP+radius)
	return center.clamp(lo,hi.max(lo))

func projected_center(button: Dictionary) -> Vector2:
	var center := default_center(button)
	var action: String = button["action"]
	if custom_positions.has(action):
		var normalized: Vector2 = custom_positions[action]
		if mirrored:
			normalized.x = 1.0-normalized.x
		center = (BASE_VIEW-layout_view)*0.5+normalized*layout_view
	elif preserve_ios_default_spacing:
		center += ios_default_offsets[default_group(button)]
	return keep_inside(center,button_radius(button))

func button_center(button: Dictionary) -> Vector2:
	return projected_custom_centers.get(button["action"],projected_center(button))

func reflow_custom_collisions() -> void:
	projected_custom_centers.clear()
	if custom_positions.is_empty():
		_place_extras()
		return
	var occupied: Array[Vector2] = []
	# Don't move authored controls to make room for a saved placement.
	for button in targets:
		if button.action not in [FINISH,REGEN] and not custom_positions.has(button["action"]):
			occupied.append(projected_center(button))
	for button in targets:
		var action: String = button["action"]
		if action in [FINISH,REGEN] or not custom_positions.has(action):
			continue
		var center := projected_center(button)
		var collapsed := false
		for other in occupied:
			if center.distance_squared_to(other) < 1.0:
				collapsed = true
				break
		if collapsed:
			var found := false
			var radius := button_radius(button)
			# First fit is deterministic and still respects the current safe area.
			for step in range(1,9):
				for direction in [Vector2.LEFT,Vector2.UP,Vector2.RIGHT,Vector2.DOWN,
						Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
					var next := keep_inside(center+Vector2(direction).normalized()*radius*0.5*step,radius)
					var clear := true
					for other in occupied:
						if next.distance_squared_to(other) < radius*radius*0.5:
							clear = false
							break
					if clear:
						projected_custom_centers[action] = next
						center = next
						found = true
						break
				if found:
					break
		occupied.append(center)

	_place_extras()

# Old eight-button layouts have priority. If a saved target occupies the new
# slot, find the nearest free space without rewriting anyone's preferences.
func _place_extras() -> void:
	if joystick:
		_place_extra(JOYSTICK)
	_place_extra(BUTTONS.back())
	_place_extra(BUTTONS[8])

func _place_extra(button: Dictionary) -> void:
	var preferred := projected_center(button)
	var radius := button_radius(button)
	for step in range(20):
		for ray in range(1 if step == 0 else 16):
			var point := keep_inside(preferred+Vector2.LEFT.rotated(ray*TAU/16.0)*radius*0.55*step,radius)
			var clear := true
			for other in targets:
				if other.action == button.action or (button.action == FINISH and other.action == REGEN):
					continue
				if button.action == STICK and other.action in [FINISH,REGEN]:
					continue
				if point.distance_to(button_center(other)) < radius+button_radius(other):
					clear = false
					break
			if clear:
				projected_custom_centers[button.action] = point
				return

# Display only the authoritative fighter state. Never start recovery locally.
func set_regen_state(health: float, cooldown_seconds: float) -> void:
	var seconds := clampi(ceili(cooldown_seconds),0,30)
	var ready := health > 0.0 and health < 100.0 and seconds == 0
	if seconds == regen_seconds and ready == regen_ready:
		return
	regen_seconds = seconds
	regen_ready = ready
	if not ready and held.has(REGEN):
		for finger in fingers.keys():
			if fingers[finger] == REGEN:
				fingers.erase(finger)
		sync_actions()
	queue_redraw()

func _draw_regen(center: Vector2, radius: float, alpha: float, overlap: float, pressed: bool, font: Font) -> void:
	var ready := regen_ready or editing
	var mint := Color("6affb3") if ready else Color("97bdaf")
	var cream := Color("fff4da")
	var ink := Color("031b20")
	var face := (Color("057954") if ready else ink) if not pressed else Color("075038")
	mint.a = lerpf(alpha,0.62,overlap)
	face.a = lerpf(alpha,0.16,overlap)
	cream.a = lerpf(minf(1.0,alpha+0.26),0.72,overlap)
	draw_set_transform(center,0,Vector2.ONE*radius/64.0)
	var plate := PackedVector2Array([Vector2(-21,-56),Vector2(31,-56),Vector2(56,-28),Vector2(56,15),Vector2(23,55),Vector2(-30,55),Vector2(-56,28),Vector2(-56,-15),Vector2(-21,-56)])
	draw_colored_polygon(plate.slice(0,8),face)
	draw_polyline(plate,mint,4,true)
	if editing and edit_action == REGEN:
		draw_arc(Vector2.ZERO,62,0,TAU,56,cream,2,true)
	if regen_seconds > 0 and not editing:
		draw_arc(Vector2.ZERO,60,-PI/2,-PI/2+TAU*regen_seconds/30.0,56,mint,5,true)
	var value := "+15" if ready else ("%ds" % regen_seconds if regen_seconds else "FULL")
	for line in [0,1]:
		var text: String = value if line==0 else "REGEN"
		var height := 36 if line==0 else 25
		var width := font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,height).x
		var at := Vector2(-width*0.5,-4 if line==0 else 26)
		draw_string_outline(font,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,height,4,Color(ink,cream.a))
		draw_string(font,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,height,cream if line==0 else mint)
	draw_set_transform(Vector2.ZERO)

func set_finisher(charge: float, ready: bool, spent: bool) -> void:
	var units := clampi(floori(charge),0,60)
	var enabled := ready and not spent and units == 60
	if units == finisher_charge and enabled == finisher_ready and spent == finisher_spent:
		return
	finisher_charge = units
	finisher_ready = enabled
	finisher_spent = spent
	if not enabled and held.has(FINISH):
		for finger in fingers.keys():
			if fingers[finger] == FINISH:
				fingers.erase(finger)
		sync_actions()
	queue_redraw()

func _draw_finisher(center: Vector2, radius: float, alpha: float, overlap: float, pressed: bool, font: Font) -> void:
	var ready := finisher_ready or editing
	var hot := Color("ffbf42")
	var ink := Color("091424")
	var letters := ink if ready and overlap<0.4 else Color("fff3de")
	var trim := hot if ready else Color("9aaebe")
	var face := (Color("fff6d0") if pressed else hot) if ready else ink
	face.a = lerpf(alpha,0.21,overlap)
	trim.a = lerpf(alpha,0.55,overlap)
	letters.a = lerpf(minf(1.0,alpha+0.24),0.80,overlap)
	# Same octagonal cut as the eight printed controls, with a live meter.
	draw_set_transform(center,0,Vector2.ONE*radius/64.0)
	var plate := PackedVector2Array([Vector2(-21,-56),Vector2(31,-56),Vector2(56,-28),Vector2(56,15),Vector2(23,55),Vector2(-30,55),Vector2(-56,28),Vector2(-56,-15),Vector2(-21,-56)])
	draw_colored_polygon(plate.slice(0,8),face)
	draw_polyline(plate,trim,4,true)
	if editing and edit_action == FINISH:
		draw_arc(Vector2.ZERO,62,0,TAU,56,Color("fff1cc"),2,true)
	if ready:
		draw_colored_polygon(PackedVector2Array([Vector2(-29,-31),Vector2(-10,-21),Vector2(2,-43),Vector2(11,-21),Vector2(31,-31),Vector2(19,-4),Vector2(-19,-4)]),letters)
		draw_line(Vector2(-17,1),Vector2(17,1),letters,3,true)
	elif finisher_spent:
		draw_line(Vector2(-13,-34),Vector2(13,-8),letters,6,true)
		draw_line(Vector2(13,-34),Vector2(-13,-8),letters,6,true)
	else:
		draw_arc(Vector2(0,-38),6,PI,TAU,16,letters,3,true)
		draw_rect(Rect2(-8,-38,16,10),letters)
		draw_string(font,Vector2(-49,-5),"FINISH",HORIZONTAL_ALIGNMENT_CENTER,98,21,letters)
		draw_rect(Rect2(-32,31,64,5),trim)
		draw_rect(Rect2(-32,31,64.0*finisher_charge/60.0,5),hot)
	var caption := "FINISH" if ready else ("USED" if finisher_spent else "%d / 60" % finisher_charge)
	var width := font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,25).x
	var base := Vector2(-width*0.5,27 if ready else 22)
	if not ready or overlap>=0.4:
		draw_string_outline(font,base,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,25,4,ink)
	draw_string(font,base,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,25,letters)
	draw_set_transform(Vector2.ZERO)

func move_button(action: String, point: Vector2) -> void:
	for button in targets:
		if button["action"] != action:
			continue
		var center := keep_inside(point,button_radius(button))
		# Never bury one button completely under another. Some overlap remains
		# possible when switching aspect/size, but centers stay distinguishable.
		for other in targets:
			if other["action"] != action and center.distance_to(button_center(other)) < (button_radius(button)+button_radius(other))*0.70:
				return
		var normalized := (center-(BASE_VIEW-layout_view)*0.5)/layout_view
		if mirrored:
			normalized.x = 1.0-normalized.x
		custom_positions[action] = normalized
		reflow_custom_collisions()
		queue_redraw()
		return

func reset_layout() -> void:
	custom_positions.clear()
	button_styles.clear()
	if preserve_ios_default_spacing:
		update_ios_default_offsets()
	edit_selection_changed.emit()
	reflow_custom_collisions()
	drag_fingers.clear()
	drag_offsets.clear()
	queue_redraw()

func set_editing(value: bool) -> void:
	release_all()
	editing = value
	visible = active or editing
	queue_redraw()

func button_radius(button: Dictionary) -> float:
	return float(button["radius"])*float(SIZES[style_index(button["action"],"size")])

# Visual-only fade when an arena fighter passes behind an action control.
# Never use this state when resolving touch, persisting settings, or editing.
var fighter_overlap: Dictionary = {}

func update_fighter_visibility(rects: Array[Rect2], delta: float) -> void:
	var changed := false
	for button in targets:
		var action: String = button["action"]
		var center := button_center(button)
		var radius := button_radius(button)
		var overlapped := false
		for rect in rects:
			var nearest := center.clamp(rect.position, rect.end)
			if nearest.distance_squared_to(center) < radius * radius:
				overlapped = true
				break
		var old := float(fighter_overlap.get(action,0.0))
		var value := move_toward(old,1.0 if overlapped else 0.0,delta*(20.0 if overlapped else 8.0))
		if not is_equal_approx(old,value):
			changed = true
			if value > 0.0:
				fighter_overlap[action] = value
			else:
				fighter_overlap.erase(action)
	if changed:
		queue_redraw()

var active := false
# Each finger owns an action; aggregate ownership prevents one release
# from cancelling another finger holding the same action.
var fingers: Dictionary = {}
var held: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	z_index = 20
	set_active(false)

func action_at(point: Vector2) -> String:
	var nearest := ""
	var best := INF
	for button in targets:
		var distance := point.distance_to(button_center(button))
		if distance <= button_radius(button) and distance < best:
			best = distance
			nearest = str(button["action"])
	return nearest

func sample_stick(point: Vector2) -> void:
	var delta := (point-button_center(JOYSTICK))/button_radius(JOYSTICK)
	# Allow some thumb overshoot but neutralize an abandoned pointer.
	if delta.length_squared() > 2.25 or not layout_safe_area.has_point(point+(layout_view-BASE_VIEW)*0.5):
		delta = Vector2.ZERO
	stick_offset = delta.limit_length(1.0)
	var side := int(signf(stick_offset.x))
	var x_gate := 0.22 if side == stick_axes.x else 0.38
	var down_gate := 0.31 if stick_axes.y > 0 else 0.52
	stick_axes.x = side if absf(stick_offset.x) >= x_gate else 0
	stick_axes.y = 1 if stick_offset.y >= down_gate else 0

func sync_actions() -> void:
	var next: Dictionary = {}
	if stick_axes.x != 0:
		next["p1_right" if stick_axes.x > 0 else "p1_left"] = true
	if stick_axes.y > 0:
		next["p1_down"] = true
	for action in fingers.values():
		if action == STICK:
			continue
		if action != "" and (action != FINISH or finisher_ready) and (action != REGEN or regen_ready):
			next[action] = true
	for action in held:
		if not next.has(action):
			Input.action_release(action)
	for action in next:
		if not held.has(action):
			Input.action_press(action)
	held = next
	queue_redraw()

func set_active(value: bool) -> void:
	active = value
	visible = value or editing
	if not value:
		release_all()

func release_all() -> void:
	stick_id = -1
	stick_offset = Vector2.ZERO
	stick_axes = Vector2i.ZERO
	fingers.clear()
	drag_fingers.clear()
	drag_offsets.clear()
	sync_actions()

func edit_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed and not event.canceled:
			var point: Vector2 = get_global_transform_with_canvas().affine_inverse()*event.position
			var action := action_at(point)
			if action.is_empty():
				return
			edit_action = action
			edit_selection_changed.emit()
			# A second finger on the same button does not take ownership.
			if not drag_fingers.values().has(action):
				for button in targets:
					if button["action"] == action:
						drag_fingers[event.index] = action
						drag_offsets[event.index] = point-button_center(button)
						break
		elif drag_fingers.has(event.index):
			drag_fingers.erase(event.index)
			drag_offsets.erase(event.index)
		else:
			return
	elif event is InputEventScreenDrag and drag_fingers.has(event.index):
		var point: Vector2 = get_global_transform_with_canvas().affine_inverse()*event.position
		var offset: Vector2 = drag_offsets[event.index]
		move_button(drag_fingers[event.index],point-offset)
	else:
		return
	get_viewport().set_input_as_handled()
	queue_redraw()

func _input(event: InputEvent) -> void:
	if editing:
		edit_input(event)
		return
	if not active:
		return
	if event is InputEventScreenTouch:
		if event.pressed and not event.canceled:
			var action := action_at(get_global_transform_with_canvas().affine_inverse() * event.position)
			if action == "" or (action == FINISH and not finisher_ready) or (action == REGEN and not regen_ready):
				return
			if action == STICK:
				if stick_id >= 0:
					return
				stick_id = event.index
				sample_stick(get_global_transform_with_canvas().affine_inverse()*event.position)
			fingers[event.index] = action
		elif fingers.has(event.index):
			if event.index == stick_id:
				stick_id = -1
				stick_offset = Vector2.ZERO
				stick_axes = Vector2i.ZERO
			fingers.erase(event.index)
		else:
			return
		sync_actions()
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and fingers.has(event.index):
		var point: Vector2 = get_global_transform_with_canvas().affine_inverse() * event.position
		if event.index == stick_id:
			sample_stick(point)
			sync_actions()
			get_viewport().set_input_as_handled()
			return
		var action := action_at(point)
		if action == STICK:
			action = ""
		# Require a deliberate first tap, never a slide from another attack.
		fingers[event.index] = "" if action in [FINISH,REGEN] and fingers[event.index] != action else action
		sync_actions()
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		release_all()

func _exit_tree() -> void:
	release_all()

func _draw() -> void:
	var font := preload("res://assets/fonts/barlow/BarlowCondensed-ExtraBoldItalic.ttf")
	var grabbed: Array = drag_fingers.values()
	if joystick:
		draw_stick()
	for i in range(3 if joystick else 0,BUTTONS.size()):
		var button: Dictionary = BUTTONS[i]
		var center := button_center(button)
		var radius := button_radius(button)
		var action: String = button["action"]
		var caption: String = button["label"]
		var pressed := held.has(action) or grabbed.has(action)
		var target := Rect2(center-Vector2.ONE*radius,Vector2.ONE*radius*2.0)
		var frame := Rect2(i*ARCADE_CELL,ARCADE_CELL if pressed else 0.0,ARCADE_CELL,ARCADE_CELL)
		# The sprite atlas has padded cells and does not participate in input.
		var alpha := 1.0 if pressed else float(OPACITIES[style_index(action,"opacity")])
		var visibility := 0.0 if editing else float(fighter_overlap.get(action,0.0))
		if action == REGEN:
			_draw_regen(center,radius,alpha,visibility,pressed,font)
			continue
		if action == FINISH:
			_draw_finisher(center,radius,alpha,visibility,pressed,font)
			continue
		draw_texture_rect_region(ARCADE_SKIN,target,frame,Color(1,1,1,lerpf(alpha,0.24 if pressed else 0.16,visibility)))
		if visibility > 0.0:
			# A thin perimeter still shows the target and pressed feedback.
			var rim := Color("ffdfa5") if pressed else Color("b9d4e8")
			rim.a = visibility * (0.95 if pressed else 0.72)
			draw_arc(center,radius-3.0,0.0,TAU,48,rim,2.0,true)
		if editing and action == edit_action:
			draw_arc(center,radius-2.0,0.0,TAU,48,Color("fff1cc"),2.0,true)
		if caption.length() == 1:
			if visibility > 0.0:
				draw_faded_direction(center,radius,action=="p1_right",visibility,pressed)
			continue
		var size := roundi(radius*0.375)
		var width := font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
		var baseline := (font.get_ascent(size)-font.get_descent(size))*0.5
		var anchor := center+Vector2(-width*0.5,baseline+radius*0.36)
		var ink := Color("101725")
		ink.a = lerpf(1.0,0.70,visibility)
		var letters := Color("fff9ec")
		letters.a = lerpf(1.0,0.80,visibility)
		if not pressed or visibility >= 0.4:
			draw_string_outline(font,anchor,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,size,4,ink)
		draw_string(font,anchor,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,size,ink if pressed and visibility < 0.4 else letters)

# Redraw just the movement arrow above the faded skin, not the opaque fill.
func draw_faded_direction(center: Vector2,radius: float,forward: bool,overlap: float,pressed: bool) -> void:
	var direction := 1.0 if forward else -1.0
	var tip := center+Vector2(radius*0.24*direction,0)
	var shoulder := center-Vector2(radius*0.06*direction,0)
	var end := center-Vector2(radius*0.28*direction,0)
	var corners := PackedVector2Array([shoulder-Vector2(0,radius*0.22),tip,shoulder+Vector2(0,radius*0.22)])
	var edge := Color(0.03,0.05,0.075,overlap*0.94)
	var mark := Color("ffdfa5") if pressed else Color("f6faf8")
	mark.a = overlap*0.88
	draw_polyline(corners,edge,6.2,true)
	draw_line(end,tip,edge,6.2,true)
	draw_polyline(corners,mark,3.7,true)
	draw_line(end,tip,mark,3.7,true)

func draw_stick() -> void:
	var center := button_center(JOYSTICK)
	var radius := button_radius(JOYSTICK)
	var alpha: float = OPACITIES[style_index(STICK,"opacity")]
	var fade := 0.0 if editing else float(fighter_overlap.get(STICK,0.0))
	var rim := Color(Color("b2def4"),alpha)
	var gold := Color(Color("ffc45a"),minf(1.0,alpha+0.22))
	var ink := Color(Color("071729"),alpha*(1.0-0.78*fade))
	draw_set_transform(center,0,Vector2.ONE*radius/112.0)
	draw_circle(Vector2.ZERO,107,ink,true,-1,true)
	draw_arc(Vector2.ZERO,106,0,TAU,72,rim,3,true)
	draw_arc(Vector2.ZERO,65,0,TAU,48,Color(rim,alpha*0.45),2,true)
	for axis in [Vector2.LEFT,Vector2.RIGHT,Vector2.DOWN]:
		var side: Vector2 = axis.orthogonal()*14
		var live: bool = axis.dot(Vector2(stick_axes)) > 0
		var points := PackedVector2Array([axis*77+side,axis*91,axis*77-side])
		draw_polyline(points,gold if live else rim,6,true)
	var knob := stick_offset*59
	draw_circle(knob,43,ink,true,-1,true)
	draw_circle(knob,38,Color(Color("37678c"),alpha*(1.0-0.55*fade)),true,-1,true)
	draw_arc(knob,39,0,TAU,48,gold if stick_id>=0 else rim,4,true)
	draw_circle(knob,10,gold if stick_axes!=Vector2i.ZERO else rim,true,-1,true)
	if editing and edit_action == STICK:
		draw_arc(Vector2.ZERO,111,0,TAU,72,gold,3,true)
	draw_set_transform(Vector2.ZERO)
