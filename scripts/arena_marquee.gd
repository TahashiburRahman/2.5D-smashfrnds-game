extends RefCounted
## Original pre-match art and typography. Don't use this display face for menu labels or settings.
const DISPLAY = preload("res://assets/fonts/barlow/BarlowCondensed-ExtraBoldItalic.ttf")
const READY_NORMAL = preload("res://assets/ui/arena_marquee/ready_normal.svg")
const READY_HOVER = preload("res://assets/ui/arena_marquee/ready_hover.svg")
const READY_PRESSED = preload("res://assets/ui/arena_marquee/ready_pressed.svg")
const READY_FOCUS = preload("res://assets/ui/arena_marquee/ready_focus.svg")
const P1_FRAME = preload("res://assets/ui/arena_marquee/selection_p1.svg")
const P2_FRAME = preload("res://assets/ui/arena_marquee/selection_p2.svg")
const GEAR = preload("res://assets/ui/arena_marquee/glyph_gear.svg")
const CLOSE = preload("res://assets/ui/arena_marquee/glyph_close.svg")
const BACK = preload("res://assets/ui/arena_marquee/glyph_back.svg")
const NEXT = preload("res://assets/ui/arena_marquee/glyph_next.svg")
const DARK_INK := Color("181516")

static func title(label: Label, font_size: int) -> void:
	label.add_theme_font_override("font",DISPLAY)
	label.add_theme_font_size_override("font_size",font_size)

static func _plate(texture: Texture2D) -> StyleBoxTexture:
	var plate := StyleBoxTexture.new()
	plate.texture = texture
	for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:
		var horizontal: bool = side == SIDE_LEFT or side == SIDE_RIGHT
		plate.set_texture_margin(side,22 if horizontal else 17)
		plate.set_content_margin(side,22 if horizontal else 5)
	return plate

static func action(button: Button, font_size: int) -> void:
	button.add_theme_font_override("font",DISPLAY)
	button.add_theme_font_size_override("font_size",font_size)
	button.add_theme_stylebox_override("normal",_plate(READY_NORMAL))
	button.add_theme_stylebox_override("hover",_plate(READY_HOVER))
	button.add_theme_stylebox_override("pressed",_plate(READY_PRESSED))
	button.add_theme_stylebox_override("focus",_plate(READY_FOCUS))
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		button.add_theme_color_override(state,DARK_INK)

static func glyph(button: Button, symbol: Texture2D, icon_only: bool = false) -> void:
	button.icon = symbol
	button.expand_icon = true
	button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER if icon_only else HORIZONTAL_ALIGNMENT_LEFT
	button.add_theme_constant_override("icon_max_width",26)
	if icon_only:
		button.text = ""
