extends SceneTree

const Dialogue = preload("res://scripts/fighter_dialogue.gd")

class PreviewGame extends "res://scripts/main.gd":
	func dialogue_preview_enabled() -> bool:
		return true

var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(description)

func run() -> void:
	var game := PreviewGame.new()
	root.add_child(game)
	await process_frame
	var dialog: Dialogue = game.fighter_dialogue
	check(is_instance_valid(dialog) and not dialog.panel.visible and not dialog.audio_armed,"Preview is quiet until explicit action")
	check(Dialogue.lines_from_roster([{"id":"z","dialogue":{"select":["Go"]}},{"id":"y"}]).size() == 1,"Missing roster dialogue is optional")
	var first: Dictionary = game.catalog.roster[game.pick1.selected]
	var id := str(first["id"])
	var name := str(first["name"])
	# Exercise real text data when packaged, then test invalid/missing optional voices.
	if not dialog.lines.has(id):
		dialog.lines[id] = {"select":["Ready"],"intro":["Begin"],"signature":["Heavy"],"victory":["Good round"]}
	var roster := game.menu.find_child("SharedRoster",true,false)
	roster.get_node("EditOpponent").pressed.emit()
	check(not dialog.panel.visible,"Changing edited slot does not speak")
	roster.get_node("EditPlayerOne").pressed.emit()
	game.pickmap.item_selected.emit(game.pickmap.selected)
	check(not dialog.panel.visible,"Arena options do not speak")
	roster.get_node("Roster%d" % game.pick1.selected).pressed.emit()
	check(dialog.active_kind == "select" and dialog.audio_armed,"Explicit tile click speaks; is not a hover or focus event")
	check(dialog.panel.mouse_filter == Control.MOUSE_FILTER_IGNORE and dialog.label.mouse_filter == Control.MOUSE_FILTER_IGNORE,"Caption does not intercept controls")

	dialog.clear_context()
	dialog.lines[id] = {"select":[{"text":"First","audio":"res://assets/audio/fighter_dialogue/missing.ogg"},false,"Second"],"intro":["Begin"],"signature":["Heavy"],"victory":["Good round"]}
	dialog.next_index.clear()
	check(dialog.present("select",id,name,1000) and "First" in dialog.label.text and not dialog.voice.playing,"Missing optional audio falls back to caption")
	check(not dialog.present("select",id,name,1200),"Selection repeat is throttled")
	check(dialog.present("select",id,name,1700) and "Second" in dialog.label.text,"Next valid line rotates after cooldown")
	check(Dialogue.read_voice("https://example.invalid/voice.ogg") == null and Dialogue.read_voice("res://assets/characters/frost.png") == null,"External or non-audio resource rejected")
	check(not dialog.present("intro","missing","Missing",2000),"Unknown fighter cannot play a line")

	game.start_selected()
	check(game.running and dialog.active_kind == "intro","Normal Fight path starts and displays one intro")
	dialog.clear_context()
	game.resolve_strike(game.fighters[0],false)
	check(dialog.active_kind.is_empty(),"Light strike does not produce a signature caption")
	game.resolve_strike(game.fighters[0],true)
	check(dialog.active_kind == "signature","Existing heavy strike release calls its caption")
	var key := id+"/signature"
	var cursor: int = dialog.next_index[key]
	game.resolve_strike(game.fighters[0],true)
	check(dialog.next_index[key] == cursor,"Repeated signatures are throttled")
	game.toggle_pause()
	check(game.paused and not dialog.panel.visible,"Pause leaves no caption blocking controls")
	game.toggle_pause()
	await game.finish_match(0)
	check(dialog.active_kind == "victory","Winner speaks once after the finish banner")
	var token := dialog.generation
	game.finish_match(0)
	check(dialog.generation == token,"Repeated finish callback cannot duplicate victory")
	game.show_menu()
	check(not dialog.panel.visible,"Returning to menu clears prior match caption")
	game.queue_free()
	await process_frame
	print("FIGHTER_DIALOGUE_RESULT checks=%d failures=%d" % [checks,failures])
	quit(0 if failures == 0 else 1)
