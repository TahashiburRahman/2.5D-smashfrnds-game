extends Node2D
## Android-only action overlay. No combat logic lives here.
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
const SIZES := [1.0, 1.12, 1.2]
const SIZE_NAMES := ["Large", "XL", "XXL"]
const OPACITIES := [0.48, 0.70, 0.92]
const OPACITY_NAMES := ["Low", "Medium", "High"]
var size_index := 1
var opacity_index := 1
var mirrored := false
var layout_view := Vector2(1280,720)

func configure(view_size: Vector2, size_choice: int, opacity_choice: int, left_handed: bool) -> void:
	release_all()
	layout_view = view_size
	size_index = clampi(size_choice,0,SIZES.size()-1)
	opacity_index = clampi(opacity_choice,0,OPACITIES.size()-1)
	mirrored = left_handed
	queue_redraw()

func button_center(button: Dictionary) -> Vector2:
	var center: Vector2 = button["center"]
	if mirrored:
		center.x = 1280.0-center.x
	var extra := (layout_view-Vector2(1280,720))*0.5
	var shift := maxf(0.0,extra.x-32.0)
	center.x += -shift if center.x < 640.0 else shift
	center.y += maxf(0.0,extra.y-20.0)
	return center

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
	visible = value
	if not value:
		release_all()

func release_all() -> void:
	fingers.clear()
	sync_actions()

func _input(event: InputEvent) -> void:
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
	for button in BUTTONS:
		var center := button_center(button)
		var radius := button_radius(button)
		var action: String = button["action"]
		var pressed := held.has(action)
		draw_circle(center,radius,Color(0.15,0.38,0.49,0.92) if pressed else Color(0.035,0.065,0.10,float(OPACITIES[opacity_index])))
		draw_arc(center,radius-2.0,0.0,TAU,48,Color(0.88,0.79,0.58,0.92),2.0,true)
		var caption: String = button["label"]
		var size := roundi((34.0 if caption.length()==1 else 21.0)*float(SIZES[size_index]))
		var width := font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
		draw_string(font,center+Vector2(-width/2.0,size*0.34),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("f3eee4"))
