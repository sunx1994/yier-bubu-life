extends "res://scripts/hq_view.gd"
## Same floor grid and actor logic, with a transparent wall pass over the drifting sky.
var horizon := GradientTexture2D.new()
var sky_mode := ""

func _init() -> void:
	super()
	art = "morning/office/"
	regions = preload("res://scripts/morning/office/regions.gd").ITEMS
	horizon.width = 16
	horizon.height = 512
	horizon.fill_to = Vector2(0,1)
	horizon.gradient = Gradient.new()

func clouds(c,at:Vector2,k:float,color:Color) -> void:
	c.local_frame(at,0,Vector2(k,k*.67))
	for p in [Vector3(-54,2,30),Vector3(-22,-11,47),Vector3(21,0,40),Vector3(56,6,26)]:
		c.draw_circle(Vector2(p.x,p.y),p.z,color,true,-1,true)
	c.box(Rect2(-93,9,185,23),11,color)
	c.local_frame()

func mill(c,at:Vector2,t:float) -> void:
	c.local_frame(at)
	c.draw_circle(Vector2(-17,-4),15,Color("7fbea6"),true,-1,true)
	c.draw_circle(Vector2(19,1),11,Color("87ceac"),true,-1,true)
	c.polygon([Vector2(-7,-25),Vector2(7,-25),Vector2(11,5),Vector2(-11,5)],Color("fff3d7"))
	c.polygon([Vector2(-11,-23),Vector2(0,-34),Vector2(11,-23)],Color("e59264"))
	c.box(Rect2(-4,-6,8,14),4,Color("b67b59"))
	c.box(Rect2(-33,4,66,9),4,Color("9cce8a"))
	for i in 4:
		c.local_frame(at+Vector2(0,-19),t*.48+i*PI*.5)
		c.draw_line(Vector2.ZERO,Vector2(0,-24),Color("b7825d"),2,true)
		c.box(Rect2(0,-24,6,16),1,Color("fff7dd"))
	c.local_frame()
	clouds(c,at+Vector2(0,20),.55,Color("f9ffff"))

func sky(c,t:float,pan:=0.) -> void:
	var rain:bool = c.life.flags.has("rain_day")
	var dusk:bool = c.life.minutes>=990
	var mode := "rain" if rain else ("dusk" if dusk else "day")
	if sky_mode!=mode:
		sky_mode=mode
		var tones := [Color("76c9f5"),Color("cff4fd"),Color("92d7e2")]
		if rain: tones = [Color("7598b7"),Color("d0dfe7"),Color("92aec4")]
		elif dusk: tones = [Color("ffab99"),Color("ffdeac"),Color("cba7be")]
		horizon.gradient.colors = PackedColorArray(tones)
		horizon.gradient.offsets = PackedFloat32Array([0.,.57,1.])
	c.draw_texture_rect(horizon,c.SCREEN,false)
	var pearl := Color("fcffff") if not rain else Color("e6eff5")
	if not rain:
		c.draw_texture_rect(c.shade_tex,Rect2(585+pan,-271,730,730),false,Color("fff3bc75"))
		c.draw_circle(Vector2(955+pan,128),39,Color("fff6d3"),true,-1,true)
	for i in 9:
		var x := fposmod(50+i*438.+t*(3+i%3)+pan,1580.)-150.
		clouds(c,Vector2(x,94+((i*177)%387)),.57+.213*(i%4),pearl.lerp(Color("a6e0f4"),.19))
	mill(c,Vector2(51+pan,322+sin(.82*t)*3.),t)
	for i in 2:
		for j in 9:
			var x := fposmod(138*j+74*i+(t*4+pan)*(1+i),1242.)-65.
			clouds(c,Vector2(x,501+i*109+55*sin(j*3.07+i*2.)),1.78+.37*(j%3),pearl.lerp(Color("bbdfea"),.36 if i==0 else .08))
	if rain:
		for i in 140:
			var p := Vector2(fposmod(i*439.-t*84.,1280.),fposmod(i*109.+t*461.,720.))
			c.draw_line(p,p+Vector2(-2,11),Color("ffffff95"),1.4,true)
	else:
		for i in 3:
			var p := Vector2(fposmod(t*23.+i*31.+pan+760.,1440.)-80.,82.+22*sin(t*.6+i))
			var h := 3.+sin(t*4.+i)*2.
			c.stroke([p+Vector2(-7,-h),p,p+Vector2(7,-h)],Color("427e927f"),1.6)

func backdrop(c) -> void:
	sky(c,c.elapsed)
	super.backdrop(c)
	# Gentle steam just above the espresso cup.
	for i in 3:
		var f := fposmod(c.elapsed*.65+i/3.,1.)
		var p := screen(Vector2(11.7,.98),1.31)+Vector2(4*sin(f*6),-24*f)
		c.draw_circle(p,2+f*3,Color(1.,1.,1.,.56*(1.-f)),true,-1,true)
