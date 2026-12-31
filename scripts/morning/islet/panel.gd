extends RefCounted
const Book = preload("res://scripts/morning/islet/passport.gd")
const INK := Color("174655")
const GOLD := Color("ffcc73")
const MINT := Color("8aeddb")

static func draw(c,t) -> void:
	c.paper(Rect2(24,604,976,90),28)
	var walk:bool = t.scene=="walk"
	var fish:bool = t.scene=="reef"
	var title:String = "云朵岛" if walk else Book.STOPS[t.AREAS.find(t.scene)]
	c.box(Rect2(24,20,238,51),25,INK,c.CREAM,2,3)
	c.text_at(title,Vector2(99,45),20,GOLD)
	c.text_at(c.life.clock(),Vector2(206,45),20,c.CREAM)
	c.cta(Rect2(901,20,179,48),"手册  %d/3"%t.marks,"isle_book","O",true,17)
	c.cta(Rect2(1090,20,164,48),"回观景台" if walk else "回栈道","isle_back","K",true,17)
	var line := ""
	var hint := ""
	var action := ""
	var busy := ""
	if walk:
		for i in 3:
			c.cta(Rect2(351+i*154,20,146,48),Book.STOPS[i],"isle_"+Book.NUM[i],str(i+1),i!=t.closest(),18)
		var id:int = t.closest()
		line = ["布布    我想尝尝你选的口味。","一二    船底是透明的，想不想去看鱼？","布布    灯塔能跟海上的船说话呢。"][id]
		hint = "方向键或点地面散步   ·   1 / 2 / 3 带路"
		if t.goal!=Vector2.INF:
			busy = "一起散步"
			hint = "前往"+Book.STOPS[t.auto_stop]+"   ·   方向键可接手" if t.auto_stop>=0 else "慢慢走，布布跟着你"
		else: action = ["去冰铺","坐玻璃船","上灯塔"][id] if t.beside() else "走到"+Book.STOPS[id]
		c.cta(Rect2(689,624,146,49),"松手" if t.hand else "牵手","isle_hold","H",not t.hand,18)
	elif t.scene=="ice":
		if t.portions<2:
			line = "一二    给自己挑个口味吧。" if t.portions==0 else "布布    帮我也选一个吧！"
			hint = "双人机票附赠两支甜筒"
			for i in 3: c.cta(Rect2(461+i*124,624,115,49),Book.TASTES[i],"isle_"+Book.NUM[i],str(i+1),true,17)
			busy = "一二的甜筒" if not t.portions else "布布的甜筒"
			if t.portions==1: c.cta(Rect2(714,533,122,45),"重挑","isle_view","V",true,17)
		else:
			line = "布布    你的那支，好像更甜一点。" if t.exchanged else "一二    要不要交换一下？"
			hint = "一二的%s    ·    布布的%s"%[Book.TASTES[t.orders[int(t.flipped)]],Book.TASTES[t.orders[1-int(t.flipped)]]]
			if t.share>=0.: busy = "交换中"
			else:
				action = "换回来" if t.flipped else "交换甜筒"
				if not t.exchanged: c.cta(Rect2(676,624,156,49),"重新挑","isle_view","V",true,18)
	elif fish:
		if t.watching:
			line = "布布    快看，是"+Book.FISH[t.species]+"！" if t.in_frame() else "一二    等它游到正中间。"
			hint = "观察记录   %d / 3    ·    每一轮都会再来"%t.found
			if t.pause>0.: busy = "看到了！"
			elif t.in_frame(): action = "记下它"
			else: busy = "等它靠近"
			c.box(Rect2(414,20,452,51),25,INK,c.CREAM,2,3)
			c.draw_line(Vector2(454,46),Vector2(826,46),Color("749fa1"),7.,true)
			c.draw_line(Vector2(575,46),Vector2(705,46),MINT,11.,true)
			c.draw_circle(Vector2(454+372*t.swim/t.SWIM,46),10.,GOLD)
			c.cta(Rect2(683,624,152,49),"看双熊","isle_view","V",true,18)
		else:
			line = "布布    快趴过来，看脚下！"
			hint = "透过玻璃找小丑鱼、海龟和蝠鲼"
			action = "看船底"
	else:
		if c.life.minutes<t.SUNSET:
			line = "布布    等到落日，咱们一起点灯吧。"
			hint = "等到 17:30，返程将在 19:00 到达西花巷"
			action = "等到 17:30"
		elif t.sunset<.98:
			line = "一二    太阳落到海里去了。"
			hint = "天快黑了，远处的小船正在等我们"
			busy = "看日落"
		elif t.replies<3:
			line = "布布    我念灯号，你来按。"
			hint = "短  ·  长  ·  短    已点亮 %d / 3"%t.replies
			for i in 2: c.cta(Rect2(565+i*143,624,130,49),["短闪","长闪"][i],"isle_"+Book.NUM[i],str(i+1),i!=t.SIGNAL[t.replies],18)
			busy = "给船回信"
		else:
			line = "布布    看，船上的灯也在眨眼！"
			hint = "快拍一张，记住我们一起点亮的灯。"
			if t.festival>=0.:
				line = "一二    那两颗心，是送给我们的吧。"
				hint = "布布    拍下来吧，我想摆在家里。"
				busy = "一起看烟花"
			else:
				action = "再发一次"
				if t.marks==3:
					hint = "三枚章集齐啦！一起看海上烟花吧。"
					c.cta(Rect2(629,624,202,49),"海上烟花","isle_hold","H",false,19)
				else: hint = "集齐三枚章，再到这里看烟花。"
	c.flat.portrait(c,false,Vector2(69,649),26)
	c.flat.portrait(c,true,Vector2(113,649),26)
	c.text_at(line,Vector2(158,631),19,c.INK,0)
	c.text_at(t.tip if t.delay>0. else hint,Vector2(158,665),16,c.TEAL,0)
	c.cta(Rect2(850,624,132,49),"拍照" if t.watching else "合影","isle_snap","C",true,18)
	if action!="": c.cta(Rect2(1018,604,236,90),action,"isle_do","E",false,21)
	else:
		c.paper(Rect2(1018,604,236,90),28)
		c.text_at(busy,Vector2(1136,649),22,c.INK)
	var fade := 1.-smoothstep(0.,.34,t.age)
	if fade>0.: c.draw_rect(c.SCREEN,Color(c.CREAM,fade))
	if t.s.flash>0.: c.draw_rect(c.SCREEN,Color(1.,.98,.92,t.s.flash*2.))
