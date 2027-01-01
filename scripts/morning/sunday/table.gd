extends "res://scripts/canvas.gd"
## The viewfinder and the live table use the same baked shop, seats, food
## and bear animation frames. The viewfinder has no controls or click ring.
const Food = preload("res://scripts/dining_view.gd")
const Pastry = preload("res://scripts/specialty.gd")
const TABLE := Vector2(962,462)
const GREEN := Color("193f42")
var shop
var items:Array
var shared:bool

var daily := preload("res://scripts/morning/closet/daily.gd").new()

func _ready() -> void:
	setup_canvas()

func _draw() -> void:
	paint(self,shop,items,"snap",1.,1.,shared)

static func paint(c,s,orders:Array,stage:String,t:float,clock:float,ate:bool) -> void:
	var snap := stage=="snap"
	var sharing := stage=="sharing"
	var paid := stage in ["table","sharing","snap"]
	var u := smoothstep(0.,.66,t) if stage=="menu" else 1.
	var zoom := lerpf(1.,4.35 if snap else 3.93,u)
	var center := Vector2(640,360).lerp(Vector2(962,448 if snap else 441),u)
	c.lens = Transform2D(0.,Vector2.ONE*zoom,0.,Vector2(640,360)-center*zoom)
	c.local_frame()
	var base = c.tex("shops/"+s.kind)
	c.draw_texture_rect(base,c.SCREEN,false)
	var giver := 0 if orders[1]==1 else 1
	var gift:int = orders[1-giver]
	var one:bool = s.dinner.single and s.kind in s.Catalog.FOOD and (snap or c.life.panel=="duo_table")
	# Slide the two saucers apart before the receiving bear lifts a bite.
	var slide := smoothstep(.18,.99,t)*(1.-smoothstep(2.64,3.58,t)) if sharing else 0.
	var lift := smoothstep(1.,1.74,t)*(1.-smoothstep(2.2,2.68,t)) if sharing else 0.
	var bite := smoothstep(1.64,2.04,t) if sharing else 0.
	var target := Vector2.ZERO
	var paw := Vector2.ZERO
	var dish := Vector2.ZERO
	for side in 2:
		var brown := side==0
		var sign_x := 1. if brown else -1.
		var feet := Vector2(894,490) if brown else Vector2(1030,496)
		var enjoy := .5-.5*cos(clock*2.66+side*1.35)
		var lean := 0.
		var mouth := 0.
		if snap:
			lean = .38
			mouth = .86 if ate else .15
		elif sharing:
			var begin := .15 if side==giver else 1.09
			lean = smoothstep(begin,begin+.73,t)*(1.-smoothstep(2.59,3.54,t))
			mouth = smoothstep(begin+.46,begin+1.05,t)*(1.-smoothstep(2.94,3.65,t))
		elif paid: mouth = pow(enjoy,2.2)*.83
		var seat := smoothstep(0.,.83,u if brown else u-.16)
		feet += Vector2(sign_x*(lean*8.-(1.-seat)*13.),enjoy*1.65-8.*sin(PI*seat))
		c.shadow(feet,76,16,.38)
		var key := "morning/breakfast/"+("bubu" if brown else "yier")+str(roundi(mouth*9))
		c.local_frame(feet,sign_x*(lean*.043-.017*enjoy))
		c.daily.frame(c,key,Rect2(-61.5,-123.*.936,123,123))
		c.local_frame()
		if sharing and side!=giver:
			target = feet+(Vector2(20,-55) if brown else Vector2(-24,-51))
			paw = feet+(Vector2(20,-30) if brown else Vector2(-18,-27))
	# Restore the round table rim in front of both sets of paws.
	var outline := PackedVector2Array()
	var uv := PackedVector2Array()
	for i in 48:
		var p := TABLE+Vector2(cos(TAU*i/48.)*44.8,sin(TAU*i/48.)*31.5)
		var half := lerpf(35.,45.,smoothstep(444.,467.,p.y))
		p.x = clampf(p.x,TABLE.x-half,TABLE.x+half)
		outline.append(p)
		uv.append(p/Vector2(1280,720))
	c.draw_polygon(outline,PackedColorArray([Color.WHITE]),uv,base)
	if paid:
		for i in 2:
			var p := Vector2(943,462) if i==0 else Vector2(981,464)
			var slot:int = orders[1-i]
			if one:
				if i!=giver: continue
				p = Vector2(962,465)
			if i==giver:
				p = p.lerp(Vector2(962.,477.),slide)
				dish = p
			else: p += Vector2(7. if i==1 else -7.,-10.)*slide
			var portion := .86 if ate else .75+.11*smoothstep(.92,1.24,t) if sharing else 0.
			Food.serve_dish(c,s,slot,p,portion if slot==1 else 0.)
			if slot==0 and s.kind=="cafe":
				for k in 2:
					var w := fposmod(clock*.71+k*.5,1.)
					c.stroke([p+Vector2(sin(w*5.)*2.,-17.-w*13.),p+Vector2(cos(w*5.)*2.,-21.-w*13.)],Color(1,1,1,.72*sin(PI*w)),1.4)
		if sharing and t>.7 and t<2.68:
			var reach := smoothstep(.7,1.,t)*(1.-smoothstep(2.22,2.68,t))
			var from := dish+Vector2(8. if giver==0 else -8.,-6.)
			var at := paw.lerp(from,reach).lerp(target,lift)-Vector2(0,sin(lift*PI)*4.)
			c.stroke([paw,at],Color("977766"),2.45)
			c.stroke([paw-Vector2(0,.4),at],Color("fff3da"),1.25)
			c.disk(at,3.3*maxf(reach,lift),Color("f2dcc1"),Color("977766"),.55)
			var scale := smoothstep(.89,1.13,t)*(1.-bite)
			if s.kind=="restaurant" and scale>.01: Food.Chef.dish(c,at-Vector2(0,3),gift,15.*scale)
			else: Pastry.item(c,s,gift,at-Vector2(0,3),25.*scale,.09*sin(PI*lift))
	if snap or (sharing and t>1.7):
		var heart := 1. if snap else smoothstep(1.7,2.,t)*(1.-smoothstep(3.,3.67,t))
		if heart>.01: c.icon("heart",Vector2(962,405-4.*heart),heart*.57)
	c.lens = Transform2D.IDENTITY
	c.local_frame()

static func controls(c,visit) -> void:
	var stage:String = visit.stage
	var age:float = visit.age
	var l = c.life
	if stage=="snap":
		if age>.64: c.draw_rect(c.SCREEN,Color(1.,.98,.94,1.-smoothstep(.64,1.2,age)))
		return
	if stage=="menu" and age<.65: return
	c.box(Rect2(372,23,536,48),24,GREEN,c.CREAM,1.)
	c.text_at("松果咖啡  ·  周日 %s    一二 %d 币    布布 %d 币"%[l.clock(),l.coins,c.shift.money],Vector2(640,47),18,c.CREAM)
	var line:String = visit.notice
	var a:int = visit.orders[0]
	var b:int = visit.orders[1]
	var total:int = visit.cost(c,a)+visit.cost(c,b)
	if stage=="sharing":
		line = "布布：草莓尖尖，给你。" if b==1 else "一二：第一口，给今天约我的布布。"
		if age>1.87: line = "一二：好甜呀！" if b==1 else "布布：嗯，刚刚好。"
		c.box(Rect2(320,596,640,60),30,GREEN)
		c.text_at(line,Vector2(640,626),24,c.CREAM)
		return
	c.paper(Rect2(122,528,1036,169),30)
	c.flat.portrait(c,not line.begins_with("一二："),Vector2(190,574),30.)
	if line=="":
		match stage:
			"menu": line = "布布：一二，今天想吃什么？咱们留点肚子给草莓蛋糕吧。"
			"bill": line = "一二点了%s，布布点了%s。一共 %d 币，谁来付？"%[visit.NAMES[a],visit.NAMES[b],total]
			"table":
				if l.flags.has("cafe_print") and l.flags.has("shared_cake"):
					line = "布布：蛋糕分过了，合影也收好了。回家摆在窗边吧。"
				elif l.flags.has("cafe_print"):
					line = "布布：合影收好了。要不要再分一口蛋糕？"
				elif l.flags.has("shared_cake"):
					line = "布布：草莓分完了，要不要一起拍张照？"
				elif b==1: line = "布布：草莓尖尖最甜了，第一口给你。"
				elif a==1: line = "布布：你的蛋糕看起来好香呀，第一口留给我好不好？"
				else: line = "布布：今天能和你坐一桌，我就很开心。"
	c.text_at(line,Vector2(653,575),22,c.INK)
	if stage=="menu":
		for i in 3:
			c.cta(Rect2(160+i*234,616,218,55),"%s  %d"%[visit.NAMES[i],visit.cost(c,i)],"sun_pick"+str(i),str(i+1),i!=0,20)
		c.cta(Rect2(862,616,249,55),"先不点","sun_back","",true,20)
	elif stage=="bill":
		var names := ["一二请客  %d"%total,"各付各的","布布请客  %d"%total]
		for i in 3: c.cta(Rect2(160+i*250,616,234,55),names[i],visit.PAY[i],"",i!=0,20)
		c.cta(Rect2(910,616,201,55),"重新选","sun_back","",true,20)
	else:
		var ate:bool = l.flags.has("shared_cake")
		var photo:bool = l.flags.has("cafe_print")
		c.cta(Rect2(170,616,294,55),"聊聊天" if ate else "分一口蛋糕","sun_chat" if ate else "sun_share","" if ate else "E",ate,21)
		if not photo: c.cta(Rect2(492,616,293,55),"一起合影","sun_snap","",not ate,21)
		elif not ate: c.cta(Rect2(492,616,293,55),"聊聊天","sun_chat","",true,21)
		else: c.text_at("已合影，照片在双熊相册",Vector2(640,644),19,c.TEAL)
		c.cta(Rect2(813,616,294,55),"一起回街上","sun_leave","",not photo,21)
