extends "res://scripts/main.gd"
## Main picker with a shared fighter order in offline play and Wi-Fi.
const Session = preload("res://scripts/network/lan_session.gd")
const Taal = preload("res://extras/taal/taal.gd")
const TaalVisuals = preload("res://extras/taal/taal_visuals.gd")

class OfflineCatalog extends "res://scripts/catalog.gd":
	func initialize() -> bool:
		if not super.initialize():
			return false
		var approval: Dictionary = TaalVisuals.load_bundle()
		if not approval["approved"]:
			push_warning("Taal art unavailable; keeping the original roster.")
			return true
		var taal := Taal.lab_data()
		taal["role"] = "Rhythm duelist · Downbeat"
		taal["bio"] = "A drummaker who learned to listen between the blows. Taal fights to bring a stolen festival drum home."
		taal["signature"] = "Downbeat"
		taal["moves"] = [{"name":"Downbeat","summary":"Grounded and on beat: 15 HP. Otherwise: 6 HP and a longer punish window."}]
		roster.insert(Manifest.TAAL_SLOT,taal)
		combat_profiles["taal"] = taal["combat"]
		fighter_visuals["taal"] = {"grid":{"columns":4,"rows":4,"cell_width":256,"cell_height":256},
			"anchor_px":[128,224],"display_cell_height":172.8}
		sheet_paths["taal"] = TaalVisuals.SHEET
		validate_visual("taal")
		if not Manifest.matches(roster,Manifest.IDS):
			problems.append("Incomplete standard roster")
		return problems.is_empty()

var taal_hud: Dictionary = {}

func _ready() -> void:
	catalog = OfflineCatalog.new()
	super._ready()

func requests_arena_lab() -> bool:
	return true

func make_fighter(data: Dictionary) -> Fighter:
	return Taal.new() if data["id"]=="taal" else super.make_fighter(data)

func roster_portrait(data: Dictionary) -> Texture2D:
	return load(TaalVisuals.PORTRAIT) as Texture2D if data["id"]=="taal" else super.roster_portrait(data)

func show_taal_lab_button(shell: Control) -> void:
	if not catalog.combat_profiles.has("taal"):
		return
	var button := button_at(shell,"FEATURED FIGHTER · TAAL",Rect2(410,22,275,52),func():
		var tile := shell.find_child("Roster%d" % Catalog.Manifest.TAAL_SLOT,true,false) as Button
		if tile:
			tile.pressed.emit())
	button.name = &"FeaturedTaal"
	button.hide() # Legacy harness only; Taal is a normal member of the carousel.

func create_hud(stage_name: String) -> void:
	super.create_hud(stage_name)
	taal_hud.clear()
	for i in range(fighters.size()):
		if not fighters[i] is Taal:
			continue
		var rail := fighter_hud_cards[i]
		var card := panel(hud,Rect2(rail.position.x,123,rail.size.x,42),Color("091322ed"))
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fighter_hud_cards.append(card)
		var note := text_at(card,"",Vector2(10,0),16)
		_rail_title(note,21,26)
		note.add_theme_color_override("font_color",Color("ffdc96"))
		var width := rail.size.x-20.0
		var meter := make_health_bar(card,Rect2(10,27,width,10))
		var band := width*Taal.BEAT_WINDOW/Taal.BEAT_PERIOD
		var left := rule(card,Rect2(10,27,band,10),Color(1.0,0.76,0.21,0.82))
		var right := rule(card,Rect2(10+width-band,27,band,10),Color(1.0,0.76,0.21,0.82))
		# Cache the projected state so a guest can refit between snapshots.
		taal_hud[i] = [note,meter,left,right,0]

# Keep the timing strip on its own rail. When a rising glove would pass
# behind it, dock a shorter strip on the clear side, even on a LAN guest.
func _fit_downbeat(slot: int) -> void:
	var other = fighters[1-slot]
	if not other.profile.heavy.has("rise_px"):
		return
	var rail := fighter_hud_cards[slot]
	var card := taal_hud[slot][0].get_parent() as Panel
	var local: Transform2D = hud.get_global_transform_with_canvas().affine_inverse()*other.get_global_transform_with_canvas()
	var tell := local*Rect2(-48,-float(other.profile.heavy.rise_px)-8,96,110)
	var frame := Rect2(rail.position.x,123,rail.size.x,42)
	if frame.intersects(tell):
		var edge := frame.end.x
		frame.size.x = floorf(rail.size.x*0.5)-64
		if tell.get_center().x < rail.position.x+rail.size.x*0.5:
			frame.position.x = edge-frame.size.x
	if card.get_rect() == frame:
		return
	card.position = frame.position
	card.size = frame.size
	var width := frame.size.x-20
	var band := width*Taal.BEAT_WINDOW/Taal.BEAT_PERIOD
	taal_hud[slot][1].size.x = width
	taal_hud[slot][2].size.x = band
	taal_hud[slot][3].size.x = band
	taal_hud[slot][3].position.x = 10+width-band
	apply_network_taal_hud(slot,taal_hud[slot][4])

func _process(delta: float) -> void:
	if running and not ended and is_instance_valid(hud):
		for i in taal_hud:
			_fit_downbeat(i)
	super._process(delta)
	if not running or paused or ended or not is_instance_valid(hud) or (lan and lan.is_guest_match()):
		return
	for i in taal_hud:
		apply_network_taal_hud(i,network_taal_hud_state(i))

func network_taal_hud_state(slot: int) -> int:
	var fighter := fighters[slot] as Taal
	if not fighter:
		return 0
	var phase_ms := clampi(floori(fighter.beat_phase*1000.0),0,Session.TAAL_PHASE_MS-1)
	var flag := Session.TAAL_OPEN_FLAG if fighter.beat_open() else 0
	var heavy := 0
	if fighter.attack_heavy and fighter.attack_left>0.0:
		heavy = 1 if fighter.last_heavy=="ON BEAT" else 2
	return phase_ms | flag | (heavy << Session.TAAL_HEAVY_SHIFT)

func apply_network_taal_hud(slot: int,state: int) -> void:
	if not taal_hud.has(slot):
		return
	taal_hud[slot][4] = state
	var note: Label = taal_hud[slot][0]
	var meter: ProgressBar = taal_hud[slot][1]
	meter.value = 100.0*float(state & Session.TAAL_PHASE_MASK)/float(Session.TAAL_PHASE_MS)
	var heavy := state >> Session.TAAL_HEAVY_SHIFT
	if meter.get_parent().size.x < fighter_hud_cards[slot].size.x:
		if heavy > 0:
			note.text = "ON BEAT" if heavy==1 else "OFF BEAT"
		else:
			note.text = "OPEN" if (state & Session.TAAL_OPEN_FLAG)!=0 else "WAIT"
	elif heavy > 0:
		note.text = "DOWNBEAT  /  ON BEAT" if heavy==1 else "DOWNBEAT  /  OFF BEAT"
	else:
		note.text = "DOWNBEAT OPEN" if (state & Session.TAAL_OPEN_FLAG)!=0 else "DOWNBEAT  /  Wait for gold"
