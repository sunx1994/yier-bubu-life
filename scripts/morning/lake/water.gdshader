shader_type spatial;
render_mode unshaded;
uniform float drift;
uniform float dusk;
uniform vec2 hull;
uniform vec3 flock[3];
varying vec2 p;
void vertex(){
	p=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment(){
	float t=drift;
	float r=sin(p.x*2.6+p.y*5.2+t)*.33+sin(p.x*3.2-p.y*7.3+t)*.25;
	r+=sin(15.*p.y+2.2*sin(p.x*3.+p.y*4.)+2.7*t)*.26;
	float g=1.-abs(dot(NORMAL,VIEW));
	vec3 col=mix(vec3(.043,.49,.52), vec3(.29,.68,.88),g+.14*r);
	col=mix(col,mix(vec3(.12,.22,.36),vec3(.91,.44,.32),g*.9+.12*r),dusk);
	float path=exp(-.14*pow(abs(p.x-hull.x-3.3+r*.68),2.));
	col+=mix(vec3(.42,.81,.95),vec3(1.,.73,.4),dusk)*(smoothstep(.67,.8,r)+path*(.08+.13*r));
	// Soft contact and broken colour from the hull and three birds.
	vec2 d=p-hull;
	float q=length((d+vec2(.05,.17*r))*vec2(.36,.52));
	col*=.61+.39*smoothstep(.91,1.31,q);
	col=mix(col,vec3(.035,.34,.37),.46*(1.-smoothstep(1.,1.46,q))*(1.-r));
	for(int i=0;i<3;i++){
		float e=length((p-flock[i].xy)*vec2(.96,1.26)+vec2(.08,.1*r));
		col=mix(col,vec3(.095,.31,.33),.58*(1.-smoothstep(.17,.68,e))*flock[i].z);
	}
	ALBEDO=col;
}
