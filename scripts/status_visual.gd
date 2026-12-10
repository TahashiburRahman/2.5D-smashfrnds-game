extends Node2D
## Small procedural status cues, independent of character artwork.
const Graphics = preload("res://scripts/graphics_quality.gd")
var elapsed := 0.0
var redraw_elapsed := 0.0
var had_effects := false

func _ready() -> void:
	z_index = 5

func _process(delta: float) -> void:
	var fighter = get_parent()
	var has_effects: bool = fighter.active and (not fighter.statuses.effects.is_empty() or (fighter.dodge_left>0 and (fighter.charge_ready or fighter.profile.has("rush"))))
	if has_effects:
		elapsed += delta
		redraw_elapsed += delta
	if has_effects!=had_effects or (has_effects and redraw_elapsed>=Graphics.fx_interval()-0.000001):
		redraw_elapsed = 0.0
		queue_redraw()
	had_effects = has_effects

func _draw() -> void:
	var fighter = get_parent()
	if not fighter.active:
		return
	if fighter.statuses.has("root"):
		for i in range(Graphics.detail_count(3)):
			var vine := PackedVector2Array()
			for j in range(13):
				var y := -float(j)*4.5
				vine.append(Vector2(sin(float(j)*0.48+i*2.1+elapsed*3.0)*21,y))
			draw_polyline(vine,Color(0.40,0.87,0.20,0.9),3,Graphics.antialias())
	if fighter.statuses.has("stun"):
		for i in range(Graphics.detail_count(3)):
			var arc := PackedVector2Array()
			for j in range(Graphics.detail_count(6)):
				arc.append(Vector2(sin(elapsed*21+i*2.0+j*1.7)*28,-12.0-j*15.0))
			draw_polyline(arc,Color(0.98,0.87,0.24,0.85),2.5,Graphics.antialias())
	if fighter.statuses.has("freeze"):
		if OS.has_feature("android"):
			# Ice crystals communicate freeze without resembling collision debug geometry.
			for side in [-1.0,1.0]:
				for i in range(3):
					var base := Vector2(side*(21.0+float(i%2)*6.0),-12.0-float(i)*28.0)
					var shard := PackedVector2Array([base+Vector2(-5,7),base+Vector2(side*9,-3),base+Vector2(0,-17),base+Vector2(-side*6,-2)])
					draw_colored_polygon(shard,Color(0.48,0.83,1.0,0.57))
					draw_polyline(PackedVector2Array([shard[0],shard[1],shard[2],shard[3],shard[0]]),Color(0.74,0.95,1.0,0.88),1.5,true)
		else:
			draw_rect(Rect2(-25,-91,50,89),Color(0.41,0.81,1.0,0.20))
			draw_rect(Rect2(-25,-91,50,89),Color(0.62,0.91,1.0,0.75),false,2)
	if fighter.statuses.has("burn") or fighter.statuses.has("poison"):
		var tint := Color("ff8736") if fighter.statuses.has("burn") else Color("a2e65b")
		for i in range(Graphics.detail_count(4)):
			var fade := fmod(elapsed*1.8+float(i)*0.25,1.0)
			draw_circle(Vector2(sin(float(i)*2.1+elapsed*4)*21,-12-fade*88),3.0*(1-fade)+1,Color(tint.r,tint.g,tint.b,1-fade))
	if fighter.charge_ready and fighter.dodge_left>0:
		draw_arc(Vector2(0,-43),41,-1.3 if fighter.facing>0 else 1.84,1.3 if fighter.facing>0 else 4.44,20,Color(0.95,0.67,0.31,0.8),4,Graphics.antialias())
	if fighter.profile.has("rush") and fighter.dodge_left>0:
		for i in range(Graphics.detail_count(6)):
			var phase := fmod(elapsed*7.0+float(i)/6.0,1.0)
			var point := Vector2(-fighter.facing*(18+64*phase),-15-float(i%3)*13)
			draw_circle(point,6*(1-phase)+2,Color(1.0,0.30+phase*0.45,0.06,(1-phase)*0.75))
