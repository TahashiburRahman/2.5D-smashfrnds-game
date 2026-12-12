extends SceneTree
const Manifest = preload("res://scripts/roster_manifest.gd")
class Phone extends "res://scripts/standard_game.gd":
	func runtime_platform() -> String:
		return "iOS" if "--ios" in OS.get_cmdline_user_args() else "Android"

var checks := 0
var failures := 0
func _initialize() -> void:
	call_deferred("run")

func verify(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func run() -> void:
	var phone := "--phone" in OS.get_cmdline_user_args()
	root.size = Vector2i(740,333) if phone else Vector2i(1280,720)
	set_meta(&"smashfrnds_open_setup",true)
	var g = Phone.new() if phone else load("res://scenes/main.tscn").instantiate()
	root.add_child(g)
	await process_frame
	g.menu.find_child("SetupReady",true,false).pressed.emit()
	await process_frame
	var track = g.menu.find_child("SharedRoster",true,false)
	var bubble = g.menu.find_child("SelectionSpeech",true,false)
	var audio = g.fighter_dialogue
	AudioServer.set_bus_mute(AudioServer.get_bus_index(&"SFX"),true)
	verify(not bubble.visible and not audio.audio_armed,"No cue on entry")
	verify(bubble.mouse_filter==Control.MOUSE_FILTER_IGNORE and bubble.focus_mode==Control.FOCUS_NONE,"Speech never takes input")
	for side in 2:
		track.get_node("EditOpponent" if side else "EditPlayerOne").pressed.emit()
		verify(not bubble.visible,"Side transition cancels previous line")
		for round_index in 3:
			for i in Manifest.COUNT:
				var fighter: Dictionary = g.catalog.roster[i]
				var entry: Dictionary = fighter.dialogue.select[round_index]
				track.cards[i].pressed.emit()
				await process_frame
				verify(bubble.visible and not audio.panel.visible and bubble.speaker.text==str(fighter.name).to_upper(),"Correct speaker in one bubble")
				verify(bubble.subtitle.text==entry.text,"Exact muted subtitle")
				verify(bubble.subtitle.get_minimum_size().y<=bubble.subtitle.size.y and bubble.subtitle.position.y+bubble.subtitle.size.y<=bubble.size.y,"No text overflow")
				verify(audio.voice.stream!=null and audio.voice.stream.resource_path==entry.audio,"SFX bus uses same event")
				var ticket: int = audio.generation
				track.cards[i].pressed.emit()
				g.apply_hero_preview_phase(0.21)
				verify(audio.generation==ticket,"No repeated speech on active selection or hop")
	var cursor: Dictionary = audio.next_index.duplicate()
	var swipes := 3
	var edited: OptionButton = g.pick2 if track.get_node("EditOpponent").button_pressed else g.pick1
	var slot := posmod(edited.selected+swipes,Manifest.COUNT)
	var expected: Dictionary = g.catalog.roster[slot]
	var cue := str(expected.id)+"/select"
	var line: int = int(cursor[cue]) % expected.dialogue.select.size()
	for i in swipes:
		track.step_requested.emit(1)
		await process_frame
		verify(not bubble.visible and not audio.voice.playing,"Nothing during rapid swiping")
	await create_timer(0.26).timeout
	verify(edited.selected==slot and track.active_index==slot and expected.id==Manifest.IDS[slot],"Final settled swipe uses the edited seat")
	verify(bubble.visible and bubble.speaker.text==str(expected.name).to_upper(),"Final settled swipe speaks")
	verify(bubble.subtitle.text==expected.dialogue.select[line].text and audio.voice.stream!=null and audio.voice.stream.resource_path==expected.dialogue.select[line].audio,"Final subtitle and voice agree")
	verify(audio.next_index[cue]==line+1,"Final cue advances exactly once")
	for key in cursor:
		if key!=cue:
			verify(cursor[key]==audio.next_index[key],"No stale cue: "+key)
	await create_timer(audio.hide_timer.time_left+0.1).timeout
	verify(not bubble.visible and bubble.versus.visible and not audio.voice.playing,"Fade restores face-off")
	track.step_requested.emit(1)
	g.menu.find_child("FightAction",true,false).pressed.emit()
	await create_timer(0.25).timeout
	verify(g.running and audio.active_kind!="select","Pending cue cannot interrupt start")
	g.queue_free()
	await process_frame
	print("SELECTION_SPEECH checks=",checks," failures=",failures)
	quit(int(failures>0))
