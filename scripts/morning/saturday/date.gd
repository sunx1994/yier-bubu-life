extends "res://scripts/morning/commute.gd"
## The date borrows the original floor grids and the spare walking cursor.
## No employee ID, second shopping wallet or alternate mall scene.
const Gallery = preload("res://scripts/morning/saturday/gallery.gd")
var in_lift := false
var companion_dy := 0

class WeekendTraffic extends Traffic:
	var trailing_feet := Vector2.INF

	func tick(delta:float,time:float,feet:Vector2,companion:=Vector2.INF) -> void:
		# Cars must still yield while the second bear finishes crossing.
		super.tick(delta,time,feet,companion if companion.is_finite() else trailing_feet)

class WeekendCity extends City:
	# While walking together, never open the employee picker over the date.
	func available(l) -> Array:
		if l.flags.get("bubu_date",false) and l.weekend(): return []
		if l.day%7==5 and l.flags.get("film_offer")=="yes": return []
		return super.available(l)

	func pill(c,at:Vector2,title:String,id:String,symbol:String,selected:=false) -> void:
		if id=="bike" and c.on_date():
			c.icon("heart",at-Vector2(55,0),.75)
			c.text_at("布布带路" if c.bubu_first() else "一二带路",at+Vector2(7,0),18,VANILLA)
			return
		super.pill(c,at,title,id,symbol,selected)

class WeekendShop extends "res://scripts/morning/together/shop.gd":
	# Shop counters/wardrobes and cut-ins are always owned by Yier.
	func draw_player(c,p:Vector2,sitting:bool) -> void:
		if not c.on_date() and not paired(c):
			super.draw_player(c,p,sitting)
			return
		if sitting and kind=="restaurant":
			super.draw_player(c,p,sitting)
			c.image_at("morning/breakfast/bubu0",Plan.screen(Vector2(17.625,Dining.PLAYER_Y)),123.,.936,true)
			return
		var other := Plan.screen(pal.feet)
		var behind := other.y<=Plan.screen(p).y
		if behind: c.walker(false,other,113.)
		super.draw_player(c,p,sitting)
		if not behind: c.walker(false,other,113.)
		if kind=="cinema": Film.foreground(c,pal.feet)

func _ready() -> void:
	mall = Gallery.new()
	city = WeekendCity.new()
	traffic = WeekendTraffic.new()
	store = WeekendShop.new()
	super._ready()

func on_date() -> bool:
	return life.flags.get("bubu_date",false) and life.weekend() and life.place in ["street","mall","store"] and store.pal.who(life)<0 and not City.bikes(life)

func cafe_invited() -> bool:
	return life.flags.get("sunday_invite")=="accepted"

func bubu_first() -> bool:
	return life.flags.get("bubu_first",false)

func sync_camera() -> void:
	super.sync_camera()
	if on_date() and life.place=="street": store.pal.meet(self)

func commit(id:String) -> void:
	var leaving := id=="out" and life.place=="home" and life.weekend() and breakfast.accompanied
	super.commit(id)
	if leaving and life.place=="street":
		life.flags.bubu_date = true
		breakfast.accompanied = false
		store.pal.meet(self)
		message("布布说，今天去松果咖啡吧！" if cafe_invited() else "布布说，去松果商场抓娃娃吧！")
	elif id=="return" and life.place=="night" and life.flags.get("bubu_date",false):
		bubu = Breakfast.THRESHOLD
		message("合影在手机的双熊相册里，挑一张摆在窗边吧。" if life.flags.get("mall_print",false) else "到家啦，今晚一起吃饭吧。",4.)

func interact(id:String) -> void:
	if on_date() and life.place=="street" and life.panel=="" and timer<=0 and not paused:
		if id in ["mall","door_mall"]:
			store.depart(self,"mall")
			return
		if id in ["bike","stroll"]:
			message("正在和布布约会，步行或坐地铁一起去吧。")
			return
	super.interact(id)

func _input(event:InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and phone.page=="" and not paused:
		if event.keycode==KEY_TAB and on_date():
			request("sat_swap")
			return
		if event.keycode in [KEY_F2,KEY_F3] and slot.date_home(life):
			use_slot(event.keycode==KEY_F3)
			return
	super._input(event)

func request(id:String) -> void:
	if not id.begins_with("sat_"):
		super.request(id)
		return
	if paused or phone.page!="" or timer>0 or pending!="" or crossing!="": return
	if id=="sat_start" and life.place=="bed" and life.day==1 and life.panel=="":
		life.day = 6
		life.start_weekend()
		super.request("wake_pair")
		return
	if not on_date(): return
	if life.place=="mall" and life.panel=="claw":
		mall.command(self,id)
		return
	if life.panel!="" or life.place=="store": return
	if id=="sat_swap" and can_trade_places():
		var outdoor := life.place=="street"
		var old := life.position if outdoor else room_pos
		if outdoor: life.position = store.pal.feet
		else: room_pos = store.pal.feet
		store.pal.reset(old)
		life.flags.bubu_first = not bubu_first()
		vertical = 1
		play_cue("pop")
	elif life.place=="street" and id in ["sat_go","sat_home"]:
		request("mall" if id=="sat_go" else "guide")

func can_trade_places() -> bool:
	if walking or has_route or room_dest.x>=0 or mall.waiting!="" or store.pal.moving: return false
	if life.place=="mall": return mall.can_stand(store.pal.feet)
	if life.place!="street" or Traffic.in_road(life.position.y) or Traffic.in_road(store.pal.feet.y): return false
	return store.pal.feet.distance_to(life.position)<180. and road.open(store.pal.feet)

func _process(delta:float) -> void:
	traffic.trailing_feet = store.pal.feet if life.place=="street" and on_date() else Vector2.INF
	super._process(delta)
	if (not on_date() and not store.paired(self)) or paused or phone.page!="" or life.panel!="" or timer>0: return
	if life.place in ["street","store"]: follow_companion(delta)

func follow_companion(delta:float,goal:=Vector2.INF) -> void:
	if life.place=="store" and store.dinner.gathering: goal = store.seat_peer()
	var start := store.pal.feet
	if life.place=="street": store.pal.follow_street(self,minf(delta,.1))
	else: store.pal.follow_room(self,minf(delta,.1),goal)
	var step := store.pal.feet-start
	companion_dy = int(signf(step.y)) if absf(step.y)>absf(step.x) else 0

func draw_ui() -> void:
	super.draw_ui()
	if paused or phone.page!="" or life.panel!="" or timer>0 or pending!="": return
	if life.place=="bed" and life.day==1:
		chip(Vector2(373,552),"sat_start","直达周六约会","heart",true,false)
	if not life.weekend() or not on_date() or has_route or room_dest.x>=0 or mall.waiting!="": return
	if life.place=="street":
		var back := life.flags.has("date_visited")
		if cafe_invited():
			chip(Vector2(640,498),"sun_go","一起去松果咖啡","heart",true,false)
		else:
			chip(Vector2(640,498),"sat_home" if back else "sat_go","一起回家" if back else "一起逛商场","heart",true,false)
	if can_trade_places():
		chip(Vector2(166,552),"sat_swap","换一二带路  Tab" if bubu_first() else "换布布带路  Tab","heart",false,false)

func pair_bear(brown:bool,p:Vector2,h:float,pose:String="front",flip:=false) -> void:
	if brown:
		if pose.ends_with("blink"): pose = "blink"
		if pose=="idle": pose = "front"
		if pose=="back": pose = "back0"
		image_at("morning/"+pose,p,h*1.045,.936,flip)
	else: super.paint_bear(pose,p,h,flip)

func walker(lead:bool,p:Vector2,h:float) -> void:
	var pal = store.pal
	var moving:bool = walking if lead else pal.moving
	var step:float = step_phase if lead else pal.phase*1.6
	var flip:bool = facing_right if lead else pal.right
	var dy := vertical if lead else companion_dy
	var pose := "front_blink" if blinking() else "front"
	if moving:
		pose = "walk%d"%(int(step)%8)
		if dy!=0:
			pose = ("down" if dy>0 else "back")+str(int(step*.5)%4)
			flip = false
	elif dy<0 or (lead and animation in ["mall_seal","mall_gift"]): pose = "back"
	elif dy==0 and lead: pose = "idle_blink" if blinking() else "idle"
	shadow(p,h*.61,h*.15,.42)
	var bob := -h*.022*absf(sin(step*PI/4)) if moving else 1.6*sin(elapsed*3.3+int(lead))
	pair_bear(not lead if life.place=="store" else bubu_first()==lead,p+Vector2(0,bob),h,pose,flip)

func street_actor() -> void:
	if not on_date():
		super.street_actor()
		return
	var offset := Vector2(camera_x,camera_y)
	var behind := store.pal.feet.y<=life.position.y
	if behind: walker(false,store.pal.feet-offset,179.)
	if animation!="" and not bubu_first(): super.street_actor()
	else: walker(true,life.position-offset,179.)
	if not behind: walker(false,store.pal.feet-offset,179.)

func paint_world() -> void:
	super.paint_world()
	if not on_date(): return
	if animation=="train":
		var t:float = duration-timer
		var b := smoothstep(2.24,3.31,t)
		if b<1.: image_at("morning/back%d"%(int(t*10)%4 if b>0. else 0),Vector2(778-137*b,495-171*b),184-27*b,.936,false,0.,Color(1,1,1,1-smoothstep(.83,1,b)))

func paint_bear(pose:String,anchor:Vector2,side:float,flip:=false,rot:=0.,tint:=Color.WHITE) -> void:
	if in_lift:
		var d := Vector2(23.+(side-92.)*1.55,0)
		pair_bear(true,anchor-d,side*.86)
		pair_bear(false,anchor+d,side*.86)
	else: super.paint_bear(pose,anchor,side,flip,rot,tint)
