extends RefCounted
const INK := Color("133d50")
const AQUA := Color("8ce5d6")
const SUN := Color("ffca72")
const Trip = preload("res://scripts/morning/flight/route.gd")

static func tickets(c,t) -> void:
	c.draw_rect(c.SCREEN,Color("0b213a85"))
	var top:float = 123+30*(1.-smoothstep(0.,.29,t.age))
	c.box(Rect2(250,top,780,327),24,INK,c.CREAM,2,6)
	c.text_at("松 果 航 空     /     "+("双 人 值 机" if t.paid else "双 人 往 返"),Vector2(640,top+29),21,SUN)
	for i in 2:
		var p := Vector2(270,top+54+i*131)
		c.box(Rect2(p,Vector2(740,119)),16,c.CREAM)
		c.box(Rect2(p+Vector2(7,7),Vector2(123,105)),12,Color("197f7c") if i==0 else Color("386685"))
		c.text_at("SG 608",p+Vector2(69,33),21,SUN)
		c.text_at("布布" if t.brown_window==(i==0) else "一二",p+Vector2(69,77),26,c.CREAM)
		c.text_at("松果    →    云朵岛",p+Vector2(300,36),25,INK)
		c.text_at("去程    "+c.life.clock(t.start)+"    —    "+c.life.clock(t.start+Trip.MINUTES),p+Vector2(300,79),18,c.TEAL)
		for j in 11: c.draw_line(p+Vector2(462,6+j*10),p+Vector2(462,12+j*10),Color("c1ae86"),2.)
		c.text_at("A3    /    08"+("A" if i==0 else "B"),p+Vector2(548,36),21,INK)
		c.text_at("靠窗" if i==0 else "相邻座",p+Vector2(548,78),20,c.TEAL)
		for j in 28:
			var v := p+Vector2(634+3.05*j,23)
			c.draw_line(v,v+Vector2(0,73),INK,2.45 if (j*j+i+j*3)%7<3 else 1.)
	c.cta(Rect2(397,472,232,54),"一二靠窗","air_a","1",t.brown_window,20)
	c.cta(Rect2(651,472,232,54),"布布靠窗","air_b","2",not t.brown_window,20)

static func draw(c,t,s) -> void:
	if s.frames<2:
		c.draw_rect(c.SCREEN,c.CREAM)
		return
	c.draw_texture_rect(s.get_texture(),c.SCREEN,false)
	var p:String = t.phase
	var seat:bool = p in ["seat","cruise"]
	var line := ""
	var hint := ""
	var action := ""
	var busy := ""
	var back := ""
	var now:int = t.clock_minutes()
	c.box(Rect2(24,20,224,50),25,INK,c.CREAM,2,3)
	c.text_at("SG 608" if not t.inbound else "SG 609",Vector2(85,45),20,SUN)
	c.text_at(c.life.clock(now),Vector2(188,45),21,c.CREAM)
	c.box(Rect2(402,20,476,50),25,INK,c.CREAM,2,3)
	c.text_at("云朵岛" if t.inbound else "松果",Vector2(469,45),20,c.CREAM)
	c.text_at("松果" if t.inbound else "云朵岛",Vector2(811,45),20,c.CREAM)
	var u := clampf(float(now-t.start)/Trip.MINUTES-float(t.inbound),0.,1.)
	var dot := Vector2(533+214*u,45)
	c.draw_line(Vector2(533,45),Vector2(747,45),Color("73939d"),4.)
	c.draw_line(Vector2(533,45),dot,AQUA,4.)
	c.draw_circle(dot,8,SUN)
	if p in Trip.BEFORE: back = "退票离开" if t.paid else "回西花巷"
	match p:
		"hall":
			line = "布布    一二，今天去云上看看，好不好？"
			hint = "双人往返 %d 币   ·   单程 90 分钟   ·   一二有 %d 币"%[Trip.PRICE,c.life.coins]
			if t.start>Trip.LAST:
				hint = "今天来晚啦。周末 15:30 前一起到机场吧。"
				busy = "已停航"
			else: action = "选座购票"
		"buy","check":
			tickets(c,t)
			if t.paid:
				line = "一二    两张都买好啦，靠窗的位置留给你？"
				hint = "确认座位后领取登机牌   ·   一二还剩 %d 币"%c.life.coins
				action = "双人值机"
			else:
				line = "布布    我想坐在你旁边，还想看云。"
				hint = "两张往返票共 %d 币   ·   开始登机前可全额退票"%Trip.PRICE
				if c.life.coins<Trip.PRICE:
					hint = "一二还差 %d 币，先回街上逛逛吧。"%(Trip.PRICE-c.life.coins)
					busy = "余额不足"
				else: action = "支付 %d 币"%Trip.PRICE
		"tag","pass":
			line = "布布    两张登机牌，一张给你，一张给我。"
			hint = "A3 登机口   ·   08A 和 08B   ·   随身行李过安检"
			if p=="tag": busy = "打印登机牌"
			else: action = "一起过安检"
		"scan":
			line = "一二    箱子放上去了，布布跟着我走。"
			hint = "请依次通过安检门，到另一边取行李"
			busy = "安检中"
		"gate","board":
			line = "布布    哇，飞机比我想的大好多！"
			hint = "A3 登机口   ·   两张登机牌已核验" if not t.inbound else "回程已含在票里，还是坐来的位置"
			if p=="gate": action = "一起登机"
			else: busy = "正在登机"
		"seat","belt","cruise":
			line = "布布    要起飞了，手给我好不好？"
			hint = "08A   "+("布布" if t.brown_window else "一二")+"靠窗    ·    08B   "+("一二" if t.brown_window else "布布")
			if p=="seat": action = "系好安全带"
			elif p=="belt": busy = "准备起飞"
			else:
				line = "一二    那片云像不像棉花糖？"
				hint = "看完窗外，随时可以准备降落"
				action = "准备降落"
				back = "去降落"
			if t.window:
				line = "一二    找到了！像一颗爱心。" if t.spotted else "布布    看，机翼旁边有个小岛！"
				hint = "拍张照，把这颗心带回家吧。" if t.spotted else "按 D 跟着布布的视线找一找"
			elif t.leaning: line = "布布    借我靠一会儿，到了叫我。"
			elif t.holding: line = "一二    握紧了。咱俩一起飞。"
		"takeoff","land","exit","return":
			busy = {"takeoff":"正在起飞","land":"正在降落","exit":"一起下机","return":"返程中"}[p]
			line = {"takeoff":"布布    跑道越来越远了！","land":"一二    布布，快看，我们到了。","exit":"布布    慢一点，我跟在你后面。","return":"布布    下次，换你靠窗。"}[p]
			hint = "飞往松果   ·   返程已含在票里" if t.inbound else "松果航空   ·   云朵岛方向"
		"island":
			line = "布布    陪我去岛上走走吧。"
			hint = "海岛栈道免费开放   ·   已含返程票"
			action = "登机返程"
			back = "快速返程"
	if back!="": c.cta(Rect2(1051,20,202,46),back,"air_back","K",true,18)
	if t.stamp>0.: hint = "照片已存入双熊相册"
	elif s.speech>0. and s.line!="": hint = s.line
	c.paper(Rect2(24,604,976,90),28)
	c.flat.portrait(c,false,Vector2(69,649),26)
	c.flat.portrait(c,true,Vector2(113,649),26)
	c.text_at(line,Vector2(158,631),19,c.INK,0)
	c.text_at(hint,Vector2(158,665),16,c.TEAL,0)
	if t.window:
		c.cta(Rect2(534,623,182,48),"看机翼" if t.spotted else "找小岛","air_find","D",t.spotted,17)
		c.cta(Rect2(731,623,123,48),"看双熊","air_view","V",true,17)
	elif seat:
		c.cta(Rect2(512,623,104,48),"松手" if t.holding else "牵手","air_hand","H",not t.holding,17)
		c.cta(Rect2(627,623,104,48),"坐好" if t.leaning else "依偎","air_rest","F",not t.leaning,17)
		if p=="cruise": c.cta(Rect2(742,623,119,48),"看窗外","air_view","V",true,17)
	if p=="island":
		c.cta(Rect2(511,623,194,48),"一起逛岛","isle_open","B",false,18)
		c.cta(Rect2(716,623,145,48),"放下手" if t.waved else "挥挥手","air_hand","H",not t.waved,17)
	if p in Trip.PHOTOS: c.cta(Rect2(871,623,109,48),"拍照" if t.window else "合影","air_snap","C",true,17)
	if action!="": c.cta(Rect2(1018,604,236,90),action,"air_go","E",false,21)
	else:
		c.paper(Rect2(1018,604,236,90),28)
		c.text_at(busy,Vector2(1136,649),22,c.INK)
	var fade:float = s.dissolve()
	if fade>0.: c.draw_rect(c.SCREEN,Color(c.CREAM,fade))
	if s.flash>0.: c.draw_rect(c.SCREEN,Color(1.,.98,.92,s.flash*2.))
