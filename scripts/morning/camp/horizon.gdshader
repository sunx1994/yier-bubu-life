shader_type spatial;
render_mode unshaded, fog_disabled, cull_disabled;
uniform float night;
uniform float dawn;
uniform float clock;
uniform float wish;
varying vec2 p;
void vertex(){p=VERTEX.xy;}
float seed(vec2 v){return fract(sin(dot(v,vec2(53.13,14.89)))*19833.4);}
void fragment(){
	float y=p.y;
	vec2 sun=vec2(6.3,mix(4.2,-2.5,night)+dawn*2.5);
	float d=length(p-sun);
	float h=smoothstep(0.,14.,y);
	vec3 day=mix(vec3(1.,.69,.41),vec3(.37,.69,.98),h);
	day=mix(day,vec3(.98,.41,.34),exp(-abs(y-4.)*.24)*.43);
	day+=vec3(.8,.39,.11)*exp(-d*.14)+vec3(1.,.91,.6)*(1.-smoothstep(2.12,2.23,d));
	vec3 dark=mix(vec3(.45,.27,.52),vec3(.045,.079,.23),smoothstep(-2.,11.,y));
	dark+=vec3(.06,.15,.19)*exp(-abs(p.x-y*1.65+15.+sin(y*.65))*.22);
	for(int i=0;i<2;i++){
		vec2 v=p*(i==0?.68:1.53);
		float r=seed(floor(v));
		vec2 a=abs(fract(v)-.5);
		float star=(1.-smoothstep(.005,i==0?.067:.04,length(a)));
		if(r>.96){star+=.6*(1.-smoothstep(0.,.016,min(a.x,a.y)))*(1.-smoothstep(.01,.19,max(a.x,a.y)));}
		dark+=step(.68,r)*star*(.8+.35*sin(r*54.+clock*2.7))*vec3(.96,.91,.82);
	}
	vec2 moon=p-vec2(-9.,9.7);
	dark+=vec3(.99,.89,.66)*(1.-smoothstep(1.42,1.53,length(moon)))*smoothstep(1.48,1.57,length(moon-vec2(.59,.51)));
	float t=mod(wish,4.);
	vec2 streak=p-vec2(14.-11.*t,15.-4.3*t);
	dark+=step(.01,wish)*(1.-smoothstep(.7,2.1,t))*smoothstep(-.09,.03,streak.x)*exp(-abs(streak.y-.391*streak.x)*18.-abs(streak.x)*.33)*vec3(1.3,1.1,.91);
	vec3 col=mix(day,dark,night);
	float hill=.64+.62*sin(p.x*.34)+.19*sin(1.28*p.x)+.08*sin(4.*p.x);
	if(y<hill) col=mix(vec3(.37,.37,.58),vec3(.085,.1,.23),night);
	if(y<hill*.55+.32*cos(.55*p.x)) col=mix(vec3(.18,.42,.44),vec3(.04,.07,.14),night);
	if(y<0.){
		float f=sin(11.*y+clock+sin(p.x*1.4))+sin(16.*y-clock+sin(.8*p.x));
		vec3 lake=mix(vec3(.08,.49,.66),vec3(.99,.6,.39),exp(.18*y));
		col=mix(lake,vec3(.072,.133,.31),night)+.019*f;
		col+=vec3(1.,.77,.44)*(.66-.36*night)*smoothstep(.24,1.56,f)*exp(-abs(p.x-mix(6.3,-9.,night)+f)*.25);
	}
	ALBEDO=col;
}
