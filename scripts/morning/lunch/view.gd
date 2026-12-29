extends RefCounted
## The same six transparent layers are used at home, in the office and on the phone.
const Box = preload("res://scripts/morning/lunch/box.gd")

static func backdrop(c,kitchen:bool) -> void:
	var base := "flat/day" if kitchen else "hq/office"
	var focus := Vector2(344,187) if kitchen else Vector2(779,206)
	c.lens = Transform2D(0.,Vector2.ONE*3.25,0.,Vector2(640,352)-focus*3.25)
	c.local_frame()
	c.draw_texture_rect(c.tex(base),c.SCREEN,false)
	c.lens = Transform2D.IDENTITY
	c.local_frame()
	c.draw_rect(c.SCREEN,Color("68392c26"))

static func counter(c) -> void:
	c.box(Rect2(-64,340,1408,436),30,Color("dc9359"),Color("ae6a41"),4)
	c.box(Rect2(-64,333,1408,414),30,Color("f1bf89"),Color("ffdfa7"),5)
	for i in 7:
		var y := 353+i*62
		c.draw_line(Vector2.ZERO+Vector2(0,y),Vector2(1280,y+35),Color("b76f3533"),2.,true)
		c.draw_line(Vector2(0,y+3),Vector2(1280,y+38),Color("fff2cc94"),1.6,true)
	# Gingham mat and stitched edge.
	c.local_frame(Vector2(635,546),-.025)
	c.box(Rect2(-559,-174,1118,414),46,Color("a8563844"))
	c.box(Rect2(-559,-182,1118,414),42,Color("fff5d9"),Color("ce9268"),2)
	for i in 23: c.draw_rect(Rect2(i*47-530,-180,23,412),Color("f19e8444"))
	for i in 9: c.draw_rect(Rect2(-557,i*47-147,1114,23),Color("f19e8444"))
	c.box(Rect2(-547,-172,1094,414),35,Color.TRANSPARENT,Color("e59471"),2)
	c.local_frame()

static func actor(c,brown:bool,x:float,bite:float) -> void:
	var name := "bubu" if brown else "yier"
	var nod := sin(2.7*c.elapsed)
	c.shadow(Vector2(x,357),403,100,.43)
	c.image_at("morning/breakfast/"+name+str(roundi(9*bite)),Vector2(x,395+nod*3+7*bite),380,.936,false,.018*nod)

static func scene(c) -> void:
	var making:bool = c.bento=="packing"
	var t:float = c.age
	var eating:bool = c.bento=="eating"
	var b := Box.today(c.life)
	var dish:String = c.dish if making else b.dish
	backdrop(c,making)
	var bite := pow(.5-.5*cos(4.7*t),1.35) if eating else 0.
	if making: actor(c,true,322 if not c.helping else 234,smoothstep(.4,.97,t)*(1.-smoothstep(1.2,1.7,t))*.48)
	if not making or c.helping: actor(c,false,1044 if making else 1002,bite)
	counter(c)
	var p := Vector2(772 if not c.helping else 640,423) if making else Vector2(439,386)
	var width := (564. if c.helping else 620.) if making else 706.
	if eating:
		var u := smoothstep(0.,.58,t)
		p += Vector2(170,29)*u
		width -= 139.*u
	c.shadow(p+Vector2(-12,81),width*1.15,width*.58,.68)
	if making:
		Box.picture(c,"tray",p,width)
		for i in 2:
			var u := smoothstep(.41+1.12*i,1.03+1.12*i,t)
			if u>0: Box.picture(c,dish+"_bear" if i==0 else dish,p-Vector2(0,88*(1.-u)),width,0,u)
		var close := smoothstep(3.02,3.86,t)
		if close>0: Box.picture(c,"closed",p+Vector2(47,-147)*(1.-close),width,.07*(1.-close),close)
		if t>3.6: c.icon("heart",p-Vector2(0,193+27*sin((t-3.6)*2.4)),1.25)
		if t>2.03 and t<3.58:
			var u := smoothstep(2.03,2.82,t)
			var card := Vector2(306 if c.helping else 397,295).lerp(p+Vector2(-94,4),u)-Vector2(0,69*sin(u*PI))
			c.local_frame(card,-.28+.37*u)
			c.box(Rect2(-58,-39,116,78),6,Color("fff4cf"),Color("d49c69"),2,3)
			for i in 3: c.draw_line(Vector2(-39,i*12-19),Vector2(12,i*12-19),Color("8cb8a9"),3.,true)
			c.local_frame()
			c.icon("heart",card+Vector2(27,12),1.)
		return
	var opening:bool = c.bento=="opening"
	var u := smoothstep(.03,.91,t) if opening else (0. if c.bento=="closed" else 1.)
	if u>.0:
		Box.picture(c,dish,p,width)
		if dish=="egg":
			for j in 4:
				var v := fmod(c.elapsed*.65+j*.29,1.)
				var pt := p+Vector2(74+j*39+9*sin(v*6.),-134-87*v)
				c.draw_arc(pt,11.+v*6.,-2.,.53,14,Color(1,1,.98,.73*sin(v*PI)*u),4.,true)
	if u<1.:
		Box.picture(c,"closed",p-Vector2(667*u,147*sin(PI*u)+233*u),width*(1.+.04*sin(PI*u)),-.22*u,1.-smoothstep(.6,1.,u))
	if eating:
		var to_mouth := Vector2(934,239)
		var piece := (p+Vector2(126,14)).lerp(to_mouth,bite)+Vector2(0,-55*sin(PI*bite))
		c.stroke([piece,Vector2(943,295)],Color("904c2d"),9)
		c.stroke([piece-Vector2(0,3),Vector2(943,292)],Color("ffc478"),4)
		c.disk(piece,19,Color("f8c785"),Color("ab633d"),2)
		if fmod(t*4.7,TAU)<3.:
			c.disk(piece-Vector2(0,5),16,Color("fff3cb"),Color("e1a75a"),1)
			c.disk(piece-Vector2(2,10),10,Color("ffab27" if dish=="egg" else "f26c61"),Color.TRANSPARENT)
		if t>1.: c.icon("heart",Vector2(792,126+7*sin(t*4)),1.3)
	elif c.bento=="open" or opening:
		var slide := smoothstep(.68,1.18,t) if opening else 1.
		letter(c,b,slide)
	if c.flash>0.: c.draw_rect(c.SCREEN,Color(1.,.98,.89,.76*c.flash/.42))

static func letter(c,b:Dictionary,u:float) -> void:
	var lines := Box.letter(b)
	c.local_frame(Vector2(993+520*(1.-u),456),.046)
	c.box(Rect2(-202,-102,404,222),9,Color("99582d4f"))
	c.box(Rect2(-202,-110,404,220),8,Color("fff8df"),Color("d5a476"),2)
	for j in 3: c.draw_line(Vector2(-172,-14+43*j),Vector2(172,-14+43*j),Color("d4ddc7"),1.8,true)
	for j in 2: c.box(Rect2(-154+273*j,-125,72,31),2,Color("80bbaeab"))
	c.text_at("给一二",Vector2(-163,-74),23,c.TEAL,0)
	c.text_at(lines[0],Vector2(-163,-34),22,c.INK,0)
	c.text_at(lines[1],Vector2(-163,9),22,c.INK,0)
	c.text_at("布布",Vector2(92,77),22,c.TEAL)
	c.local_frame()
	c.icon("heart",Vector2(1131+520*(1.-u),538),.94)

static func controls(c) -> void:
	var mode:String = c.bento
	if mode in ["choose","help"]:
		var select:bool = mode=="choose"
		c.paper(Rect2(178,434,924,252),31)
		c.flat.portrait(c,true,Vector2(261,515),47)
		c.text_at("布布",Vector2(261,580),19,c.TEAL)
		c.text_at("一二，今天想带哪一盒去上班？" if select else "我来装盒，好不好？",Vector2(671,492),27)
		c.text_at("家里有现成的食材，装好一盒要 10 分钟。" if select else "我还想偷偷放一张小纸条，午休再打开看。",Vector2(671,545),20,c.TEAL)
		c.cta(Rect2(210,598,268,60),"煎蛋饭团" if select else "交给布布","bento_egg" if select else "bento_solo","1",false,22)
		c.cta(Rect2(503,598,268,60),"草莓吐司" if select else "一起装盒","bento_toast" if select else "bento_both","2",true,22)
		c.cta(Rect2(796,598,268,60),"今天先不了","bento_cancel","",true,20)
		return
	if mode=="walking":
		c.flat.banner(c,"布布","我去厨房装便当啦。","food")
	elif mode=="packing":
		var line := "先把小熊放好。"
		if c.age>1.4: line = "再放几颗你爱吃的草莓。" if c.dish=="toast" else "加个太阳蛋，给你打打气。"
		if c.age>2.77: line = "嘘，小纸条藏进去了。"
		if c.age>3.89: line = "好啦，放进你的包里。"
		c.flat.banner(c,"布布",line,"heart")
	elif mode=="closed":
		c.flat.banner(c,"午休","包里多了一只小熊，打开看看？","food")
		c.hit(Rect2(108,155,648,438),"bento_open")
		c.cta(Rect2(819,428,337,70),"打开布布的便当","bento_open","E")
	elif mode=="open":
		var b := Box.today(c.life)
		c.flat.banner(c,"午休",Box.MENU[b.dish]+"   ·   布布做的便当","heart")
		c.cta(Rect2(887,606,292,70),"开动啦","bento_eat","E")
		if not b.photo:
			c.cta(Rect2(513,606,343,70),"拍给布布看","bento_snap","C",true)
		else:
			c.paper(Rect2(513,610,343,62),23)
			c.text_at("照片已经发给布布啦",Vector2(684,641),20,c.TEAL)
	elif mode=="eating":
		c.flat.banner(c,"一二","嗯，连小熊的耳朵都好吃。","heart")
	if mode in ["walking","packing","closed","open"]:
		c.chip(Vector2(229,641),"bento_cancel","等会儿再吃" if mode in ["closed","open"] else "取消","close",false,false)
