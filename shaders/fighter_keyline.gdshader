shader_type canvas_item;
render_mode unshaded;

// Lean, compression, reach and trailing cloth. All warps vanish at the soles.
// Operate in cell space so mirroring is inherited from AnimatedSprite2D.
uniform bool buoy_away = false;
uniform float cell_fit = 1.0;
uniform vec4 pose = vec4(0.0);
varying vec4 tint;

void vertex() {
	// Sprite origin is the foot anchor. Scale the quad, never the atlas UVs.
	VERTEX *= cell_fit;
	tint = COLOR;
}

void fragment() {
	vec2 cell = floor(UV * 4.0) * 0.25;
	vec2 local = (UV - cell) * 4.0;
	// Kheya only: the authored recovery reuses the overhead load cell.
	// Display the empty-handed release instead; animation clocks stay intact.
	if (buoy_away && cell == vec2(0.5,0.5)) {
		cell.x = 0.75;
	}
	float height = max(0.0, 0.875 - local.y);
	float arm = smoothstep(0.52, 0.80, local.x) * smoothstep(0.12, 0.32, height);
	float hem = (1.0 - smoothstep(0.18, 0.46, local.x)) * smoothstep(0.05, 0.30, height);
	local.x -= pose.x * height + pose.z * arm + pose.w * hem;
	local.y += pose.y * height + pose.w * hem * 0.45;
	vec2 low = cell + 0.5 * TEXTURE_PIXEL_SIZE;
	vec2 high = low + vec2(0.25) - TEXTURE_PIXEL_SIZE;
	vec2 sample_uv = clamp(cell + local * 0.25, low, high);
	vec4 base = texture(TEXTURE, sample_uv) * tint;
	// In transit, replace the painted prop on each carried pose with the
	// navy folds of the ferry coat. Coordinates are atlas-local and mirror.
	if (buoy_away && cell != vec2(0.75,0.5)) {
		int i = int(cell.y * 16.0 + cell.x * 4.0);
		vec2 centers[16] = vec2[16](
			vec2(106,166),vec2(106,172),vec2(104,163),vec2(91,163),
			vec2(113,151),vec2(80,169),vec2(111,175),vec2(86,146),
			vec2(111,167),vec2(114,169),vec2(0),vec2(0),
			vec2(149,153),vec2(93,168),vec2(112,172),vec2(154,201));
		vec2 q = local*256.0 - centers[i];
		float r = length(q);
		if (r < 38.0 && r > 14.0 && (base.r > base.b*1.12 || base.g > 0.38)) {
			float fold = smoothstep(-0.5,0.7,sin(q.x*0.23 + q.y*0.14));
			base.rgb = mix(vec3(0.033,0.040,0.090),vec3(0.102,0.118,0.204),fold) * tint.rgb;
		}
	}
	vec2 px = 2.0 * TEXTURE_PIXEL_SIZE;
	float near_alpha = max(
		max(texture(TEXTURE, clamp(sample_uv + vec2(px.x, 0.0), low, high)).a, texture(TEXTURE, clamp(sample_uv - vec2(px.x, 0.0), low, high)).a),
		max(texture(TEXTURE, clamp(sample_uv + vec2(0.0, px.y), low, high)).a, texture(TEXTURE, clamp(sample_uv - vec2(0.0, px.y), low, high)).a)
	);
	float outline_alpha = 0.36 * smoothstep(0.45, 0.90, near_alpha) * tint.a;
	float under = outline_alpha * (1.0 - base.a);
	float composed_alpha = base.a + under;
	vec3 composed_rgb = (base.rgb * base.a + vec3(0.032, 0.043, 0.071) * under) / max(composed_alpha, 0.00001);
	COLOR = vec4(composed_rgb, composed_alpha);
}
