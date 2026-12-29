extends RefCounted
## Reuse the morning canvas at either window size. Keep the middle clear.
const Route = preload("res://scripts/morning/ride/route.gd")
const DARK := Color("143942f5")
const MINT := Color("94e2cf")
const LABELS := {"ride_guide":"带我骑","ride_brake":"刹车","ride_enter":"进大楼",
	"ride_park":"停车下车","ride_board":"一起上车","ride_align":"扶正车头"}

static func action(r:Route) -> String:
	if r.parked: return "ride_enter"
	if not r.mounted: return "ride_board"
	if r.ready_to_park(): return "ride_park"
	if r.guided: return "ride_brake"
	if r.drive.speed==0 and r.needs_alignment(): return "ride_align"
	return "ride_guide"

static func status(r:Route) -> String:
	if r.parked: return "到家啦" if r.home else "到公司啦"
	if not r.mounted: return "先上车" if not r.home else "准备回家"
	if r.ready_to_park(): return "已到停车区"
	if r.drive.speed<0: return "正在倒车"
	if r.braking and r.drive.speed>0: return "正在刹车"
	if r.remaining()<-2.9: return "已过车位，可倒回"
	if r.remaining()<11.: return "靠近薄荷色车位"
	if absf(r.drive.center.x)<Route.BRIDGE: return "滨河大桥"
	if r.remaining()>Route.DOOR: return "前方上桥"
	return "前方靠左停车" if r.home else "前方靠右停车"

static func fare_line(r:Route, l) -> String:
	if r.fee(l)==0:
		return "这一程已付过租金，重新上车免费"
	return "上车租金 %d 币 · 一二支付 · 余额 %d" % [r.fee(l), l.coins]

static func draw(c,r:Route,side:bool) -> void:
	var l = c.life
	var dest := "松果里" if r.home else "办公园区"
	c.paper(Rect2(26,23,243,60),28)
	c.icon("moon" if r.home else "sun",Vector2(60,53),.94)
	c.text_at(l.clock(),Vector2(125,54),26,c.INK,1,true)
	c.stroke([Vector2(178,35),Vector2(178,71)],Color("e6c9a8"),2)
	c.icon("coin",Vector2(204,53),.7)
	c.text_at(str(l.coins),Vector2(238,53),19,c.INK,1,true)
	c.box(Rect2(310,22,660,67),30,DARK,c.CREAM,1,3)
	c.icon("home" if r.home else "pc",Vector2(348,54),.94,c.CREAM)
	c.text_at(dest,Vector2(414,54),21,c.CREAM)
	c.stroke([Vector2(491,54),Vector2(625,54)],Color("53797e"),5)
	var at := lerpf(491.,625.,r.progress())
	c.stroke([Vector2(491,54),Vector2(at,54)],MINT,5)
	c.disk(Vector2(at,54),7,c.GOLD,c.CREAM,2)
	c.text_at(status(r),Vector2(752,54),18,MINT)
	var meters := "到了" if r.parked or r.ready_to_park() else "%d 米" % ceili(r.drive.center.distance_to(r.parking))
	c.text_at(meters,Vector2(909,54),20,c.CREAM)
	c.chip(Vector2(1145,54),"ride_view","V  跟随" if side else "V  侧看","right",false,false)
	c.paper(Rect2(26,601,961,94),29)
	c.flat.portrait(c,false,Vector2(75,648),29)
	c.flat.portrait(c,true,Vector2(126,648),29)
	var line := "一二驾驶，布布坐后座"
	var help := fare_line(r, l) + " · 点「一起上车」或按 E"
	var id := action(r)
	var title: String = LABELS[id]
	if r.parked:
		line = "车停好啦，牵着手回家吧" if r.home else "布布在楼下等，一二先去上班吧"
		help = "进门后继续今晚的生活 · K 可回到街上" if r.home else "进大楼乘电梯 · 到岗后按 Tab 切布布"
		if r.home: title = "一起回家"
	elif r.mounted:
		var mode := "自动带路" if r.guided else "自己骑"
		if r.drive.speed<0: mode = "倒车"
		elif r.braking and r.drive.speed>0: mode = "刹车"
		line = mode + "   ·   %d km/h" % roundi(absf(r.drive.speed)*3.6)
		help = "W 前进   A / D 转向   S 倒车   空格刹车   ·   点「带我骑」自动到站"
		if r.guided: help = "正在带路 · 方向键随时接手 · 空格刹车 · K 结束骑行回 2D"
		if r.ready_to_park():
			line = "到啦，停好车再下车"
			help = "车留在薄荷色车位，两只熊一起下车"
		elif id=="ride_align":
			line = "车头需要扶正"
			help = "停稳后点「扶正车头」，再继续骑或带路"
		elif r.remaining() < -2.9 and not r.guided:
			help = "已过车位，按 S 倒车或点「带我骑」自动倒回"
		elif r.remaining() < 9. and not r.guided:
			line += "   ·   按空格减速"
		elif not r.guided and r.drive.speed==0 and not r.travelled:
			help = fare_line(r, l) + " · 点「带我骑」或自己出发"
	else:
		help = fare_line(r, l) + " · 按 K 可随时回到街上"
	c.text_at(line,Vector2(178,633),22,c.INK,0)
	c.text_at(r.hint if r.hint_time>0 else help,Vector2(178,666),16,c.FAINT,0)
	c.cta(Rect2(782,619,182,57),"继续 2D","ride_back","K",true,19)
	c.cta(Rect2(1007,602,247,90),title,id,"E",false,23)
	if r.parked: c.chip(Vector2(884,554),"ride_board","重新上车","energy",false,false)
