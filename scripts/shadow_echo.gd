extends Node2D
## Nyx's short-lived visual echoes. No physics bodies, hitboxes or attacks.
var settings: Dictionary = {}
var echoes: Array[Dictionary] = []
var chain_left := 0.0

func clear() -> void:
	for echo in echoes:
		var sprite: Sprite2D = echo["sprite"]
		sprite.hide()
		sprite.queue_free()
	echoes.clear()
	chain_left = 0.0

func light_strike(art: AnimatedSprite2D,facing: int) -> void:
	var rapid := chain_left>0.0
	clear()
	chain_left = float(settings["chain_window"])
	var count := int(settings["chain_count"] if rapid else settings["base_count"])
	var frames := art.sprite_frames
	var strike_frame := mini(1,frames.get_frame_count(&"light_attack")-1)
	if strike_frame<0:
		return
	var texture := frames.get_frame_texture(&"light_attack",strike_frame)
	var life := float(settings["life"])
	for i in range(count):
		var ghost := Sprite2D.new()
		ghost.texture = texture
		ghost.offset = art.offset
		ghost.scale = art.scale
		ghost.flip_h = facing<0
		ghost.texture_filter = art.texture_filter
		ghost.z_index = -1
		var strength := 0.48-float(i)*0.10
		ghost.modulate = Color(0.38,0.20,0.64,strength)
		add_child(ghost)
		var origin := art.global_position-Vector2(facing*float(settings["spacing"])*(i+1),0)
		ghost.global_position = origin
		echoes.append({"sprite":ghost,"origin":origin,"left":life,"alpha":strength,"drift":Vector2(-facing*(10.0+i*4.0),0)})

func tick(delta: float) -> void:
	chain_left = maxf(0.0,chain_left-delta)
	var life := float(settings["life"])
	for i in range(echoes.size()-1,-1,-1):
		var echo: Dictionary = echoes[i]
		var ghost: Sprite2D = echo["sprite"]
		echo["left"] = maxf(0.0,float(echo["left"])-delta)
		if echo["left"]<=0:
			ghost.hide()
			ghost.queue_free()
			echoes.remove_at(i)
		else:
			var remaining := float(echo["left"])/life
			var origin: Vector2 = echo["origin"]
			var drift: Vector2 = echo["drift"]
			ghost.global_position = origin+drift*(1.0-remaining)
			ghost.modulate.a = float(echo["alpha"])*remaining
