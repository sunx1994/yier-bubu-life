shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled;

uniform float clock = 0.0;
uniform vec4 bear0 = vec4(1.0, -1.15, 0.0, 0.0); // x, z, activity(0..1.5), cycle
uniform vec4 bear1 = vec4(1.0,  1.15, 0.0, 0.0);
uniform vec4 ripple0 = vec4(-99.0, 0.0, 0.0, 0.0); // x, z, radius, strength
uniform vec4 ripple1 = vec4(-99.0, 0.0, 0.0, 0.0);

varying vec2 world_xz;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_xz = wp.xz;
	// Subtle vertical surface undulation + local displacement near active swimmers
	float w = sin(wp.x * 1.45 + clock * 2.1) * 0.014 + cos(wp.z * 2.1 - clock * 1.7) * 0.011;
	float d0 = length(wp.xz - bear0.xy);
	float d1 = length(wp.xz - bear1.xy);
	w += sin(d0 * 7.0 - clock * 9.5) * exp(-d0 * 0.95) * 0.022 * bear0.z;
	w += sin(d1 * 7.0 - clock * 9.5) * exp(-d1 * 0.95) * 0.022 * bear1.z;
	VERTEX.y += w;
}

float ring_wave(vec2 p, vec4 r) {
	if (r.w <= 0.001) return 0.0;
	float dist = length(p - r.xy);
	float band = exp(-pow((dist - r.z) * 5.2, 2.0));
	return band * r.w;
}

void fragment() {
	vec2 p = world_xz;
	float t = clock;
	// Crisp indoor pool caustics & gentle overlapping ripples
	float c1 = sin(p.x * 2.1 + t * 1.9 + sin(p.y * 1.7 - t * 1.2) * 0.9);
	float c2 = cos(p.x * 1.6 - p.y * 2.4 + t * 1.4);
	float caustic = smoothstep(0.38, 0.96, (c1 + c2) * 0.5 + 0.5);

	// Local concentric ripples & splash froth around both bears
	float d0 = length(p - bear0.xy);
	float d1 = length(p - bear1.xy);
	float w0 = sin(d0 * 8.5 - t * 10.5) * exp(-d0 * 1.05) * bear0.z;
	float w1 = sin(d1 * 8.5 - t * 10.5) * exp(-d1 * 1.05) * bear1.z;
	float foam0 = smoothstep(0.28, 0.72, w0 * 0.5 + 0.5) * exp(-d0 * 1.35) * bear0.z;
	float foam1 = smoothstep(0.28, 0.72, w1 * 0.5 + 0.5) * exp(-d1 * 1.35) * bear1.z;
	float rings = ring_wave(p, ripple0) + ring_wave(p, ripple1);

	// Tall-window sunlit shafts cast across the water surface
	float sun_band = pow(max(0.0, sin((p.x + 1.4) * 0.78)), 4.0) * smoothstep(3.8, -3.5, p.y);

	float fresnel = pow(1.0 - clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 2.2);
	vec3 shallow_col = vec3(0.38, 0.84, 0.92);
	vec3 deep_col = vec3(0.18, 0.68, 0.84);
	float depth_mix = smoothstep(1.2, 6.0, p.x);
	vec3 base = mix(shallow_col, deep_col, depth_mix);
	base = mix(base, vec3(0.76, 0.96, 1.0), fresnel * 0.42);
	base += vec3(0.22, 0.30, 0.30) * caustic * (0.28 + 0.24 * sun_band);
	base += vec3(0.18, 0.22, 0.20) * sun_band * 0.34;
	base = mix(base, vec3(0.95, 0.99, 1.0), clamp((foam0 + foam1) * 0.62 + rings * 0.78, 0.0, 0.85));

	ALBEDO = base;
	ROUGHNESS = 0.12;
	SPECULAR = 0.55;
	// Clear enough to watch underwater mosaic tiles, T-lines, and breaststroke kicks!
	ALPHA = clamp(0.34 + fresnel * 0.24 + (foam0 + foam1) * 0.30 + rings * 0.35, 0.30, 0.84);
}
