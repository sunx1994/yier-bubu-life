shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
uniform float strength = 0.0;
void vertex() {
	// Face the lens, retaining the lamp's actual depth and occlusion.
	MODELVIEW_MATRIX = mat4(vec4(1,0,0,0),vec4(0,1,0,0),vec4(0,0,1,0),MODELVIEW_MATRIX[3]);
}
void fragment() {
	float r = 2.0*length(UV-vec2(0.5));
	ALBEDO = vec3(1.0,0.55,0.16);
	ALPHA = strength*(0.5*exp(-5.0*r)+0.16*exp(-2.8*r))*(1.0-smoothstep(0.65,1.0,r));
}
