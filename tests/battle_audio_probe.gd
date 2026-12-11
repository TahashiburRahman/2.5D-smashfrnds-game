extends SceneTree
## Exercises actual effects and round transitions through the normal picker.
const Game = preload("res://scripts/standard_game.gd")
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func verify(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(description)

func run() -> void:
	var game := Game.new()
	game.audio_mix.preferences_path = "user://audio-battle-probe-unsaved.cfg"
	root.add_child(game)
	await process_frame
	game.battle_audio.playback_enabled = true
	game.audio_mix.menu_music_enabled = true
	game.setup_menu_music()
	await process_frame
	verify(game.menu_music.playing,"optional menu song plays")
	for mode in [0,1]:
		game.mode.select(mode)
		var fight := game.menu.find_child("FightAction",true,false) as Button
		fight.pressed.emit()
		await process_frame
		verify(game.running and game.fighters[1].cpu==(mode==0),"mode %d starts through the picker" % mode)
		var audio = game.battle_audio
		verify(not game.menu_music.playing and audio.music.playing,"menu-to-round music switches exclusively")
		verify(audio.music.bus==&"Music" and audio.music.stream.loop,"battle loop uses the Music bus and loops")
		for player: AudioStreamPlayer in [audio.light,audio.heavy,audio.knockout,audio.block,audio.jump,audio.dash]:
			verify(player.bus==&"SFX","effect routes to SFX")
		verify((audio.light.stream as AudioStreamWAV).data != (audio.heavy.stream as AudioStreamWAV).data,"light and heavy cues are distinct")
		var attacker = game.fighters[0]
		var target = game.fighters[1]
		target.invuln = 99.0
		game.apply_combat_hit(attacker,target,{"damage":3.0},false,1)
		verify(not audio.light.playing,"rejected attack does not play effects")
		target.invuln = 0.0
		game.apply_combat_hit(attacker,target,{"damage":3.0},false,1)
		verify(audio.light.playing,"confirmed light hit triggers its sound")
		target.invuln = 0.0
		game.apply_combat_hit(attacker,target,{"damage":5.0},true,1)
		verify(audio.heavy.playing,"confirmed heavy hit triggers its sound")
		target.invuln = 0.0
		target.guard = true
		target.facing = -1
		audio.light.stop()
		game.apply_combat_hit(attacker,target,{"damage":3.0},false,1)
		verify(audio.block.playing and not audio.light.playing,"blocked hit plays clang instead of hit sound")
		var movement: Array[StringName] = []
		var input := {"want_jump":true,"want_dash":false}
		attacker.movement_cue.connect(func(action_name: StringName): movement.append(action_name))
		attacker.external_input = func(action_name: String, _held: bool):
			if action_name == "jump" and input.want_jump:
				input.want_jump = false
				return true
			return action_name == "dodge" and input.want_dash
		attacker.stun = 0.0
		await physics_frame
		await physics_frame
		verify(movement.count(&"jump")==1 and audio.jump.playing,"accepted jump emits a single movement cue")
		input.want_dash = true
		await physics_frame
		await physics_frame
		await physics_frame
		input.want_dash = false
		verify(movement.count(&"dash")==1 and audio.dash.playing,"held dodge cannot repeat the dash cue each frame")
		game.toggle_pause()
		verify(audio.music.stream_paused and game.paused,"offline pause preserves playback position")
		game.toggle_pause()
		verify(audio.music.playing and not audio.music.stream_paused,"resume continues music")
		target.damage = 100.0
		game.finish_match()
		verify(not audio.music.playing and audio.knockout.playing,"KO ends music and plays its own effect")
		game.show_menu()
		await process_frame
		await process_frame
		verify(game.menu_music.playing and not audio.knockout.playing,"returning to picker restores menu music without overlap")
	game.clear_match()
	await create_timer(0.9).timeout
	game.queue_free()
	await process_frame
	await process_frame
	print("SMASHFRNDS_BATTLE_AUDIO_RESULT checks=%d failures=%d" % [checks,failures])
	quit(int(failures>0))
