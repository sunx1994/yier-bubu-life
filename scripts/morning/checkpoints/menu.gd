extends RefCounted

static func draw(c) -> void:
	c.dim()
	c.paper(Rect2(310,78,660,564),30)
	if c.save_confirm!="":
		var verb:String = {"new":"重新开始","copy":"覆盖存档","load":"读取存档","discard":"直接退出"}[c.save_confirm]
		var tip := "将替换存档 %d 的进度，其他存档不变。"%c.profiles.selected
		if c.save_confirm in ["load","discard"]: tip = "上次保存后的操作会丢失。"
		c.text_at(verb+"？",Vector2(640,238),32)
		c.text_at(tip,Vector2(640,323),21)
		c.cta(Rect2(368,458,256,66),"取消","back","",true)
		c.cta(Rect2(656,458,256,66),verb,"yes")
	elif c.save_page!="":
		select_slot(c)
	else:
		pause(c)

static func select_slot(c) -> void:
	var p = c.profiles
	var startup:bool = c.save_page=="welcome"
	c.text_at("早安，布布" if startup else "选择存档",Vector2(640,135),32)
	c.text_at(c.save_hint if c.save_hint!="" else "选一个存档，接着上次的进度玩。",Vector2(640,183),19)
	for i in 3:
		var r := Rect2(355,217+i*87,570,72)
		var active:bool = p.selected==i+1
		var row:Dictionary = p.rows[i]
		var hot:bool = c.hit(r,"row_%d"%(i+1))
		c.box(r,20,Color("ffe4aa" if active else ("fff3db" if hot else "fffaf0")),Color("cb843b" if active else "dfc9ae"),2,3)
		var y := r.get_center().y
		c.text_at("存档 %d"%(i+1),Vector2(413,y),20)
		c.text_at(row.label,Vector2(640,y),19)
		c.text_at(row.kind,Vector2(867,y),18,Color("307773"))
	if not startup:
		c.cta(Rect2(355,480,268,44),"返回暂停菜单","back","",true,18)
		c.cta(Rect2(646,480,279,44),"新游戏","new","",true,18)
	c.cta(Rect2(355,548,268,58),"新游戏" if startup else "保存到这里","new" if startup else "copy","",true)
	if p.rows[p.selected-1].file!="":
		c.cta(Rect2(646,548,279,58),"继续游戏" if startup else "读取存档","load","E")
	else:
		c.text_at("暂无可读进度",Vector2(786,578),20,Color("927762"))

static func pause(c) -> void:
	var p = c.profiles
	var safe:bool = c.slot.allowed(c,false,true)
	c.text_at("早安，布布   ·   存档 %d"%p.current,Vector2(640,148),30)
	c.text_at(p.saved if p.saved!="" else "尚未保存",Vector2(640,216),20)
	var tip := "自动档和手动档分别保存。按 F3 读取手动档。"
	if not safe: tip = "请先结束动作，回到家、办公室或人行道再保存。"
	elif p.failed: tip = "自动保存失败，请检查存储空间。"
	if c.save_hint!="": tip = c.save_hint
	c.text_at(tip,Vector2(640,266),19,Color("307773" if safe and not p.failed else "a34429"))
	c.cta(Rect2(359,320,562,62),"继续游戏","resume","E")
	if safe:
		c.cta(Rect2(359,407,270,60),"保存游戏","save","F2",true)
		c.cta(Rect2(651,407,270,60),"管理存档","manage","",true)
		c.cta(Rect2(359,495,562,60),"保存并退出","save_exit")
	else:
		c.text_at("现在退出，只能从上次保存的位置继续。",Vector2(640,458),20)
	var r := Rect2(493,574,294,44)
	c.text_at("退出，不再保存",r.get_center(),18,Color("a34429") if c.hit(r,"discard") else c.INK)
