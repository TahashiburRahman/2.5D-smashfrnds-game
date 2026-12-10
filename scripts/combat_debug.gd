extends Node2D
## F3 toggles platform lines plus actual logical collision shapes.
const Geometry = preload("res://scripts/combat_geometry.gd")
var game

func _process(_delta: float) -> void:
	if is_visible_in_tree():
		queue_redraw()

func _draw() -> void:
	if not is_instance_valid(game) or not game.running:
		return
	for fighter in game.fighters:
		if not fighter.active:
			continue
		var body := Geometry.hurtbox(fighter.position)
		draw_rect(body,Color(0.2,0.85,1.0,0.15))
		draw_rect(body,Color("55deff"),false,2.0)
		draw_circle(fighter.position,3,Color.WHITE)
		if fighter.attack_left<=0:
			continue
		var move: Dictionary = fighter.profile["heavy" if fighter.attack_heavy else "light"]
		var tint := Color("ffcc53") if fighter.art.frame==fighter.attack_strike_frame(fighter.attack_heavy) else Color(0.95,0.55,0.26,0.6)
		match str(move["kind"]):
			"melee":
				draw_rect(Geometry.melee_box(fighter.position,fighter.facing,move),tint,false,2.0)
			"area":
				var reach := float(move["reach"])
				var vertical := float(move["vertical"])
				draw_rect(Rect2(fighter.position-Vector2(reach,vertical),Vector2(reach*2,vertical*2)),tint,false,2.0)
			"projectile":
				draw_circle(fighter.position+Vector2(fighter.facing*Geometry.MUZZLE.x,Geometry.MUZZLE.y),5,tint)
	for shot in get_tree().get_nodes_in_group("match_projectile"):
		if shot.get_parent()==game.stage_root and shot.valid_shot():
			draw_rect(Rect2(shot.position-Vector2.ONE*shot.radius,Vector2.ONE*shot.radius*2),Color("ff79bd"),false,2.0)
