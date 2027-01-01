extends RefCounted
const NAVY := Color("204553")
const GOLD := Color("ffd487")
const PAPER := Color("fff4db")
static func button(c,x:int,y:int,w:int,id:String,title:String,key:String,main:=false) -> void:
	c.cta(Rect2(x,y,w,48),title,"plush_"+id,key,not main,18)

static func draw(c,s,v) -> void:
	c.draw_texture_rect(v.get_texture(),c.SCREEN,false)
	var r = s.rig
	var play:bool = s.mode=="play"
	var title := "毛绒挂件册" if s.home else ("练习模式" if s.practice else "松果精品娃娃机")
	c.box(Rect2(22,22,340,52),26,NAVY,PAPER,1)
	c.icon("heart",Vector2(55,48),.93)
	c.text_at(title,Vector2(201,48),23,GOLD)
	c.box(Rect2(383,23,275,51),25,NAVY)
	c.text_at(("已集齐 %d / 3 款"%(3-s.data.count.count(0))) if s.home else ("今日已领取" if s.data.day==c.life.day else "免费挑战   ·   每天一只"),Vector2(520,48),19,PAPER)
	if play: button(c,865,24,204,"view","正面看" if s.side else "侧面看","V")
	button(c,1084,24,172,"back","回家" if s.home else "回商场","K")
	c.paper(Rect2(22,558,1236,142),24)
	if play and r.phase!="won":
		for i in 3:
			button(c,652+i*195,570,187,str(i),("♥ " if i==s.wish else "")+s.Chicks.NAMES[i],str(i+1),s.target==i)
		c.flat.portrait(c,s.player==0,Vector2(73,602),31)
		c.text_at(s.BEARS[1-s.player]+"  ·  "+s.advice(),Vector2(117,601),21,c.INK,0)
		c.text_at(s.BEARS[s.player]+"操控    WASD / 方向键",Vector2(219,660),18,NAVY)
		button(c,410,635,194,"swap","换手","Tab")
		for i in 4:
			button(c,652+83*i,625,77,["left","up","down","right"][i],["左","里","外","右"][i],"",s.pointer==["left","up","down","right"][i])
		button(c,1042,625,187,"drop",{"aim":"下爪","lower":"下降中","close":"抓紧","lift":"提起","carry":"运往出口","release":"松爪"}.get(r.phase,"下爪"),"E",true)
	elif s.home:
		c.text_at(s.advice(),Vector2(640,594),21,c.INK)
		for i in 3:
			button(c,53+i*279,630,262,str(i),s.Chicks.NAMES[i]+"   × "+str(s.data.count[i]),str(i+1),s.show==i)
		if s.show>=0: button(c,942,630,268,"pin","取下来" if s.data.hang==s.show else "挂在客厅","B",true)
	else:
		c.text_at(s.advice(),Vector2(640,594),21,c.INK)
		if not s.practice:
			button(c,57,629,299,"give","已送出" if s.data.gift else "送给"+s.BEARS[1-s.data.player],"G",not s.data.gift)
			button(c,374,629,234,"photo","一起合影","C",true)
		button(c,951,629,263,"practice","再练一局","R")
	if not s.saved: button(c,830,104,230,"retry","重试保存","F",true)
