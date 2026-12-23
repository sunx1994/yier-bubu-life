extends "res://scripts/indoor.gd"
## One walkable gallery per level. The mall remains the shop's parent until
## the player actually leaves through the south doors on level one.
const Plan=preload("res://scripts/hq.gd")
const Catalog=preload("res://scripts/shop_catalog.gd")
const Guests=preload("res://scripts/service_view.gd")
const Crane=preload("res://scripts/mall_crane.gd")
const DOOR:=Vector2(3720,-690)
const BONUS:=30
const LEVELS:= [["cloth","flower","mart"],["books","record","gallery"],["cinema","restaurant","cafe"]]
const NAMES:=["花园中庭","灵感街区","云上食集"]
const DOORS:=[Vector2(3.125,3.125),Vector2(9,3.125),Vector2(14.5,3.125)]
const EXTRA:=["service","crane","photo"]
const DESK:=Vector2(2.5,7.875)
const LIFT:=Vector2(18.375,3.125)
const UP:=Vector2(14.625,5.5)
const DOWN:=Vector2(14.625,6.75)
const ENTRY:=Vector2(10.,9.125)
const WALLS:=[Rect2(0,0,20,2.625), Rect2(6.25,4.75,7.5,2.5),
	Rect2(1.125,5.125,2.75,2.25),Rect2(15,4.875,4.5,2.5),
	Rect2(.15,8.8,.93,1.1),Rect2(18.92,8.8,.97,1.1)]
const TITLES:={"pal_stop":"取消带路","mall_exit":"回广场","service":"服务台","crane":"抓娃娃","photo":"拍纪念照","es_up":"扶梯上楼","es_down":"扶梯下楼","mall_lift":"观光电梯","directory":"楼层导览"}
const STOPS:=[Vector2(4.75,3.25),Vector2(10.375,3.375),Vector2(15.875,3.25),
	Vector2(17.5,8.5),Vector2(4.75,7.875),Vector2(8.875,9.25)]
const Flow=preload("res://scripts/mall_flow.gd")
const Plans=preload("res://scripts/mall_plans.gd")
var flow:=Flow.new()
var plans:=Plans.new()
var visitors:=[Guests.new(),Guests.new(),Guests.new()]
var guests:Guests=visitors[0]
var machine:=Crane.new()
var level:=1
var target:=1
var spots:={}
var waiting:=""
var wait_goal:=Vector2.INF
var fresh:=true
var chime:=false

func _init() -> void:
	build_grid(Vector2i(20,10),Plan.YAW,Rect2(.625,2.625,18.75,6.875),WALLS)

func clear() -> void:
	super.clear()
	waiting=""
	wait_goal=Vector2.INF

func enter(c) -> void:
	c.life.position=DOOR
	c.life.place="mall"
	c.life.flags.mall_floor=1
	c.life.flags.mall_feet=ENTRY
	c.sync_camera()
	c.note_time=0.
	c.fade=.8
	c.vertical=-1
	c.play_cue("start")
	c.save()

func restore(c) -> void:
	var l=c.life
	clear()
	l.panel=""
	level=clampi(int(l.flags.get("mall_floor",1)),1,3)
	l.flags.mall_floor=level
	target=level
	spots={"mall_lift":LIFT,EXTRA[level-1]:DESK}
	for i in 3: spots["visit_"+LEVELS[level-1][i]]=DOORS[i]
	if level==1: spots.mall_exit=ENTRY
	if level<3: spots.es_up=UP
	if level>1: spots.es_down=DOWN
	var saved=l.flags.get("mall_feet")
	c.room_pos=saved if saved is Vector2 and saved.is_finite() and can_stand(saved) else ENTRY
	fresh=c.room_pos==ENTRY
	var pal=c.store.pal
	pal.grid=grid
	pal.aim=Vector2.INF
	pal.reset(Vector2(nearest(c.room_pos+Vector2(1.5 if c.room_pos.x<14 else -1.5,0)))/GRID)
	guests=visitors[level-1]
	flow.prepare(self,l)
	plans.restore(c,self)

func back_from_store(c,shop:String) -> void:
	var l=c.life
	level=clampi(int(l.flags.get("mall_floor",1)),1,3)
	var index:int=LEVELS[level-1].find(shop)
	l.flags.mall_feet=DOORS[index] if index>=0 else ENTRY
	for k in ["shop","shop_feet","selection"]: l.flags.erase(k)
	l.place="mall"
	c.sync_camera()
	c.vertical=1
	c.fade=.5
	c.save()

func exit_mall(c) -> void:
	var l=c.life
	l.place="street"
	l.flags.erase("mall_feet")
	l.flags.erase("mall_floor")
	l.position=DOOR+Vector2(0,78)
	plans.exit(c)
	c.store.recent=""
	c.skipped_door=""
	c.sync_camera()
	c.vertical=1
	c.fade=.7
	c.save()

func stamps(l) -> int:
	var count:=0
	for i in 3:
		if l.flags.has("seal"+str(i+1)): count+=1
	return count

func stamp(l) -> void:
	if l.weekend() and l.flags.has("mall_floor"):
		l.flags["seal"+str(l.flags.mall_floor)]=true

func caption(c,id:String) -> String:
	if id.begins_with("lift_to"): return "乘电梯"
	if id.begins_with("visit_"): return Catalog.TITLES.get(id.trim_prefix("visit_"),"逛逛")
	var l=c.life
	if id=="service" and l.weekend():
		if not l.flags.has("seal1"): return "领取首章"
		if stamps(l)==3 and not l.flags.has("mall_bonus"): return "领 30 金币"
	if id=="crane" and l.flags.has("mall_toy"): return "玩偶收藏"
	return TITLES.get(id,"导览")

func primary(c) -> String:
	if plans.destination!="": return "pal_stop"
	if waiting!="": return waiting
	if c.room_action!="": return c.room_action
	var best:="directory"
	var gap:=1.35
	for id in spots:
		if id=="mall_exit" and fresh: continue
		var distance:float=c.room_pos.distance_to(spots[id])
		if distance<gap:
			gap=distance
			best=id
	if best=="directory" and fresh and c.life.weekend(): return "service"
	return best

func panel_tip(c) -> String:
	match c.life.panel:
		"claw": return "抓到啦" if machine.result==1 else "E  下爪"
		"mall_lift","directory": return "1 – 3  选楼层"
		_: return "E  收好"

func task(c) -> String:
	match c.animation:
		"mall_ride": return "前往 %d 楼"%target
		"mall_shot": return "拍照中"
		"mall_seal": return "集章中"
		_: return "领取礼物"

func key(c,k:Key) -> bool:
	if plans.key(c,k): return true
	var panel:String=c.life.panel
	if panel=="":
		if k==KEY_M:
			c.request("directory")
			return true
		return false
	if k==KEY_ESCAPE and panel=="claw" and not machine.can_close(): return false
	if k==KEY_ESCAPE or (k==KEY_M and panel=="directory"): c.request("mall_close")
	elif k in [KEY_E,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:
		c.request("claw_drop" if panel=="claw" and machine.result!=1 else "mall_close")
	elif k>=KEY_1 and k<=KEY_3 and panel in ["mall_lift","directory"]:
		c.request("level"+str(k-KEY_1+1))
	return true

func show_panel(c,name:String) -> void:
	c.stop_route()
	c.buttons.clear()
	c.life.panel=name
	c.note_time=0.
	c.play_cue("pop")
	c.save()

func command(c,id:String) -> void:
	var l=c.life
	if plans.handle(c,self,id): return
	if l.panel!="":
		if id in ["mall_close","claw_close"]:
			if l.panel!="claw" or machine.can_close(): show_panel(c,"")
		elif l.panel=="claw" and id=="claw_drop":
			machine.drop()
		elif l.panel in ["directory","mall_lift"]:
			if id in ["level1","level2","level3"]:
				show_panel(c,"")
				var dest:=int(id.right(1))
				if dest!=level: command(c,"lift_to"+str(dest))
			elif id=="my_toys": show_panel(c,"toys")
			elif id=="album" and l.souvenirs.has("photo"): show_panel(c,"postcard")
		return
	if id=="directory":
		show_panel(c,id)
		return
	var point:Vector2=LIFT if id in ["lift_to1","lift_to2","lift_to3"] else spots.get(id,Vector2.INF)
	if point==Vector2.INF: return
	if c.room_pos.distance_to(point)>.13:
		c.target_floor(point,id)
		return
	c.stop_route()
	c.buttons.clear()
	c.note_time=0.
	if c.store.pal.who(l)>=0 and (id.begins_with("lift_to") or id in ["photo","es_up","es_down"] or (plans.destination!="" and id=="visit_"+plans.destination)):
		wait_goal=point+Vector2(-1.375 if point.x>10. else 1.5,0.)
		if point==UP: wait_goal=Vector2(14.375,4.)
		if point==DOWN: wait_goal=Vector2(14.375,8.125)
		if c.store.pal.feet.distance_to(wait_goal)>.13:
			waiting=id
			return
	perform(c,id)

func perform(c,id:String) -> void:
	var l=c.life
	if id.begins_with("visit_"):
		plans.destination=""
		c.store.enter_store(c,id.trim_prefix("visit_"))
	elif id=="mall_exit": exit_mall(c)
	elif id=="mall_lift": show_panel(c,"mall_lift")
	elif id=="service":
		if l.weekend() and not l.flags.has("seal1"): begin(c,"mall_seal",1.1)
		elif l.weekend() and stamps(l)==3 and not l.flags.has("mall_bonus"): begin(c,"mall_gift",1.5)
		else: show_panel(c,"directory")
	elif id=="crane":
		if l.flags.has("mall_toy"): show_panel(c,"toys")
		else:
			machine.start()
			show_panel(c,"claw")
	elif id=="photo": begin(c,"mall_shot",2.85)
	else:
		target=int(id.right(1)) if id.begins_with("lift_to") else level+(1 if id=="es_up" else -1)
		begin(c,"mall_ride",4.3 if id.begins_with("lift_to") else 3.2)

func begin(c,action:String,seconds:float) -> void:
	c.animation=action
	c.pending=action
	c.timer=seconds
	c.duration=seconds
	chime=false
	c.play_cue("tap")
	c.save()

func finish(c,id:String) -> void:
	var l=c.life
	match id:
		"mall_ride":
			var esc:bool=c.room_pos.distance_to(LIFT)>1.
			l.flags.mall_feet=(DOWN if target>level else UP) if esc else LIFT
			l.flags.mall_floor=target
			l.change(0,2,[0,0,0,0,0])
			c.sync_camera()
			c.vertical=0 if esc else 1
			c.facing_right=false
			c.play_cue("bell")
		"mall_shot":
			var partner:int=c.store.pal.who(l)
			l.souvenirs.photo={"day":l.day,"pal":partner,"wear":[l.coat,l.scarf,l.hat]}
			if not l.flags.has("mall_photo"):
				l.flags.mall_photo=true
				l.change(0,10,[0,0,0,4,12])
				stamp(l)
				c.store.celebrate(c,"照片洗好啦！","photo")
			show_panel(c,"postcard")
		"mall_seal":
			stamp(l)
			c.message("第一枚章到手！二楼抓娃娃，三楼拍照，集齐后回这里领奖。")
			c.play_cue("stamp")
		"mall_gift":
			if l.weekend() and stamps(l)==3 and not l.flags.has("mall_bonus"):
				l.flags.mall_bonus=true
				l.change(-BONUS,0,[0,0,0,0,8])
				c.message("周末集章完成！金币 +%d，娱乐 +8。"%BONUS)
				c.play_cue("done")
	c.save()

func tick(c,dt:float) -> void:
	var l=c.life
	flow.tick(self,c,dt)
	update_player(c,l,dt)
	plans.tick(c,self,dt)

func update_player(c,l,dt:float) -> void:
	if c.room_pos.distance_to(ENTRY)>1.3: fresh=false
	if l.panel=="claw":
		machine.tick(c,dt)
		if machine.result==1 and not l.flags.has("mall_toy"):
			l.flags.mall_toy=true
			l.souvenirs[machine.prize]=true
			l.change(0,15,[0,0,0,0,15])
			stamp(l)
			c.store.celebrate(c,"抓到了"+machine.prize+"！")
			c.note_time=0.
			c.save()
	if c.timer>0:
		if not chime and c.timer<.6:
			if c.animation=="mall_shot": c.play_cue("scan")
			if c.animation=="mall_ride": c.play_cue("pop")
			chime=true
		return
	if l.panel!="" or c.store.pal.who(l)<0: return
	c.store.pal.follow_room(c,dt,plans.lead_goal(c,self) if waiting=="" else wait_goal)
	if waiting!="" and c.store.pal.feet.distance_to(wait_goal)<.13:
		var id:=waiting
		clear()
		perform(c,id)
