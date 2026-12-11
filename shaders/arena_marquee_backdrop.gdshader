shader_type canvas_item;
render_mode unshaded;

// Arena art appears once in its own preview. These abstract strokes are
// procedural, take the selected arena's accent, and do not sample that art.
uniform vec4 arena_accent : source_color = vec4(1.0, 0.36, 0.18, 1.0);
void fragment() {
	vec2 p = UV;
	float stage_light = pow(max(0.0, 1.0 - length((p - vec2(0.82, 0.32)) * vec2(1.25, 1.95))), 2.0);
	float warm_edge = pow(max(0.0, 1.0 - length((p - vec2(0.08, 0.9)) * vec2(2.3, 2.7))), 3.0);
	float cut_axis = p.x - 0.56 * p.y;
	float streak = smoothstep(0.979, 1.0, cos(cut_axis * 57.0)) * 0.022;
	float wide_stripe = smoothstep(0.78, 0.98, cos(cut_axis * 12.0)) * 0.04;
	float vignette = 0.67 + 0.33 * (1.0 - abs(p.y - 0.5) * 2.0);
	vec3 color = vec3(0.027, 0.041, 0.063);
	color += arena_accent.rgb * (stage_light * 0.30 + warm_edge * 0.12 + streak + wide_stripe);
	COLOR = vec4(color * vignette, 1.0);
}
