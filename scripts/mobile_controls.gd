extends Node2D
## Shared handheld action overlay. No combat logic lives here.
const BUTTONS := [
	{"action":"p1_left","label":"<","center":Vector2(86,512),"radius":64.0},
	{"action":"p1_right","label":">","center":Vector2(250,512),"radius":64.0},
	{"action":"p1_down","label":"DOWN","center":Vector2(168,644),"radius":56.0},
	{"action":"p1_light","label":"LIGHT","center":Vector2(960,642),"radius":64.0},
	{"action":"p1_heavy","label":"HEAVY","center":Vector2(1126,642),"radius":64.0},
	{"action":"p1_jump","label":"JUMP","center":Vector2(1194,480),"radius":64.0},
	{"action":"p1_block","label":"BLOCK","center":Vector2(1030,480),"radius":60.0},
	{"action":"p1_dodge","label":"DODGE","center":Vector2(866,480),"radius":60.0},
]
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
# Transient correction for distinct saved buttons clamped onto the same pixel.
var projected_custom_centers: Dictionary = {}
var editing := false
var drag_fingers: Dictionary = {}
var drag_offsets: Dictionary = {}

func configure(view_size: Vector2, size_choice: int, opacity_choice: int, left_handed: bool, positions: Dictionary = {}, safe_area: Rect2 = Rect2()) -> void:
	release_all()
	layout_view = view_size
	var visible := Rect2(Vector2.ZERO,view_size)
	layout_safe_area = visible.intersection(safe_area) if safe_area.has_area() else visible
	if not layout_safe_area.has_area():
		layout_safe_area = visible
	size_index = clampi(size_choice,0,SIZES.size()-1)
	opacity_index = clampi(opacity_choice,0,OPACITIES.size()-1)
	mirrored = left_handed
	custom_positions = sanitize_positions(positions)
	if preserve_ios_default_spacing:
		update_ios_default_offsets()
	reflow_custom_collisions()
	queue_redraw()

static func sanitize_positions(value: Variant) -> Dictionary:
	var clean: Dictionary = {}
	if value is Dictionary:
		for button in BUTTONS:
			var action: String = button["action"]
			var point: Variant = value.get(action)
			if point is Vector2 and point.is_finite():
				clean[action] = point.clamp(Vector2.ZERO,Vector2.ONE)
	return clean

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
		for button in BUTTONS:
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
		return
	var occupied: Array[Vector2] = []
	# Don't move authored controls to make room for a saved placement.
	for button in BUTTONS:
		if not custom_positions.has(button["action"]):
			occupied.append(projected_center(button))
	for button in BUTTONS:
		var action: String = button["action"]
		if not custom_positions.has(action):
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

func move_button(action: String, point: Vector2) -> void:
	for button in BUTTONS:
		if button["action"] != action:
			continue
		var center := keep_inside(point,button_radius(button))
		# Never bury one button completely under another. Some overlap remains
		# possible when switching aspect/size, but centers stay distinguishable.
		for other in BUTTONS:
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
	projected_custom_centers.clear()
	drag_fingers.clear()
	drag_offsets.clear()
	queue_redraw()

func set_editing(value: bool) -> void:
	release_all()
	editing = value
	visible = active or editing
	queue_redraw()

func button_radius(button: Dictionary) -> float:
	return float(button["radius"])*float(SIZES[size_index])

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
	for button in BUTTONS:
		var distance := point.distance_to(button_center(button))
		if distance <= button_radius(button) and distance < best:
			best = distance
			nearest = str(button["action"])
	return nearest

func sync_actions() -> void:
	var next: Dictionary = {}
	for action in fingers.values():
		if action != "":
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
			# A second finger on the same button does not take ownership.
			if not drag_fingers.values().has(action):
				for button in BUTTONS:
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
			if action == "":
				return
			fingers[event.index] = action
		elif fingers.has(event.index):
			fingers.erase(event.index)
		else:
			return
		sync_actions()
		get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag and fingers.has(event.index):
		fingers[event.index] = action_at(get_global_transform_with_canvas().affine_inverse() * event.position)
		sync_actions()
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		release_all()

func _exit_tree() -> void:
	release_all()

func _draw() -> void:
	var font := ThemeDB.fallback_font
	var grabbed: Array = drag_fingers.values()
	for button in BUTTONS:
		var center := button_center(button)
		var radius := button_radius(button)
		var action: String = button["action"]
		var caption: String = button["label"]
		var directional := caption.length() == 1
		var pressed := held.has(action) or grabbed.has(action)
		var accent := Color("9ae5ee") if directional or action == "p1_down" else Color("f4d29a")
		var ink := Color("101725")
		var paper := Color("fff9ec")
		var fill := Color(0.035,0.065,0.10,float(OPACITIES[opacity_index]))
		if pressed:
			fill = accent.darkened(0.08)
		# Two thin contrasting strokes stay readable over dark and bright stages.
		# All pixels remain inside the existing target; idle fill retains its opacity setting.
		draw_circle(center,radius,fill,true,-1.0,true)
		draw_arc(center,radius-2.0,0.0,TAU,48,ink,3.0,true)
		draw_arc(center,radius-5.0,0.0,TAU,48,accent if pressed else accent.darkened(0.17),2.0,true)
		var content := center+Vector2(0.0,1.5 if pressed else 0.0)
		if directional:
			draw_direction(content,radius,caption == ">",ink if pressed else paper,ink)
		else:
			var size := roundi(23.0*float(SIZES[size_index]))
			var width := font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
			var baseline := (font.get_ascent(size)-font.get_descent(size))*0.5
			var anchor := content+Vector2(-width*0.5,baseline)
			if not pressed:
				draw_string_outline(font,anchor,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,size,3,ink)
			draw_string(font,anchor,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,size,ink if pressed else paper)

func draw_direction(center: Vector2, radius: float, right: bool, glyph: Color, ink: Color) -> void:
	var direction := 1.0 if right else -1.0
	var tip := center+Vector2(direction*radius*0.22,0)
	var points := PackedVector2Array([
		center+Vector2(-direction*radius*0.18,-radius*0.31),
		tip,
		center+Vector2(-direction*radius*0.18,radius*0.31),
	])
	var width := maxf(4.0,radius*0.080)
	if glyph != ink:
		draw_polyline(points,ink,width+4.0,true)
	draw_polyline(points,glyph,width,true)
