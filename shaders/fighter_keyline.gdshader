shader_type canvas_item;
render_mode unshaded;

// Lean, compression, reach and trailing cloth. All warps vanish at the soles.
// Operate in cell space so mirroring is inherited from AnimatedSprite2D.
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
	float height = max(0.0, 0.875 - local.y);
	float arm = smoothstep(0.52, 0.80, local.x) * smoothstep(0.12, 0.32, height);
	float hem = (1.0 - smoothstep(0.18, 0.46, local.x)) * smoothstep(0.05, 0.30, height);
	local.x -= pose.x * height + pose.z * arm + pose.w * hem;
	local.y += pose.y * height + pose.w * hem * 0.45;
	vec2 low = cell + 0.5 * TEXTURE_PIXEL_SIZE;
	vec2 high = low + vec2(0.25) - TEXTURE_PIXEL_SIZE;
	vec2 sample_uv = clamp(cell + local * 0.25, low, high);
	vec4 base = texture(TEXTURE, sample_uv) * tint;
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
