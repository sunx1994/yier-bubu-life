extends RefCounted
## Checkout drafts last only until payment. Paid tickets follow the day, including re-entry.
const Catalog = preload("res://scripts/shop_catalog.gd")
const Life = preload("res://scripts/life.gd")
const Camera = preload("res://scripts/morning/sunday/coffee.gd")
const Food = preload("res://scripts/dining_view.gd")
const Prefix := "duo_order_"
var orders := [[],[]]
var owner := 0
var payer := 0
var line := ""
var age := 0.
var photo := Camera.new()
var shared := false
var sharing := -1.
var topic := 0
var gathering := false
var single := false

func open(c) -> void:
	orders = [[c.store.selection(c.life)],[]]
	owner = 1
	payer = 0
	line = ""
	c.life.panel = "duo_bill"

func price(c,i:int) -> int:
	return c.store.cost(c,Catalog.ITEMS[c.store.kind][i])

func split(c) -> Vector2i:
	var totals := Vector2i.ZERO
	for who in 2:
		for item in orders[who]: totals[who if payer==1 else int(payer==2)] += price(c,item)
	return totals

func pay(c) -> void:
	var l = c.life
	var s = c.store
	var bill := split(c)
	if bill==Vector2i.ZERO:
		line = "至少选一份，咱们可以分着吃。"
		return
	if bill.x>l.coins or bill.y>c.shift.money:
		line = "一二还差 %d 币"% (bill.x-l.coins) if bill.x>l.coins else "布布还差 %d 币"%(bill.y-c.shift.money)
		line += "，换个付法或减一份吧。"
		return
	l.flags.selection = orders[0][0] if orders[0] else orders[1][0]
	l.panel = ""
	s.start(c,"pay",2.1)

func settle(c) -> void:
	var l = c.life
	var kind:String = c.store.kind
	if l.flags.has("paid_"+kind): return
	var bill := split(c)
	if l.coins<bill.x or c.shift.money<bill.y: return
	l.coins -= bill.x
	c.shift.money -= bill.y
	if bill.y>0: l.flags.meal_spend = l.flags.get("meal_spend",0)+bill.y
	l.flags[Prefix+kind] = orders.duplicate(true)
	l.flags["paid_"+kind] = l.flags.selection
	c.message("结好啦，去右边的小圆桌一起吃吧。")
	c.play_cue("done")

func portion(c,slot:int) -> Array:
	var item:String = Catalog.ITEMS[c.store.kind][slot]
	if item=="bakery":
		var info:Array = c.City.HIGHLIGHTS.bakery
		return [info[3],info[5]]
	if item in Catalog.EXTRA: return Catalog.EXTRA[item].slice(1)
	var sample := Life.new()
	sample.minutes = 0
	sample.needs = [50,50,50,50,50]
	sample.serve(item)
	for i in 5: sample.needs[i] -= 50
	return [sample.minutes,sample.needs]

func sit(c) -> void:
	var l = c.life
	var kind:String = c.store.kind
	var key := Prefix+kind
	orders = l.flags.get(key,[[c.store.selection(l)],[]])
	l.flags.erase(key)
	l.flags.erase("paid_"+kind)
	l.flags.erase("selection")
	var minutes := [0,0]
	var stats := [l.needs,c.breakfast.needs]
	single = orders[0].size()+orders[1].size()==1
	shared = orders[0].is_empty() or orders[1].is_empty()
	for who in 2:
		for n in orders[who].size():
			var item:int = orders[who][n]
			var effect := portion(c,item)
			minutes[who] += effect[0]
			for j in 5:
				var part := roundi(effect[1][j]*.5) if shared and n==0 else 0
				stats[who][j] = clampi(stats[who][j]+effect[1][j]-part,0,100)
				stats[1-who][j] = clampi(stats[1-who][j]+part,0,100)
	l.change(0,maxi(minutes[0],minutes[1]),[0,0,0,0,0])
	l.flags.date_visited = true
	c.store.celebrate(c,"吃饱了，再逛逛吧。")
	l.panel = "duo_table"
	age = 0.
	sharing = 0. if shared else -1.
	topic = 0
	line = "一人一半，趁热尝尝！" if shared else "坐到你对面，刚好能看见你笑。"
	c.buttons.clear()

func dishes() -> Array:
	var pair := []
	for i in 2:
		var row:Array = orders[i] if orders[i] else orders[1-i]
		pair.append(row[int(age/3.)%row.size()])
	return pair

func tick(c,dt:float) -> void:
	age += dt
	if is_instance_valid(photo.camera) and age-photo.age>.25:
		var file := photo.develop(c)
		line = "合影收进双熊相册啦。" if file!="" else "合影没存好，请检查相册目录。"
	if sharing>=0. and age-sharing>3.6: sharing = -1.

func key(c,k:Key) -> void:
	var cmd:String = {KEY_1:"add0",KEY_2:"add1",KEY_3:"add2",KEY_TAB:"switch",KEY_P:"payer",
		KEY_BACKSPACE:"less",KEY_E:"go",KEY_ENTER:"go",KEY_ESCAPE:"back",KEY_C:"snap",KEY_F:"share",KEY_T:"talk"}.get(k,"")
	if cmd!="": command(c,"duo_"+cmd)

func command(c,id:String) -> void:
	if not id.begins_with("duo_"): return
	var cmd := id.trim_prefix("duo_")
	var l = c.life
	if l.panel=="duo_bill":
		line = ""
		match cmd:
			"less": orders[owner].pop_back()
			"switch": owner = 1-owner
			"who0","who1": owner = int(cmd=="who1")
			"payer": payer = (payer+1)%3
			"pay0","pay1","pay2": payer = int(cmd.right(1))
			"go": pay(c)
			"back":
				c.store.crowd.player_leaves()
				l.panel = ""
			"add0","add1","add2":
				if orders[owner].size()<6: orders[owner].append(int(cmd.right(1)))
				else: line = "每只熊一单最多六份，吃完还能再点。"
	elif l.panel=="duo_table" and not is_instance_valid(photo.camera):
		match cmd:
			"share":
				if sharing>=0.: return
				if not shared:
					for needs in [l.needs,c.breakfast.needs]: needs[3] = mini(100,needs[3]+4)
				shared = true
				sharing = age
				line = "啊——给你尝尝我的。"
			"talk":
				line = ["你嘴角沾了一点，我帮你擦掉。","下次还坐这张桌子，好不好？","今天的照片，回家摆在窗边吧。"][topic%3]
				topic += 1
			"snap":
				photo.orders = dishes()
				photo.expose(c)
				photo.age = age
			"go","back":
				l.panel = ""
				c.wait_release = true
				c.message("还想吃的话，可以再去挑一份。")
	else: return
	c.buttons.clear()
	c.play_cue("tap")

func draw(c) -> void:
	var s = c.store
	if c.life.panel=="duo_bill":
		s.draw(c)
		c.dim()
		c.paper(Rect2(196,54,888,612),31)
		c.text_at(Catalog.TITLES[s.kind]+"   ·   两只熊的点单簿",Vector2(640,103),28)
		for who in 2:
			var x := 228+421*who
			var r := Rect2(x,145,403,122)
			c.box(r,18,Color("ffebc7") if owner==who else Color("f7ecdb"),c.TEAL if owner==who else Color("dcc4ab"),2)
			c.hit(r,"duo_who%d"%who)
			c.flat.portrait(c,who==1,Vector2(x+43,183),27)
			c.text_at(("一二    %d 币"%c.life.coins if who==0 else "布布    %d 币"%c.shift.money)+("   ·   正在选" if owner==who else ""),Vector2(x+222,180),20)
			var names := []
			for i in 3:
				var count:int = orders[who].count(i)
				if count: names.append(Catalog.DISPLAYS[s.kind][i]+"×%d"%count)
			c.text_at("  ".join(names) if names else "一起分享",Vector2(x+201,231),16,c.TEAL)
		for i in 3:
			var x := 230+i*279
			Food.serve_dish(c,s,i,Vector2(x+130,318),0.)
			c.cta(Rect2(x,354,263,52),"%s  %d 币"%( [Catalog.DISPLAYS[s.kind][i],price(c,i)] ),"duo_add%d"%i,str(i+1),true,19)
		c.text_at(line if line!="" else "Tab 换人选餐   ·   再点同款加一份   ·   只点一份可以分着吃",Vector2(640,437),18,c.TEAL if line=="" else Color("b34437"))
		for i in 3:
			c.cta(Rect2(230+i*279,466,263,49),["一二请客","各付各的","布布请客"][i],"duo_pay%d"%i,"",payer!=i,19)
		var bill := split(c)
		c.text_at("合计 %d 币     一二付 %d   /   布布付 %d"%[bill.x+bill.y,bill.x,bill.y],Vector2(640,548),20)
		c.cta(Rect2(230,579,201,55),"再逛逛","duo_back","Esc",true,18)
		c.cta(Rect2(451,579,241,55),"撤回上一份","duo_less","",true,18)
		c.cta(Rect2(714,579,336,55),"确认付款","duo_go","E",false,21)
		return
	var stage := "sharing" if sharing>=0 else "table"
	Camera.Scene.paint(c,s,dishes(),stage,age-sharing if sharing>=0 else age,c.elapsed,false)
	c.box(Rect2(414,25,452,49),24,Color("193e40ef"))
	c.text_at("%s    ·    一二饱腹 %d     布布饱腹 %d"%[Catalog.TITLES[s.kind],c.life.needs[0],c.breakfast.needs[0]],Vector2(640,50),19,c.CREAM)
	c.paper(Rect2(120,553,1040,143),26)
	c.text_at("布布   "+line,Vector2(640,590),21)
	for i in 4:
		c.cta(Rect2(147+i*251,624,233,49),["分你一口","聊聊天","合影","吃好了"][i],"duo_"+["share","talk","snap","go"][i],["F","T","C","E"][i],i!=3,19)
