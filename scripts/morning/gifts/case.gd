extends RefCounted
const Art = preload("res://scripts/morning/gifts/art.gd")
const Book = preload("res://scripts/morning/gifts/book.gd")
const SEA := Color("205457")
const MILK := Color("fff7e6")
const HONEY := Color("f7b85f")
const TABS := ["纪念品","贝壳盒","明信片"]
const KEYS := {KEY_1:"gift",KEY_2:"shell",KEY_3:"card",KEY_LEFT:"prev",KEY_RIGHT:"next",
	KEY_ENTER:"do",KEY_SPACE:"do",KEY_E:"do",KEY_ESCAPE:"close",KEY_K:"close",KEY_G:"close"}
const REPLIES := ["回家一推门，就有盏小灯等着我们。","窗边的风够大，小船可以出发啦！","叮铃。你听，晴海的风也到家了。"]
const SHELLS := ["那天，我们差点把星星踩在脚下。","像不像你害羞时红红的脸？","嘘……我听见我们踩浪花的声音了。"]
var data:Dictionary
var page := 0
var index := 0
var age := 0.
var action := ""
var elapsed := 0.
var back := false

func _init(d:Dictionary) -> void:
	data = d
	if not d.gifts.is_empty() and not d.gifts[0].seen: change(0)
	elif not d.cards.is_empty() and not d.cards[0].seen: change(2)
	elif not d.gifts.is_empty(): change(0)
	elif d.shells.count(0)<3: change(1)
	else: change(2)

func items() -> Array:
	if page==0: return data.gifts
	if page==2: return data.cards
	var list := []
	for i in 3:
		if data.shells[i]: list.append({"kind":i,"day":data.shells[i]})
	return list

func change(tab:int) -> void:
	page = tab
	index = 0
	action = ""
	back = false

func command(c,id:String) -> void:
	var list := items()
	if id in ["gift","shell","card"]:
		change(["gift","shell","card"].find(id))
	elif list.is_empty(): return
	elif id in ["prev","next"]:
		index = posmod(index+(1 if id=="next" else -1),list.size())
		action = ""
		back = false
	elif id=="do":
		if action!="" and elapsed<.6: return
		if page==2: back = not back
		action = ["unwrap","listen","read"][page]
		elapsed = 0.
		if page!=1 and not list[index].seen:
			list[index].seen = true
			c.life.souvenirs.qinghai = data
		c.play_cue("bell")
		return
	else: return
	c.play_cue("tap")

func draw(c) -> void:
	var list := items()
	var present := not list.is_empty()
	var entry:Dictionary = list[index] if present else {}
	var k:int = entry.get("kind",0)
	c.draw_rect(c.SCREEN,Color("172936ab"))
	c.box(Rect2(71,41,1138,632),36,MILK,c.INK,3,9)
	c.box(Rect2(81,51,1118,612),29,Color.TRANSPARENT,Color("eac398"),2)
	c.text_at("晴海收藏盒",Vector2(227,104),32,SEA)
	for i in 3:
		var title:String = TABS[i]+"   "+["%d/3"%data.gifts.size(),"%d/3"%(3-data.shells.count(0)),str(data.cards.size())][i]
		c.cta(Rect2(400+i*197,75,183,49),title,"case_"+["gift","shell","card"][i],str(i+1),page!=i,18)
	c.cta(Rect2(1021,75,146,49),"收好","case_close","K",true,18)
	c.box(Rect2(108,151,1064,383),23,Color("f5e3c7"),Color("ead1aa"),2)
	c.box(Rect2(115,158,1050,369),18,Color("ffefda"))
	var line := ["从晴海小铺选一件礼物，回来一起拆。","去沙滩按 E 拾贝，一共能找到三种。","在小铺按 P，寄张明信片给自己吧。"][page] as String
	var verb := ""
	var title := "等下一趟海风号"
	if present:
		title = "第 %d 天    ·    "%entry.day
		match page:
			0:
				title += Book.GIFTS[k]
				line = "一二    布布，猜猜行李箱里还藏着什么？" if not entry.seen else "布布    "+REPLIES[k]
				verb = "一起拆礼物" if not entry.seen else "再抱一下"
			1:
				title += Book.FINDS[k]
				line = "一二    还记得它是在哪儿捡到的吗？" if action=="" else "布布    "+SHELLS[k]
				verb = "一起听海" if k==2 else "一起回想"
			2:
				title += Book.VIEWS[k]
				line = "布布    阿橘送来的信，寄件人是我们自己！" if not back else "一二    读到最后一行，好想再陪你去一次。"
				verb = "看画面" if back else "一起读信"
		if page==2:
			Art.card(c,Rect2(595,167,544,350),k,entry.day,back)
		else:
			_tray(c,entry)
	else:
		c.text_at("还没有收藏",Vector2(871,290),24,SEA)
		c.text_at(line,Vector2(871,347),19,c.INK)
		line = "布布    下次呀，我们再坐靠窗的那两个位子。"
	_pair(c,k,present)
	c.text_at(title,Vector2(123,571),18,c.TEAL,0)
	c.text_at(line,Vector2(123,612),21,c.INK,0)
	if list.size()>1:
		c.cta(Rect2(682,565,91,50),"上一件","case_prev","",true,17)
		c.text_at("%d / %d"%[index+1,list.size()],Vector2(823,591),18,SEA)
		c.cta(Rect2(871,565,91,50),"下一件","case_next","",true,17)
	if present: c.cta(Rect2(982,559,185,63),verb,"case_do","E",false,19)

func _pair(c,k:int,present:bool) -> void:
	var u := smoothstep(.14,1.28,elapsed) if action!="" else 0.
	var center := Vector2(353,447)
	var snuggle := action=="unwrap"
	var shared := action=="listen" or action=="read"
	var close := smoothstep(.12,1.47,elapsed) if snuggle else u
	close *= 1.-smoothstep(3.2,4.41,elapsed)
	var pose := roundi((22. if snuggle else 11.)*close) if snuggle or shared else 0
	var bob := sin(age*3.)*2.
	c.shadow(center,409-110*close if snuggle else 409,47,.34)
	# The embrace atlas starts with Bubu on the left. Keep the train's seating order.
	c.local_frame(center+Vector2(0,bob),0.,Vector2(-1,1))
	c.daily.frame(c,"morning/hug%02d"%pose,Rect2(-253,-237,506,253))
	c.local_frame()
	if snuggle or shared:
		var at := center+Vector2(0,-79.+bob)
		if action=="listen" and close>.02:
			Art.shell(c,k,at,66.*close)
		elif action=="read" and close>.02:
			c.local_frame(at,-.1,Vector2.ONE*close)
			c.box(Rect2(-40,-25,80,50),5,MILK,c.INK,2,3)
			c.box(Rect2(-35,-20,35,40),2,Color("78d3ce"))
			c.draw_circle(Vector2(-24,-9),6,HONEY)
			c.box(Rect2(20,-19,13,13),2,Color("ef735a"))
			for i in 3: c.draw_line(Vector2(6,2+i*6),Vector2(29,2+i*6),c.INK,1.3)
			c.local_frame()
		if close>.01: c.icon("heart",Vector2(353,210+sin(age*4.)*4.),close*.96)
	c.box(Rect2(193,463,320,41),20,SEA)
	c.text_at(["布布和一二的旅行小物","把沙滩装进口袋","寄给未来的我们"][page] if present else "一起去看海吧",Vector2(353,484),18,MILK)

func _tray(c,entry:Dictionary) -> void:
	var p := Vector2(866,342)
	c.box(Rect2(598,184,538,318),28,Color("ba7650"),Color("8d543f"),2,5)
	c.box(Rect2(604,190,526,301),24,Color("ffce8c"))
	c.box(Rect2(616,202,502,277),21,SEA,Color("af7444"),2)
	if page==1:
		for i in 3:
			var at := Vector2(706+160*i,337)
			var chosen:bool = entry.kind==i
			c.box(Rect2(at-Vector2(73,112),Vector2(146,224)),19,MILK if chosen else Color("3e7370"),HONEY if chosen else Color("75a89a"),3)
			if data.shells[i]:
				Art.shell(c,i,at-Vector2(0,13),112.)
				c.text_at(Book.FINDS[i],at+Vector2(0,76),19,SEA if chosen else MILK)
			else: c.text_at("待发现",at,19,MILK)
		return
	var u := smoothstep(.0,1.,elapsed) if action=="unwrap" else 1. if entry.seen else 0.
	c.shadow(p+Vector2(0,83),271,38,.34)
	if u<1.:
		c.box(Rect2(p+Vector2(-108,-37+51*u),Vector2(216,129-34*u)),12,Color("ed8065"),c.INK,3)
		c.box(Rect2(p+Vector2(-19,-37+51*u),Vector2(38,129-34*u)),3,HONEY)
		c.local_frame(p+Vector2(-107*u,-60-38*u),-.25*u,Vector2.ONE*(1.-u*.62))
		c.box(Rect2(-119,-24,238,54),10,Color("ff9e7e"),c.INK,3)
		c.box(Rect2(-20,-23,40,52),3,HONEY)
		for sign_x in [-1,1]: c.disk(Vector2(28*sign_x,-35),23,HONEY,c.INK,3.)
		c.disk(Vector2(0,-25),15,HONEY,c.INK,3.)
		c.local_frame()
	if u>0.:
		Art.gift(c,entry.kind,p+Vector2(0,48.-u*58.+3.*sin(age*3.)),219.*u)
		for i in 7:
			var at := p+Vector2(164.*cos(i*.898),100.*sin(i*.898))
			var d := 6.+3.*sin(age*4.+i)
			c.draw_line(at-Vector2(d,0),at+Vector2(d,0),HONEY,3.,true)
			c.draw_line(at-Vector2(0,d),at+Vector2(0,d),HONEY,3.,true)
