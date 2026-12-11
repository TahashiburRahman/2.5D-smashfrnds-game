extends "res://scripts/main.gd"
## Explicit offline mode; standard roster and LAN remain separate.
const Taal = preload("res://extras/taal/taal.gd")
const TaalVisuals = preload("res://extras/taal/taal_visuals.gd")

class ExperimentalCatalog extends "res://scripts/catalog.gd":
	func initialize() -> bool:
		if not super.initialize():
			return false
		var approval: Dictionary = TaalVisuals.load_bundle()
		if not approval["approved"]:
			problems.append("Taal art was missing or did not match its reviewed hashes; offline roster disabled.")
			return false
		var taal := Taal.lab_data()
		taal["role"] = "Rhythm duelist · Downbeat"
		taal["bio"] = "A drummaker who learned to listen between the blows. Taal fights to bring a stolen festival drum home."
		taal["signature"] = "Downbeat"
		taal["moves"] = [{"name":"Downbeat","summary":"Grounded and on beat: 15 HP. Otherwise: 6 HP and a longer punish window."}]
		roster.append(taal)
		combat_profiles["taal"] = taal["combat"]
		fighter_visuals["taal"] = {"grid":{"columns":4,"rows":4,"cell_width":256,"cell_height":256},
			"anchor_px":[128,224],"display_cell_height":172.8}
		sheet_paths["taal"] = TaalVisuals.SHEET
		validate_visual("taal")
		return problems.is_empty()

var taal_hud: Dictionary = {}
var first_picker := true

func _ready() -> void:
	catalog = ExperimentalCatalog.new()
	super._ready()

func mobile_settings_path() -> String:
	return "user://taal_lab_mobile_controls.cfg"

func enable_optional_modes() -> bool:
	return false

func requests_arena_lab() -> bool:
	return true

func make_fighter(data: Dictionary) -> Fighter:
	return Taal.new() if data["id"]=="taal" else super.make_fighter(data)

func roster_portrait(data: Dictionary) -> Texture2D:
	return load(TaalVisuals.PORTRAIT) as Texture2D if data["id"]=="taal" else super.roster_portrait(data)

func show_taal_lab_button(shell: Control) -> void:
	var button := button_at(shell,"BACK · STANDARD ROSTER",Rect2(410,22,250,52),func():
		get_tree().change_scene_to_file("res://scenes/main.tscn"))
	button.name = &"TaalLabExit"

func show_menu() -> void:
	super.show_menu()
	if first_picker:
		first_picker = false
		# Start on the featured fighter in both compact and desktop pickers.
		var shared := menu.find_child("SharedRoster",true,false)
		shared.get_node("PreviousFighter").pressed.emit()
	var badge := text_at(menu,"OFFLINE EXPERIMENT · 11 FIGHTERS",Vector2(925,35),16)
	badge.mouse_filter = Control.MOUSE_FILTER_IGNORE

func create_hud(stage_name: String) -> void:
	super.create_hud(stage_name)
	taal_hud.clear()
	for i in range(fighters.size()):
		if not fighters[i] is Taal:
			continue
		var card := panel(hud,Rect2(22 if i==0 else 930,131,328,49),Color("182636"))
		card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var note := text_at(card,"",Vector2(8,2),16)
		var meter := make_health_bar(card,Rect2(8,29,312,12))
		var band := 312.0*Taal.BEAT_WINDOW/Taal.BEAT_PERIOD
		rule(card,Rect2(8,29,band,12),Color(1.0,0.76,0.21,0.62))
		rule(card,Rect2(320-band,29,band,12),Color(1.0,0.76,0.21,0.62))
		taal_hud[i] = [note,meter]

func _process(delta: float) -> void:
	super._process(delta)
	if not running or paused or ended or not is_instance_valid(hud):
		return
	for i in taal_hud:
		var fighter = fighters[i]
		var note: Label = taal_hud[i][0]
		var meter: ProgressBar = taal_hud[i][1]
		meter.value = 100.0*fighter.beat_phase/Taal.BEAT_PERIOD
		note.text = "DOWNBEAT OPEN" if fighter.beat_open() else "DOWNBEAT  /  Wait for gold"
		if fighter.attack_heavy and fighter.attack_left>0.0:
			note.text = "DOWNBEAT  /  " + fighter.last_heavy
