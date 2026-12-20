extends "res://scripts/shops.gd"
const Scene=preload("res://scripts/dining_view.gd")
const Film = preload("res://scripts/cinema_show.gd")
const TASK := {"ticket":"取票中","check_ticket":"检票中","show":"正在放映","sit_read":"翻开书页","meal":"享用中","pay":"结账中","listen":"试听中","discuss":"坐一会儿","corn":"取爆米花"}
const NAVY := Color("173b46")
const HONEY := Color("ffda88")
const ROSE := Color("b45544")

func draw(c) -> void:
	var l=c.life
	crowd.focus(self,c)
	c.draw_texture_rect(c.tex("shops/"+kind),c.SCREEN,false)
	if kind=="restaurant": Scene.kitchen(c,crowd.dining,crowd.clock)
	if kind in NOOK:
		c.shadow(Plan.screen(Vector2(10.,5.375)),219,70,.28)
		c.draw_texture_rect(c.tex("diner/lounge"),Rect2(512,288,256,160),false)
	if kind=="cinema":
		var passed:bool=l.flags.has("checked")
		var pole:=Vector2(512,267)
		var ratio:float=1. if passed else (1.-c.timer/c.duration if c.animation=="check_ticket" else 0.)
		var tip:=pole+Vector2(-6+42*ratio,84*(1.-ratio))
		c.stroke([pole,tip],Color("563131"),9)
		c.stroke([pole,tip],Color("49c194") if passed else Color("e5654a"),6)
		c.disk(pole,6,Color("7df6b7") if passed else HONEY,c.INK,1)
	if c.room_dest.x>=0 and c.room_dest.distance_to(c.room_pos)>.12:
		var p:=Plan.screen(c.room_dest)
		c.shadow(p,46,16,.4)
		c.draw_arc(p,11.+1.4*sin(c.elapsed*9.),0.,TAU,30,Color("fffaf0"),3.,true)
		c.draw_circle(p,5.,c.TEAL)
	var hero:Vector2=c.room_pos
	var friend:=pal.feet
	var sitting:bool=c.animation in ["show","meal","table","sit_read","listen","discuss"] or l.panel=="reader"
	if sitting:
		var to_hero:=Vector2(13.5,6.375) if kind=="cinema" else Vector2(15.25,7.75) if kind in NOOK else Vector2(15.125,Dining.PLAYER_Y if kind in Catalog.FOOD else 7.375)
		var to_pal:=Vector2(14.875,6.375) if kind=="cinema" else Vector2(17.75,7.75) if kind in NOOK else Vector2(17.625,Dining.PLAYER_Y if kind in Catalog.FOOD else 7.375)
		var k:=1. if l.panel=="reader" else smoothstep(0.,.54 if kind=="cinema" else .79,c.duration-c.timer)
		if c.animation=="table": k=smoothstep(0.,.68,crowd.dining.player_time)
		if c.animation=="meal" and kind=="restaurant": k=1.
		hero=hero.lerp(to_hero,k)
		# The companion steps around the far side of the shared table.
		friend=friend.lerp(to_pal,k)
	# The checkout and the people share the same depth order. The register
	# can occlude someone walking along the aisle behind it.
	var actors:=[{"at":Plan.screen(hero).y,"type":"hero"},{"at":0. if kind=="cinema" else 374.,"type":"desk"}]
	if pal.who(l)>=0: actors.append({"at":Plan.screen(friend).y,"type":"friend"})
	if kind=="restaurant": actors.append({"at":Plan.screen(crowd.dining.staff_pos).y,"type":"waiter"})
	for guest in crowd.patrons:
		actors.append({"at":Plan.screen(crowd.dining.guest_position(self,guest)).y,"type":"customer","guest":guest})
	actors.sort_custom(func(a,b): return a.at<b.at)
	for actor in actors:
		match actor.type:
			"hero": draw_player(c,hero,sitting)
			"friend": draw_friend(c,friend,sitting and (l.panel=="reader" or (c.animation=="table" and crowd.dining.player_time>.36) or (c.animation=="meal" and kind=="restaurant") or c.duration-c.timer>.36))
			"desk": crowd.draw_till(self,c)
			"waiter": Scene.waiter(c,crowd.dining,crowd)
			"customer": crowd.draw_patron(c,self,actor.guest)
	crowd.draw_handoff(self,c)
	c.lens=Transform2D.IDENTITY
	c.local_frame()
	if c.animation=="show":
		Film.draw(c,l.flags.ticket,c.duration-c.timer)
	elif c.animation=="listen":
		var center:=Vector2(645,345)
		c.disk(center,82,Color("293041"),c.CREAM,4)
		for radius in [35,42,50,58,66,74]: c.draw_arc(center,radius,0,TAU,72,Color("535662"),1.7,true)
		c.disk(center,28,ROSE,HONEY,2)
		c.draw_circle(center,5,c.CREAM)
		c.draw_circle(center+Vector2.from_angle(c.elapsed*4)*21,3,HONEY)
		for j in 10:
			var h:=12.+33.*absf(sin(c.elapsed*6.+j*3.7))
			c.box(Rect2(574+j*15,489-h,10,h),5,c.TEAL)
	elif c.animation=="discuss":
		var phrase:String="一起坐一会儿，真好。" if pal.who(l)>=0 else "今天的街上真热闹。"
		if kind=="gallery": phrase=["那扇窗里还亮着灯呢。","好想沿这条小路走走！","它的耳朵真像两片叶子。"][selection(l)]
		c.box(Rect2(817,284,307,45),22,c.CREAM,c.INK,2,3)
		c.text_at(phrase,Vector2(970,306),18)
	if l.panel!="" or c.animation=="show": return
	top(c)
	if c.timer<=0. and not c.paused: markers(c)

func draw_friend(c,p:Vector2,sitting:bool) -> void:
	var feet:=Plan.screen(p)
	var n:=pal.who(c.life)
	if sitting:
		if kind=="cinema": c.image_at("shops/back"+str(n),feet,147,.875)
		else:
			var blink:bool=fmod(c.elapsed,2.8)<.18
			c.image_at("hq/people/"+str(n)+("b" if blink else ""),feet-Vector2(0,6.+sin(c.elapsed*4.)),155,.875)
	else: pal.draw_walker(c,feet,132.)
	if kind=="cinema": Film.foreground(c,p)

func draw_player(c,p:Vector2,sitting:bool) -> void:
	var foot:=Plan.screen(p)
	var t:float=c.duration-c.timer
	if sitting:
		if kind=="cinema": c.paint_bear("back",foot,108.)
		else:
			var anchor:=foot-Vector2(0,12.+1.6*sin(4.*t))
			if c.animation=="meal":
				Scene.player_meal(c,self,anchor)
			elif c.animation=="discuss": c.bear_frame(c.motion_key("chat"),anchor,119.,.9375,true)
			else:
				c.paint_bear("sit",anchor,112.,false)
				if kind=="books":
					c.icon("book",anchor-Vector2(-13,22),1.05)
	else:
		c.shadow(foot,69,17,.45)
		var frame:=int(c.step_phase)%8
		var flip:bool=c.facing_right
		var pose:="front_blink" if c.blinking() else "front"
		if c.walking:
			pose="walk"+str(frame)
			if c.vertical!=0:
				pose=("down" if c.vertical>0 else "back")+str(frame/2)
				flip=false
		elif c.vertical<0 or c.animation in ["ticket","corn"]: pose="back"
		elif c.vertical==0: pose="idle_blink" if c.blinking() else "idle"
		var bob:=2.4*absf(sin(frame*PI/4.)) if c.walking else 1.2*sin(c.elapsed*3.)
		if c.animation in ["ticket","pay","check_ticket","corn"]:
			bob+=3.*sin(minf(1.,t*1.65)*PI)
			if c.animation=="pay":
				foot.x-=7.*sin(PI*smoothstep(.71,.998,crowd.progress(c)))
		var holding:bool=kind=="cafe" and c.life.flags.get("paid_cafe",-1)==0
		var reaching:bool=c.animation in ["pay","demo"] and crowd.progress(c)>.757
		var behind:bool=pose.begins_with("back")
		if holding and behind: crowd.carry(c,foot,flip,bob,true)
		if reaching or holding:
			# Keep the matching sleeves, hat and scarf for the original body frame.
			var grip:=pose
			if reaching:
				var f:=crowd.progress(c)
				grip="reach"+str(clampi(1+int((f-.757)*29.),1,4)) if f<.963 else "idle"
				pose="idle"
			c.bear_frame("staff/hold_"+grip,foot-Vector2(0,bob),111.,.9375,flip,0.,Color.WHITE,"bear/"+pose)
		else:
			c.paint_bear(pose,foot-Vector2(0,bob),111.,flip)
		if holding:
			if not behind: crowd.carry(c,foot,flip,bob,false)
		elif kind in Catalog.FOOD and c.life.flags.has("paid_"+kind):
			var at:=foot+Vector2(23 if flip else -23,-25-bob)
			if kind=="restaurant": crowd.prop(c,7,at,45.,-.17)
			else: Specialty.item(c,self,selection(c.life),at,46.)
		if kind=="books" and selection(c.life)>=0 and c.animation!="pay":
			var cover:=Color(Catalog.BOOKS[selection(c.life)][2])
			var at:=foot+Vector2(22 if flip else -22,-23-bob)
			c.box(Rect2(at-Vector2(9,12),Vector2(18,24)),3,cover,c.INK,1,2)
			c.stroke([at-Vector2(5,7),at+Vector2(5,-7)],HONEY,2)
		if c.animation=="check_ticket" or (c.animation in ["pay","ticket"] and t<.54):
			var origin:=foot-Vector2(0,109+9*sin(t*PI))
			if c.animation=="check_ticket": origin=origin.lerp(Vector2(512,263),smoothstep(.35,.95,t))
			c.box(Rect2(origin-Vector2(28,15),Vector2(56,30)),5,HONEY,c.INK,2)
			c.icon("coin" if c.animation=="pay" else "heart",origin,.65)
	if kind=="cinema": Film.foreground(c,p)

func top(c) -> void:
	var l=c.life
	var title:String=Catalog.TITLES[kind]
	var hint:=label(l)
	if kind=="cinema":
		if l.flags.has("cinema"): hint="放映结束  ·  欢迎下次再来"
		elif l.flags.has("ticket"): hint+=("  ·  第 2 排" if l.flags.has("checked") else "  ·  待检票")
	elif hint=="":
		hint={"books":"挑一本书，去窗边试读","record":"挑选唱片，去窗边试听","gallery":"走近作品，看看细节"}.get(kind,"挑选商品，再到柜台结账")
	elif kind in Catalog.FOOD:
		hint+="  ·  已付款" if l.flags.has("paid_"+kind) else "  ·  待结账"
	var service_hint:=crowd.instruction(self,c)
	if service_hint!="": hint=service_hint
	if kind=="restaurant":
		if label(l)=="": hint="先选一道菜，再到左边下单"
		if l.flags.has("paid_restaurant") and c.animation!="table":
			hint=label(l)+("  ·  请慢用" if c.animation=="meal" else "  ·  右下角入座等菜")
	if waiting: hint="等"+pal.title(l)+"走到座位旁"
	c.box(Rect2(298,24,654,55),26,NAVY,Color("fff0c6"),1,3)
	c.text_at(title,Vector2(368,51),21,HONEY)
	c.stroke([Vector2(438,36),Vector2(438,66)],Color("54757a"),1.8)
	c.text_at(hint,Vector2(622,51),18,c.CREAM)
	if pal.who(l)>=0:
		c.hq.portrait(c,pal.who(l),Vector2(850,52),19)
		c.text_at(pal.title(l),Vector2(903,51),18,HONEY)

func markers(c) -> void:
	var l=c.life
	var next:=primary(c)
	if kind=="cinema":
		c.hit(Rect2(259,123,197,155),"cash")
		c.hit(Rect2(147,130,112,142),"popcorn")
		c.hit(Rect2(475,253,73,204),"verify")
		c.hit(Rect2(624,293,509,260),"seat")
		c.city.pill(c,Vector2(192,153),"爆米花 5","popcorn","food")
		c.city.pill(c,Vector2(414,128),"已购票" if l.flags.has("ticket") else "售票台","cash","coin",next=="cash")
		c.city.pill(c,Vector2(521,229),"已检票" if l.flags.has("checked") else "检票口","verify","heart",next=="verify")
		if not l.flags.has("cinema"):
			c.city.pill(c,Vector2(885,339),"第 2 排入座","seat","heart",next=="seat")
		c.hit(Rect2(215,452,211,85),"shop_exit")
		c.city.pill(c,Vector2(326,498),("回商场" if c.life.flags.has("mall_floor") else "出口"),"shop_exit","left",next=="shop_exit")
	else:
		for i in 3:
			var loc:=Vector2(310+i*344,119+i*18)
			var txt:String=Catalog.DISPLAYS[kind][i]
			if kind=="restaurant" and i==1: loc=Vector2(788,122)
			var sym:String={"books":"book","record":"sound","gallery":"heart","cloth":"heart","flower":"clean","cafe":"cup"}.get(kind,"food")
			c.hit(Rect2(loc.x-117,loc.y,234,158),RACKS[i])
			c.city.pill(c,loc,txt,RACKS[i],sym,next==RACKS[i])
		c.hit(Rect2(124,337,276,161),"cash")
		c.hit(Rect2(845,418 if kind in Catalog.FOOD else 395,237,128),"seat")
		c.hit(Rect2(527,485,184,56),"shop_exit")
		var cashier:=caption(c,"cash") if kind in ["record","gallery"] else "收银台"
		c.city.pill(c,Vector2(198,300 if kind in NOOK else 265),cashier,"cash","social" if cashier=="问店员" else "coin",next=="cash")
		c.city.pill(c,Vector2(962,546) if kind in Catalog.FOOD else Vector2(972,371),caption(c,"seat"),"seat","book" if kind=="books" else "heart",next=="seat")
		c.city.pill(c,Vector2(619,523),("回商场" if c.life.flags.has("mall_floor") else "出口"),"shop_exit","left",next=="shop_exit")

func frame(c,r:Rect2,title:String) -> void:
	c.paper(r,30)
	c.text_at(title,Vector2(640,r.position.y+44),27,NAVY)
	var x:=r.end.x-47.
	c.hit(Rect2(x-28,r.position.y+15,56,58),"close_shop")
	c.icon("close",Vector2(x,r.position.y+44),.92)

func cover(c,n:int,p:Vector2,scale:float) -> void:
	var b:Array=Catalog.BOOKS[n]
	var r:=Rect2(p-Vector2(61,78)*scale,Vector2(122,156)*scale)
	c.box(r,8,Color(b[2]),c.INK,2,5)
	c.stroke([r.position+Vector2(10,5)*scale,r.position+Vector2(10,150)*scale],Color("302b3645"),4*scale)
	var center:=p+Vector2(4,1)*scale
	c.disk(center,34*scale,Color("ffecbc"),Color("ffffff96"),2)
	match n/2:
		0:
			c.draw_circle(center-Vector2(4,6)*scale,20*scale,Color(b[2]))
			c.draw_circle(center+Vector2(2,-11)*scale,15*scale,Color("ffecbc"))
			c.stroke([center+Vector2(-9,5)*scale,center+Vector2(8,17)*scale],c.INK,3*scale)
		1:
			for i in [-1,1]:
				var a:=center+Vector2(9*i,11)*scale
				c.polygon([a+Vector2(-20,0)*scale,a+Vector2(0,-24-i*4)*scale,a+Vector2(20,0)*scale],c.TEAL if i==1 else Color(b[2]))
		_:
			for i in [-1,1]:
				c.box(Rect2(center+Vector2(i*8-5,-24)*scale,Vector2(10,23)*scale),5,Color(b[2]))
			c.draw_circle(center+Vector2(0,6)*scale,17*scale,Color(b[2]))
			for i in [-1,1]: c.draw_circle(center+Vector2(i*6,6)*scale,2*scale,c.CREAM)
	for y in [-56,56]:
		c.stroke([center+Vector2(-30,y)*scale,center+Vector2(30,y)*scale],HONEY,1.5)

func menu(c) -> void:
	var l=c.life
	c.dim()
	match l.panel:
		"titles":
			frame(c,Rect2(241,95,798,470),Catalog.DISPLAYS.books[rack]+"  ·  选一本带去试读")
			for i in 2:
				var n:=rack*2+i
				var b:Array=Catalog.BOOKS[n]
				var x:=463.+i*354
				cover(c,n,Vector2(x,262),1.)
				c.text_at("《"+b[0]+"》",Vector2(x,381),23,NAVY)
				c.text_at(b[1],Vector2(x,420),18,c.FAINT)
				c.hit(Rect2(x-150,178,300,258),"pick"+str(i))
				c.cta(Rect2(x-122,456,244,66),"拿起这本" if n not in l.library else "再读一次","pick"+str(i),str(i+1),false,21)
		"reader":
			var n:=home_book if l.place!="store" else selection(l)
			var b:Array=Catalog.BOOKS[n]
			frame(c,Rect2(185,110,910,452),"《"+b[0]+"》")
			cover(c,n,Vector2(371,338),1.48)
			c.stroke([Vector2(513,198),Vector2(513,509)],Color("e6d6bb"),2.)
			for j in 3:
				c.text_at(b[3+j+page*3],Vector2(560,246+56*j),21,c.INK,HORIZONTAL_ALIGNMENT_LEFT)
			c.text_at("%d  /  2"%(page+1),Vector2(807,415),17,c.FAINT)
			if page==1: c.cta(Rect2(548,452,188,64),"上一页","previous","",true,20)
			c.cta(Rect2(777,452,250,64),"下一页" if page==0 else "合上书","turn","E",false,21)
		"tickets":
			frame(c,Rect2(198,91,884,485),"北街影院  ·  今日放映")
			for i in 2:
				var x:=438.+i*404
				Film.poster(c,i,Vector2(x,289),366.)
				c.hit(Rect2(x-183,186,366,210),"pick"+str(i))
				c.text_at("《"+Catalog.FILMS[i]+"》",Vector2(x,426),23,NAVY)
				c.cta(Rect2(x-134,459,268,61),"买票   12 金币","pick"+str(i),str(i+1),false,20)
			c.text_at("片长 90 分钟  ·  "+("已留好相邻座位，同行人自付票款" if pal.who(l)>=0 else "买票后请到右手边检票"),Vector2(640,547),17,c.FAINT)
		"take":
			frame(c,Rect2(348,166,584,330),"确认结账")
			var total:=Catalog.BOOK_COST if kind=="books" else cost(c,selected_id(l))
			c.text_at(label(l),Vector2(640,278),28,NAVY)
			c.icon("coin",Vector2(576,344),.95)
			c.text_at("%d 金币"%total,Vector2(663,344),22,ROSE)
			c.cta(Rect2(398,393,211,65),"再逛逛","close_shop","",true,21)
			c.cta(Rect2(635,393,242,65),"确认付款","pick0","1",false,21)
		"goods","library":
			var home:bool=l.panel=="library"
			frame(c,Rect2(275,129,730,416),"我的藏书" if home else "选一件带回家")
			for i in (l.library.size() if home else Catalog.HOME.size()):
				var title:String
				if home: title=Catalog.BOOKS[l.library[i]][0]
				else: title="%s  ·  %d 金币"%[Catalog.HOME_NAMES[i],cost(c,Catalog.HOME[i])]
				c.cta(Rect2(311+i%2*342,231+i/2*96,315,74),title,"pick"+str(i),str(i+1),true,20)
		"art":
			frame(c,Rect2(351,95,578,481),"《"+Catalog.DISPLAYS.gallery[rack]+"》")
			var texture:Texture2D=c.tex("shops/gallery")
			var center:=Vector2(313+rack*343,174+rack*19)
			c.draw_texture_rect_region(texture,Rect2(449,193,382,225),Rect2(center-Vector2(117,69),Vector2(234,138)))
			c.text_at(["月光落在屋顶，只有一扇窗还醒着。","穿过草坡，就能听见山风。","花园里最守时的客人。"][rack],Vector2(640,454),19,c.INK)
			c.cta(Rect2(503,490,274,58),"记住这幅画","pick0","1",false,20)
