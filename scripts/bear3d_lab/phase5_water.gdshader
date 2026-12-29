shader_type spatial;
render_mode unshaded;
uniform float dusk = 0.0;
uniform float night = 0.0;
uniform float drift = 0.0;
uniform bool detail = true;
varying vec3 world;
void vertex() {
	world = (MODEL_MATRIX*vec4(VERTEX,1.0)).xyz;
}
void fragment() {
	vec2 p = world.xz;
	vec2 v = normalize(CAMERA_POSITION_WORLD.xz-p+vec2(0.0001));
	float ripple = sin(p.x*5.3+p.y*11.9+drift*1.47)*0.45 + sin(p.x*2.3-p.y*7.3+drift)*0.33;
	if (detail) {
		ripple += 0.22*sin(23.4*dot(p,v)+2.2*sin(p.x*3.0+p.y*4.0)+2.7*drift);
	}
	float wave = ripple*0.5+0.5;
	float grazing = 1.0-abs(dot(NORMAL,VIEW));
	vec3 water = mix(vec3(0.12,0.52,0.70),vec3(0.39,0.72,0.83),wave*0.36+grazing*0.62);
	water = mix(water,mix(vec3(0.21,0.22,0.43),vec3(0.85,0.46,0.38),grazing*0.75+0.19*wave),dusk);
	water = mix(water,vec3(0.022,0.083,0.175)+vec3(0.06,0.09,0.18)*grazing,night);
	// Long streaks under the bridge lamps. Break up their edges with current.
	float lamps = 0.0;
	for (int i=0;i<3;i++) {
		vec2 delta = vec2(abs(p.x)-2.85,p.y+3.4-2.4*float(i-1));
		float spread = abs(delta.y+0.22*ripple)+0.15*abs(delta.x);
		lamps += exp(-3.2*spread);
	}
	float path = pow(max(0.0,dot(v,normalize(vec2(-0.52,-0.87)))+ripple*0.024),45.0);
	vec3 gleam = mix(vec3(1.0,0.64,0.29),vec3(0.48,0.77,1.0),night);
	water += gleam * (0.1+0.5*dusk+0.17*night)*path*(0.10+0.55*wave);
	water += vec3(1.0,0.63,0.26)*lamps*(0.55*night+0.28*dusk)*(0.32+wave);
	if (detail) {
		water += vec3(0.46,0.60,0.69)*smoothstep(0.87,0.95,wave)*(1.0-0.64*night);
	}
	ALBEDO = water;
}
