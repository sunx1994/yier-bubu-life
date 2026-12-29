extends RefCounted
const PINE := Color("225b54")
const PAPER := Color("fffaed")
const EDGE := Color("dab790")
const HONEY := Color("ffda8e")
const ROSE := Color("a74744")
const Board = preload("res://scripts/morning/moving/board.gd")
const CROPS := {"sofa":Rect2(546,289,182,70),"shelf":Rect2(802,353,119,116),
	"lamp":Rect2(827,249,62,114),"plant":Rect2(486,160,72,103),"kitchen":Rect2(380,141,40,41)}

static func tab(c,rect:Rect2,id:String,label:String,on:bool) -> void:
	var hot:bool = c.hit(rect,id)
	c.box(rect,18,PINE if on else HONEY if hot else Color("f7e9d2"),PINE if on else EDGE,1.5)
	c.text_at(label,rect.get_center(),18,PAPER if on else c.INK)

static func heading(c,s) -> void:
	c.box(Rect2(22,17,257,54),27,PAPER,c.INK,2,4)
	c.icon("home",Vector2(55,44),1.12)
	c.text_at("一起布置我们的家",Vector2(169,44),21)
	if s.page not in ["review","done"]:
		c.paper(Rect2(311,16,582,56),28)
		for i in 4:
			var key:String = ["items","board","photos","toys"][i]
			tab(c,Rect2(318+i*143,23,139,42),"nest_"+key,["挑家具","自由摆放","双联相框","摆玩偶"][i],s.page==key)
	var cost:int = s.total(c)
	c.box(Rect2(920,17,336,54),27,PAPER,c.INK,2,4)
	c.icon("coin",Vector2(948,44),.92)
	c.text_at("一二  "+str(c.life.coins),Vector2(1024,44),19)
	c.draw_line(Vector2(1094,29),Vector2(1094,59),EDGE,2.)
	c.text_at("布置好啦" if s.page=="done" else "待付  %d 币"%cost,Vector2(1172,44),19,ROSE if cost>c.life.coins else PINE)

static func speech(c,s) -> void:
	var width := maxf(336.,c.face.get_string_size(s.line,0,-1,19).x+136.)
	var x := 627.-width*.5
	var y := 44. if s.page in ["review","done"] else 505.
	if s.spot=="tv" and s.page in ["photos","toys"]:
		x = minf(730.,1250.-width)
	c.box(Rect2(x,y-27,width,55),27,Color("183937f5"),EDGE,1.6,4)
	c.flat.portrait(c,s.speaker,Vector2(x+29,y),21)
	c.text_at("布布" if s.speaker else "一二",Vector2(x+78,y),17,HONEY)
	var original:bool = s.page=="review" and s.editor.comparing
	c.text_at("这是原来的样子。" if original else s.line,Vector2(x+width*.5+49,y),19,PAPER)

static func items(c,s) -> void:
	for i in s.ITEMS.size():
		var key:String = s.ITEMS.keys()[i]
		var chosen:bool = s.placed(c.life,key)
		var r := Rect2(42+i*149,561,138,125)
		var hover:bool = c.hit(r,"nest_buy_"+key)
		c.box(r,18,Color("e0f2dd") if chosen else Color("ffedc9") if hover else PAPER,PINE if chosen else EDGE,2)
		var p := r.get_center()
		var source:Rect2 = CROPS[key]
		var size := source.size*minf(118./source.size.x,59./source.size.y)
		c.draw_texture_rect_region(c.tex("flat/upgrades"),Rect2(p-Vector2(0,24)-size*.5,size),Rect2(source.position*1.4,source.size*1.4))
		c.text_at(s.ITEMS[key],p+Vector2(0,20),18)
		if chosen: c.icon("heart",r.position+Vector2(118,19),.63)
		var price:String = "已拥有" if c.life.get(key) else ("撤回 · " if chosen else "")+str(c.PRICES[key])+" 币"
		c.text_at(price,p+Vector2(0,45),16,PINE if chosen else c.FAINT)
	c.cta(Rect2(796,565,204,49),"布布来挑","nest_suggest","",false,19)
	if s.placed(c.life,"plant") or s.placed(c.life,"lamp"):
		c.cta(Rect2(796,629,204,49),"玄关  ↔  床边","nest_move","",true,18)
	else: c.text_at("灯和绿植能换位置",Vector2(898,653),17,c.FAINT)

static func location(file:String) -> String:
	var label := preload("res://scripts/morning/memory/album.gd").location(file)
	var parts := file.get_basename().split("-")
	if parts.size()>2 and parts[-2].begins_with("d") and parts[-1].begins_with("m"):
		var day := parts[-2].substr(1).to_int()
		if day>=1 and day<=1000000: label += "   ·   第 %d 天"%day
	return label

static func photo(c,s,i:int,r:Rect2) -> void:
	c.box(r.grow(8),5,PAPER,EDGE,1.5,3)
	if s.prints[i]:
		c.draw_texture_rect(s.prints[i],r,false)
	else:
		c.box(r,4,Color("f6e9d6"))
		c.icon("heart",r.get_center()-Vector2(0,12),.88)
		c.text_at("等下一张合影" if s.pair[i]=="" else "原图不在相册里",r.get_center()+Vector2(0,17),16,c.FAINT)

static func photos(c,s) -> void:
	for i in 2:
		var r := Rect2(50+213*i,572,176,99)
		photo(c,s,i,r)
		if s.gallery.names.size()>2 or (s.prints[i]==null and s.gallery.names.size()>=2):
			c.hit(r,"nest_left" if i==0 else "nest_right")
			c.box(Rect2(r.position+Vector2(0,70),Vector2(176,29)),5,Color("183937dc"))
			c.text_at("换"+("左" if i==0 else "右")+"边  ›",r.position+Vector2(88,84),16,PAPER)
	if s.complete():
		c.cta(Rect2(471,565,156,49),"左右对调","nest_reverse","",true,18)
		for i in 2:
			var pos:String = s.SPOTS.keys()[i]
			tab(c,Rect2(649+177*i,567,166,49),"nest_put_"+pos,s.SPOTS[pos],s.spot==pos)
		c.text_at("点照片换一张，选好后点摆放位置" if s.gallery.names.size()>2 else "两张合影已选好，点上方位置试摆",Vector2(815,653),17,c.FAINT)
	else:
		c.text_at("两张不同的本地合影，就能摆成一对。",Vector2(744,592),20,PINE)
	if s.spot!="": c.cta(Rect2(471,628,156,49),"收起相框","nest_take","",true,18)

static func toys(c,s) -> void:
	var stock:Array = s.owned(c.life)
	if stock.is_empty():
		c.icon("heart",Vector2(194,620),1.3)
		c.text_at("抓到的玩偶会出现在这里，送给对方的也算哦。",Vector2(533,621),22,PINE)
		return
	for i in stock.size():
		var name:String = stock[i]
		var rect := Rect2(43+108*i,563,99,119)
		var chosen:bool = s.selected==name
		c.hit(rect,"nest_toy_"+name)
		c.box(rect,16,Color("e0f2dd") if chosen else PAPER,PINE if chosen else EDGE,2)
		c.mall.machine.draw_prize(c,s.Crane.TOYS.find(name),rect.get_center()-Vector2(0,12),.61)
		c.text_at(name,rect.get_center()+Vector2(0,41),16)
	if stock.size()<4:
		c.text_at(s.details(c.life,s.selected),Vector2(97+108*stock.size()+76,606),18,PINE)
		c.text_at("每个位置坐一只",Vector2(97+108*stock.size()+76,640),16,c.FAINT)
	for i in 4:
		var perch:String = ["sofa","desk","shelf","away"][i]
		var label:String = s.PERCH.get(perch,"收回收藏")
		if i==2 and not s.placed(c.life,"shelf"): label = "需小书架"
		tab(c,Rect2(600+(i%2)*206,568+floori(i*.5)*63,194,48),"nest_set_"+perch,label,s.toys.get(perch)==s.selected)

static func inspect(c,s) -> void:
	c.dim()
	c.paper(Rect2(58,96,1164,528),32)
	c.flat.portrait(c,true,Vector2(480,152),29)
	c.flat.portrait(c,false,Vector2(800,152),29)
	c.text_at("我们的双联相框",Vector2(640,151),28,PINE)
	for i in 2:
		var x := 364.+552.*i
		var r := Rect2(x-256,209,512,288)
		c.box(r.grow(18),13,Color("e1a566"),Color("9e5e37"),2,4)
		photo(c,s,i,r)
		c.text_at(location(s.pair[i]) if s.pair[i]!="" else "等下一张合影",Vector2(x,553),21)
	for y in [232,441]: c.box(Rect2(631,y,18,38),4,c.GOLD,Color("9e5e37"),2)
	c.icon("heart",Vector2(640,555),1.2)
	c.cta(Rect2(1008,121,172,49),"放回去","nest_back","E",true,19)

static func draw(c,s) -> void:
	if s.page=="inspect":
		inspect(c,s)
		return
	if s.page=="move":
		Board.bar(c,s)
		return
	heading(c,s)
	speech(c,s)
	if s.page=="done":
		c.cta(Rect2(502,599,276,62),"回到家里","nest_back","E")
		return
	c.paper(Rect2(24,546,1232,155),27)
	if s.page=="review":
		var data = c.nest if s.editor.comparing else s
		var list := PackedStringArray()
		for key in s.basket: list.append(s.ITEMS[key])
		var short:String = "、".join(list) if not list.is_empty() else "只挪位置，不买新家具"
		var gifts := 0
		for id in s.Plan.GIFTS:
			if data.points.has(id): gifts += 1
		if gifts>0 and list.is_empty(): short = "布布的礼物  ·  摆好 %d 件"%gifts
		c.text_at("原来的家" if s.editor.comparing else short,Vector2(62,601),19 if list.size()>4 else 22,PINE,0)
		var info:String = "双联相框  ·  "+s.SPOTS.get(data.spot,"未摆放")+"      玩偶  ·  %d 只"%data.toys.size()
		c.text_at(info,Vector2(62,648),19,c.FAINT,0)
		c.cta(Rect2(701,589,210,60),"再挪一挪","nest_edit","",true)
		if s.editor.comparing:
			c.cta(Rect2(935,589,286,60),"返回试摆","nest_compare","E",false,20)
			return
		if s.editor.reviewing:
			c.cta(Rect2(502,589,178,60),"看原样","nest_compare","",true,19)
		var cost:int = s.total(c)
		c.cta(Rect2(935,589,286,60),("一二付 %d 币"%cost if cost else "就这样摆") if cost<=c.life.coins else "还差 %d 币"%(cost-c.life.coins),"nest_yes","E",cost>c.life.coins,21)
		return
	match s.page:
		"items": items(c,s)
		"photos": photos(c,s)
		"toys": toys(c,s)
	c.draw_line(Vector2(1016,566),Vector2(1016,680),EDGE,1.5)
	c.cta(Rect2(1034,565,198,49),"一起看看","nest_review","E",false,19)
	c.cta(Rect2(1034,629,198,49),"放弃试摆","nest_back","",true,18)
