extends RefCounted
## Store first sightings and the first shared pair of flavours with the pair save.
const KEYS := {KEY_1:"one",KEY_2:"two",KEY_3:"three",KEY_H:"hold",KEY_C:"snap",KEY_E:"do",
	KEY_ENTER:"do",KEY_SPACE:"do",KEY_K:"back",KEY_ESCAPE:"back",KEY_O:"book",KEY_V:"view",
	KEY_LEFT:"prev",KEY_RIGHT:"next"}
const STOPS := ["云朵冰铺","玻璃船","爱心灯塔"]
const TASTES := ["草莓","芒果","薄荷"]
const FISH := ["小丑鱼","海龟","蝠鲼"]
const PAPER := Color("fff7de")
const INK := Color("19485a")
const PAINT := [Color("da654c"),Color("158a8c"),Color("4375a0")]
const NUM := ["one","two","three"]
var data:Dictionary
var page := 0
var note := ""

static func read(l) -> Dictionary:
	var d := {"marks":[0,0,0],"fish":[0,0,0],"scoops":[0,1],"favorite":-1}
	var raw = l.souvenirs.get("cloud_isle")
	if not raw is Dictionary: return d
	for k in ["marks","fish","scoops"]:
		var row = raw.get(k)
		if not row is Array or row.size()!=d[k].size(): continue
		for i in row.size():
			var limit:int = 2 if k=="scoops" else l.day
			if row[i] is int and row[i]>=0 and row[i]<=limit: d[k][i] = row[i]
	if raw.get("favorite") is int and raw.favorite in [0,1,2] and d.marks[raw.favorite]>0:
		d.favorite = raw.favorite
	return d

func _init(l) -> void:
	data = read(l)
	if data.favorite>=0: page = data.favorite
	elif data.marks[0]==0 and data.fish.count(0)<3: page = 1
	elif data.marks[0]==0 and data.marks[2]>0: page = 2

func command(id:String,l) -> void:
	note = ""
	if id in NUM: page = NUM.find(id)
	if id in ["prev","next"]: page = posmod(page+(1 if id=="next" else -1),3)
	if id=="do" and data.marks[page]>0:
		data.favorite = page
		l.souvenirs.cloud_isle = data
		note = ["布布    下次，第一口还是留给你。","一二    还记得海龟从脚下游过去吗？","布布    开着灯，我就知道你在等我。"][page]

func _seal(c,p:Vector2,i:int) -> void:
	var col:Color = PAINT[i] if data.marks[i] else Color("c0b9a5")
	c.draw_circle(p,71,col)
	c.draw_arc(p,64,0.,TAU,88,PAPER,2.5,true)
	if i==0:
		c.draw_colored_polygon(PackedVector2Array([p+Vector2(-21,0),p+Vector2(21,0),p+Vector2(0,44)]),Color("ffcf7e"))
		for dx in [-15,15]: c.draw_circle(p+Vector2(dx,-7),16,PAPER)
		c.draw_circle(p+Vector2(0,-26),18,Color("ffb2ac"))
		c.draw_circle(p+Vector2(6,-45),6,PAPER)
	elif i==1:
		c.draw_colored_polygon(PackedVector2Array([p+Vector2(-46,-15),p+Vector2(-17,1),p+Vector2(-46,21)]),PAPER)
		c.draw_circle(p,28,PAPER)
		c.draw_circle(p+Vector2(11,-6),4,col)
		for k in 3: c.draw_circle(p+Vector2(31+k*4,-14-10*k),3,PAPER)
	else:
		for j in 4: c.draw_rect(Rect2(p+Vector2(-17+j*2,20-j*15),Vector2(34-4*j,15)),PAPER if j%2==0 else Color("ff8367"))
		c.draw_circle(p+Vector2(0,-27),10,Color("ffdf83"))
		for sign_x in [-1,1]: c.draw_line(p+Vector2(17*sign_x,-27),p+Vector2(42*sign_x,-27),PAPER,4.)
		c.draw_line(p+Vector2(-32,35),p+Vector2(32,35),PAPER,5.)

func draw(c) -> void:
	c.draw_rect(c.SCREEN,Color("0d293caa"))
	c.box(Rect2(119,80,1042,562),32,INK,PAPER,3,7)
	c.text_at("云朵岛   /   双熊旅行手册",Vector2(176,131),28,PAPER,0)
	c.text_at("纪念章    %d / 3"%(3-data.marks.count(0)),Vector2(847,131),20,Color("ffcf70"))
	c.cta(Rect2(967,106,156,49),"收好","isle_back","K",true,18)
	c.box(Rect2(149,179,978,344),18,PAPER)
	for i in 3:
		var x := 313.+325.*i
		if i==page: c.box(Rect2(x-151,188,302,322),14,Color("ffebbe"))
		_seal(c,Vector2(x,280),i)
		var day:int = data.marks[i]
		c.text_at(("最爱 · " if data.favorite==i else "")+STOPS[i],Vector2(x,384),23,INK)
		c.text_at("第 %d 天"%day if day else ["交换一口冰淇淋","观察三种海洋伙伴","给帆船回灯号"][i],Vector2(x,420),17,PAINT[i])
		var info := ""
		if i==0 and day: info = TASTES[data.scoops[0]]+" × "+TASTES[data.scoops[1]]
		elif i==1:
			for n in 3: info += (FISH[n] if data.fish[n] else "？")+"  "
		elif i==2 and day: info = "短   ·   长   ·   短"
		c.text_at(info,Vector2(x,455),17,c.TEAL)
		c.hit(Rect2(x-151,188,302,322),"isle_"+NUM[i])
		if i<2:
			for j in 22: c.draw_line(Vector2(x+162,198+j*14),Vector2(x+162,205+j*14),Color("cdb391"),2.)
	c.flat.portrait(c,false,Vector2(196,575),26)
	c.flat.portrait(c,true,Vector2(239,575),26)
	var phrase := "点选纪念章或按 1 / 2 / 3，选一枚最喜欢的吧。"
	if data.marks.count(0)==0: phrase = "三枚章都齐啦！选一枚最爱，下次翻开手册先看它。"
	c.text_at(note if note!="" else phrase,Vector2(285,577),19,PAPER,0)
	if data.marks[page]>0: c.cta(Rect2(901,548,218,58),"设为最爱","isle_do","E",false,20)
