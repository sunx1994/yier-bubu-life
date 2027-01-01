extends "res://scripts/canvas.gd"

const Acting = preload("res://scripts/acting.gd")
const DateMeet = preload("res://scripts/date_meet.gd")
var acting := Acting.new()
const Life = preload("res://scripts/life.gd")
var life := Life.new()
var elapsed := 0.0
var animation := ""
var timer := 0.0
var duration := 0.0
var camera_x := 0.0
var camera_y := 0.0
const Boulevard=preload("res://scripts/boulevard.gd")
const City=preload("res://scripts/city_view.gd")
var city:=City.new()
const Store=preload("res://scripts/shop_view.gd")
var store:=Store.new()
const Mall=preload("res://scripts/mall_view.gd")
var mall:=Mall.new()
var road:=Boulevard.new()
var step_phase := 0.0
var walking := false
const Traffic = preload("res://scripts/traffic.gd")
var traffic := Traffic.new()
var facing_right := false
var vertical := 0
var destination := Vector2(-1,-1)
var auto_action := ""
var has_route := false
var skipped_door := ""
var note := ""
var note_time := 0.0
var paused := false
var confirming := false
var displayed := [0.0,0.0,0.0,0.0,0.0]
const Flat = preload("res://scripts/flat_view.gd")
var flat := Flat.new()
const HQ = preload("res://scripts/hq_view.gd")
var hq := HQ.new()
const Lobby = preload("res://scripts/elevator.gd")
var room_pos := Flat.START
var room_dest := Vector2(-1, -1)
var room_action := ""

const RUG := Flat.START
const PARK := Vector2(900, 560)
const MART := Vector2(150, 348)
# folder, frame count, seconds. Playback only; rules still live in life.gd.
const CLIPS := {
	"wake": ["rise", 20, 2.95],
	"snooze": ["rise", 20, 1.05],
	"breakfast": ["eat", 24, 2.0],
	"dinner": ["eat", 24, 2.0],
	"lunch": ["eat", 24, 2.0],
	"work": ["type", 24, Acting.WORK_TIME],
	"coffee": ["coffee", 20, 1.7],
	"bread": ["bread", 20, 1.7],
	"chat": ["chat", 20, 1.4],
	"greet": ["chat", 20, 1.4],
	"play": ["play", 28, 2.3],
	"rest": ["rest", 20, 1.55],
	"sleep": ["flop", 20, 1.75],
	"park": ["stretch", 20, 1.6],
	"snack": ["eat", 24, 1.6],
	"soap": ["rest", 20, 1.3],
	"plant": ["stretch", 20, 1.2],
	"scarf": ["stretch", 20, 1.2],
	"lamp": ["stretch", 20, 1.1],
	"sofa": ["stretch", 20, 1.1],
	"shelf": ["stretch", 20, 1.1],
	"kitchen": ["stretch", 20, 1.1],
	"lease": ["stretch", 20, 1.2],
	"cook": ["eat", 24, 2.0],
	"stove": ["type", 24, 2.35],
	"relax": ["rest", 20, 1.8],
	"bath": ["stretch", 20, 1.75],
	"read": ["rest", 20, 1.6],
	"visit": ["chat", 20, 1.4],
	"meeting": ["chat",20,2.55],
	"assist": ["chat",20,1.95],
	"team": ["chat",20,1.85],
	"bonus": ["type",24,2.25],
	"raise": ["chat",20,1.55],
	"leave": ["stride", 8, 0.75],
	"jianbing": ["eat", 24, 1.6],
	"milktea": ["coffee", 20, 1.5],
	"coat": ["stretch", 20, 1.1],
	"hat": ["stretch", 20, 1.0],
}
const WORLD_LEFT := -2560.0
const CLOTH := Vector2(-1660, 368)
const SNACKBAR := Vector2(-890, 368)
const FLOWER := Vector2(-2190, 368)
const CROSSINGS := Traffic.JUNCTIONS

func paint_world() -> void:
	if life.place=="mall":
		mall.draw(self)
		return
	if life.place=="store":
		store.draw(self)
		return
	if animation=="train":
		city.train(self)
		return
	match life.place:
		"bed","home","night","report": flat.draw(self)
		"street": street()
		"office": hq.draw(self)
		"lobby": Lobby.draw(self)

func motion_key(id: String) -> String:
	var count: int = CLIPS[id][1]
	var t := 0.0 if duration <= 0.0 else clampf((duration - timer) / duration, 0.0, 0.999)
	return "motion/%s/%02d" % [CLIPS[id][0], mini(int(t * count), count - 1)]

func draw_motion(id: String, anchor: Vector2, side := 250.0, flip := false, rot := 0.0) -> void:
	shadow(anchor + Vector2(6, -2), side * 0.64, 40, 0.42)
	bear_frame(motion_key(id), anchor, side, 0.9375, flip, rot)

const Outfits = preload("res://scripts/outfit_regions.gd")
const PlushOutfits = preload("res://scripts/plush_regions.gd")
const SequenceOutfits = preload("res://scripts/sequence_regions.gd")

func dressed() -> bool:
	return life.coat or life.scarf or life.hat

# The bear, paw cutout, portrait and film camera all use the same UV transform.
func clothes(key: String, dst: Rect2, src: Rect2, tint := Color.WHITE, outfit:=[]) -> void:
	if outfit.is_empty() and not dressed(): return
	var layers: Array = SequenceOutfits.LAYERS.get(key,PlushOutfits.LAYERS.get(key,Outfits.LAYERS.get(key,[])))
	if layers.is_empty(): return
	var enabled := [life.coat,life.scarf,life.hat] if outfit.is_empty() else outfit
	for i in 3:
		var item: Array = layers[i]
		if not enabled[i] or item.is_empty(): continue
		var region := Rect2(item[3],item[4],item[5],item[6])
		var cut := region.intersection(src)
		if not cut.has_area(): continue
		var scale_uv := dst.size/src.size
		var rect := Rect2(dst.position+(cut.position-src.position)*scale_uv,cut.size*scale_uv)
		var uv := Rect2(Vector2(item[1],item[2])+cut.position-region.position,cut.size)
		draw_texture_rect_region(tex("wear/"+item[0]),rect,uv,tint)

func bear_frame(key: String, anchor: Vector2, side: float, foot := 0.9375, flip := false, rot := 0.0, tint := Color.WHITE, wardrobe_key := "") -> void:
	var dst := Rect2(-side*0.5,-side*foot,side,side)
	local_frame(anchor,rot,Vector2(-1 if flip else 1,1))
	draw_texture_rect(tex(key),dst,false,tint)
	# Overscan keeps the pompom visible above the original sprite boundary.
	# Counter and table poses have their own cutouts for raised sleeves.
	var clothes_key := key if wardrobe_key=="" or SequenceOutfits.LAYERS.has(key) else wardrobe_key
	clothes(clothes_key,dst.grow(side*48.0/320),Rect2(-48,-48,416,416),tint)
	local_frame()

func paint_bear(pose: String, anchor: Vector2, side: float, flip := false, rot := 0.0, tint := Color.WHITE) -> void:
	bear_frame("bear/"+pose,anchor,side,0.9375,flip,rot,tint)

func draw_pose(pose: String, anchor: Vector2, side: float, flip := false, rot := 0.0) -> void:
	shadow(anchor + Vector2(6, -2), side * 0.64, 40, 0.42)
	paint_bear(pose, anchor, side, flip, rot)

func blinking() -> bool:
	return fmod(elapsed,3.7) > 3.56

const CAREER_COLORS := [Color("29867b"), Color("be612b"), Color("436a99")]

func suggested() -> String:
	var date := DateMeet.action(self)
	if date != "": return date
	if life.place=="mall": return mall.primary(self)
	if life.place=="store": return store.primary(self)
	if life.place=="street" and life.panel=="" and timer<=0:
		return city.near_action(self)
	return hq.primary(self) if life.place=="office" else flat.primary(self)

func street_actor() -> void:
	var p := life.position - Vector2(camera_x,camera_y)
	if City.bikes(life):
		city.draw_scooter(self,p)
		return
	var h := 179.0
	var flip := facing_right
	var pose := "idle_blink" if blinking() else "idle"
	if walking:
		pose = "walk%d" % (int(step_phase)%8)
		if vertical != 0:
			pose = ("down" if vertical > 0 else "back") + str(int(step_phase/2)%4)
			flip = false
	elif vertical < 0: pose = "back"
	elif vertical > 0: pose = "down0"
	var bob := -4*absf(sin(step_phase*PI/4)) if walking else 1.7*sin(elapsed*3.3)
	if animation in City.HIGHLIGHTS:
		if store.pal.who(life)>=0 and animation in City.RIVERS:
			city.pair(self,p,h)
			return
		var motion:="stretch"
		if animation in ["bakery","fruit"]: motion="bread"
		elif animation in ["books","gallery","cinema"]: motion="chat"
		draw_motion(motion,p,h,flip)
		return
	if animation == "greet":
		# Keep the standing pose on the pavement. The office chat animation is seated.
		var nod := sin(PI*clampf((duration-timer-0.18)*1.8,0,1))
		shadow(p+Vector2(7,-1),h*0.66,35,0.5)
		paint_bear("idle_blink" if nod>0.87 else "idle",p,h,flip,nod*(0.11 if flip else -0.11))
		return
	if animation != "" and CLIPS.has(animation):
		draw_motion(animation, p + Vector2(0, bob), h, flip)
		return
	shadow(p+Vector2(7,-1),h*0.66,35,0.5)
	paint_bear(pose, p + Vector2(0, bob), h, flip)

func draw_vehicles_and_people() -> void:
	var actors: Array = []
	for car in traffic.cars:
		if absf(car.x - camera_x - 640) < 790 and absf(car.y-camera_y-422)<485:
			actors.append(car)
	for npc in traffic.walkers:
		if absf(npc.x - camera_x - 640) < 725 and absf(npc.y-camera_y-422)<485:
			actors.append(npc)
	if absf(Traffic.TAXI_X - camera_x - 640) < 730:
		actors.append({"taxi":true,"y":traffic.taxi_y+101.0})
	if store.pal.who(life)>=0: actors.append({"pal":true,"y":store.pal.feet.y})
	elif DateMeet.visible(self): actors.append({"date":true,"y":DateMeet.waiter_street(self).y})
	actors.append({"player":true,"y":life.position.y})
	actors.sort_custom(func(a,b): return a.y < b.y)
	for item in actors:
		if item.has("player"):
			street_actor()
		elif item.has("pal"):
			store.pal.draw_walker(self,store.pal.feet-Vector2(camera_x,camera_y),195.)
		elif item.has("date"):
			DateMeet.draw_waiter(self,DateMeet.waiter_street(self)-Vector2(camera_x,camera_y),195.)
		elif item.has("taxi"):
			var center := Vector2(Traffic.TAXI_X-camera_x,traffic.taxi_y-camera_y)
			var opacity:=smoothstep(-250,-122,traffic.taxi_y)*(1.-smoothstep(738,850,traffic.taxi_y))
			shadow(center+Vector2(2,15),148,221,0.5*opacity)
			draw_texture_rect(tex("town/cab_up"),Rect2(center-Traffic.UP_SIZE/2,Traffic.UP_SIZE),false,Color(1,1,1,opacity))
		elif item.has("kind"):
			var feet := Vector2(item.x-camera_x,item.y-camera_y)
			var talking := is_same(item,traffic.talking)
			var direction: float = item.dir
			if talking: direction = -1.0 if facing_right else 1.0
			var standing: bool = talking and is_equal_approx(item.x,traffic.talk_x)
			if int(item.pet) < 2:
				draw_set_transform(feet+Vector2(-direction*42,-2),0,Vector2(direction,1))
				draw_pet(Vector2.ZERO,int(item.pet),0.0 if standing else float(item.phase))
				draw_set_transform(Vector2.ZERO)
			shadow(feet,68,15,0.36)
			var frame := 0 if standing else posmod(int(item.phase),8)
			const FOOT_Y := [152,149,146,149,152,149,148,149]
			image_at("town/pal%d_%d" % [int(item.kind), frame],feet,
				149 if item.y<400 else 164,float(FOOT_Y[frame])/180.0,Traffic.mirror_walker(direction))
		else:
			var wheel := Vector2(item.x-camera_x,item.y-camera_y)
			shadow(wheel-Vector2(0,6),276,49,0.55)
			draw_set_transform(wheel,0,Vector2(item.dir,1))
			var body: String = ["town/cab_side", "town/van_side", "town/bus_side"][clampi(int(item.get("style", 0)), 0, 2)]
			draw_texture_rect(tex(body), Rect2(Vector2(-140, -137), Traffic.SIDE_SIZE), false)
			draw_set_transform(Vector2.ZERO)

func draw_pet(at: Vector2, kind: int, phase: float) -> void:
	var bob := 2.2 * absf(sin(phase - 0.7))
	var p := at + Vector2(0, -bob)
	var fur := Color("e7b15a") if kind == 0 else Color("f7f4ee")
	shadow(p, 34, 9, 0.28)
	disk(p + Vector2(0, -9), 10, fur)
	disk(p + Vector2(9, -16), 6.5, fur)
	if kind == 0:
		disk(p + Vector2(5, -21), 3.2, Color("c4843a"))
		disk(p + Vector2(13, -21), 3.2, Color("c4843a"))
		stroke([p + Vector2(-12, -8), p + Vector2(-18, -14+3*sin(elapsed*14))], fur, 3)
	else:
		polygon([p + Vector2(5, -24), p + Vector2(8, -16), p + Vector2(3, -16)], fur)
		polygon([p + Vector2(13, -24), p + Vector2(16, -16), p + Vector2(11, -16)], fur)
		stroke([p + Vector2(-10, -10), p + Vector2(-16, -8), p + Vector2(-12, -4)], fur, 2.4)
	disk(p + Vector2(11, -16), 1.3, INK, INK, 1)

func sky_kind() -> int:
	return posmod(life.day,4)

func paint_sky() -> void:
	var kind := sky_kind()
	if kind == 0:
		return
	if kind == 1:
		# The camera looks down onto the street, so let cloud shadows pass over it.
		for i in 3:
			var x := fposmod(elapsed*22.0+i*860.0-camera_x*0.34,2580.0)-650.0
			draw_texture_rect(shade_tex,Rect2(x-580,-260,1160,1150),false,Color(0.24,0.37,0.52,0.19))
	elif kind == 2:
		draw_rect(SCREEN, Color(0.45, 0.55, 0.68, 0.16))
		for i in 42:
			var x := fmod(i * 97.0 + elapsed * 156.0, 1360.0) - 20.0
			var y := fmod(i * 53.0 + elapsed * 520.0, 760.0) - 20.0
			draw_line(Vector2(x, y), Vector2(x - 4.8, y - 16), Color(0.82, 0.9, 0.98, 0.55), 1.6, true)
	else:
		draw_rect(SCREEN, Color(0.86, 0.91, 0.96, 0.18))
		for i in 36:
			var x := fmod(i * 113.0 + elapsed * 36.0, 1360.0) - 20.0
			var y := fmod(i * 71.0 + elapsed * 48.0, 760.0) - 20.0
			draw_circle(Vector2(x, y), 2.4, Color(1, 1, 1, 0.85), true, -1, true)

func offer_greet() -> void:
	if life.flags.has("greet"):
		return
	var npc: Dictionary = traffic.nearest_walker(life.position)
	if npc.is_empty():
		return
	var sx: float = float(npc.x) - camera_x
	if sx < 70 or sx > 1210:
		return
	# Reserve space for the bear's head; the neighbour is also directly clickable.
	var side := 1.0 if npc.x >= life.position.x else -1.0
	var x := clampf(life.position.x-camera_x+side*142,72,1208)
	if absf(x-(life.position.x-camera_x))<110: x = life.position.x-camera_x-side*142
	var h:=clampf(npc.y-camera_y-153,115,518)
	chip(Vector2(x,h),"greet","打招呼","social")
	hit(Rect2(sx-33,npc.y-camera_y-113,66,113),"greet")

func greeting_bubble() -> void:
	if traffic.talking.is_empty(): return
	var side := 1.0 if facing_right else -1.0
	var wave := sin(PI*(1.0-timer/duration))
	var center := Vector2(clampf(traffic.talk_x-camera_x+side*42,145,1135),traffic.talking.y-camera_y-181-5*wave)
	var width := face.get_string_size(life.greet_note,0,-1,18).x+36
	box(Rect2(center-Vector2(width*0.5,21),Vector2(width,42)),20,CREAM,INK,2,4)
	text_at(life.greet_note,center,18)
	var tip := center+Vector2(-side*34,20)
	polygon([tip+Vector2(-8,-2),tip+Vector2(0,9),tip+Vector2(8,-2)],CREAM)
	stroke([tip+Vector2(-8,0),tip+Vector2(0,9),tip+Vector2(8,0)],INK,2)
	icon("heart",life.position-Vector2(camera_x,185+wave*18+camera_y),0.75+wave*0.35)

func signal_lamp(world_x: float, world_y: float, vertical: bool) -> void:
	var p := Vector2(world_x - camera_x, world_y-camera_y)
	if p.x < -30 or p.x > 1310: return
	var t := fmod(elapsed, 18.0)
	var red_on := false
	var yel_on := false
	var grn_on := false
	if vertical:
		red_on = t < 10.0
		yel_on = t >= 16.0
		grn_on = t >= 10.0 and t < 16.0
	else:
		red_on = t >= 10.0
		yel_on = t >= 8.0 and t < 10.0
		grn_on = t < 8.0
	box(Rect2(p + Vector2(-5, -36), Vector2(10, 48)), 3, Color("3c434c"), INK, 2)
	box(Rect2(p + Vector2(-11, -86), Vector2(22, 52)), 5, Color("24292f"), INK, 2)
	disk(p + Vector2(0, -74), 6, Color("ff5a4a") if red_on else Color("5a3030"), INK, 1)
	disk(p + Vector2(0, -60), 6, Color("ffd15a") if yel_on else Color("5a4a28"), INK, 1)
	disk(p + Vector2(0, -46), 6, Color("5dde78") if grn_on else Color("245038"), INK, 1)

func street() -> void:
	var evening := life.minutes>=1080 if life.weekend() or life.flags.has("pair_early") else life.flags.has("off")
	var cam:=Vector2(camera_x,camera_y)
	if camera_x<0: draw_texture_rect(tex("city/district_west"),Rect2(Vector2(-2560,-1240)-cam,Vector2(2560,2970)),false)
	if camera_x> -1280: draw_texture_rect(tex("city/district_east"),Rect2(Vector2(0,-1240)-cam,Vector2(2880,2970)),false)
	if camera_x>1600:
		draw_texture_rect(tex("mall/plaza"),Rect2(Vector2(2880,-1240)-cam,Vector2(1600,1240)),false)
	city.gates(self,cam,false)
	# A parked rental marks the pickup point. Use the same vehicle model as the rider.
	if not City.bikes(life):
		for x in [2040,535,-575]:
			var bike_pos:=Vector2(x,310)-cam
			if SCREEN.grow(150).has_point(bike_pos) and absf(x-life.position.x)>142:
				shadow(bike_pos,155,29,.45)
				image_at("city/scooter_park",bike_pos,205,.875)
	for crossing in CROSSINGS:
		signal_lamp(crossing - 78, 300, false)
		signal_lamp(crossing + 78, 470, true)
	draw_vehicles_and_people()
	for origin in [0.0, -2560.0]:
		for pair in [[80,590],[613,547],[761,695],[1557,651],[1932,544],[2431,602],[2565,666]]:
			var wx: float = pair[0] + origin
			var x: float = wx - camera_x
			if x < -160 or x > 1440: continue
			var p := Vector2(x, pair[1]-camera_y)
			if p.y<0 or p.y>1010: continue
			var size := 253.0 + (float(pair[1]) - 550) * 0.3
			shadow(p + Vector2(6, -2), 148, 39, 0.48)
			var dx := absf(life.position.x-wx)
			if store.pal.who(life)>=0: dx=minf(dx,absf(store.pal.feet.x-wx))
			var alpha := 1.0
			if life.position.y > pair[1]-size*0.85 and life.position.y < pair[1]+155:
				alpha = lerpf(0.18,1.0,smoothstep(66,152,dx))
			if not traffic.talking.is_empty() and traffic.talking.y>pair[1]-size*0.85:
				alpha = minf(alpha,lerpf(0.18,1.0,smoothstep(52,128,absf(traffic.talking.x-wx))))
			image_at("town/fir", p, size, 0.945, false, 0, Color(0.87, 0.88, 0.78, alpha))
	if evening:
		draw_rect(SCREEN, Color("fa833327"))
		for origin in [0.0, -2560.0]:
			for x in [207,611,1096,1470,1873,2364]:
				draw_texture_rect(shade_tex, Rect2(x + origin - camera_x - 125, 60-camera_y, 250, 290), false, Color("ffb34157"))
	paint_sky()
	if animation=="greet": greeting_bubble()
	if timer > 0 or paused or life.panel != "": return
	facade(Life.CAFES[0], "shop0", "餐厅", "food")
	facade(Life.CAFES[1], "shop1", "咖啡馆", "cup")
	facade(MART.x, "mart", "便利店", "food")
	facade(CLOTH.x, "cloth", "服装店", "heart")
	facade(SNACKBAR.x, "snackbar", "小吃店", "food")
	facade(FLOWER.x, "flower", "花店", "clean")
	facade(Life.MARKET, "jobs", "人才市场", "pc")
	facade(Life.AGENCY, "lease", "看房", "home")
	var park:=PARK-cam
	if park.x>80 and park.x<1200 and park.y>202 and park.y<618:
		hit(Rect2(park-Vector2(70,130),Vector2(140,90)),"park")
		chip(park-Vector2(0,92),"park","公园","heart")
	var tx:float=life.target()-camera_x
	var after:=life.flags.has("off")
	if tx>84 and tx<1196 and 124-camera_y>=110 and 124-camera_y<=505:
		hit(Rect2(tx-80,138-camera_y,160,163),"entrance")
		chip(Vector2(tx,124-camera_y),"entrance","回家" if after else "公司","home" if after else "pc",true)
	if has_route:
		var target_pos:=road.aim(life.position)-cam
		draw_arc(target_pos,16+2*sin(elapsed*8),0,TAU,28,Color("fff9e3"),3,true)
		draw_circle(target_pos,5,GOLD,true)
	if not City.bikes(life): offer_greet()
	city.points(self,cam)
	if not City.bikes(life):
		for x in [2040,535,-575]:
			var pick:=Vector2(x,310)-cam
			if absf(x-life.position.x)>142 and pick.y>170 and pick.y<570:
				var hovered:=hit(Rect2(pick-Vector2(70,77),Vector2(140,80)),"bike")
				if hovered: city.pill(self,pick-Vector2(0,99),"骑车 2 币","bike","energy",true)
	city.toolbar(self)

func facade(world_x:float,id:String,title:String,symbol:String) -> void:
	var p:=Vector2(world_x-camera_x,136-camera_y)
	if p.x>67 and p.x<1213 and p.y>=108 and p.y<=508:
		hit(Rect2(p+Vector2(-53,28),Vector2(106,142)),id)
		chip(p,id,title,symbol)

func strip(msg: String) -> void:
	var width := face.get_string_size(msg,0,-1,18).x + 44
	box(Rect2(640-width/2,546,width,42),21,Color("382b28dc"),Color("ffeac360"),1)
	text_at(msg,Vector2(640,566),18,CREAM)
