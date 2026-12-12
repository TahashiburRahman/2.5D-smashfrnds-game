extends "res://tests/command_special_probe.gd"
const FIT = {
	"aegis": [1.07,0.95,1.35], "dune": [1.14,1.0,1.0],
	"meilin": [1.07,1.0,1.0], "shade": [1.14,1.0,1.54],
	"taal": [1.0,1.0,1.20], "titan": [1.0,1.0,1.40], "volt": [1.0,1.0,1.14]
}

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await ticks(4)
	for i in range(game.catalog.roster.size()):
		await reset_round(i,1)
		var a = game.fighters[0]
		var fit = FIT.get(a.fighter_id,[1.0,1.0,1.0])
		var offset = a.art.offset
		var scale = a.art.scale
		for key in [["idle",0,1.0],["heavy_attack",0,fit[0]],["heavy_attack",1,fit[1]],["hit",0,1.0],["knockout",0,fit[2]],["idle",0,1.0]]:
			a.art.play(key[0])
			a.art.set_frame_and_progress(key[1],0.0)
			var value = a.art.material.get_shader_parameter("cell_fit")
			check(is_equal_approx(1.0 if value == null else value,key[2]),a.fighter_id+" "+str(key))
			check(a.art.offset==offset and a.art.scale==scale, "fixed foot origin")
	game.queue_free()
	await ticks(3)
	print("OPTICAL_FIT checks=%d failures=%d" % [checks,failures])
	quit(1 if failures else 0)
