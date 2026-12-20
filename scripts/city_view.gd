extends "res://scripts/transit.gd"
const DEEP := Color("173b46")
const MINT := Color("167d79")
const VANILLA := Color("fff7df")
const RED := Color("c95640")

func pill(c,at:Vector2,title:String,id:String,symbol:String,selected:=false) -> void:
	var w:=float(c.face.get_string_size(title,0,-1,18).x)+58.
	var r:=Rect2(at-Vector2(w*.5,20),Vector2(w,40))
	var hot:bool=c.hit(r,id)
	var fill:Color=Color("ffe2a0") if hot else c.CREAM
	if selected: fill=Color("32a190") if hot else MINT
	var text:Color=Color.WHITE if selected else c.INK
	c.box(r,19,fill,Color("faf5e5") if selected else c.INK,2,3)
	if symbol=="M":
		c.disk(Vector2(r.position.x+22,at.y),12,Color.WHITE,MINT,1)
		c.text_at("M",Vector2(r.position.x+22,at.y),15,MINT,1,true)
	else:
		c.icon(symbol,Vector2(r.position.x+22,at.y),.76,text)
	c.text_at(title,Vector2(r.position.x+42,at.y),18,text,HORIZONTAL_ALIGNMENT_LEFT)

func district(p:Vector2) -> String:
	if p.y<-340 and p.x>=2840: return "松果广场"
	if p.y<-340: return "北街口" if p.x>=0 else "西花巷"
	if p.y<300: return "银杏路" if p.x>=0 else "花市路"
	if p.y>705: return "滨河公园" if p.x>0 else "柳岸长堤"
	if p.x< -250: return "西街"
	return "办公园区" if p.x<1280 else "松果里"

func toolbar(c) -> void:
	var l=c.life
	var sky_name:String=["晴天","多云","小雨","小雪"][posmod(l.day,4)]
	if c.timer>0 or l.panel!="" or c.paused: return
	var r:=Rect2(299,24,652,56)
	c.box(r,26,DEEP,Color("fff0c6"),1,4)
	c.text_at(district(l.position),Vector2(325,52),20,VANILLA,HORIZONTAL_ALIGNMENT_LEFT)
	if c.store.pal.who(l)>=0:
		c.text_at(c.store.pal.title(l),Vector2(442,53),16,Color("ffdc85"))
	else: c.text_at(sky_name,Vector2(441,53),15,Color("aad8d3"))
	pill(c,Vector2(540,52),"地图","atlas","home")
	pill(c,Vector2(676,52),"乘地铁","metro","M",true)
	if c.store.pal.who(l)>=0:
		pill(c,Vector2(850,52),"道别  C","stroll","social")
		return
	if not available(l).is_empty(): pill(c,Vector2(1134,126),"约同事  C","stroll","social",true)
	pill(c,Vector2(850,52),"还车  B" if bikes(l) else "骑车 2 币","bike","energy",bikes(l))

func draw_scooter(c,p:Vector2) -> void:
	var view:="side"
	if c.vertical!=0: view="back" if c.vertical<0 else "front"
	var key:="city/scooter_"+view
	var flip:bool=view=="side" and not c.facing_right
	var a:=p-Vector2(0,0 if view=="side" else 13)
	var moving:bool=c.walking
	if moving:
		a.y+=sin(c.elapsed*19)*1.25
		if view=="side":
			var sign_x:=1. if flip else -1.
			for i in 3:
				var x:=fmod(c.elapsed*200+17*i,38.)
				var v:=a+Vector2(sign_x*(89+x),-30-i*12)
				c.stroke([v,v+Vector2(sign_x*(8+10*sin(x/38*PI)),0)],Color("fff6cbba"),2)
	c.shadow(p,222 if view=="side" else 122,43 if view=="side" else 67,.56)
	c.image_at(key+("_blink" if c.blinking() and view!="back" else ""),a,272,.875,flip)
	for layer in ["coat","hat","scarf"]:
		if c.life.get(layer): c.image_at(key+"_"+layer,a,272,.875,flip)

func gates(c,cam:Vector2,labels:bool) -> void:
	for i in GATES.size():
		var at:Vector2=GATES[i]-cam-Vector2(0,30 if i!=3 else 45)
		if at.x< -160 or at.x>1440 or at.y<0 or at.y>960: continue
		if not labels:
			c.shadow(at-Vector2(0,12),318,72,.42)
			var fade:=1.
			if i==3 and c.life.position.y<885:
				fade=lerpf(.22,1.,smoothstep(75.,180.,absf(c.life.position.x-GATES[3].x)))
			c.draw_texture_rect(c.tex("city/metro_gate"),Rect2(at-Vector2(150,240),Vector2(300,240)),false,Color(1,1,1,fade))
		elif at.x>=68 and at.x<=1212 and at.y>=127 and at.y<=679:
			c.hit(Rect2(at-Vector2(106,222),Vector2(212,237)),"gate"+str(i))
			pill(c,at-Vector2(0,minf(at.y-120,121.)),STOPS[i]+"站","gate"+str(i),"M",true)

func points(c,cam:Vector2) -> void:
	gates(c,cam,true)
	var mall_at:Vector2=c.Mall.DOOR-cam
	if mall_at.x>70 and mall_at.x<1210 and mall_at.y>130:
		c.hit(Rect2(mall_at-Vector2(156,225),Vector2(312,234)),"mall")
		pill(c,mall_at-Vector2(0,minf(181.,mall_at.y-111.)),"松果商场","mall","heart",true)
	for key in HIGHLIGHTS:
		var data:Array=HIGHLIGHTS[key]
		var p:Vector2=data[0]-cam
		if p.x<68 or p.x>1212 or p.y<135 or p.y>695: continue
		var river:bool=data[0].y>1200
		var at:=p+Vector2(0,105 if river else -198)
		at.y=clampf(at.y,115,510)
		if river:
			c.hit(Rect2(p-Vector2(76,8),Vector2(152,132)),key)
		else:
			c.hit(Rect2(p-Vector2(72,212),Vector2(144,168)),key)
		var title:String=data[1]
		if key in c.store.Catalog.DOORS: title=c.store.Catalog.TITLES[key]
		elif c.life.flags.has(key): title="已"+title
		elif data[4]>0: title+=" "+str(data[4])
		pill(c,at,title,key,data[2])
	var p:Vector2=c.life.position
	if p.y> -240 and p.y<410:
		for center in [-1280,1280]:
			var x:int=center+(-180 if p.x<center else 180)
			var at:=Vector2(center,165)-cam
			if at.x>70 and at.x<1210 and at.y>106 and at.y<520 and absf(p.x-x)<680:
				pill(c,at,"北街 ↑","north"+str(x),"home")
	if p.y> -680 and p.y< -350:
		for center in [-1280,1280]:
			var x:int=center+(-180 if p.x<center else 180)
			var at:=Vector2(center-cam.x,119)
			if at.x>65 and at.x<1215: pill(c,at,"主街 ↓","south"+str(x),"home")
	if c.note_time<=0:
		var hint:="M 打开地图，B 骑车。沿路口人行道往北逛街，往南到河边。"
		if p.y< -340: hint="北街步行区   ·   点店铺逛一逛，沿路口两边往南回主街。"
		if p.x>2600 and p.y< -340: hint="松果广场    ·    逛三层商场，坐扶梯去二楼抓娃娃。"
		elif c.life.weekend() and p.y>=300 and p.y<=400: hint="周末快乐！按 M 选松果商场，或乘地铁到松果广场站。"
		elif p.y>680: hint="滨河步道   ·   往南到河边，往北沿斑马线回主街。"
		if bikes(c.life): hint="骑行中   ·   WASD 控制方向，B 还车，进入目的地自动还车。"
		if c.has_route: hint="正在"+("骑车" if bikes(c.life) else "步行")+"前往目的地   ·   按方向键可改道"
		c.strip(hint)

func metro_menu(c) -> void:
	c.dim()
	c.paper(Rect2(205,92,870,510),30)
	c.box(Rect2(227,109,826,79),22,DEEP)
	c.disk(Vector2(275,148),24,VANILLA,VANILLA,1)
	c.text_at("M",Vector2(275,148),28,MINT,1,true)
	c.text_at("1 号线   /   "+STOPS[from_stop]+"站",Vector2(319,148),24,VANILLA,HORIZONTAL_ALIGNMENT_LEFT)
	c.text_at("单程  3 金币",Vector2(872,148),20,Color("ffdf92"))
	c.hit(Rect2(978,122,55,52),"cancel")
	c.icon("close",Vector2(1006,148),.9,VANILLA)
	c.stroke([Vector2(279,228),Vector2(279,538)],MINT,8.)
	for i in STOPS.size():
		var y:=228.+62*i
		var here:=i==from_stop
		var can:bool=c.life.coins>=FARE
		var r:=Rect2(311,y-27,727,54)
		var hot:bool=not here and can and c.hit(r,"rail"+str(i))
		c.box(r,17,Color("cbece1") if here else (Color("ffe5ae") if hot else Color("f6e9d6")))
		c.disk(Vector2(279,y),13,c.GOLD if here else VANILLA,MINT,4)
		c.text_at(STOPS[i],Vector2(337,y),21,DEEP,HORIZONTAL_ALIGNMENT_LEFT)
		c.text_at(NEAR[i],Vector2(507,y),17,c.FAINT,HORIZONTAL_ALIGNMENT_LEFT)
		if not here:
			c.text_at("%d 分钟"%ride_time(from_stop,i),Vector2(802,y),18,DEEP)
			c.box(Rect2(890,y-19,131,38),17,MINT if can else c.FAINT)
			c.text_at("乘车  "+str(i+1) if can else "余额不足",Vector2(955,y),18,Color.WHITE)
		else: c.text_at("当前站",Vector2(955,y),18,MINT)
	c.text_at("选择目的地或按数字 1–6 乘车     ·     Esc 出站" if c.life.coins>=FARE else "金币不足，可以按 Esc 出站步行。",Vector2(640,581),16,c.FAINT)

func atlas(c) -> void:
	c.dim()
	c.paper(Rect2(65,86,1150,503),30)
	c.text_at("小熊城",Vector2(106,127),28,DEEP,HORIZONTAL_ALIGNMENT_LEFT)
	c.text_at("你在"+district(c.life.position)+"    ·    选一个目的地，"+("骑车" if bikes(c.life) else "步行")+"过去",Vector2(274,128),18,c.FAINT,HORIZONTAL_ALIGNMENT_LEFT)
	c.hit(Rect2(1134,101,64,55),"cancel")
	c.icon("close",Vector2(1167,126),1)
	c.box(Rect2(91,163,1098,395),19,Color("e4eddc"))
	c.box(Rect2(91,480,1098,78),18,Color("b0dfdf"))
	for x in [378,878]:
		c.stroke([Vector2(x,192),Vector2(x,469)],Color("fffdf1"),27)
	for y in [217,331,451]:
		c.stroke([Vector2(120,y),Vector2(1159,y)],Color("fffdf1"),24)
	for x in [378,878]:
		for y in [217,331,451]: c.disk(Vector2(x,y),10,Color("ffbc66"),Color("faf8ec"),2)
	var nodes:=[
		[184,203,"画室","gallery","heart"],[378,245,"西花巷","gate0","M"],[546,203,"唱片店","record","sound"],
		[702,203,"书店","books","book"],[878,245,"北街口","gate4","M"],[889,196,"电影院","cinema","heart"],
		[185,320,"服装店","cloth","heart"],[359,320,"人才市场","jobs","pc"],[542,320,"办公园区","gate1","M"],
		[737,320,"公司","guide","pc"],[894,320,"咖啡馆","shop1","cup"],[1072,320,"松果里","gate2","M"],
		[176,380,"花店","flower","clean"],[395,380,"小吃店","snackbar","food"],[590,380,"便利店","mart","food"],[773,380,"餐厅","shop0","food"],[1052,380,"烘焙坊","bakery","food"],
		[186,441,"柳岸长堤","harbor","clean"],[530,441,"水果摊","fruit","food"],
		[707,441,"看小鸭","ducks","heart"],[1007,441,"滨河公园","gate3","M"],
		[1072,196,"松果商场","mall","heart"],[1072,246,"松果广场","gate5","M"]]
	if c.life.flags.has("off"): nodes[9]=[737,320,"回家","guide","home"]
	for entry in nodes:
		pill(c,Vector2(entry[0],entry[1]),entry[2],"pin_"+entry[3],entry[4],entry[4]=="M" or entry[3]=="mall")
	c.text_at("柳    河",Vector2(230,518),20,MINT)
	c.text_at("北  ↑      M 为地铁入口    ·    乘到松果广场站可逛商场",Vector2(762,518),17,DEEP)

func train(c) -> void:
	var t:float=RIDE-c.timer
	var platform:=c.tex("city/metro_platform") as Texture2D
	c.draw_texture_rect(platform,c.SCREEN,false)
	# Extend the original five-stop platform sign for the plaza.
	c.box(Rect2(443,154,394,36),15,DEEP)
	c.stroke([Vector2(476,172),Vector2(806,172)],Color("74cbba"),3.)
	for i in STOPS.size(): c.draw_circle(Vector2(476+i*66,172),4.,VANILLA)
	c.disk(Vector2(476+66*(from_stop if t<4.2 else to_stop),172),6,c.GOLD,c.GOLD,1)
	var off:= -1570*pow(1.-smoothstep(.24,1.92,t),1.3)+1570*pow(smoothstep(3.84,5.46,t),1.3)
	c.draw_texture_rect(c.tex("city/metro_train"),Rect2(-256+off,80,1792,304),false)
	var slide:=smoothstep(1.89,2.29,t)*(1.-smoothstep(3.32,3.75,t))
	var w:=90.*(1.-slide)
	if w>.01:
		var doors:=c.tex("city/metro_doors") as Texture2D
		c.draw_texture_rect_region(doors,Rect2(550+off,144,w,204),Rect2(90*slide,0,w,204))
		c.draw_texture_rect_region(doors,Rect2(640+off+90*slide,144,w,204),Rect2(90,0,w,204))
	var cut:=Rect2(1032,290,137,101)
	c.draw_texture_rect_region(platform,cut,cut)
	var board:=smoothstep(2.24,3.31,t)
	if board<1:
		var p:=Vector2(640,493-171*board)
		var key:="bear/back"+(str(int(t*10)%4) if board>0 else "")
		var alpha:=1.-smoothstep(.83,1.,board)
		if c.store.pal.who(c.life)>=0:
			var other:=Vector2(778-137*board,495-171*board)
			c.image_at("hq/people/w%d_%d"%[c.store.pal.who(c.life),1+int(t*10)%5 if board>0 else 0],other,184-27*board,.89,false,0.,Color(1,1,1,alpha))
		c.shadow(p,94,23,.3*alpha)
		c.bear_frame(key,p,187-27*board,.9375,false,0.,Color(1,1,1,alpha))
	c.box(Rect2(370,16,540,56),24,DEEP,Color("9dcfc9"),2,3)
	c.text_at("1 号线      "+STOPS[from_stop]+"    →    "+STOPS[to_stop],Vector2(640,44),22,VANILLA)
	var line:="列车即将到站，请站在黄线外。"
	if t>=1.8: line="车门开启，请有序上车。"
	if t>=3.4: line="开往"+STOPS[to_stop]+"站    ·    全程 %d 分钟"%ride_time(from_stop,to_stop)
	c.strip(line)

func outing_menu(c) -> void:
	var ids:=available(c.life)
	c.dim()
	c.paper(Rect2(262,108,756,458),32)
	var dest:String=c.life.flags.outing_pick
	var where:String="散步"
	if dest in HIGHLIGHTS: where=HIGHLIGHTS[dest][1]
	elif dest in c.store.Catalog.TITLES: where="去"+c.store.Catalog.TITLES[dest]
	elif dest=="mall": where="逛松果商场"
	c.text_at(("周末啦，约谁一起" if c.life.weekend() else "下班啦，约谁一起")+where+"？",Vector2(640,155),26,DEEP)
	var hint:="一起完成活动可获好感 +8、社交 +12，每天一次"
	if bikes(c.life): hint="邀请后自动还车，和朋友一起步行"
	c.text_at(hint,Vector2(640,195),18,c.FAINT)
	c.hit(Rect2(937,122,58,55),"cancel")
	c.icon("close",Vector2(967,150),.8)
	var count:=mini(3,ids.size())
	for j in ids.size():
		var i:int=ids[j]
		var col:=j%3
		var x:=640.+(col-(count-1)*.5)*222.
		var y:=325. if ids.size()<=3 else 274.+j/3*110.
		var r:=Rect2(x-103,y-47,206,94)
		var hot:bool=c.hit(r,"invite_"+str(i))
		c.box(r,22,Color("ffda8d") if hot else Color("f7e6c8"),Color("bd9068"),2,3)
		c.hq.portrait(c,i,Vector2(x-55,y),33)
		c.text_at("%d  %s"%[j+1,Social.PEOPLE[i][0]],Vector2(x+36,y-15),20)
		c.text_at(Social.level(Social.score(c.life,i)),Vector2(x+36,y+15),17,MINT)
	c.cta(Rect2(393,459,238,65),"自己去","alone","E",true,21)
	c.cta(Rect2(657,459,210,65),"改天再约","cancel","",true,20)

func pair(c,feet:Vector2,h:float) -> void:
	var t:float=c.duration-c.timer
	var guest:int=c.store.pal.who(c.life)
	var a:Vector2=c.store.pal.feet-Vector2(c.camera_x,c.camera_y)
	c.shadow(feet,h*.65,32,.37)
	c.paint_bear("idle_blink" if c.blinking() else "idle",feet-Vector2(0,3*absf(sin(t*4))),h,a.x>feet.x)
	if t>.4 and t<3.8:
		var phrase:String="快看！小鸭在排队呢。" if c.animation=="ducks" else OUTING_LINES[guest]
		var q:=a-Vector2(0,199)
		c.box(Rect2(q-Vector2(115,22),Vector2(230,44)),22,VANILLA,c.INK,2,4)
		c.text_at(phrase,q,18)
		c.icon("heart",Vector2((a.x+feet.x)/2,feet.y-155.-13*t),.94)
