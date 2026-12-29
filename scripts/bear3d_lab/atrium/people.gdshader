shader_type spatial;
render_mode unshaded;

// Blender's uniform colors are linear. The Compatibility target expects sRGB output.
void fragment() {
	vec3 n = normalize(mat3(INV_VIEW_MATRIX) * NORMAL);
	float key = clamp(dot(n, normalize(vec3(0.4, 1.0, 0.52))), 0.0, 1.0);
	float fill = clamp(dot(n, normalize(vec3(-0.8, 0.5, -0.5))), 0.0, 1.0);
	vec3 lit = COLOR.rgb * (vec3(0.44, 0.40, 0.39) + 0.54 * key + 0.19 * fill);
	lit = mix(lit, vec3(0.32, 0.25, 0.22), 0.08);
	ALBEDO = OUTPUT_IS_SRGB ? pow(lit, vec3(1.0 / 2.2)) : lit;
}
