extends RefCounted
## Fixed world geometry. Crop/reveal overscan without changing colliders or aspect.
static func camera(view: Vector2, frame: Rect2, play_rect: Rect2, overscan: Rect2) -> Transform2D:
	var design_zoom := minf(view.x/frame.size.x,view.y/frame.size.y)
	var fill_zoom := maxf(view.x/overscan.size.x,view.y/overscan.size.y)
	var play_zoom := minf(view.x/play_rect.size.x,view.y/play_rect.size.y)
	var scale := clampf(maxf(design_zoom,fill_zoom),0.001,play_zoom)
	var half := view/(2.0*scale)
	var center := frame.get_center()
	var lo := (play_rect.end-half).max(overscan.position+half)
	var hi := (play_rect.position+half).min(overscan.end-half)
	for axis in range(2):
		# At a perfectly filled edge, floating-point rounding can invert equal bounds.
		center[axis] = clampf(center[axis],lo[axis],maxf(lo[axis],hi[axis])) 			if lo[axis]<=hi[axis]+0.01 else play_rect.get_center()[axis]
	return Transform2D(0.0,Vector2.ONE*scale,0.0,view*0.5-center*scale)
