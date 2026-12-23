extends RefCounted
## Position is the pavement outside a gate. Boarding never consumes the fare
## before the animation finishes. A quit mid-ride resumes outside the gate.
const Social=preload("res://scripts/colleagues.gd")
const RIVERS:=["ducks","harbor"]
const OUTING_LINES:=["这个角度适合拍照！","要不要一起拍张照？","下次一起去听现场吧。","河边的花也开啦！","今天的故事真有趣。","记下了，下次再来！"]
const STOPS := ["西花巷","办公园区","松果里","滨河公园","北街口","松果广场"]
const NEAR := ["画室 · 烘焙坊","公司 · 便利店","家 · 咖啡馆","河堤 · 果摊","书店 · 影院","松果商场 · 抓娃娃"]
const GATES := [Vector2(-1280,-682),Vector2(-98,334),Vector2(2621,334),Vector2(1845,923),Vector2(1280,-682),Vector2(3090,-682)]
const FARE := 3
const RENT := 2
const RIDE := 5.5
const HIGHLIGHTS := {
	"gallery":[Vector2(-1845,-680),"看画展","heart",35,0,[-5,-3,0,6,26],"遇见一幅画得很像自己的小熊！"],
	"record":[Vector2(234,-680),"听唱片","sound",18,0,[-1,5,0,0,15],"听完一首老歌，心情变轻快了。"],
	"books":[Vector2(715,-680),"逛书店","pc",25,0,[-2,4,0,0,18],"把喜欢的那页悄悄记了下来。"],
	"cinema":[Vector2(1829,-680),"看电影","heart",90,12,[-9,10,0,5,36],"片尾曲都听完了，今天真开心。"],
	"bakery":[Vector2(2326,-680),"买面包","food",8,6,[26,8,0,0,6],"刚出炉的黄油面包，趁热吃！"],
	"fruit":[Vector2(345,935),"买水果","food",8,4,[19,7,0,1,3],"买了一袋甜橘子，分给了摊主一颗。"],
	"ducks":[Vector2(850,1282),"看小鸭","heart",15,0,[-2,9,0,0,17],"今天有三只小鸭排成队游过去。"],
	"harbor":[Vector2(-1540,1282),"吹河风","clean",20,0,[-3,12,0,0,15],"沿着河吹吹风，给自己放个小假。"]
}
var from_stop:=-1
var to_stop:=-1

static func nearest(p:Vector2) -> int:
	var index:=0
	for i in GATES.size():
		if p.distance_squared_to(GATES[i])<p.distance_squared_to(GATES[index]): index=i
	return index

static func ride_time(a:int,b:int) -> int:
	return 4+4*absi(a-b)

static func bikes(l) -> bool:
	return l.place=="street" and l.flags.get("scooter",false)

static func park(l) -> void:
	l.flags.erase("scooter")

static func ride_step(l,d:float) -> void:
	var meters:float=l.flags.get("bike_distance",0.)+d
	while meters>=460.:
		l.change(0,2,[0,0,0,0,0])
		meters-=460.
	l.flags.bike_distance=meters

func clock(c) -> String:
	var m:=mini(1439,c.life.minutes+roundi(ride_time(from_stop,to_stop)*(1.-c.timer/RIDE)))
	return "%02d:%02d"%[m/60,m%60]

func arrival(c) -> void:
	var l=c.life
	if l.place!="street" or to_stop<0 or from_stop<0: return
	l.change(FARE,ride_time(from_stop,to_stop),[0,0,0,0,0])
	l.position=GATES[to_stop]
	l.flags.arrived_at=to_stop
	c.sync_camera()
	c.message("到达%s站  ·  车费 %d 金币"%[STOPS[to_stop],FARE])
	c.play_cue("done")
	from_stop=-1
	to_stop=-1
	c.fade=.65
	c.save()

func finish_visit(c,id:String) -> void:
	var item:Array=HIGHLIGHTS[id]
	c.life.flags[id]=true
	c.life.change(item[4],item[3],item[5])
	if c.store.pal.who(c.life)>=0: c.store.celebrate(c,item[6],id)
	else: c.message(item[6])
	c.play_cue("pop")
	c.save()

func near_action(c) -> String:
	if c.has_route: return "continue_route"
	var p:Vector2=c.life.position
	if p.distance_to(c.Mall.DOOR)<93.: return "mall"
	if c.life.flags.get("arrived_at",-1)==5 and p.distance_to(GATES[5])<65.: return "mall"
	if c.store.recent!="": return "guide"
	for k in HIGHLIGHTS:
		if p.distance_to(HIGHLIGHTS[k][0])<89 and (k in c.store.Catalog.DOORS or not c.life.flags.has(k)): return k
	for door in c.store.Catalog.MAIN:
		if p.distance_to(c.store.entrance(c,door))<66: return c.store.Catalog.DOORS.find_key(door)
	var i:=nearest(p)
	if p.distance_to(GATES[i])<65 and c.life.flags.get("arrived_at",-1)!=i: return "gate"+str(i)
	return c.life.primary()

func available(l) -> Array:
	var people:=[]
	if not l.flags.has("off") or l.flags.has("outing_done"): return people
	for i in 6:
		if (l.weekend() or not Social.absent(l,i)) and Social.score(l,i)>=Social.FRIEND: people.append(i)
	return people

func begin_visit(c,id:String) -> void:
	c.buttons.clear()
	c.life.panel=""
	c.life.flags.erase("outing_pick")
	c.animation=id
	c.timer=4.1 if c.store.pal.who(c.life)>=0 else 2.
	c.duration=c.timer
	c.pending=id
	c.play_cue("tap")
	c.DateMeet.during(c,id)

func command(c,id:String) -> bool:
	var l=c.life
	if l.place!="street": return false
	if id=="continue_route":
		c.stop_route()
		c.save()
		return true
	if l.panel in ["atlas","metro"]:
		if id in ["cancel","atlas","metro"]:
			l.panel=""
			if id=="cancel" or id=="atlas":
				c.save()
				return true
		elif l.panel=="metro" and id.begins_with("rail"):
			var i:=int(id.trim_prefix("rail"))
			if i==from_stop or i<0 or i>=GATES.size(): return true
			if l.coins<FARE:
				c.play_cue("no")
				return true
			l.panel=""
			c.stop_route()
			c.note_time=0.
			c.buttons.clear()
			to_stop=i
			c.animation="train"
			c.duration=RIDE
			c.timer=RIDE
			c.pending="train"
			c.save()
			c.play_cue("start")
			return true
		elif l.panel=="atlas" and id.begins_with("pin_"):
			l.panel=""
			c.request(id.trim_prefix("pin_"))
			return true
		else: return true
	if l.panel!="": return false
	if id=="atlas":
		c.stop_route()
		l.panel="atlas"
		c.play_cue("pop")
		return true
	if id=="bike":
		if c.Traffic.in_road(l.position.y):
			c.message("先过完斑马线再换车吧。")
			return true
		if bikes(l):
			park(l)
			c.message("已还车，继续步行。")
		elif l.coins>=RENT:
			l.flags.scooter=true
			l.change(RENT,0,[0,0,0,0,0])
			c.message("已租电动车  ·  -%d 金币  ·  按 B 还车，进店自动还车"%RENT)
		else:
			c.message("租一次需要 %d 金币，你也可以步行。"%RENT)
			return true
		c.play_cue("pop")
		c.save()
		return true
	if id=="metro": id="gate"+str(nearest(l.position))
	if id.begins_with("arrive_") and id.trim_prefix("arrive_") in RIVERS:
		id=id.trim_prefix("arrive_")
	if id.begins_with("gate") or id in HIGHLIGHTS:
		var stop:=int(id.trim_prefix("gate")) if id.begins_with("gate") else -1
		var pos:Vector2=GATES[stop] if stop>=0 else HIGHLIGHTS[id][0]
		if l.position.distance_to(pos)>16:
			c.route(pos.x,pos.y,"arrive_"+id if id in RIVERS else id)
			return true
		c.stop_route()
		c.buttons.clear()
		c.note_time=0.
		if stop>=0:
			park(l)
			from_stop=stop
			l.panel="metro"
			c.play_cue("pop")
			c.save()
			return true
		var item:Array=HIGHLIGHTS[id]
		if l.flags.has(id):
			c.message("今天已经来过了，明天再来吧。")
		elif l.coins<item[4]:
			c.message("还差 %d 金币。"%(item[4]-l.coins))
		else:
			park(l)
			begin_visit(c,id)
		return true
	return false
