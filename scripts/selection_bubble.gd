extends Panel
## The bubble follows the VS centre, never owns focus and never participates in layout.
const Dialogue = preload("res://scripts/fighter_dialogue.gd")
const Marquee = preload("res://scripts/arena_marquee.gd")
var dialogue: Dialogue
var versus: Label
var speaker := Label.new()
var subtitle := Label.new()
var tip := Polygon2D.new()
var pending: Tween
var fade: Tween
var last_key := ""
var ticket := -1

func attach(anchor: Label, player: Dialogue) -> void:
	name = &"SelectionSpeech"
	versus = anchor
	dialogue = player
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchor.get_parent().add_child(self)
	size = Vector2(244,158)
	z_index = 3
	for child in [speaker,subtitle]:
		child.mouse_filter = Control.MOUSE_FILTER_IGNORE
		child.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		child.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		add_child(child)
	speaker.name = &"Speaker"
	Marquee.title(speaker,28)
	speaker.size = Vector2(size.x,39)
	subtitle.name = &"Subtitle"
	subtitle.position = Vector2(9,37)
	subtitle.size = Vector2(size.x-18,114)
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	subtitle.add_theme_font_size_override("font_size",25)
	subtitle.add_theme_color_override("font_color",Color("fff2d6"))
	add_child(tip)
	anchor.item_rect_changed.connect(centre)
	anchor.get_parent().visibility_changed.connect(cancel)
	centre()
	hide()

func centre() -> void:
	position = Vector2(versus.position.x+95-size.x/2.0,141)

func cancel() -> void:
	if pending:
		pending.kill()
	if fade:
		fade.kill()
	if dialogue.generation==ticket and dialogue.active_kind=="select":
		dialogue.clear_caption()
	ticket = -1
	last_key = ""
	versus.show()
	hide()

func request(data: Dictionary, side: int, settle: bool) -> void:
	var key := str(data.id)+str(side)
	if key==last_key and visible and ticket==dialogue.generation:
		return
	cancel()
	last_key = key
	if settle:
		pending = create_tween()
		pending.tween_interval(0.20)
		pending.tween_callback(speak.bind(data,side))
	else:
		speak(data,side)

func speak(data: Dictionary, side: int) -> void:
	if not versus.get_parent().is_visible_in_tree():
		return
	dialogue.arm_audio()
	dialogue.available_at.erase("select")
	if not dialogue.present("select",str(data.id),str(data.name)):
		return
	ticket = dialogue.generation
	dialogue.panel.hide()
	var edge := Color("43f3ed") if side==0 else Color("ff8467")
	var style := StyleBoxFlat.new()
	style.bg_color = Color("061322f8")
	style.border_color = edge
	style.set_corner_radius_all(12)
	style.set_border_width_all(3)
	style.shadow_color = Color("00000088")
	style.shadow_size = 5
	add_theme_stylebox_override("panel",style)
	tip.color = edge
	tip.polygon = PackedVector2Array([Vector2(0,0),Vector2(-21,25),Vector2(0,21)])
	tip.position = Vector2(1 if side==0 else size.x-1,75)
	tip.scale.x = 1 if side==0 else -1
	speaker.text = str(data.name).to_upper()
	speaker.add_theme_color_override("font_color",edge)
	subtitle.text = dialogue.label.text.trim_prefix(speaker.text+"  ·  ")
	versus.hide()
	modulate.a = 1
	show()
	fade = create_tween()
	fade.tween_interval(maxf(0.1,dialogue.hide_timer.time_left-0.19))
	fade.tween_property(self,"modulate:a",0.0,0.18)
	fade.tween_callback(cancel)
