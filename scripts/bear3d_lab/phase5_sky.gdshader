shader_type sky;
// Clear air over the river. The changing clock and the water share the same
// illumination weights. No TIME dependency, so photo mode can freeze the sky.
uniform float dusk = 0.0;
uniform float night = 0.0;
uniform float drift = 0.0;
uniform bool detail = true;
uniform vec3 sun_direction = vec3(0.4,0.3,0.85);

float hash21(vec2 p) {
	vec3 q = fract(p.xyx * vec3(0.1031,0.1137,0.1298));
	q += dot(q, q.yzx + 31.32);
	return fract((q.x+q.y)*q.z);
}

float noise2(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f*f*(3.0-2.0*f);
	return mix(mix(hash21(i),hash21(i+vec2(1,0)),f.x),
	           mix(hash21(i+vec2(0,1)),hash21(i+1.0),f.x),f.y);
}

void sky() {
	vec3 dir = normalize(EYEDIR);
	float h = max(0.0,dir.y);
	vec3 horizon = mix(mix(vec3(0.84,0.935,1.0),vec3(1.0,0.584,0.30),dusk),vec3(0.155,0.22,0.425),night);
	vec3 mid = mix(mix(vec3(0.39,0.75,0.98),vec3(0.788,0.355,0.51),dusk),vec3(0.047,0.084,0.23),night);
	vec3 top = mix(mix(vec3(0.15,0.46,0.91),vec3(0.205,0.147,0.42),dusk),vec3(0.014,0.018,0.098),night);
	vec3 col = mix(mix(horizon,mid,smoothstep(0.0,0.32,h)),top,smoothstep(0.19,0.75,h));
	float d = length(dir-normalize(sun_direction));
	vec3 light = mix(vec3(1.0,0.94,0.72),vec3(1.0,0.58,0.17),dusk);
	col += (1.0-night)*light*(0.52*exp(-6.0*d)+0.25*exp(-18.0*d));
	col = mix(col,vec3(1.0,0.96,0.76),(1.0-night)*(1.0-smoothstep(0.041,0.043,d)));
	if (night>0.0) {
		float moon = length(dir-normalize(vec3(0.58,0.24,0.87)));
		col += night*vec3(0.30,0.43,0.70)*exp(-13.0*moon);
		col = mix(col,vec3(0.99,0.965,0.83),night*(1.0-smoothstep(0.04,0.042,moon)));
		vec2 p = dir.xz/(h+0.35)*42.0;
		float seed = hash21(floor(p));
		float star = 1.0-smoothstep(0.006,0.095,length(fract(p)-0.5));
		col += night*step(0.91,seed)*star*vec3(0.97,0.87,0.7)*smoothstep(0.04,0.23,h);
	}
	if (detail && h>0.035) {
		vec2 p = dir.xz/(h+0.035)*1.45 + vec2(0.014*drift,0.0);
		float clouds = noise2(p) + 0.32*noise2(p*2.8) + 0.14*noise2(p*6.2);
		float cover = smoothstep(0.90,1.04,clouds)*smoothstep(0.035,0.26,h);
		vec3 vapor = mix(mix(vec3(1.0,0.995,0.98),vec3(1.0,0.73,0.52),dusk),vec3(0.28,0.32,0.56),night);
		col = mix(col,vapor,cover*(0.75-0.55*night));
	}
	COLOR = col;
}
