extends RefCounted
const Pendant = preload("res://scripts/morning/clawmachine/session.gd")
const SetData = preload("res://scripts/morning/hobbies/collection.gd")

# A small freestanding display on the existing sideboard, outside navigation.
static func draw(c,night:bool) -> void:
	var d := SetData.read(c.life)
	var charm:int = Pendant.read(c.life).hang
	if not d.items and charm<0: return
	var at := Vector2(723,210) if not c.memories.print_image else Vector2(695,264)
	var shade := Color("d2af97") if night else Color.WHITE
	c.local_frame(at,.056)
	c.shadow(Vector2(1,6),126,10,.34)
	# 暖木与奶油双层小陈列台（保持原尺寸不占书架/老相框热区）
	c.box(Rect2(-61,-4,122,11),5,Color("bc7141")*shade,Color("794526"),1)
	c.box(Rect2(-61,-8,122,10),5,Color("ffdc9c")*shade,Color("d19a61"),.6)
	if d.owned.min()>0 and d.lit:
		for j in 9:
			var lp := Vector2(13*j-52,3)
			c.disk(lp,4.2,Color(1.,.95,.62,.28),Color(0,0,0,0),0.)
			c.disk(lp,2.1,Color("fff7b3"),Color("fcaf5a"),.5)
	for i in 3:
		if not (d.items & (1<<i)): continue
		var slot := i-1
		if i==d.center: slot = 0
		elif i==1 and d.center>=0: slot = d.center-1
		var p := Vector2(37*slot,-20)
		# 迷你陶瓷底座与彩色色环
		c.box(Rect2(p+Vector2(-15,10),Vector2(30,7)),3,Color("ffefc9")*shade,Color("9d6847"),1)
		c.draw_line(p+Vector2(-13,13.5),p+Vector2(13,13.5),Color(["218e87","e75962","548bb8"][i])*shade,2,true)
		# 小脚丫 + 软萌圆身 + 浅奶油肚皮 + 腮红
		for x in [-5,5]:
			c.disk(p+Vector2(x,10.5),3.2,Color("fa862b")*shade,Color("b75a1a"),.5)
		c.disk(p,14,Color(["ffce47","ffe39d","ffeba2"][i])*shade,Color("bd8347"),1)
		c.disk(p+Vector2(0,5),7.5,Color("fff5cf")*shade,Color(0,0,0,0),0.)
		for x in [-8,8]:
			c.disk(p+Vector2(x,2),2.4,Color("ff8b70")*shade,Color(0,0,0,0),0.)
		# 眼睛与小嘴
		if i != 2:
			for x in [-4.8,4.8]:
				c.disk(p+Vector2(x,-1.5),2.,c.INK,c.INK,.1)
				c.disk(p+Vector2(x-.6,-2.1),.7,Color("fffdf2"),Color(0,0,0,0),0.)
		else:
			for x in [-4.8,4.8]:
				c.draw_line(p+Vector2(x-2.4,-1.),p+Vector2(x,-2.3),c.INK,1.4,true)
				c.draw_line(p+Vector2(x,-2.3),p+Vector2(x+2.4,-1.),c.INK,1.4,true)
		c.disk(p+Vector2(0,1.6),2.5,Color("fc8524")*shade,Color("d96518"),.3)
		if i == 0:
			# 麦霸鸡：头顶呆毛 + 红领结 + 翅膀握小粉话筒
			c.draw_line(p+Vector2(0,-13),p+Vector2(-2,-19),Color("f5a72c")*shade,2.2,true)
			c.draw_line(p+Vector2(0,-13),p+Vector2(3,-18),Color("f5a72c")*shade,2.,true)
			for x in [-3.2,3.2]: c.disk(p+Vector2(x,5.8),2.2,Color("e23b4b")*shade,Color(0,0,0,0),0.)
			c.disk(p+Vector2(0,5.8),1.4,Color("ffb052")*shade,Color(0,0,0,0),0.)
			c.draw_line(p+Vector2(10,8),p+Vector2(16,-1),Color("9a2b61")*shade,3.,true)
			c.disk(p+Vector2(16,-1.5),4.2,Color("ff6d94")*shade,Color("b24666"),.8)
			c.disk(p+Vector2(15,-2.6),1.3,Color("ffd4e2"),Color(0,0,0,0),0.)
		elif i == 1:
			# 草莓鸡：红草莓帽带黄籽 + 翠绿萼叶 + 怀抱小红草莓
			c.box(Rect2(p+Vector2(-13,-18),Vector2(26,12)),6,Color("ee3f49")*shade,Color("a62830"),.7)
			for sx in [-8,0,8]: c.disk(p+Vector2(sx,-11.5),1.1,Color("ffeba8")*shade,Color(0,0,0,0),0.)
			for lx in [-5,0,5]: c.disk(p+Vector2(lx,-18.5),2.8,Color("5ea43d")*shade,Color(0,0,0,0),0.)
			c.disk(p+Vector2(0,7.5),4.6,Color("f03c48")*shade,Color("a62830"),.6)
			c.disk(p+Vector2(0,3.6),2.1,Color("5aa13c")*shade,Color(0,0,0,0),0.)
		else:
			# 睡帽鸡：蓝条纹尖睡帽 + 暖白大毛球 + 怀抱暖金月牙枕
			c.box(Rect2(p+Vector2(-13,-17),Vector2(26,11)),5,Color("72b4e5")*shade,Color("4c84b0"),.7)
			c.box(Rect2(p+Vector2(-14,-8),Vector2(28,4)),2,Color("f3fbff")*shade)
			c.disk(p+Vector2(-13,-15),4.5,Color("fff9f0")*shade,Color("cfc7bc"),.6)
			c.disk(p+Vector2(0,7.2),4.5,Color("ffd875")*shade,Color("c79b3e"),.6)
	if charm>=0:
		var x := 48 if d.items else 0
		var col := Color(["218e87","e75962","548bb8"][charm])*shade
		c.draw_line(Vector2(x,3),Vector2(x,19),col,3,true)
		c.disk(Vector2(x,4),3.,Color("ffdd85"),c.INK,.6)
		c.disk(Vector2(x,23),11.,Color("ffe081")*shade,Color("a5683a"),1.)
		c.box(Rect2(x-9,11,18,5),2,col)
		for dx in [-4,4]: c.disk(Vector2(x+dx,22),1.75,c.INK,c.INK,.1)
		c.disk(Vector2(x,25),2.3,Color("f98d35"),Color("d87629"),.5)
	c.local_frame()

static func hit(c,view) -> void:
	if not SetData.read(c.life).items and Pendant.read(c.life).hang<0: return
	var at := Vector2(723,210) if not c.memories.print_image else Vector2(695,264)
	var r:Rect2 = view.camera*Rect2(at-Vector2(61,40),Vector2(122,74 if Pendant.read(c.life).hang>=0 else 48))
	if c.hit(r,"studio_shelf"):
		c.box(Rect2(r.get_center()-Vector2(61,56),Vector2(122,30)),15,Color("205250"))
		c.text_at("看看小鸡",r.get_center()-Vector2(0,41),16,c.CREAM)
