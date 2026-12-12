extends Control
## Circular roster track. Buttons still support native focus/accept, while gestures
## are handled only when they begin in the track, never in tabs or match controls.
signal fighter_selected(index: int)
signal step_requested(direction: int)
const FIRST_TILE_Y := 58.0
const TILE_BOTTOM := 159.0
const SWIPE_MIN := 36.0
const MOUSE_POINTER := -2
var compact := false
var cards: Array[Button] = []
var active_index := 0
var press_id := -1
var press_point := Vector2.ZERO
var animations: Dictionary = {}
var home_positions: Dictionary = {}

func present(index: int, width: float, animate: bool = false) -> void:
	active_index = index
	size.x = width
	var track := swipe_area()
	var center_x := track.get_center().x
	var half_count := floori(float(cards.size())*0.5)
	for i in range(cards.size()):
		var card := cards[i]
		var delta := posmod(i-active_index+half_count,cards.size())-half_count
		var distance := absi(delta)
		var was_visible := card.visible
		card.visible = distance <= (1 if compact else 2)
		if animations.has(i):
			animations[i].kill()
			animations.erase(i)
		if not card.visible:
			continue
		var card_width: float = [184.0,140.0,108.0][distance]
		var card_height: float = [98.0,88.0,75.0][distance]
		var lateral: float = [0.0,0.225,0.402][distance]
		if compact:
			card_width = 204.0 if distance==0 else 180.0
			card_height = 103.0
			lateral = 0.32
		var destination := Vector2(center_x+signf(delta)*track.size.x*lateral-card_width*0.5,TILE_BOTTOM-card_height)
		card.z_index = 3-distance
		card.modulate = Color(0.82,0.84,0.90) if distance==2 else Color.WHITE
		home_positions[i] = destination
		card.size = Vector2(card_width,card_height)
		if animate and was_visible and DisplayServer.get_name()!="headless":
			var slide := create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
			slide.tween_property(card,"position",destination,0.16)
			animations[i] = slide
		else:
			card.position = destination
		var portrait := card.get_node("CardPortrait") as TextureRect
		portrait.position = Vector2(7,3)
		var caption_space := 32 if compact else (29 if card.get_node("CardName").get_theme_font_size("font_size") > 19 else 24)
		portrait.size = Vector2(card_width-14,card_height-caption_space-(3 if compact else 4))
		var caption := card.get_node("CardName") as Label
		caption.position = Vector2(2,card_height-caption_space)
		caption.size = Vector2(card_width-4,caption_space-(2 if compact else 3))
		var accent := card.get_node("CardTrim") as ColorRect
		accent.position = Vector2(8,0)
		accent.size = Vector2(card_width-16,3 if distance==0 else 2)

func swipe_area() -> Rect2:
	if compact:
		return Rect2(106,56,size.x-212,TILE_BOTTOM-55)
	return Rect2(77,FIRST_TILE_Y,size.x-154,TILE_BOTTOM-FIRST_TILE_Y+1)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		# The OS may swallow the release while the app is in the background.
		if press_id != -1:
			press_id = -1
			present(active_index,size.x)

func _input(event: InputEvent) -> void:
	if cards.is_empty() or not is_visible_in_tree():
		press_id = -1
		return
	if event is InputEventScreenDrag and event.index==press_id:
		_follow_finger(event.position)
	elif event is InputEventMouseMotion and press_id==MOUSE_POINTER:
		_follow_finger(event.position)
	elif event is InputEventScreenTouch:
		_handle_press(event.index,event.position,event.pressed,event.canceled)
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		var point: Vector2 = get_global_transform_with_canvas().affine_inverse()*event.position
		if event.device==InputEvent.DEVICE_ID_EMULATION:
			if swipe_area().has_point(point) or press_id>=0:
				get_viewport().set_input_as_handled()
			return
		_handle_press(MOUSE_POINTER,event.position,event.pressed,false)

func _follow_finger(screen_point: Vector2) -> void:
	var motion := get_global_transform_with_canvas().affine_inverse()*screen_point-press_point
	get_viewport().set_input_as_handled()
	if absf(motion.x)<=absf(motion.y):
		return
	for i in range(cards.size()):
		if cards[i].visible:
			cards[i].position = home_positions[i]+Vector2(clampf(motion.x,-135,135),0)

func _handle_press(pointer: int, screen_point: Vector2, pressed: bool, canceled: bool) -> void:
	var point := get_global_transform_with_canvas().affine_inverse()*screen_point
	if pressed:
		if press_id==-1 and swipe_area().has_point(point):
			press_id = pointer
			press_point = point
			for slide in animations.values():
				slide.kill()
			animations.clear()
			get_viewport().set_input_as_handled()
		return
	if pointer!=press_id:
		return
	press_id = -1
	# Always consume release from a track gesture, including a swipe ending on Start.
	get_viewport().set_input_as_handled()
	if canceled:
		present(active_index,size.x,true)
		return
	var movement := point-press_point
	if absf(movement.x)>=SWIPE_MIN and absf(movement.x)>absf(movement.y)*1.15:
		step_requested.emit(1 if movement.x<0 else -1)
		return
	if movement.length()<=17.0 and swipe_area().has_point(point):
		var top := -1
		var hit := -1
		for i in range(cards.size()):
			var card := cards[i]
			if card.visible and card.get_rect().has_point(point) and card.z_index>top:
				hit = i
				top = card.z_index
		if hit>=0:
			if pointer==MOUSE_POINTER:
				cards[hit].grab_focus()
			fighter_selected.emit(hit)
	present(active_index,size.x,true)
