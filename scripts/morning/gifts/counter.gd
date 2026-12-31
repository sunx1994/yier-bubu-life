extends RefCounted
const Book = preload("res://scripts/morning/gifts/book.gd")
const Art = preload("res://scripts/morning/gifts/art.gd")
const KEYS := {KEY_1:"a",KEY_2:"b",KEY_3:"c",KEY_P:"write"}
const INK := Color("154351")
const PITCH := ["夜里亮起来，给睡不着的小熊带路。","风一吹，它就知道家的方向。","听！好像海浪在敲玻璃。"]
var mode := "pick"
var kind := 0
var view := 0
var back := false
var age := 0.
var data:Dictionary

func change(to:String) -> void:
	mode = to
	age = 0.

func begin(l,t) -> void:
	data = Book.read(l)
	var prior := Book.find_entry(data.gifts,"trip",Book.trip_id(l,t))
	if prior>=0: kind = data.gifts[prior].kind
	else:
		for i in 3:
			if Book.find_entry(data.gifts,"kind",i)<0:
				kind = i
				break
	change("pick")

func command(c,action:String) -> void:
	var t = c.excursion
	var l = c.life
	if action=="back":
		if mode in ["confirm","write"]: change("pick")
		else: t.go("shore")
	elif mode=="post":
		if age<1.65: return
		if action=="go": t.go("shore")
		else: return
	elif mode=="confirm":
		if action!="go" or age<.36: return
		if Book.take(l,t,kind,false):
			data = Book.read(l)
			c.play_cue("bell")
			change("wrapped")
			return
		change("pick")
	elif action=="write":
		var prior := Book.find_entry(data.cards,"trip",Book.trip_id(l,t))
		if prior>=0: return
		view = kind
		back = false
		change("write")
	elif action in ["a","b","c"]:
		var i := ["a","b","c"].find(action)
		if mode=="write": view = i
		else:
			kind = i
			change("pick")
	elif action=="hand" and mode=="write": back = not back
	elif action=="go":
		if mode=="write":
			if not Book.take(l,t,view,true): return
			data = Book.read(l)
			change("post")
			c.play_cue("bell")
			return
		elif Book.reason(data,l,t,kind,false)=="": change("confirm")
		else: return
	else: return
	c.play_cue("tap")

func draw(c,t,s) -> void:
	var l = c.life
	var writing := mode=="write"
	var posted := Book.reason(data,l,t,view,true)
	var status := Book.reason(data,l,t,kind,false)
	var buying := mode=="confirm"
	var sending := mode=="post"
	if writing or buying: c.draw_rect(c.SCREEN,Color("112b3c94"))
	c.box(Rect2(25,20,282,50),25,INK,c.CREAM,2,3)
	c.text_at("晴海小铺",Vector2(98,45),20,c.CREAM)
	c.text_at("一二   %d 币"%l.coins,Vector2(226,45),18,Color("ffce7d"))
	c.cta(Rect2(1072,20,182,46),"再想想" if buying else "回小铺" if writing else "回栈桥","rail_back","K",true,18)
	var line:String = "布布    "+PITCH[kind]
	var hint := "每趟选一件  ·  明信片免费寄回家"
	var go := "选这件" if status=="" else ""
	if sending:
		line = "一二    明信片会比火车跑得快吗？" if age<1.65 else "布布    阿橘会帮我们送到家的。"
		hint = "寄给未来的我们   ·   "+Book.VIEWS[view]
		if age>=1.65: go = "回栈桥"
		else: go = ""
	elif buying:
		c.paper(Rect2(400,150,480,343),32)
		Art.gift(c,kind,Vector2(640,271),163)
		c.text_at("要把%s带回家吗？"%Book.GIFTS[kind],Vector2(640,394),26,c.INK)
		c.text_at("一二付 %d 币     剩下 %d 币"%[Book.PRICES[kind],l.coins-Book.PRICES[kind]],Vector2(640,444),20,c.TEAL)
		hint = "一趟旅行只能带一件，按 K 可以换选。"
		go = "确认购买"
	else:
		if writing:
			Art.card(c,Rect2(333,104,614,396),view,l.day,back)
			c.cta(Rect2(977,423,151,48),"看正面" if back else "读背面","rail_hand","H",true,18)
			line = "一二    这张，寄给回到家的我们。"
			hint = "选一张风景，按 H 看看布布写了什么。"
			if data.cards.size()>=Book.LIMIT: hint = "保留最近 12 张。寄出会替换最早一张。"
			go = "投进邮筒"
		else:
			if status!="": hint = status
			if mode=="wrapped": line = "一二    装好啦！布布，回家你来拆。"
			if posted!="":
				line = "布布    "+posted
			else: c.cta(Rect2(857,20,197,46),"寄明信片","rail_write","P",false,18)
	c.paper(Rect2(24,604,976,90),28)
	c.flat.portrait(c,false,Vector2(69,649),26)
	c.flat.portrait(c,true,Vector2(113,649),26)
	c.text_at(line,Vector2(155,631),17 if line.length()>19 else 19,c.INK,0)
	c.text_at(hint,Vector2(155,665),16,c.TEAL,0)
	if buying or sending:
		c.text_at("拾贝   %d / 3"%(3-data.shells.count(0)),Vector2(881,649),20,c.TEAL)
	else:
		for i in 3:
			var title:String = Book.VIEWS[i] if writing else "%s %d"%[Book.GIFTS[i],Book.PRICES[i]]
			c.cta(Rect2(494+166*i,621,157,51),title,"rail_"+["a","b","c"][i],str(i+1),i!=(view if writing else kind),17)
	if go!="": c.cta(Rect2(1018,604,236,90),go,"rail_go","E",false,21)
	else:
		c.paper(Rect2(1018,604,236,90),28)
		c.text_at("寄出中…" if sending else "已打包" if Book.find_entry(data.gifts,"trip",Book.trip_id(l,t))>=0 else "已收藏" if Book.find_entry(data.gifts,"kind",kind)>=0 else "余额不足",Vector2(1136,649),21,c.INK)
	var fade:float = s.dissolve()
	if fade>0.: c.draw_rect(c.SCREEN,Color(c.CREAM,fade))
