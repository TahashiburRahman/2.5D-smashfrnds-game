extends RefCounted
## Touch UI is shared. Platform-specific CI probes and packaging stay separate.

static func uses_touch_ui(platform: String) -> bool:
	return platform == "Android" or platform == "iOS"

static func safe_area_in_viewport(view_size: Vector2, display_pixels: Vector2i, safe_pixels: Rect2i) -> Rect2:
	var visible := Rect2(Vector2.ZERO,view_size)
	if display_pixels.x <= 0 or display_pixels.y <= 0 or not safe_pixels.has_area():
		return visible
	var clipped := safe_pixels.intersection(Rect2i(Vector2i.ZERO,display_pixels))
	# UIKit or Godot may report stale orientation geometry during startup.
	if clipped.size.x <= display_pixels.x/2.0 or clipped.size.y <= display_pixels.y/2.0:
		return visible
	var factor := view_size / Vector2(display_pixels)
	return Rect2(Vector2(clipped.position)*factor,Vector2(clipped.size)*factor)

## Uniform fit preserves proportions, and never enlarges authored controls.
static func fit_ui_rect(design_size: Vector2, safe: Rect2) -> Rect2:
	var factor := minf(1.0,minf(safe.size.x/design_size.x,safe.size.y/design_size.y))
	var fitted := design_size * factor
	return Rect2(safe.get_center()-fitted*0.5,fitted)
