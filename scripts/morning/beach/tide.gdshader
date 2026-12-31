shader_type spatial;
render_mode cull_disabled;
uniform float clock;
uniform float crest;
varying vec2 p;

void vertex() {
	p = VERTEX.xz;
	VERTEX.y -= .97*smoothstep(3.,8.,-p.y);
}
float hash(vec2 q) {
	vec3 v = fract(q.xyx * vec3(.1031,.1030,.0973));
	v += dot(v,v.yzx+33.33);
	return fract((v.x+v.y)*v.z);
}
void fragment() {
	float edge = crest+.25*sin(.96*p.x+clock)+.08*cos(3.7*p.x-clock*1.2);
	float depth = edge-p.y;
	float sand = hash(floor(p*32.));
	vec3 shore = mix(vec3(.99,.66,.335), vec3(1.,.83,.53), .46+.055*sin(5.*p.y+sin(1.3*p.x))+.23*sand);
	shore = mix(shore, vec3(.78,.549,.325), smoothstep(-1.4,-1.27,depth)*.55);
	float r = p.y*9.-clock*3. + 1.6*sin(p.x*1.9+clock*.51)+.9*sin(p.y*4.+p.x*5.+clock);
	float shine = sin(r)*.54 + .46*sin(p.y*18. + 1.9*sin(p.x*3.6-clock)+clock);
	vec3 sea = mix(vec3(.168,.845,.749),vec3(.033,.466,.684),smoothstep(.13,6.,depth));
	sea = mix(sea,vec3(.044,.324,.55),smoothstep(7.,35.,depth));
	sea += .049*shine + .41*smoothstep(.82,.97,shine);
	float foam = 1.-smoothstep(.06,.18,abs(depth-.065)+.083*shine);
	foam += .54*smoothstep(.7,.95,shine)*(1.-smoothstep(0.,1.1,depth));
	vec3 c = mix(shore,sea,smoothstep(-.035,.35,depth));
	c = mix(c,vec3(.96,1.,1.),min(1.,foam));
	ALBEDO = c;
	ROUGHNESS = .91;
	EMISSION = c*.09;
}
