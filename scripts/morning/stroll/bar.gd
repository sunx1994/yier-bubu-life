extends RefCounted
const Pair = preload("res://scripts/morning/stroll/pair.gd")
const DARK := Color("183b41ef")
const PALE := Color("a7e5cf")
const ACTION := {"walk_go":"走到长椅","walk_stop":"停一停","walk_sit":"坐一会儿","walk_talk":"聊聊天"}
const LINES := [
	["布布    今天的第一杯拿铁，送到你楼下了。","一二    下次等我一下呀，我也想见你。"],
	["布布    你看，桥上的灯一盏盏亮了。","一二    嗯，再陪我坐一会儿吧。"],
	["布布    明天还来接你，好不好？","一二    好呀，还是在老地方等你。"],
	["布布    下班路上风有点凉，你饿不饿？","一二    回家给你热一碗面，好不好。"],
	["布布    今天店里好忙，可一想到你就有劲。","一二    辛苦啦。晚上想吃什么，我来做。"],
	["布布    晚霞把河面染成橘子色了。","一二    那就再坐一会儿，把今天说完。"],
	["布布    明天要是下雨，我就带伞来接你。","一二    那我早点收工，别让你等太久。"],
	["布布    你今天开会顺利吗？看起来有点累。","一二    还好。看见你，就不累了。"],
	["布布    回家先洗手，再一起挑晚饭好不好？","一二    好。你选菜，我来洗碗。"],
	["布布    要是每天都能这样慢慢走就好了。","一二    那就约好，下班后先来河边。"]]

static func spoken(p:Pair) -> String:
	var group: Array = LINES[maxi(p.talk,0) % LINES.size()]
	return group[0 if p.line_time > 2. else 1]

static func draw(c,p:Pair) -> void:
	if p.photo:
		c.cta(Rect2(35,614,178,60),"返回","walk_photo","C",true)
		c.cta(Rect2(232,614,190,60),"换姿势","walk_pose","G",true)
		c.box(Rect2(460,620,397,49),24,DARK,c.CREAM,1,1)
		c.text_at("拖动换角度  ·  滚轮远近  ·  G 换姿势",Vector2(659,644),18,c.CREAM)
		c.cta(Rect2(1006,601,246,85),"保存合影","walk_snap","E")
		if p.flash>0.: c.draw_rect(c.SCREEN,Color(1.,.97,.89,p.flash*2.6))
		if p.notice_time>0.:
			c.box(Rect2(430,33,420,52),26,DARK,c.CREAM,1,3)
			c.text_at(p.notice,Vector2(640,59),20,c.CREAM)
			if c.stage.last_photo!="": c.hit(Rect2(430,33,420,52),"walk_album")
		elif p.flash<=0.:
			c.box(Rect2(390,33,500,46),22,DARK,c.CREAM,1,2)
			c.text_at("E 保存合影  ·  保存后点提示打开相册",Vector2(640,56),17,c.CREAM)
		return
	c.paper(Rect2(24,23,153,60),28)
	c.icon("sun",Vector2(58,53),.95)
	c.text_at(c.life.clock(),Vector2(121,53),25,c.INK,1,true)
	c.box(Rect2(405,22,470,60),29,DARK,c.CREAM,1,3)
	c.text_at("滨河步道",Vector2(485,52),21,c.CREAM)
	c.stroke([Vector2(555,52),Vector2(684,52)],Color("557b7e"),5)
	var at := remap(p.z,p.START,p.END,555.,684.)
	c.stroke([Vector2(555,52),Vector2(at,52)],PALE,5)
	c.disk(Vector2(at,52),7,c.GOLD,c.CREAM,2)
	var dest := "长椅  %d 米" % ceili(p.END-p.z)
	if p.near_seat(): dest = "河畔长椅"
	c.text_at(dest,Vector2(779,52),19,PALE)
	c.chip(Vector2(998,53),"walk_view","V  近景" if p.wide else "V  远景","right",false,false)
	c.chip(Vector2(1178,53),"walk_back","K  回街上","right",false,false)
	c.paper(Rect2(25,601,961,94),29)
	c.flat.portrait(c,false,Vector2(74,648),28)
	c.flat.portrait(c,true,Vector2(124,648),28)
	var label := "牵着手，慢慢走" if p.hand else "布布在身边"
	var tip := "H 牵手 · 方向键散步 · C 合影 · K 回街上，一起回家会走回住宅"
	if not p.hand: tip = "先点「牵手」或按 H，再沿河慢慢走"
	if p.guide: tip = "正往长椅走，按方向键可以接手"
	if p.near_seat() and not p.resting: tip = "到啦，按 E 坐下看看晚霞"
	if p.resting:
		label = "一起看晚霞"
		tip = "E 聊天 · C 合影 · 起身后可继续走"
	if p.switching():
		if p.approach>0. and p.sit<1.:
			label = "一起坐下" if p.resting else "回到步道"
			tip = "先走到椅前，再慢慢坐下" if p.resting else "站稳后再走，布布陪着你"
		elif p.hand:
			label = "靠近一点"
			tip = "两只熊走近，握住对方的手"
		else:
			label = "松开手"
			tip = "手松开了，还可以并肩走"
	if p.notice_time>0.: tip = p.notice
	c.text_at(label,Vector2(171,633),22,c.INK,0)
	c.text_at(tip,Vector2(171,665),16,c.FAINT,0)
	if not p.switching():
		c.cta(Rect2(469,618,149,55),"松手" if p.hand else "牵手","walk_hand","H",not p.hand,20)
		c.cta(Rect2(632,618,143,55),"合影","walk_photo","C",true,20)
		if p.resting: c.chip(Vector2(1131,548),"walk_up","起身走走","right",false,false)
	c.cta(Rect2(789,618,179,55),"一起回家","walk_home","",true,20)
	if not p.switching() or p.guide:
		c.cta(Rect2(1007,602,246,89),ACTION[p.action()],p.action(),"E",false,23)
	else:
		c.box(Rect2(470,620,255,49),24,DARK,c.CREAM,1,1)
		c.icon("heart",Vector2(502,644),.78)
		c.text_at("一二  ·  布布",Vector2(612,644),20,c.CREAM)
	if p.line_time>0.:
		c.box(Rect2(366,519,548,56),26,DARK,c.CREAM,1,3)
		c.text_at(spoken(p),Vector2(640,547),20,c.CREAM)
	elif p.hand and p.reach>.45 and p.reach<1.:
		c.icon("heart",Vector2(640,170.-48.*p.together),.6+.4*p.together)
