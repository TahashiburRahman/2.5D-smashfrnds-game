shader_type canvas_item;
render_mode unshaded;

// Keep all authored arena art in exact alignment with the 1280 x 720 collision plane.
uniform vec2 art_fraction = vec2(1.0);
uniform bool is_menu = false;

void fragment() {
	if (is_menu) {
		float glow = max(0.0, 1.0 - length((UV - vec2(0.35, 0.10)) * vec2(1.2, 0.95)));
		COLOR = vec4(mix(vec3(0.045, 0.065, 0.085), vec3(0.17, 0.235, 0.26), glow), 1.0);
	} else {
		vec2 arena = (UV - vec2(0.5)) / art_fraction + vec2(0.5);
		vec2 inside = min(arena, vec2(1.0) - arena);
		vec2 width = clamp((vec2(1.0) / art_fraction - vec2(1.0)) * 0.33, vec2(0.0), vec2(0.038));
		// Feather just inside the image. Rails never stretch or repeat the artwork.
		float h = width.x > 0.001 ? 1.0 - smoothstep(0.0, width.x, inside.x) : 0.0;
		float v = width.y > 0.001 ? 1.0 - smoothstep(0.0, width.y, inside.y) : 0.0;
		float use_rail = max(h, v);
		vec3 pixel = vec3(0.0);
		if (use_rail < 1.0) {
			pixel = texture(TEXTURE, clamp(arena, vec2(0.0), vec2(1.0))).rgb;
		}
		if (use_rail > 0.0) {
			vec2 tint_position = h > v ? vec2(step(0.5, UV.x), 0.4) : vec2(0.5, step(0.5, UV.y));
			vec3 tint = texture(TEXTURE, tint_position).rgb;
			vec3 rail = vec3(0.048, 0.067, 0.087) + (vec3(0.026) + tint * 0.21) * (1.0 - abs(UV.y - 0.4));
			pixel = mix(pixel, rail, use_rail);
		}
		COLOR = vec4(pixel, 1.0);
	}
}
