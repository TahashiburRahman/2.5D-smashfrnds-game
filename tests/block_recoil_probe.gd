extends "res://tests/command_special_probe.gd"
## Keyboard block contact should brace, not play a clean-hit flinch.
## Assert the same chip, stun, guard release and ability to re-guard.
func exchange(id: int, held: bool, heavy: bool) -> void:
	await reset_round(Manifest.IDS.find("aegis"),id)
	var b = game.fighters[1]
	var k := KEY_G if heavy else KEY_F
	key(KEY_L,held)
	await ticks(2)
	check(b.guard==held and b.shield.visible==held,"correct guard before contact")
	key(k,true)
	await ticks()
	key(k,false)
	for t in range(21):
		if b.health()<100.0:
			break
		await ticks()
	var expected := (14.0 if heavy else 9.0)*(float(b.profile.guard) if held else 1.0)
	check(is_equal_approx(100.0-b.health(),expected),"normal chip or full damage")
	var frames := 0
	while b.stun>0.0 and frames<30:
		check(b.art.animation==(&"block" if held else &"hit"),"braced block or clean flinch")
		check(not b.guard and not b.shield.visible,"no active guard during recoil")
		check(is_equal_approx(b.art.modulate.a,1.0),"opaque contact")
		frames+=1
		await ticks()
	check((frames==7 if held else frames>7) and b.stun<=0.0,"unchanged recovery time")
	if held:
		check(b.guard and b.shield.visible,"held guard resumes at recovery")
	key(KEY_L,false)
	await ticks(2)
	check(not b.guard and not b.shield.visible,"guard releases")
func run() -> void:
	game=load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await ticks(2)
	for held in [false,true]:
		for heavy in [false,true]:
			for id in range(Manifest.IDS.size()):
				await exchange(id,held,heavy)
	await reset_round(0,1)
	var b=game.fighters[1]
	key(KEY_L,true)
	await ticks(2)
	check(not b.receive_hit(40.0,1,false,1.0,true) and b.health()==100.0 and b.guard,"blocked command stays harmless")
	b.damage=99.9
	check(b.receive_hit(9.0,1,false) and b.health()==0.0 and b.art.animation==&"hit","lethal chip enters defeat pose")
	key(KEY_L,false)
	await reset_round(0,1)
	b=game.fighters[1]
	key(KEY_L,true)
	await ticks(2)
	check(b.receive_hit(9.0,1,false) and b.art.animation==&"block","impact braces immediately")
	key(KEY_L,false)
	await ticks(2)
	check(b.art.animation==&"block" and not b.guard,"key release does not break blockstun pose")
	b.reset_after_fall()
	check(b.art.animation==&"fall" and not b.block_recoil,"respawn resets the pose")
	game.show_menu()
	await ticks(100)
	game.queue_free()
	await process_frame
	print("BLOCK_RECOIL_RESULT checks=%d failures=%d" % [checks,failures])
	quit(int(failures>0))
