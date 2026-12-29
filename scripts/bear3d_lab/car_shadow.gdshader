shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, shadows_disabled;
void fragment() {
	vec2 p = abs(UV * 2.0 - 1.0);
	float edge = length(max(p - vec2(0.54, 0.61), vec2(0.0)));
	ALBEDO = vec3(0.012, 0.009, 0.025);
	ALPHA = 0.45 * (1.0 - smoothstep(0.0, 0.38, edge));
}
