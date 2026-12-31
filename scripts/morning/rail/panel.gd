extends RefCounted
const INK := Color("173c4a")
const AQUA := Color("85e5d5")
const SUN := Color("ffcb76")
const Trip = preload("res://scripts/morning/rail/trip.gd")
const Hotel = preload("res://scripts/morning/hotel/panel.gd")

static func stub(c,t,x:float,y:float,who:String,window:bool) -> void:
	var p := Vector2(x,y)
	c.box(Rect2(p,Vector2(724,112)),16,Color("fff6df"),INK,2,4)
	c.box(Rect2(p+Vector2(7,7),Vector2(109,98)),12,INK if window else Color("227b79"))
	c.text_at("G 207",p+Vector2(61,33),23,SUN)
	c.text_at(who,p+Vector2(61,76),24,c.CREAM)
	c.text_at("松果站    →    晴海站",p+Vector2(329,34),27,INK)
	c.text_at("去程时刻      "+c.life.clock(t.start)+"  —  "+c.life.clock(t.start+Trip.MINUTES),p+Vector2(329,76),19,c.TEAL)
	for j in 10: c.draw_line(p+Vector2(533,7+j*10),p+Vector2(533,13+j*10),Color("b69c7b"),2.)
	c.text_at("02 车   05"+("A" if window else "B"),p+Vector2(627,34),22,INK)
	c.text_at("靠窗" if window else "相邻座",p+Vector2(627,78),22,c.TEAL)

static func review(c,t) -> void:
	c.draw_rect(c.SCREEN,Color("1126379a"))
	var y:float = 154+32*(1.-smoothstep(0.,.31,t.elapsed))
	c.box(Rect2(252,y-56,776,332),24,INK,Color("f3d4a0"),2,9)
	c.text_at("海 风 号      /      双 人 往 返 票",Vector2(640,y-26),22,SUN)
	stub(c,t,278,y+6,"布布" if t.bubu_window else "一二",true)
	stub(c,t,278,y+134,"一二" if t.bubu_window else "布布",false)
	c.cta(Rect2(398,475,232,53),"一二靠窗","rail_a","1",t.bubu_window,20)
	c.cta(Rect2(650,475,232,53),"布布靠窗","rail_b","2",not t.bubu_window,20)

static func draw(c,t,s) -> void:
	if s.frames<2:
		c.draw_rect(c.SCREEN,c.CREAM)
		return
	c.draw_texture_rect(s.get_texture(),c.SCREEN,false)
	if t.phase=="gifts":
		t.counter.draw(c,t,s)
		return
	if t.phase=="hotel":
		Hotel.draw(c,t,s)
		return
	if t.phase=="beach":
		s.beach.controls(c,s)
		return
	c.box(Rect2(24,20,235,50),25,INK,c.CREAM,2,3)
	c.text_at("海风号",Vector2(89,45),21,SUN)
	c.text_at(c.life.clock(t.clock_minutes()),Vector2(191,45),21,c.CREAM)
	var coast:bool = t.phase=="shore"
	var seat:bool = t.seated()
	var action := ""
	var back := ""
	var line := ""
	var hint := ""
	var progress:float = t.progress()
	var returning:bool = t.phase=="return"
	c.box(Rect2(389,20,502,50),25,INK,c.CREAM,2,3)
	c.text_at("晴海市" if returning else "松果站",Vector2(464,45),20,c.CREAM)
	c.text_at("松果站" if returning else "晴海市",Vector2(815,45),20,c.CREAM)
	c.draw_line(Vector2(534,45),Vector2(746,45),Color("799c99"),4.)
	var cursor := Vector2(534+212*(t.elapsed/4.6 if returning else progress),45)
	c.draw_line(Vector2(534,45),cursor,AQUA,4.)
	c.draw_circle(cursor,8,SUN)
	match t.phase:
		"hall":
			line = "布布    一二，坐海风号去看海，好不好？"
			hint = "双熊往返 %d 币   ·   单程 1 小时   ·   一二有 %d 币"%[Trip.FARE,c.life.coins]
			back = "回广场"
			action = "选座购票"
			if t.start>Trip.LAST:
				action = ""
				hint = "今天的末班车已经开走啦。周末 16:30 前再来吧。"
		"review":
			review(c,t)
			line = "布布    靠窗的位子，今天谁坐呀？"
			hint = "两张往返票共 %d 币   ·   上车前可全额退票"%Trip.FARE
			action = "支付 %d 币"%Trip.FARE
			if c.life.coins<Trip.FARE:
				hint = "一二还差 %d 币，先回广场逛逛吧。"%(Trip.FARE-c.life.coins)
				action = ""
			back = "取消购票"
		"gate","check":
			line = "布布    两张票都拿好啦。行李箱交给你喽。"
			hint = "海风号 G207   ·   1 站台   ·   02 车   ·   05A / 05B"
			if t.phase=="gate": action = "检票进站"
			back = "退票离开"
		"approach","ready","board":
			line = "一二    看，蓝白色的那一列，车头上还有海鸥！"
			hint = "请在黄线后等候   ·   02 车厢"
			if t.phase!="board": back = "退票离开"
			if t.phase=="ready":
				line = "布布    门开啦，跟着我上车吧！" if t.lead else "一二    我先放好箱子，布布跟上哦。"
				action = "一起上车"
			if t.phase=="board":
				line = "布布    找到啦，05A 和 05B！"
				hint = "放好行李，准备出发"
		"travel","arrive":
			line = "布布    楼房在往后跑呢。"
			if progress>.19: line = "一二    田里有座小风车！"
			if progress>.43: line = "布布    钻进隧道啦，出来就是海吗？"
			if progress>.585: line = "一二    快看，海上有白帆！"
			if t.hold: line = "布布    手给我，就这样坐一会儿。"
			if t.resting: line = "布布    到海边的时候，记得叫我哦……"
			if t.snack>0.: line = "一二    小饭团，咱们一人一个。"
			hint = "02 车   ·   "+("布布" if t.bubu_window else "一二")+"靠窗   ·   05A / 05B"
			action = "快进到站"
			if t.phase=="arrive":
				line = "布布    晴海到了！我已经看到灯塔啦。"
				action = "一起下车"
			c.cta(Rect2(1062,20,191,46),"看窗外" if t.wide else "看我们","rail_view","V",true,18)
		"exit":
			line = "一二    带上小箱子，去吹吹海风吧。"
			hint = "晴海站   ·   海港出口"
		"shore":
			c.cta(Rect2(900,20,142,46),"小铺","rail_gifts","G",false,18)
			line = "布布    听，海鸥也在跟我们打招呼呢。"
			hint = "晴海市   ·   回程票已含，返回松果广场不再扣费"
			if not t.stay.booked:
				c.cta(Rect2(266,20,116,46),"住店","rail_inn","J",false,17)
			else:
				line = "布布    要不要再去沙滩走走？"
				hint = c.life.weekday()+("   ·   返程后继续约会" if c.life.weekend() else "   ·   按 K 乘早班车回家，照常上班")
			action = "回站前" if t.pier else "沿海走走"
			back = "乘车返程"
		"return":
			line = "布布    下次来，我们去沙滩上捡贝壳吧。" if not s.beach else "布布    鞋子里还藏着几粒晴海的沙呢。"
			hint = "海风号   ·   返回松果广场，出站可换乘公交或地铁"
			if t.stay.booked and not c.life.weekend():
				line = "布布    早班车上，再靠着你睡一会儿。"
				hint = "07:30 到家   ·   从家里开始"+c.life.weekday()
	if back!="": c.cta(Rect2(1051,20,202,46),back,"rail_back","K",true,18)
	if t.stamped>0.: hint = "合影已存入双熊相册"
	elif s.speech>0. and s.line!="": hint = s.line
	c.paper(Rect2(24,604,976,90),28)
	c.flat.portrait(c,false,Vector2(69,649),26)
	c.flat.portrait(c,true,Vector2(113,649),26)
	c.text_at(line,Vector2(158,631),20,c.INK,0)
	c.text_at(hint,Vector2(158,665),16,c.TEAL,0)
	if seat:
		c.cta(Rect2(514,623,109,48),"松手" if t.hold else "牵手","rail_hand","H",not t.hold,17)
		c.cta(Rect2(633,623,109,48),"坐好" if t.resting else "依偎","rail_rest","F",not t.resting,17)
		c.cta(Rect2(752,623,109,48),"饭团","rail_eat","D",t.snack<=0.,17)
	if coast:
		c.cta(Rect2(540,623,164,48),"去沙滩","rail_beach","B",false,18)
		c.cta(Rect2(716,623,145,48),"放下手" if t.wave else "招招手","rail_hand","H",not t.wave,17)
	if coast or seat: c.cta(Rect2(871,623,109,48),"合影","rail_snap","C",true,17)
	if action!="": c.cta(Rect2(1018,604,236,90),action,"rail_go","E")
	else:
		c.paper(Rect2(1018,604,236,90),28)
		c.text_at({"hall":"已停运","review":"余额不足","check":"检票中","approach":"列车进站","board":"正在上车","exit":"正在下车","return":"返程中"}.get(t.phase,"海风号"),Vector2(1136,649),22,c.INK)
	var fade:float = s.dissolve()
	if fade>0.: c.draw_rect(c.SCREEN,Color(c.CREAM,fade))
	if s.flash>0.: c.draw_rect(c.SCREEN,Color(1.,.98,.92,s.flash*2.))
