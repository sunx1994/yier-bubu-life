shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
// Blender exports linear vertex colours. The compatibility renderer lights in sRGB.
void fragment() {
	vec3 paint = mix(COLOR.rgb,vec3(0.875,0.89,0.95),0.024);
	ALBEDO = OUTPUT_IS_SRGB ? pow(paint,vec3(1.0/2.2)) : paint;
	ROUGHNESS = 0.83;
	SPECULAR = 0.22;
}
