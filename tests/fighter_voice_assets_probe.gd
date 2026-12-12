extends SceneTree

const Game = preload("res://scripts/standard_game.gd")
const Dialogue = preload("res://scripts/fighter_dialogue.gd")
const EXPECTED_COUNTS := {"select": 3, "intro": 1, "signature": 1, "victory": 1}
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func run() -> void:
	var catalog := Game.OfflineCatalog.new()
	check(catalog.initialize(),"Roster initialization failed")
	var lines := Dialogue.lines_from_roster(catalog.roster)
	var visited := {}
	var longest := 0.0
	check(lines.size()==catalog.roster.size() and lines.has("taal"),"Expected every fighter to have dialogue")
	for fighter in lines:
		for kind in EXPECTED_COUNTS:
			var cues: Array = lines[fighter].get(kind, [])
			check(cues.size()==EXPECTED_COUNTS[kind],"Wrong cue count: %s %s" % [fighter,kind])
			for cue in cues:
				if not cue is Dictionary:
					check(false,"A voice cue lacks metadata: %s %s" % [fighter,kind])
					continue
				var path := str(cue.get("audio",""))
				var stream := Dialogue.read_voice(path)
				check(not str(cue.get("text","")).is_empty(),"A voiced cue lacks its caption")
				check(not visited.has(path),"Duplicate voice path: "+path)
				visited[path] = true
				check(stream is AudioStreamOggVorbis and stream.get_length()>0.1,"Voice asset missing, empty, or invalid: "+path)
				if stream is AudioStreamOggVorbis:
					longest = maxf(longest,stream.get_length())
	check(visited.size()==catalog.roster.size()*6,"Expected six voice assets per fighter")
	var dialogue := Dialogue.new()
	var layer := CanvasLayer.new()
	root.add_child(layer)
	root.add_child(dialogue)
	dialogue.setup(layer,lines)
	var id := str(catalog.roster[0].id)
	var name := str(catalog.roster[0].name)
	check(dialogue.present("select",id,name) and not dialogue.voice.playing,"No audio may start before explicit action")
	dialogue.clear_context()
	dialogue.arm_audio()
	var now := Time.get_ticks_msec()
	check(dialogue.present("intro",id,name,now) and dialogue.voice.playing,"Armed match intro did not start recorded audio")
	if dialogue.voice.stream != null:
		check(dialogue.until_ms>=now+ceili(dialogue.voice.stream.get_length()*1000.0),"Caption timer must not truncate the recording")
	await create_timer(0.12).timeout
	dialogue.clear_context()
	check(not dialogue.voice.playing,"Leaving a screen must stop pending voice")
	layer.queue_free()
	dialogue.queue_free()
	await process_frame
	# Give the audio mixer time to release the stopped stream before quitting.
	await create_timer(0.35).timeout
	print("FIGHTER_VOICE_ASSETS_RESULT clips=%d longest_seconds=%.3f failures=%d" % [visited.size(),longest,failures])
	quit(0 if failures==0 else 1)
