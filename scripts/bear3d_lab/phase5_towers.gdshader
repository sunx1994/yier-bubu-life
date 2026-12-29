shader_type spatial;
render_mode unshaded, fog_disabled;
uniform float dusk = 0.0;
uniform float night = 0.0;
uniform bool detail = true;
varying vec4 facade;
varying float wall;
varying float axis;
varying float elevation;
void vertex() {
	facade = INSTANCE_CUSTOM;
	wall = 1.0-abs(NORMAL.y);
	axis = abs(NORMAL.x);
	elevation = VERTEX.y + 0.5;
}
void fragment() {
	float style = facade.z;
	float haze = facade.w;
	vec3 stone = mix(vec3(0.29,0.47,0.66),vec3(0.66,0.77,0.82),style);
	stone = mix(stone,mix(vec3(0.31,0.195,0.362),vec3(0.68,0.391,0.368),style),dusk);
	stone = mix(stone,vec3(0.038,0.066,0.153)+style*vec3(0.06,0.06,0.09),night);
	vec3 col = stone*(0.83+0.17*axis+0.12*elevation);
	// BoxMesh packs its six faces into a 3 x 2 UV atlas.
	vec2 grid = UV*facade.xy*vec2(3.0,2.0);
	vec2 square = abs(fract(grid)-0.5);
	float rnd = fract(sin(dot(floor(grid),vec2(37.81,73.61))+style*93.7)*779.1);
	float width = detail ? 0.285 : 0.26;
	vec2 aa = max(fwidth(grid)*0.56,vec2(0.015));
	vec2 panes = 1.0-smoothstep(vec2(width,0.28)-aa,vec2(width,0.28)+aa,square);
	float window = panes.x*panes.y*wall;
	float lit = smoothstep(0.94,1.01,rnd+0.18*dusk+0.31*night);
	vec3 glow = mix(vec3(1.0,0.79,0.44),vec3(0.6,0.855,1.0),step(0.77,rnd));
	col = mix(col,stone*0.74+vec3(0.09,0.12,0.155),window);
	col = mix(col,glow,window*lit*(0.65*dusk+0.11*night)*(0.68+0.32*style));
	float trim = smoothstep(0.976,0.989,elevation)*wall;
	col = mix(col,mix(vec3(1.0,0.58,0.28),vec3(0.35,0.86,0.98),style),trim*(0.27*dusk+0.35*night));
	vec3 air = mix(mix(vec3(0.80,0.90,0.97),vec3(1.0,0.60,0.47),dusk),vec3(0.13,0.18,0.36),night);
	ALBEDO = mix(col,air,haze*(1.0-0.45*night));
}
