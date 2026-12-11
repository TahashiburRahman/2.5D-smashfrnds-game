shader_type canvas_item;
render_mode unshaded;

// Only place contrast behind the alpha contour. Do not recolor opaque art.
varying float sprite_alpha;

void vertex() {
	sprite_alpha = COLOR.a;
}

void fragment() {
	vec4 base = COLOR;
	vec2 px = 2.0 * TEXTURE_PIXEL_SIZE;
	// Fighter sheets are packed as a 4×4 atlas; avoid sampling another pose.
	vec2 low = floor(UV * 4.0) * 0.25 + 0.5 * TEXTURE_PIXEL_SIZE;
	vec2 high = low + vec2(0.25) - TEXTURE_PIXEL_SIZE;
	float near_alpha = max(
		max(texture(TEXTURE, clamp(UV + vec2(px.x, 0.0), low, high)).a, texture(TEXTURE, clamp(UV - vec2(px.x, 0.0), low, high)).a),
		max(texture(TEXTURE, clamp(UV + vec2(0.0, px.y), low, high)).a, texture(TEXTURE, clamp(UV - vec2(0.0, px.y), low, high)).a)
	);
	float outline_alpha = 0.36 * smoothstep(0.45, 0.90, near_alpha) * sprite_alpha;
	float under = outline_alpha * (1.0 - base.a);
	float composed_alpha = base.a + under;
	vec3 composed_rgb = (base.rgb * base.a + vec3(0.032, 0.043, 0.071) * under) / max(composed_alpha, 0.00001);
	COLOR = vec4(composed_rgb, composed_alpha);
}
