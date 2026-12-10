extends Node2D
## Android-only action overlay. No combat logic lives here.
const BUTTONS := [
	{"action":"p1_left","label":"<","center":Vector2(78,570),"radius":54.0},
	{"action":"p1_right","label":">","center":Vector2(208,570),"radius":54.0},
	{"action":"p1_down","label":"DOWN","center":Vector2(143,660),"radius":44.0},
	{"action":"p1_light","label":"LIGHT","center":Vector2(1000,635),"radius":57.0},
	{"action":"p1_heavy","label":"HEAVY","center":Vector2(1135,635),"radius":57.0},
	{"action":"p1_jump","label":"JUMP","center":Vector2(1200,505),"radius":58.0},
	{"action":"p1_block","label":"BLOCK","center":Vector2(1060,505),"radius":54.0},
	{"action":"p1_dodge","label":"DODGE","center":Vector2(925,505),"radius":50.0},
]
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
	for button in BUTTONS:
		var center: Vector2 = button["center"]
		if point.distance_to(center) <= float(button["radius"]):
			return str(button["action"])
	return ""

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
		var center: Vector2 = button["center"]
		var radius: float = button["radius"]
		var action: String = button["action"]
		var pressed := held.has(action)
		draw_circle(center,radius,Color(0.15,0.38,0.49,0.92) if pressed else Color(0.035,0.065,0.10,0.70))
		draw_arc(center,radius-2.0,0.0,TAU,48,Color(0.88,0.79,0.58,0.92),2.0,true)
		var caption: String = button["label"]
		var size := 29 if caption.length()==1 else 18
		var width := font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
		draw_string(font,center+Vector2(-width/2.0,size*0.34),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,size,Color("f3eee4"))
