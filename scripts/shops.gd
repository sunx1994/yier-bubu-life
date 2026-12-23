extends "res://scripts/indoor.gd"
## A trip has distinct door, browsing, payment, seating and reward states.
## Durable facts are on Life. A transient dialog never confirms a purchase on load.
const Catalog = preload("res://scripts/shop_catalog.gd")
const Plan = preload("res://scripts/hq.gd")
const Companion = preload("res://scripts/companion.gd")
const Social = preload("res://scripts/colleagues.gd")
const Dates = preload("res://scripts/dates.gd")
const DateMeet = preload("res://scripts/date_meet.gd")
const RACKS := ["rack0","rack1","rack2"]
const NOOK := ["books","gallery","record"]
const PANELS := ["titles","reader","tickets","goods","take","library","art"]
const CINEMA_BLOCKS := [Rect2(0,0,7.6,3.125),Rect2(0,5.125,2.125,3.75),
	Rect2(7.125,0,.875,4.1),Rect2(7.125,6.375,.875,3.625),Rect2(7.75,0,12.25,1.875),
	Rect2(9.75,3.75,8.875,1.375),Rect2(9.75,6.125,8.875,1.375),Rect2(9.75,8.5,8.875,1.5)]
const GATE := Rect2(7.125,3.875,.875,2.75)
const TRACKS := [[392,493,587,659,587,440,349,392],[523,659,784,880,784,659,587,523],[294,440,587,659,587,440,330,392]]
const Specialty=preload("res://scripts/specialty.gd")
const Dining=preload("res://scripts/dining.gd")
const Crowd=preload("res://scripts/service_view.gd")
var crowd:=Crowd.new()
var pal := Companion.new()
var kind := ""
var spots := {}
var rack := 0
var page := 0
var home_book := 0
var waiting := false
var fresh := true
var recent := ""
var beat := -1

func clear() -> void:
	super.clear()
	waiting=false

func restore(c) -> void:
	var l=c.life
	if crowd.linked and (l.place!="store" or not l.flags.has("mall_floor")):
		crowd.player_leaves()
		crowd=Crowd.new()
	if l.panel in PANELS: l.panel=""
	if l.place=="street":
		if l.panel in ["cafe","mart","cloth","snackbar"]: l.panel=""
		if pal.who(l)>=0: pal.meet(c)
		return
	if l.place!="store": return
	kind=l.flags.get("shop","")
	if kind not in Catalog.TITLES:
		l.place="street"
		l.panel=""
		return
	fresh=true
	layout(l)
	if l.flags.has("mall_floor"):
		c.mall.flow.prepare(c.mall,l)
		crowd=c.mall.flow.branches[kind].crowd
	else:
		crowd.reset(self,l.day)
	var p=l.flags.get("shop_feet")
	c.room_pos=p if p is Vector2 and p.is_finite() and can_stand(p) and not locked(l,p) else spots.shop_exit
	pal.reset(Vector2(nearest(c.room_pos+Vector2(1.75,0)))/GRID)
	if locked(l,pal.feet): pal.reset(c.room_pos-Vector2(1.75,0))

func layout(l) -> void:
	spots={"shop_exit":Vector2(10,8.875),"cash":Vector2(6.5,7.5),"seat":Vector2(13.5,7.5)}
	for j in 3: spots[RACKS[j]]=Vector2(3.5+j*6.5,3.25 if kind in NOOK else 2.625)
	if kind=="cinema":
		spots={"shop_exit":Vector2(4.5,8.875),"cash":Vector2(3.5,3.5),"popcorn":Vector2(1.5,3.5),
			"verify":Vector2(6.625,5.25),"seat":Vector2(13.5,5.625)}
	elif kind in Catalog.FOOD:
		spots.seat=Vector2(14.25,Dining.PLAYER_Y)
		if kind=="restaurant": spots.rack1=Vector2(10.,4.)
	elif kind not in NOOK:
		spots.seat=Vector2(14.25,7.375)
	configure(l)

func configure(l) -> void:
	if kind=="cinema":
		var walls:=CINEMA_BLOCKS.duplicate()
		if not l.flags.has("checked"): walls.append(GATE)
		build_grid(Vector2i(20,10),Plan.YAW,Rect2(.5,.5,19,9),walls)
	elif kind in NOOK:
		build_grid(Vector2i(20,10),Plan.YAW,Rect2(.5,1.625,19,7.875),[
			Rect2(1.25,1.5,4.5,1.5),Rect2(7.75,1.5,4.5,1.5),Rect2(14.25,1.5,4.5,1.5),
			Rect2(0,5.125,6.125,4.875),Rect2(13.875,5.125,6.125,4.875),
			Rect2(8.25,4.625,3.5,1.5)])
	elif kind in Catalog.FOOD:
		var blocks:=[Rect2(0,5.875,6.125,4.125),Rect2(18.25,8.25,1.75,1.75)]
		for y in [Dining.GUEST_Y,Dining.PLAYER_Y]:
			blocks.append(Rect2(14.625,y-1.,3.625,2.125))
		if kind=="restaurant": blocks.append(Rect2(7.5,0,4.875,3.625))
		build_grid(Vector2i(20,10),Plan.YAW,Rect2(.5,2.125,19,7.375),blocks)
	else:
		build_grid(Vector2i(20,10),Plan.YAW,Rect2(.5,2.125,19,7.375),[
			Rect2(0,5.875,6.125,4.125),Rect2(14.625,5.875,3.625,2.875),Rect2(18.25,8.25,1.75,1.75)])
	pal.grid=grid
	pal.clear()
	pal.aim=Vector2.INF

func plan(start_pos:Vector2,end:Vector2) -> bool:
	# The front aisle keeps departing customers out of the oncoming queue.
	if kind=="cinema" or start_pos.distance_to(spots.cash)>.7 or end not in [spots.seat,spots.shop_exit] or crowd.line.is_empty():
		return super.plan(start_pos,end)
	var from:=start_pos
	var path:=PackedVector2Array()
	for via in [Vector2(6.625,8.875),Vector2(end.x-1.25,8.875),end]:
		if not super.plan(from,via): return false
		path.append_array(route.slice(cursor))
		from=via
	route=path
	cursor=0
	return true

func locked(l,p:Vector2) -> bool:
	return kind=="cinema" and not l.flags.has("checked") and p.x>=7.125

func entrance(c,shop:String) -> Vector2:
	if shop=="mall": return c.Mall.DOOR
	if shop in Catalog.MAIN: return Vector2(Catalog.MAIN[shop],334)
	return c.City.HIGHLIGHTS[shop][0]

func outside(c,id:String) -> bool:
	var l=c.life
	if l.panel=="outing":
		if id=="cancel":
			l.panel=""
			l.flags.erase("outing_pick")
			c.save()
		elif id=="alone" or id.begins_with("invite_"):
			var shop:String=l.flags.outing_pick
			if id!="alone":
				var guest:=int(id.trim_prefix("invite_"))
				if guest not in c.city.available(l): return true
				l.flags.partner=guest
				c.City.park(l)
				var behind:=1 if shop!="stroll" and entrance(c,shop).x<l.position.x else -1
				pal.meet(c,behind)
				c.play_cue("start")
			l.flags.erase("outing_pick")
			l.panel=""
			c.buttons.clear()
			if shop in c.City.RIVERS: c.city.command(c,shop)
			elif shop!="stroll": depart(c,shop)
			if pal.who(l)>=0: c.message(pal.title(l)+"来啦，一起走吧！")
			c.save()
		return true
	if l.panel!="": return false
	if id=="stroll" and c.Traffic.in_road(l.position.y):
		c.message("先过完斑马线再联系同事吧。")
		return true
	if id=="bike" and pal.who(l)>=0:
		c.message("和"+pal.title(l)+"一起步行或坐地铁吧。")
		return true
	if id=="stroll" and pal.who(l)>=0:
		c.message("和"+pal.title(l)+"道了别。")
		l.flags.erase("partner")
		c.save()
		return true
	if id.begins_with("door_"):
		var shop:=id.trim_prefix("door_")
		if shop in Catalog.TITLES or shop=="mall": depart(c,shop)
		return true
	if id=="cafe": id="shop0" if l.position.x<1280 else "shop1"
	if not (id in Catalog.DOORS or id in ["mall","stroll"] or id in c.City.RIVERS): return false
	var key:String=Catalog.DOORS.get(id,id)
	c.stop_route()
	c.buttons.clear()
	if pal.who(l)<0 and not c.city.available(l).is_empty() and not (key in c.City.RIVERS and l.flags.has(key)):
		l.flags.outing_pick=key
		l.panel="outing"
		c.play_cue("pop")
	elif key=="stroll":
		c.message("周末或下班后可约好感达到 25 的同事，每天一次。")
	elif key in c.City.RIVERS: return false
	else: depart(c,key)
	return true

func depart(c,shop:String) -> void:
	var l=c.life
	var pos:=entrance(c,shop)
	if l.position.distance_to(pos)>12:
		c.route(pos.x,pos.y,"door_"+shop)
		return
	c.stop_route()
	c.City.park(l)
	if shop=="mall":
		c.mall.enter(c)
		return
	enter_store(c,shop)

func enter_store(c,shop:String) -> void:
	var l=c.life
	l.place="store"
	l.flags.shop=shop
	l.flags.erase("shop_feet")
	l.flags.erase("selection")
	c.note_time=0.
	c.buttons.clear()
	c.sync_camera()
	c.vertical=-1
	c.fade=.8
	c.play_cue("pop")
	c.save()
	DateMeet.during(c, shop)

func leave(c) -> void:
	var l=c.life
	if l.flags.has("mall_floor"):
		c.mall.back_from_store(c,kind)
		return
	recent=kind
	l.position=entrance(c,kind)+Vector2(0,34 if kind not in Catalog.MAIN else 4)
	l.place="street"
	for key in ["shop","shop_feet","selection"]: l.flags.erase(key)
	c.sync_camera()
	c.vertical=1
	c.fade=.65
	c.save()

func seat_peer() -> Vector2:
	if kind=="cinema": return Vector2(14.875,5.625)
	if kind in NOOK: return Vector2(17.75,4.75)
	return Vector2(17.625,6.5) if kind in Catalog.FOOD else Vector2(17.625,5.5)

func tick(c,dt:float) -> void:
	var l=c.life
	if l.place=="store":
		if c.room_pos.distance_to(spots.shop_exit)>1.25: fresh=false
		crowd.tick(self,c,dt)
		if crowd.linked: c.mall.flow.tick(c.mall,c,dt,kind)
	if recent!="" and (l.place!="street" or l.position.distance_to(entrance(c,recent))>97.): recent=""
	if c.animation=="listen":
		var n:=int((c.duration-c.timer)*3)
		if beat!=n:
			beat=n
			if not l.muted and not c.testing: c.audio.chime(str(TRACKS[selection(l)][n%8]))
	if pal.who(l)<0: return
	if l.place=="street":
		if c.animation!="train": pal.follow_street(c,dt)
	elif l.place=="store":
		var target:=Vector2.INF
		if waiting or c.room_action=="seat" or c.animation in ["show","listen","table","meal","sit_read","discuss"] or l.panel=="reader":
			target=seat_peer()
		if Crowd.YOU in crowd.line:
			target=Vector2(3.5,6.5) if kind=="cinema" else Vector2(7.375,5.5)
		pal.follow_room(c,dt,target)
		if waiting and pal.feet.distance_to(target)<.14:
			waiting=false
			seat(c)

func selection(l) -> int:
	return l.flags.get("paid_"+kind,l.flags.get("selection",-1))

func selected_id(l) -> String:
	var index:=selection(l)
	if index<0 or not kind in Catalog.ITEMS: return ""
	if index>=3: return Catalog.HOME[index-3]
	return Catalog.ITEMS[kind][index]

func label(l) -> String:
	var i:=selection(l)
	if kind=="cinema":
		if not l.flags.has("ticket"): return "到售票台选片"
		return "《"+Catalog.FILMS[l.flags.ticket]+"》"
	if i<0: return ""
	if kind=="books": return "《"+Catalog.BOOKS[i][0]+"》"
	if i>=3: return Catalog.HOME_NAMES[i-3]
	return Catalog.DISPLAYS[kind][i]

func cost(c,item:String) -> int:
	if item=="bakery": return c.City.HIGHLIGHTS.bakery[4]
	if item in Catalog.EXTRA: return Catalog.EXTRA[item][0]
	return c.PRICES.get(item,0)

func primary(c) -> String:
	var l=c.life
	if c.room_action=="cash" and not crowd.player_turn(): return "quit_line"
	if c.room_action!="": return c.room_action
	if waiting: return "seat"
	var best:="rack1"
	if kind=="cinema":
		best="shop_exit" if l.flags.has("cinema") else ("seat" if l.flags.has("checked") else ("verify" if l.flags.has("ticket") else "cash"))
	elif selection(l)>=0:
		best="seat" if kind in NOOK or l.flags.has("paid_"+kind) else "cash"
		if kind=="books" and (l.flags.get("finished_book",-1)==selection(l) or selection(l) in l.library):
			best="cash" if selection(l) not in l.library else "shop_exit"
	var nearest_distance:=1.22
	for key in spots:
		var d:float=c.room_pos.distance_to(spots[key])
		if d>=nearest_distance: continue
		if key=="shop_exit" and fresh: continue
		if key in RACKS and selection(l)>=0:
			var chosen:=selection(l)
			if kind=="books": chosen=chosen/2
			elif chosen>=3: chosen=2
			if RACKS[chosen]==key or l.flags.has("paid_"+kind): continue
		if key=="cash" and (best=="shop_exit" or l.flags.has("paid_"+kind) or (kind=="cinema" and l.flags.has("ticket"))): continue
		if key=="verify" and (l.flags.has("checked") or not l.flags.has("ticket")): continue
		if key=="seat" and (best in ["cash","shop_exit"] or (kind=="cinema" and best=="verify")): continue
		best=key
		nearest_distance=d
	return best

func caption(c,id:String) -> String:
	if id=="quit_line": return "离开队伍"
	if id in RACKS: return Catalog.DISPLAYS[kind][RACKS.find(id)]
	if id=="seat":
		if kind=="restaurant": return "入座等菜"
		return {"books":"坐下试读","cinema":"入座观影","gallery":"聊聊画作","record":"放唱片"}.get(kind,"入座享用" if kind in Catalog.FOOD else "坐下休息")
	if id=="cash":
		if kind=="cinema": return "售票台"
		if kind=="books": return "买下这本" if selection(c.life)>=0 else "收银台"
		if kind in NOOK: return "请店员试音" if kind=="record" else "请店员装框"
		return "去结账"
	return {"verify":"检票","popcorn":"爆米花","shop_exit":"离开店铺"}.get(id,"逛逛")

func show_panel(c,name:String) -> void:
	c.life.panel=name
	c.buttons.clear()
	c.note_time=0.
	c.play_cue("pop")
	c.save()

func key(c,k:Key) -> bool:
	if c.life.panel not in PANELS: return false
	if k==KEY_ESCAPE: c.request("close_shop")
	elif c.life.panel=="reader" and k in [KEY_LEFT,KEY_A]: c.request("previous")
	elif k in [KEY_E,KEY_ENTER,KEY_SPACE,KEY_KP_ENTER] or (k==KEY_RIGHT and c.life.panel=="reader"):
		c.request("turn" if c.life.panel=="reader" else "pick0")
	elif k>=KEY_1 and k<=KEY_6: c.request("pick"+str(k-KEY_1))
	return true

func command(c,id:String) -> bool:
	var l=c.life
	if l.place=="street": return outside(c,id)
	if l.panel in PANELS:
		panel_input(c,id)
		return true
	if l.place in ["night","home"] and id=="read" and not l.library.is_empty() and id in c.flat.options(l):
		if not c.approach(id):
			c.stop_route()
			show_panel(c,"library")
		return true
	if l.place!="store": return false
	if id=="quit_line":
		crowd.player_leaves()
		c.stop_route()
		c.message("先逛逛，想好了再来。")
		return true
	if id not in spots: return true
	if id=="cash":
		if not crowd.join(c): return true
	else:
		crowd.player_leaves()
		if c.room_action=="cash": c.stop_route()
	if id=="seat" and locked(l,spots.seat):
		c.message("先去检票口验票。" if l.flags.has("ticket") else "先在左边的售票台买票。")
		return true
	if c.room_pos.distance_to(spots[id])>.14:
		c.target_floor(spots[id],id)
		return true
	c.stop_route()
	c.buttons.clear()
	c.note_time=0.
	if id in RACKS:
		c.vertical=-1
		rack=RACKS.find(id)
		if kind=="books": show_panel(c,"titles")
		elif kind=="gallery": show_panel(c,"art")
		elif kind=="mart" and rack==2: show_panel(c,"goods")
		else: choose(c,rack)
	elif id=="cash":
		c.vertical=0
		c.facing_right=false
		if kind=="cinema":
			if not l.flags.has("ticket"): show_panel(c,"tickets")
			else: c.message("今天的票已经买好啦。")
		elif kind in ["record","gallery"]:
			if selection(l)<0: c.message("先去后排挑一件喜欢的作品吧。")
			else: start(c,"demo",Specialty.duration(self,c))
		elif selection(l)<0: c.message("先去后排挑选一下吧。")
		elif kind=="books" and selection(l) in l.library: c.message("这本书已经在家里了。")
		elif kind=="books" or not l.flags.has("paid_"+kind): show_panel(c,"take")
		else: c.message("已经付过钱，去窗边坐下吧。")
		if l.panel=="" and c.timer<=0: crowd.player_leaves()
	elif id=="verify":
		if l.flags.has("checked"): c.message("票已检过，沿过道入座。")
		elif not l.flags.has("ticket"): c.message("请先去售票台买票。")
		else: start(c,"check_ticket",1.05)
	elif id=="popcorn":
		if affordable(c,"popcorn"): start(c,"corn",1.3)
	elif id=="seat":
		if kind=="cinema" and l.flags.has("cinema"): c.message("今天的场次结束啦，明天再来吧。")
		elif kind in NOOK and selection(l)<0: c.message("先去后面的展架挑一件喜欢的吧。")
		elif kind in Catalog.FOOD and not l.flags.has("paid_"+kind): c.message("先去点单，再到收银台付款吧。")
		elif pal.who(l)>=0 and pal.feet.distance_to(seat_peer())>.14: waiting=true
		else: seat(c)
	elif id=="shop_exit": leave(c)
	c.save()
	return true

func affordable(c,item:String) -> bool:
	var l=c.life
	if (item in Catalog.PERMANENT and l.get(item)) or l.flags.has(item):
		c.message("家里已经有啦。" if item in Catalog.PERMANENT else "今天已经买过啦。")
	elif l.coins<cost(c,item): c.message("还差 %d 金币。"%(cost(c,item)-l.coins))
	else: return true
	c.play_cue("no")
	return false

func choose(c,index:int) -> void:
	var l=c.life
	if l.flags.has("paid_"+kind):
		c.message("这份已经付过款啦，先去坐下享用吧。")
		return
	l.flags.selection=index
	c.play_cue("tap")
	if kind=="record": c.message("可去左边请店员试音，也可以去右边坐下听。")
	elif kind=="gallery": c.message("可请左边店员装框，或去右边沙发欣赏。")
	elif kind=="books": c.message("拿到了"+label(l)+"，可以去右边试读，或到左边买下。")
	elif kind=="gallery": c.message("去右边的沙发坐坐，聊聊这幅画吧。")
	else: c.message(label(l)+"  ·  %d 金币，去左边收银台结账。"%cost(c,selected_id(l)))
	c.save()

func panel_input(c,id:String) -> void:
	var l=c.life
	var menu:String=l.panel
	var i:=int(id.trim_prefix("pick")) if id.begins_with("pick") else -1
	if id=="close_shop":
		l.panel=""
		c.note_time=0.
	elif menu=="reader":
		if id=="previous": page=maxi(0,page-1)
		elif id=="turn" and page<1: page+=1
		elif id=="turn":
			l.panel=""
			if l.place=="store":
				l.flags.finished_book=selection(l)
				reward(c,"books","读完了"+label(l)+"，喜欢的话可以买下来。")
			elif not l.flags.has("read"): c.message(l.execute("read"))
		c.play_cue("tap")
	elif i<0: return
	elif menu=="library" and i<l.library.size():
		page=0
		home_book=l.library[i]
		l.panel="reader"
	elif menu=="titles" and i<2:
		l.panel=""
		choose(c,rack*2+i)
	elif menu=="art" and i==0:
		l.panel=""
		choose(c,rack)
	elif menu=="goods" and i<Catalog.HOME.size():
		l.panel=""
		choose(c,3+i)
	elif menu=="tickets" and i<2:
		l.panel=""
		if l.coins<c.City.HIGHLIGHTS.cinema[4]:
			c.message("电影票要 12 金币，今天先逛逛吧。")
		elif not l.flags.has("ticket"):
			rack=i
			start(c,"ticket",Specialty.duration(self,c))
	elif menu=="take" and i==0:
		l.panel=""
		if kind=="books":
			if l.coins<Catalog.BOOK_COST: c.message("还差 %d 金币。"%(Catalog.BOOK_COST-l.coins))
			elif selection(l) not in l.library: start(c,"pay",Specialty.duration(self,c))
		elif affordable(c,selected_id(l)):
			var seconds:=2.1 if kind=="restaurant" else Specialty.duration(self,c)
			start(c,"pay",Crowd.LATTE_TIME if selected_id(l)=="coffee" else seconds)
	if menu in ["tickets","take"] and l.panel=="" and c.timer<=0: crowd.player_leaves()
	c.buttons.clear()
	c.save()

func start(c,id:String,seconds:float) -> void:
	c.stop_route()
	c.note_time=0.
	c.play_cue("tap")
	c.animation=id
	c.pending=id
	c.timer=seconds
	c.duration=seconds
	c.buttons.clear()

func seat(c) -> void:
	match kind:
		"restaurant": crowd.dining.order_player(self,c)
		"cinema": start(c,"show",11.)
		"books": start(c,"sit_read",1.25)
		"record":
			beat=-1
			start(c,"listen",5.34)
		"gallery": start(c,"discuss",3.4)
		_:
			if kind in Catalog.FOOD: start(c,"meal",3.)
			else: start(c,"discuss",2.8)

func reward(c,id:String,msg:String) -> void:
	var l=c.life
	if not l.flags.has(id):
		var data:Array=c.City.HIGHLIGHTS[id]
		l.change(0,data[3],data[5])
		l.flags[id]=true
	celebrate(c,msg)

func celebrate(c,msg:String,shop:="") -> void:
	var l=c.life
	if shop=="": shop=kind
	if l.place=="store" and l.flags.has("mall_floor"): c.mall.stamp(l)
	if pal.who(l)>=0 and not l.flags.has("outing_done"):
		l.flags.outing_done=true
		l.change(0,0,[0,0,0,12,4])
		msg=Social.award(l,pal.who(l),8)+"，社交 +12"
	if Dates.finish(l,shop):
		var after:=DateMeet.after_line(l)
		if after!="": msg=Social.PEOPLE[int(l.phone.contact)][0]+"："+after
	c.message(msg,3.)
	c.play_cue("done")

func checkout(c) -> void:
	var l=c.life
	var before:int=l.coins
	var item:=selected_id(l)
	if kind=="books":
		if l.coins<Catalog.BOOK_COST or selection(l) in l.library: return
		l.library.append(selection(l))
		l.change(Catalog.BOOK_COST,0,[0,0,0,0,0])
		c.message(label(l)+"买好啦，晚上回家可以再读。")
	elif affordable(c,item):
		if kind in Catalog.FOOD:
			l.coins-=cost(c,item)
			l.flags["paid_"+kind]=selection(l)
			if kind=="restaurant": c.message("拿到点菜单啦。去右下角入座，服务员会来上菜。")
			else: c.message("接到拿铁啦，去右边坐下慢慢喝。" if item=="coffee" else "已付款，带上"+label(l)+"去右边坐下吧。")
		elif item in Catalog.EXTRA:
			var data:Array=Catalog.EXTRA[item]
			l.change(data[0],data[1],data[2])
			l.flags[item]=true
			l.flags.erase("selection")
			c.message("抱着一束向日葵，心情亮了起来。")
		else:
			c.message(l.execute(item))
			l.flags.erase("selection")
	if l.flags.has("mall_floor") and kind not in Catalog.FOOD and l.coins<before: c.mall.stamp(l)
	c.play_cue("done")

func finish(c,id:String) -> void:
	var l=c.life
	if id in ["pay","ticket","demo"]: crowd.player_leaves()
	match id:
		"demo": c.message("店员帮你准备好了，去右边坐坐吧。")
		"pay": checkout(c)
		"ticket":
			if not l.flags.has("ticket") and l.coins>=c.City.HIGHLIGHTS.cinema[4]:
				l.flags.ticket=rack
				l.coins-=c.City.HIGHLIGHTS.cinema[4]
				c.play_cue("done")
				c.message("拿到"+label(l)+"的票了，走到检票口吧。")
		"check_ticket":
			l.flags.checked=true
			configure(l)
			c.play_cue("pop")
			c.message("检票通过，沿过道去第 2 排入座。")
		"corn":
			var item:Array=Catalog.EXTRA.popcorn
			l.flags.popcorn=true
			l.change(item[0],item[1],item[2])
			c.message("热腾腾的爆米花！")
		"show","listen": reward(c,kind,c.City.HIGHLIGHTS[kind][6])
		"sit_read":
			page=0
			show_panel(c,"reader")
		"discuss":
			if kind=="gallery": reward(c,kind,"把「"+label(l)+"」记在了今天的日记里。")
			else: celebrate(c,"坐下歇了一会儿。")
		"meal":
			var key:="paid_"+kind
			if not l.flags.has(key): return
			var item:=selected_id(l)
			var msg:=label(l)+"真好吃！"
			if item=="bakery":
				var data:Array=c.City.HIGHLIGHTS.bakery
				l.change(0,data[3],data[5])
				msg=data[6]
			elif item in Catalog.EXTRA:
				var data:Array=Catalog.EXTRA[item]
				l.change(0,data[1],data[2])
			else: msg=l.serve(item)
			l.flags[item]=true
			l.flags.erase(key)
			l.flags.erase("selection")
			celebrate(c,msg)
	c.save()
