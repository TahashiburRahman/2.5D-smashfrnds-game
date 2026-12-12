extends RefCounted
## Hollow center stays clear of stage details at both projectile and command scales.
static func paint(canvas: CanvasItem, at: Vector2, radius: float, tint: Color, angle: float) -> void:
	var width := radius*0.39
	canvas.draw_arc(at,radius,0,TAU,32,Color("132431"),width+3,true)
	canvas.draw_arc(at,radius,0,TAU,32,tint,width,true)
	for i in range(4):
		var phase := angle+i*PI/2
		canvas.draw_arc(at,radius,phase,phase+0.50,8,Color("fff4cd"),width,true)

# Reserved visual palette in the existing snapshot RGBA field. The eight
# exact non-opaque tokens encode launch seat, return, and current direction.
# No gameplay code reads these tokens. Even a mirror match is unambiguous.
const TOKEN := 0xff742fe0
static func encode(player: int, returning: bool, direction: int) -> int:
	return TOKEN | (player-1) | (2 if returning else 0) | (4 if direction<0 else 0)

static func seat(code: int) -> int:
	return 1+(code&1) if (code&0xfffffff8)==TOKEN else 0

static func flight(canvas: CanvasItem, at: Vector2, returning: bool, direction: int) -> void:
	# A dark outer stroke and solid arrow survive bright skies and reduced motion.
	var tint := Color("ff721c") if not returning else Color("33eaff")
	var dark := Color("10142d")
	canvas.draw_arc(at,11,0,TAU,32,dark,11,true)
	paint(canvas,at,11,tint,0.0)
	if returning:
		var arrow := PackedVector2Array([at+Vector2(18*direction,-8),at+Vector2(25*direction,0),at+Vector2(18*direction,8)])
		canvas.draw_polyline(arrow,dark,8,true)
		canvas.draw_polyline(arrow,tint,3,true)
