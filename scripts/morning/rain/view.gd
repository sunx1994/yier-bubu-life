extends RefCounted
## The umbrella pose and both walk cycles were baked together, in the original 2D rig.
const POSES := "morning/rain/"
const FOG := Color("39587838")

static func cloud(c,p:Vector2) -> void:
	c.disk(p,23,c.CREAM,Color.TRANSPARENT,0)
	for d in [Vector2(-9,-3),Vector2(1,-8),Vector2(9,-3)]:
		c.draw_circle(p+d,10.,Color("819cb8"),true,-1,true)
	for i in 3:
		var a := p+Vector2(-8+i*9,10)
		c.draw_line(a,a+Vector2(-3,6),Color("4998c3"),3.,true)

static func window(c) -> void:
	for corner in [Vector2(738,139),Vector2(986,159)]:
		if corner.x<800 and c.memories.print_image: continue
		for i in 20:
			var p:Vector2 = corner+Vector2(i*37%82,fposmod(i*17+c.elapsed*(34+i),45))
			c.draw_line(c.flat.camera*(p+Vector2(0,p.x*.065-corner.x*.065)),c.flat.camera*(p+Vector2(-2,8)),Color("e3f7ffaf"),1.25,true)

static func drops(c,scroll:float,feet:float,shade:Rect2,close:bool) -> void:
	var t:float = c.elapsed
	var shower:bool = close or c.life.flags.has("off")
	for i in (212 if shower else 116):
		var z := .62+float((i*13)%11)*.061
		var y := fposmod(i*238.12+t*578.*z,778.)-38.
		var x := fposmod(i*87.13+scroll*z-y*.212,1350.)-32.
		if shade.has_point(Vector2(x,y)): continue
		var len := z*(24. if close else 16.)
		c.draw_line(Vector2(x,y),Vector2(x-.212*len,y+len),Color(.84,.93,1.,(.54 if shower else .38)*z),1.38*z,true)
	for i in 22:
		var u := fposmod(t*1.37+i*.317,1.)
		var p := Vector2(fposmod(i*219.8+scroll,1350.)-32.,feet+5.+(i*61%148))
		c.local_frame(p,0,Vector2(1,.22))
		c.draw_arc(Vector2.ZERO,3.+u*15.,0,TAU,18,Color(.82,.93,1.,.6*(1.-u)),3.8,true)
	c.local_frame()

static func weather(c) -> void:
	c.draw_rect(c.SCREEN,FOG)
	var p:Vector2 = c.life.position-Vector2(c.camera_x,c.camera_y)
	var shield := Rect2()
	if c.has_canopy():
		var dx := 58 if c.breakfast.accompanied else 21
		shield = Rect2(p+Vector2((dx if c.facing_right else -dx)-132,-188),Vector2(264,192))
	drops(c,-c.camera_x,p.y,shield,false)

static func umbrella(c,p:Vector2,w:float,key:String,flip:=false,reflection:=false) -> void:
	var h := w*480./608.
	var r := Rect2(-w*.5,-h*.91,w,h)
	var size := Vector2(-1 if flip else 1,1)
	var image = c.tex(POSES+key)
	if reflection:
		c.local_frame(p,0,size*Vector2(1,-.24))
		c.draw_texture_rect(image,r,false,Color(.78,.88,1.,.14))
		c.local_frame()
		return
	c.shadow(p,w*.84,w*.112,.55)
	c.local_frame(p,0,size)
	c.draw_texture_rect(image,r,false)
	c.local_frame()

static func guide(c) -> void:
	var m := ceili(c.life.position.distance_to(c.SHELTER)/23.)
	c.box(Rect2(483,102,314,46),23,Color("193e54ef"),Color("c9edf4"),1,3)
	c.icon("cup",Vector2(510,125),.83)
	var status := "布布在等你" if c.shift.feet.distance_to(c.shift.CAFE)<2 else "布布在路上"
	c.text_at("松果咖啡  ·  %s  %d 米"%[status,m],Vector2(653,125),17,c.CREAM)

static func backdrop(c,street:bool) -> void:
	var z := 2.32 if street else 3.15
	var offset := Vector2(640,542)-Vector2(1620,334)*z if street else Vector2(640,537)-Vector2(455,329)*z
	c.lens = Transform2D(0.,Vector2.ONE*z,0.,offset)
	c.local_frame()
	if street: c.draw_texture_rect(c.tex("city/district_east"),Rect2(0,-1240,2880,2970),false)
	else: c.flat.backdrop(c,true)
	c.lens = Transform2D.IDENTITY
	c.local_frame()
	c.draw_rect(c.SCREEN,Color("24436d52") if street else Color("ffbd7725"))
	c.draw_texture_rect(c.shade_tex,Rect2(293,-166,906,850),false,Color("ffca8069"))

static func shelter(c) -> void:
	backdrop(c,true)
	var t:float = c.rain_age
	var meet:bool = c.rain_scene=="meet"
	var gap := 1. if meet else 1.-smoothstep(0.,.58,t)
	var anchor := Vector2(640,550)
	# During approach Yier's paws stay at the same point on the umbrella shaft.
	if gap>0:
		var bob := sin(gap*TAU)*5.
		var center := anchor-Vector2(69+139*gap,0)
		umbrella(c,center,655,"solo")
		var at := anchor+Vector2(95+138*gap,-absf(bob))
		c.shadow(at,212,49,.56)
		c.image_at("morning/blink" if c.blinking() else "morning/front",at,318,.936,false,-.038)
	else:
		umbrella(c,anchor,655,"lean" if t>1.05 else "stand")
		if t>1.05: c.icon("heart",Vector2(643,178+sin(t*4.)*4),1.+.14*sin(t*4.))
	drops(c,0.,550.,Rect2(224,221,823,330),true)

static func mug(c,p:Vector2,body:Color,flip:bool) -> void:
	c.shadow(p+Vector2(0,9),183,48,.46)
	c.local_frame(p,0,Vector2(-1 if flip else 1,1))
	c.draw_arc(Vector2(53,-39),24,-1.7,1.7,28,Color("ab7155"),15.,true)
	c.draw_arc(Vector2(53,-40),24,-1.7,1.7,28,body,10.,true)
	c.box(Rect2(-54,-72,108,82),26,body,Color("ae7c62"),2,3)
	c.local_frame(p-Vector2(0,69),0,Vector2(1,.36))
	c.disk(Vector2.ZERO,54,Color("fff5da"),Color("ad7858"),2.)
	c.disk(Vector2.ZERO,45,Color("ac6141"),Color("eaaf78"),3.)
	c.draw_arc(Vector2(0,4),37,.13,2.14,33,Color("ffe1b2"),4,true)
	c.local_frame()
	c.icon("heart",p-Vector2(0,23),.87)
	for j in 3:
		var u := fposmod(c.elapsed*.58+j*.36,1.)
		var a := p+Vector2(20*j-19+6*sin(7*u),-91-u*62)
		c.draw_arc(a,14,-1.3,1.1,16,Color(1,.98,.94,.83*sin(PI*u)),3.7,true)

static func scene(c) -> void:
	if c.rain_scene in ["meet","lean"]:
		shelter(c)
		return
	var t:float = c.rain_age
	if c.rain_scene=="towel":
		backdrop(c,false)
		c.shadow(Vector2(647,541),498,77,.52)
		var k := clampi(roundi(10.*smoothstep(.08,1.3,t)-2.8*maxf(0.,sin((t-1.3)*5.))*smoothstep(1.3,1.46,t)),0,10)
		c.draw_texture_rect(c.tex(POSES+"wipe"+str(k)),Rect2(340,136,600,468),false)
		if t>1.32: c.icon("heart",Vector2(641,160+sin(t*4.)*4.),1.13)
	else:
		# Same two chairs and foreground occlusion as the regular dinner.
		var z := 3.65
		var offset := Vector2(640,360)-Vector2(290,269)*z
		c.lens = Transform2D(0.,Vector2.ONE*z,0.,offset)
		c.local_frame()
		c.flat.backdrop(c,true)
		var u := smoothstep(.04,.86,t)*(1.-smoothstep(1.98,2.81,t)) if c.rain_scene=="toast" else 0.
		for i in 2:
			var nod := sin(3*c.elapsed+i*1.3)
			var feet := Vector2(209,304) if i==0 else Vector2(371,312)
			var side := 1. if i==0 else -1.
			feet.x += side*16.*u
			c.shadow(feet,75,18,.34)
			var key := "morning/breakfast/"+("bubu" if i==0 else "yier")+str(roundi(3*u))
			c.image_at(key,feet+Vector2(0,nod),c.flat.FRAME,.936,false,.017*nod+.065*side*u,Color("ffe7ce"))
		var table:Array = c.flat.Mask.ITEMS[0]
		var crop := Rect2(239,254,103,70)
		c.draw_texture_rect_region(c.tex("flat/night_front"),crop,Rect2(table[1]+crop.position*c.flat.ATLAS_SCALE-table[0].position,crop.size*c.flat.ATLAS_SCALE))
		c.lens = Transform2D.IDENTITY
		c.local_frame()
		for i in 2:
			var p := Vector2(640+(1 if i else -1)*lerpf(106.,54.,u),439.+i*8.-54.*u-10.*sin(PI*u))
			mug(c,p,Color("a0e0ce" if i==0 else "ffc783"),i==0)
		if t>.79: c.icon("heart",Vector2(640,250+sin(3*t)*4),1.27)

static func controls(c) -> void:
	var line:String
	var title:String
	match c.rain_scene:
		"meet":
			line = "布布：我一眼就认出这把小黄伞啦。" if c.life.flags.rain_umbrella=="home" else "一二：借到一把大伞，刚好够我们两个。"
			title = "往布布那边撑"
		"lean":
			line = "布布：你也往里靠一点嘛。"
			title = "一起回家"
		"towel":
			line = "布布：别动，脸颊上还有一滴。" if c.rain_age<2.24 else "一二：还好，有只小熊帮我擦干啦。"
			title = "喝杯热的"
		"tea":
			line = "一二：听，雨点敲在窗上，叮叮咚咚的。"
			title = "碰个杯"
		"toast":
			line = "布布：敬今天来接我的小熊。"
			title = "去歇会儿"
	c.paper(Rect2(160,599,960,91),28)
	c.text_at(line,Vector2(498,643),24)
	c.cta(Rect2(843,611,258,62),title,c.next_rain(),"E",false,22)
	c.chip(Vector2(1167,55),"rain_exit",{"meet":"在家见","lean":"手动走"}.get(c.rain_scene,"先歇会儿"),"close",false,false)
