extends SceneTree
const UiAudio = preload("res://scripts/ui_audio.gd")
const Mix = preload("res://scripts/audio_mix.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func verify(ok: bool, note: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(note)

func run() -> void:
	var mix := Mix.new()
	mix.preferences_path = "user://smashfrnds-ui-audio-unwritten.cfg"
	mix.load_preferences()
	mix.set_level(&"Master",73)
	mix.set_level(&"Music",52)
	mix.set_level(&"SFX",39)
	var audio := UiAudio.new()
	audio.playback_enabled = true
	root.add_child(audio)
	var distinct: Array[int] = []
	for cue: StringName in UiAudio.CUES:
		var player: AudioStreamPlayer = audio.players[cue]
		var data: PackedByteArray = player.stream.data
		var peak := 0
		for i in range(0,data.size(),2):
			peak = maxi(peak,absi(data.decode_s16(i)))
		var peak_db := linear_to_db(float(peak)/32767.0)+player.volume_db
		verify(peak_db < -13.0 and peak_db > -31.0,"%s peak is quiet and nonzero" % cue)
		verify(player.bus==&"SFX" and data.decode_s16(0)==0 and data.decode_s16(data.size()-2)==0,"%s uses SFX and has smooth edges" % cue)
		verify(data==UiAudio.render(cue).data,"%s synthesis is deterministic" % cue)
		distinct.append(hash(data))
		print("SMASHFRNDS_UI_CUE cue=%s duration=%.3f peak_dbfs=%.2f" % [cue,player.stream.get_length(),peak_db])
	for id in distinct:
		verify(distinct.count(id)==1,"sounds are distinct")
	var button := Button.new()
	root.add_child(button)
	audio.bind_button(button,&"confirm",true)
	button.focus_entered.emit()
	verify(audio.players[&"focus"].playing,"focus cue is connected")
	var previous := audio.last_focus
	button.focus_entered.emit()
	verify(audio.last_focus==previous,"same-frame focus is debounced")
	button.pressed.emit()
	verify(audio.players[&"confirm"].playing and not audio.players[&"focus"].playing,"confirm supersedes focus")
	audio.play_cue(&"cancel")
	verify(audio.players[&"cancel"].playing and not audio.players[&"confirm"].playing,"cancel supersedes confirm")
	audio.play_cue(&"winner")
	verify(audio.players[&"winner"].playing,"winner cue can be triggered")
	verify(mix.levels[&"Master"]==73 and mix.levels[&"Music"]==52 and mix.levels[&"SFX"]==39,"cue creation does not alter saved mix")
	mix.set_level(&"SFX",0)
	verify(AudioServer.is_bus_mute(AudioServer.get_bus_index(&"SFX")),"all new cues respect SFX mute")
	await create_timer(0.75).timeout
	audio.queue_free()
	button.queue_free()
	await create_timer(0.15).timeout
	await process_frame
	print("SMASHFRNDS_UI_AUDIO_RESULT checks=%d failures=%d" % [checks,failures])
	quit(int(failures>0))
