shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
uniform float drift;
uniform float dusk;
uniform float night;
uniform float sun_height;
varying vec2 p;

void vertex() {
	p = VERTEX.xy;
}
float stars(vec2 v) {
	vec3 q = fract(v.xyx*vec3(.106,.113,.098));
	q += dot(q,q.yzx+31.);
	return fract((q.x+q.y)*q.z);
}
void fragment() {
	float h = p.y;
	vec2 disk = vec2(12.7,sun_height);
	float r = length(p-disk);
	vec3 horizon = mix(vec3(1.,.86,.57),vec3(1.,.38,.165),dusk);
	vec3 sky = mix(vec3(.22,.66,.96),vec3(.41,.12,.32),dusk);
	vec3 col = mix(horizon,sky,smoothstep(0.,15.,h));
	float clouds = sin(.31*p.x+.14*drift+sin(h*2.))+.53*sin(.75*p.x+.24*drift+h);
	col = mix(col,vec3(1.,.82,.63),.43*smoothstep(.74,1.29,clouds)*smoothstep(1.,8.,h));
	col += vec3(.59,.31,.086)*exp(-r*.21);
	col = mix(col,vec3(1.67,1.32,.73),1.-smoothstep(2.04,2.13,r));
	vec2 q = p*.83;
	float star = step(.93,stars(floor(q)))*(1.-smoothstep(.013,.074,length(fract(q)-.5)));
	col = mix(col,mix(vec3(.145,.119,.3),vec3(.027,.049,.16),smoothstep(0.,11.,h))+star,night);
	float shore = (1.+.52*sin(.29*p.x)+.21*cos(.82*p.x)+.083*sin(1.51*p.x))*smoothstep(4.,12.,abs(p.x-10.));
	if (h<shore) col = mix(mix(vec3(.21,.46,.52),vec3(.38,.19,.28),dusk),vec3(.03,.046,.1),night);
	if (h<0.) {
		float ripple = sin(h*9.+drift*1.17+sin(p.x*1.22+h*2.))+sin(h*16.-drift*1.7+cos(p.x*2.51+h*4.2));
		vec3 sea = mix(vec3(.034,.48,.62),vec3(.45,.13,.23),dusk);
		sea = mix(sea,horizon,.47*exp(h*.19))+.035*ripple;
		float lane = abs(p.x-disk.x+ripple*1.48);
		sea += vec3(.89,.54,.18)*(1.-smoothstep(1.,3.7-h*.21,lane))*(.47+.53*sin(ripple*2.+h*4.));
		sea += .32*smoothstep(1.82,1.96,ripple);
		col = mix(sea,vec3(.025,.057,.15)+.013*ripple,night);
	}
	ALBEDO = col;
}
