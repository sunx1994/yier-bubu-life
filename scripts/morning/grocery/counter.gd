extends RefCounted
## Transparent Blender layers. The basket rim sits in front of the real selections.
const Basket = preload("res://scripts/morning/grocery/basket.gd")
const Lunch = preload("res://scripts/morning/lunch/view.gd")
const ART := "morning/grocery/"
const NAVY := Color("163d41f5")
const CENTRE := Vector2(640,426)

static func layer(c,name:String,p:Vector2,width:float,turn:=0.) -> void:
	var tex:Texture2D = c.tex(ART+name)
	var size := tex.get_size()*(width/tex.get_width())
	c.local_frame(p,turn)
	c.daily.frame(c,ART+name,Rect2(-size*.5,size))
	c.local_frame()

static func scene(c,b) -> void:
	var kitchen:bool = b.scene in Basket.KITCHEN
	var t:float = b.time
	var backdrop := "flat/night" if kitchen else "shops/mart"
	var crop := Rect2(213,112,438,240) if kitchen else Rect2(179,109,905,490)
	c.draw_texture_rect_region(c.tex(backdrop),c.SCREEN,crop)
	c.draw_rect(c.SCREEN,Color("9f482417" if kitchen else "59271c26"))
	if not kitchen:
		for i in 17:
			var tint := Color("fff0ce") if i%2 else Color("58af99")
			c.box(Rect2(i*80-39,-42,80,120),26,Color("6a391854"),Color.TRANSPARENT,0,5)
			c.box(Rect2(i*80-39,-45,80,120),26,tint)
			c.draw_line(Vector2(i*80-38,48),Vector2(i*80+39,48),Color("a7603727"),3)
	var happy:bool = b.scene in ["paid","serve"]
	for j in 2:
		var p := Vector2(464+j*352,271+2.4*sin(c.elapsed*2.92+1.41*j))
		var lift := .22
		if b.scene=="drop"+str(1-j): lift = sin(clampf(t/.94,0.,1.)*PI)
		elif b.scene=="cut" and j==0: lift = .68+.32*cos(t*16)
		elif b.scene=="pour" and j==0: lift = sin(t*2.5)
		elif b.scene=="simmer" and j==1: lift = .76+.24*cos(t*7)
		elif b.scene in ["first","second"] and (b.scene=="first")==(j==1): lift = .52+.14*sin(c.elapsed*3.)
		elif happy: lift = 1.
		var frame := 7 if happy or fmod(c.elapsed+.62*j,4.7)<.12 else roundi(6*lift)
		layer(c,("bubu" if j==0 else "yier")+str(frame),p+Vector2(0,6*lift),398.,.016*sin(c.elapsed*2.+j))
	# Counter hides the feet but leaves the faces and reaching paws visible.
	c.local_frame(Vector2(0,34))
	Lunch.counter(c)
	c.local_frame()
	if happy: c.icon("heart",Vector2(640,144+4*sin(t*4)),1.+.12*sin(t*6))
	if kitchen: cook(c,b)
	else: shop(c,b)

static func crate(c,k:int,p:Vector2,enabled:bool) -> void:
	var hot:bool = enabled and c.hit(Rect2(p-Vector2(148,108),Vector2(296,210)),"veg_left" if k%2==0 else "veg_right")
	c.shadow(p+Vector2(0,58),316,82,.39)
	layer(c,"crate"+str(k),p-Vector2(0,8 if hot else 0),310)

static func shop(c,b) -> void:
	var t:float = b.time
	var picking:bool = b.scene in ["first","second"]
	var i := 0 if b.scene in ["first","drop0"] else 2
	if picking or b.scene.begins_with("drop"):
		for j in 2: crate(c,i+j,Vector2(202+876*j,435),picking)
	else:
		for j in 2: crate(c,b.picks[j],Vector2(202+876*j,435),false)
	if b.scene=="paid":
		var rise := smoothstep(0,.48,t)
		c.shadow(CENTRE+Vector2(0,98),284,73,.43)
		layer(c,"bag",CENTRE+Vector2(0,12-40*sin(rise*PI)),237)
		for j in 2:
			layer(c,Basket.IMAGES[b.picks[j]],CENTRE+Vector2(49*(2*j-1),-22-41*sin(rise*PI)),76,.15*(2*j-1))
		return
	var slide := 0.
	if b.scene=="first": slide = -80.*(1.-smoothstep(0.,.46,t))
	if b.scene=="second": slide = 55.*sin(smoothstep(0.,.66,t)*PI)
	var cart := CENTRE+Vector2(slide,14)
	c.shadow(cart+Vector2(0,99),327,59,.51)
	layer(c,"cart",cart,314)
	for j in 2:
		var item:int = b.picks[j]
		if item<0: continue
		var to := cart+Vector2(54*(j*2-1),-23)
		var u := smoothstep(.08,.81,t) if b.scene=="drop"+str(j) else 1.
		var pos := Vector2(202+876*(item%2),400).lerp(to,u)-Vector2(0,98*sin(u*PI))
		layer(c,Basket.IMAGES[item],pos,106.+36*sin(u*PI),.16*(2*j-1)+.4*sin(TAU*u))
	layer(c,"lip",cart,314)

static func cook(c,b) -> void:
	var t:float = b.time
	var at := Vector2(834,451)
	var board := Vector2(396,460)
	var simmer:bool = b.scene=="simmer"
	var made:bool = simmer or b.scene in ["stir","serve"]
	c.shadow(board+Vector2(0,51),450,122,.38)
	layer(c,"board",board,425)
	c.shadow(at+Vector2(0,72),406,102,.44)
	layer(c,Basket.pot(b.picks) if made else "broth",at,337)
	if not made:
		for j in 2:
			var item:int = b.picks[j]
			var spot := board+Vector2(148*j-74,-31)
			if b.scene=="board" or (b.scene=="cut" and t<.45+.74*j):
				c.shadow(spot+Vector2(0,36),112,40,.32)
				layer(c,Basket.IMAGES[item],spot,114)
			else:
				for n in 3:
					var u := smoothstep(.07*n+.31*j,.72+.07*n+.31*j,t) if b.scene=="pour" else 0.
					var p := spot+Vector2((n-1)*41,18 if n%2 else -7)
					p = p.lerp(at+Vector2((j*2-1)*42+n*14,-34+n*11),u)-Vector2(0,102*sin(u*PI))
					layer(c,Basket.IMAGES[item],p,54,.5*n+u*PI)
		if b.scene=="cut":
			var knife := board+Vector2(-66+148*smoothstep(.47,1.,t),-58-19*cos(t*16))
			c.local_frame(knife,-.25)
			c.box(Rect2(-78,-12,79,18),8,Color("8d492b"))
			c.box(Rect2(-4,-10,96,38),8,Color("f7f2df"),Color("c0c4bf"),2)
			c.local_frame()
	if b.scene in ["stir","simmer"]:
		var angle := sin(t*7.) if simmer else 0.
		layer(c,"spoon",at+Vector2(42+34*angle,-77+8*cos(t*7)),59,.46-.26*angle)
	if made:
		for j in 9:
			var u := fmod(t*.64+j*.325,1.)
			c.draw_arc(at+Vector2(-70+j*17+6*sin(TAU*u),-53-78*u),9+3*j%4,-2.2,.9,14,Color(1,.98,.88,.65*sin(PI*u)),3.,true)

static func controls(c,b) -> void:
	var stage:String = b.scene
	var market:bool = stage not in Basket.KITCHEN
	c.box(Rect2(292,20,696,52),26,NAVY,Color("ffe3a9"),1.5)
	var head := "松果鲜蔬 · 周三小市" if market else Basket.recipe(b.picks)
	c.text_at("%s    %s    一二 %d 币    布布 %d 币"%[head,c.life.clock(),c.life.coins,c.shift.money],Vector2(640,46),18,c.CREAM)
	if stage!="simmer":
		c.cta(Rect2(1063,22,190,42),"Esc  回到街上" if market else "Esc  回到厨房","veg_exit","",true,17)
	c.paper(Rect2(72,563,1136,134),25)
	var title := ""
	if stage in ["first","second","drop0","drop1"]:
		var first:bool = stage in ["first","drop0"]
		title = "布布：一二，今晚喝什么汤？你来挑汤底。" if first else "一二：布布，配菜交给你啦。你挑哪样？"
		var who := "布布" if first else "一二"
		c.flat.portrait(c,first,Vector2(417,625),31)
		c.text_at(who,Vector2(417,671),16,c.TEAL)
		c.text_at(title,Vector2(704,602),20)
		var picked := "购物车还是空的，先挑今晚的汤底。"
		if stage=="drop0": picked = "一二挑了"+Basket.NAMES[b.picks[0]]+"，放进购物车。"
		elif stage=="second": picked = "一二挑了"+Basket.NAMES[b.picks[0]]+"。配菜还可以重挑。"
		elif stage=="drop1": picked = "布布挑了"+Basket.NAMES[b.picks[1]]+"，放进购物车。"
		c.text_at(picked,Vector2(704,634),17,c.TEAL)
		if stage=="second": c.cta(Rect2(646,654,116,32),"重新挑","veg_again","",true,15)
		if stage in ["first","second"]:
			for j in 2:
				var k := j if first else 2+j
				c.cta(Rect2(100+864*j,593,216,68),"%s  %d 币"%[Basket.NAMES[k],Basket.PRICES[k]],"veg_left" if j==0 else "veg_right",str(j+1),false,21)
		return
	var dish := Basket.recipe(b.picks)
	var cost := Basket.prices(b.picks,"veg_split")
	var total := cost.x+cost.y
	if stage=="review":
		title = "一二挑了%s，布布挑了%s。今晚就做%s吧！"%[Basket.NAMES[b.picks[0]],Basket.NAMES[b.picks[1]],dish]
		c.cta(Rect2(273,624,192,48),"重新挑","veg_again","",true,18)
		c.cta(Rect2(482,624,192,48),"换配菜","veg_edit","",true,18)
		c.cta(Rect2(691,624,316,48),"去结账  ·  %d 币"%total,"veg_bill","E",false,20)
	elif stage=="bill":
		if b.notice=="":
			title = "%s · 共 %d 币。一二 %d，布布 %d。谁来付？"%[dish,total,cost.x,cost.y]
		else:
			title = b.notice+" 可以重新挑，或换一种付法。"
		c.cta(Rect2(111,624,235,48),"一二请客  %d"%total,"veg_yier","1",false,18)
		c.cta(Rect2(358,624,307,48),"各付各的  一二%d + 布布%d"%[cost.x,cost.y],"veg_split","2",true,17)
		c.cta(Rect2(677,624,235,48),"布布请客  %d"%total,"veg_bubu","3",true,18)
		c.cta(Rect2(924,624,230,48),"重新挑","veg_again","",true,18)
	else:
		match stage:
			"paid":
				var paid:Vector2i = c.life.flags.groceries.paid
				if paid.y==0: title = "一二请客，付了 %d 币。布布把袋子接了过去。"%paid.x
				elif paid.x==0: title = "布布请客，付了 %d 币。布布把袋子接了过去。"%paid.y
				else: title = "各付各的：一二 %d 币，布布 %d 币。布布把袋子接了过去。"%[paid.x,paid.y]
			"board":
				title = "布布：菜洗好啦。香菇我留了两朵小的，切的时候轻一点。" if b.picks[1]==2 else "布布：豆腐好嫩，我轻一点切。你看着锅就好。"
			"cut": title = "布布在切菜。锅里的水快开了，等她切好再放。"
			"add": title = "布布：切好啦。一二，帮我把菜放进锅里吧。"
			"pour": title = "一二：慢一点放，别溅到布布。"
			"stir": title = "一二：再搅一搅，今晚的%s就好啦。"%dish
			"simmer": title = "咕嘟，咕嘟……香味飘到客厅了。"
			"serve": title = "布布：好香呀！汤盛好了，我们一起开饭吧。"
		var action:String = b.primary()
		if action!="":
			var label:String = {"veg_home":"一起回家","veg_cut":"布布切菜","veg_add":"一二放菜","veg_stir":"一起搅拌","veg_serve":"一起开饭"}[action]
			c.cta(Rect2(494,624,292,48),label,action,"E",false,20)
	c.text_at(title,Vector2(640,594 if b.primary()!="" or stage=="bill" else 630),20,c.INK if b.notice=="" else Color("b24b37"))
