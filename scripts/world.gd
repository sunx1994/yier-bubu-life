extends "res://scripts/canvas.gd"

const Acting = preload("res://scripts/acting.gd")
var acting := Acting.new()
const Life = preload("res://scripts/life.gd")
var life := Life.new()
var elapsed := 0.0
var animation := ""
var timer := 0.0
var duration := 0.0
var camera_x := 0.0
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
var room_pos := Vector2(474, 461)
var room_dest := Vector2(-1, -1)
var room_action := ""

const RUG := Vector2(474, 461)
const PARK := Vector2(900, 560)
const MART := Vector2(150, 348)
const ROOM_SPOTS := {
	"wash": Vector2(210, 500),
	"out": Vector2(190, 490),
	"breakfast": Vector2(900, 500),
	"dinner": Vector2(860, 495),
	"play": Vector2(940, 510),
	"sleep": Vector2(600, 480),
}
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
	"enter": ["sitdown", 14, 1.0],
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
	if life.panel in ["cafe", "snackbar"] or animation in ["coffee", "bread", "jianbing", "milktea"]:
		shop_room(false)
		return
	if life.panel in ["mart", "cloth"] or animation in ["snack", "soap", "plant", "scarf", "lamp", "coat", "hat"]:
		shop_room(true)
		return
	match life.place:
		"bed","home","night","report": bedroom()
		"street": street()
		"office": workplace()

func motion_key(id: String) -> String:
	var count: int = CLIPS[id][1]
	var t := 0.0 if duration <= 0.0 else clampf((duration - timer) / duration, 0.0, 0.999)
	return "motion/%s/%02d" % [CLIPS[id][0], mini(int(t * count), count - 1)]

func draw_motion(id: String, anchor: Vector2, side := 250.0, flip := false, rot := 0.0) -> void:
	shadow(anchor + Vector2(6, -2), side * 0.64, 40, 0.42)
	bear_frame(motion_key(id), anchor, side, 0.9375, flip, rot)

const Outfits = preload("res://scripts/outfit_regions.gd")

func dressed() -> bool:
	return life.coat or life.scarf or life.hat

# The bear, paw cutout, portrait and film camera all use the same UV transform.
func clothes(key: String, dst: Rect2, src: Rect2, tint := Color.WHITE) -> void:
	if not dressed() or not Outfits.LAYERS.has(key): return
	var layers: Array = Outfits.LAYERS[key]
	var enabled := [life.coat,life.scarf,life.hat]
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

func bear_frame(key: String, anchor: Vector2, side: float, foot := 0.9375, flip := false, rot := 0.0, tint := Color.WHITE) -> void:
	var dst := Rect2(-side*0.5,-side*foot,side,side)
	draw_set_transform(anchor,rot,Vector2(-1 if flip else 1,1))
	draw_texture_rect(tex(key),dst,false,tint)
	# Overscan keeps the pompom visible above the original sprite boundary.
	clothes(key,dst.grow(side*48.0/320),Rect2(-48,-48,416,416),tint)
	draw_set_transform(Vector2.ZERO)

func paint_bear(pose: String, anchor: Vector2, side: float, flip := false, rot := 0.0, tint := Color.WHITE) -> void:
	bear_frame("bear/"+pose,anchor,side,0.9375,flip,rot,tint)

func draw_plant(at: Vector2) -> void:
	box(Rect2(at + Vector2(-14, 2), Vector2(28, 20)), 4, Color("c47a45"), INK, 2)
	disk(at + Vector2(0, -18), 16, Color("67a84a"), Color("2f5a30"), 2)
	disk(at + Vector2(-14, -8), 11, Color("7cbc58"), Color("2f5a30"), 2)
	disk(at + Vector2(13, -9), 10, Color("8dcc62"), Color("2f5a30"), 2)

func draw_lamp(at: Vector2) -> void:
	box(Rect2(at + Vector2(-12, 28), Vector2(24, 8)), 3, Color("8d6848"), INK, 2)
	stroke([at + Vector2(0, 28), at + Vector2(0, -6)], Color("6b5344"), 4)
	disk(at + Vector2(0, -16), 16, Color("ffe3a1"), Color("c47a3a"), 2)

func draw_pose(pose: String, anchor: Vector2, side: float, flip := false, rot := 0.0) -> void:
	shadow(anchor + Vector2(6, -2), side * 0.64, 40, 0.42)
	paint_bear(pose, anchor, side, flip, rot)

func shop_room(mart: bool) -> void:
	draw_texture_rect(tex("mart_room" if mart else "cafe_room"), SCREEN, false)
	var anchor := Vector2(420, 468) if mart else Vector2(429, 470)
	if animation != "" and CLIPS.has(animation):
		draw_motion(animation, anchor, 250)
	else:
		var pose := "front_blink" if blinking() else "front"
		draw_pose(pose, anchor + Vector2(0, 1.6 * sin(elapsed * 3.2)), 236)
	if timer > 0 or paused or life.panel == "": return
	if life.panel == "snackbar":
		chip(Vector2(160, 150), "cancel", "离开", "left")
		chip(Vector2(430, 150), "jianbing", "煎饼 7" if not life.flags.has("jianbing") else "煎饼 已买", "food", not life.flags.has("jianbing"))
		chip(Vector2(680, 150), "milktea", "奶茶 9" if not life.flags.has("milktea") else "奶茶 已买", "cup", not life.flags.has("milktea"))
		return
	if life.panel == "cloth":
		chip(Vector2(150, 210), "cancel", "离开", "left")
		chip(Vector2(400, 140), "coat", "外套 22" if not life.coat else "外套 已有", "social", not life.coat)
		chip(Vector2(640, 140), "hat", "帽子 14" if not life.hat else "帽子 已有", "sun", not life.hat)
		chip(Vector2(880, 140), "scarf", "围巾 16" if not life.scarf else "围巾 已有", "heart", not life.scarf)
		return
	if mart:
		chip(Vector2(150, 220), "cancel", "离开", "left")
		chip(Vector2(360, 128), "snack", "饭团 6" if not life.flags.has("snack") else "饭团 已买", "food", not life.flags.has("snack"))
		chip(Vector2(540, 128), "soap", "香皂 5" if not life.flags.has("soap") else "香皂 已买", "clean", not life.flags.has("soap"))
		chip(Vector2(740, 128), "plant", "绿植 18" if not life.plant else "绿植 已有", "food", not life.plant)
		chip(Vector2(940, 128), "lamp", "台灯 15" if not life.lamp else "台灯 已有", "energy", not life.lamp)
		chip(Vector2(1120, 128), "scarf", "围巾 16" if not life.scarf else "围巾 已有", "heart", not life.scarf)
	else:
		chip(Vector2(430, 150), "coffee", "拿铁 12" if not life.flags.has("coffee") else "拿铁 已买", "cup", not life.flags.has("coffee"))
		chip(Vector2(680, 150), "bread", "面包 8" if not life.flags.has("bread") else "面包 已买", "food", not life.flags.has("bread"))
		chip(Vector2(160, 150), "cancel", "离开", "left")

func blinking() -> bool:
	return fmod(elapsed,3.7) > 3.56

func bedroom() -> void:
	var evening := life.place in ["night","report"]
	draw_texture_rect(tex("bedroom_night" if evening else "bedroom"),SCREEN,false)
	if life.plant: draw_plant(Vector2(990, 300))
	if life.lamp: draw_lamp(Vector2(250, 430))
	if animation in ["wake", "sleep", "snooze"]:
		acting.bed_action(self,animation,1.0-timer/duration,$BedroomLayout/SleepPose,RUG,room_pos)
	elif life.place in ["bed", "report"] and animation == "":
		var pose: Sprite2D = $BedroomLayout/SleepPose
		var h := sin(elapsed * 2.25)*1.3
		draw_set_transform(pose.position-Vector2(687,403))
		shadow(Vector2(699,382),253,78,0.48)
		shadow(Vector2(723,400),138,34,0.35)
		shadow(Vector2(679,413),67,14,0.28)
		draw_set_transform(Vector2.ZERO)
		bear_frame("bear/sleep",pose.position+Vector2(0,h),320*pose.scale.x,0.9375,false,pose.rotation, Color(0.91,0.79,0.75) if evening else Color.WHITE)
		for i in 3:
			var phase := fmod(elapsed*0.37 + i/3.0,1.0)
			var p := Vector2(764+phase*55+7*sin(phase*7.5),280-98*phase)
			var alpha := minf(1,minf(phase*6,(1-phase)*6))
			text_at("Z",p+Vector2(1.6,2),int(20+phase*13),Color(0.28,0.24,0.22,alpha),1,true)
			text_at("Z",p,int(20+phase*13),Color(1,0.99,0.87,alpha),1,true)
	else:
		draw_room_bear(evening)
	if room_dest.x >= 0 and timer <= 0:
		draw_arc(room_dest, 14 + 2 * sin(elapsed * 8), 0, TAU, 24, Color("fff9e3"), 3, true)
		draw_circle(room_dest, 4, GOLD, true, -1, true)
	if timer > 0 or paused: return
	match life.place:
		"bed":
			hit(Rect2(520,223,320,211),"wake")
			hit(Rect2(368,286,68,66),"wake")
			chip($BedroomLayout/Alarm.position,"wake","起床","clock",true)
			if not life.flags.has("snooze"):
				chip(Vector2(717,477),"snooze","再睡半小时","moon")
		"home":
			if not life.flags.has("wash"):
				chip($BedroomLayout/Door.position,"wash","去洗漱","clean",true)
			else:
				chip($BedroomLayout/Door.position,"out","出门上班","left",true)
			hit(Rect2(230,236,122,186),life.primary())
			if not life.flags.has("breakfast"):
				chip($BedroomLayout/Breakfast.position,"breakfast","吃早餐","food")
			if life.day >= 3 and not life.flags.has("event"):
				chip(Vector2(534, 430), "event", "今日小事", "social")
		"night":
			chip(Vector2(641,230),"sleep","睡觉","moon",true)
			hit(Rect2(546,260,270,144),"sleep")
			if not life.flags.has("play"):
				chip(Vector2(876,237),"play","玩游戏","heart")
			if not life.flags.has("dinner"):
				chip(Vector2(397,254),"dinner","吃晚饭","food")
	if life.place in ["home", "night"] and room_dest.x >= 0 and note_time <= 0:
		strip("正在走过去")

func draw_room_bear(evening: bool) -> void:
	var anchor := room_pos
	if animation != "" and CLIPS.has(animation):
		draw_motion(animation, anchor, 250)
		return
	var pose := "front_blink" if blinking() else "front"
	var flip := facing_right
	if walking:
		pose = "walk%d" % (int(step_phase) % 8)
	var bob := -4.0 * absf(sin(step_phase * PI / 4.0)) if walking else 1.7 * sin(elapsed * 3.3)
	var tint := Color(0.91, 0.79, 0.75) if evening else Color.WHITE
	shadow(anchor + Vector2(4, -2), 160, 46, 0.42)
	if walking:
		bear_frame("motion/stride/%02d" % (int(step_phase)%8),anchor+Vector2(0,bob),241,0.9375,flip,0.0,tint)
	else:
		paint_bear(pose, anchor + Vector2(0, bob), 241, flip, 0.0, tint)

func workplace() -> void:
	if animation=="work" and acting.cutaway(self,duration-timer): return
	draw_texture_rect(tex("office"),SCREEN,false)
	var anchor := Vector2(663, 476)
	var hands := ""
	if animation == "work":
		var f := int((duration-timer)*Acting.FPS)
		var pose := f%Acting.KEYFRAMES if f<Acting.OUT_FRAME else 16+(f-Acting.OUT_FRAME)
		hands = "motion/type/%02d" % pose
		bear_frame(hands,anchor,237)
	elif animation != "" and CLIPS.has(animation):
		draw_motion(animation, anchor, 237)
	else:
		var y := 476.0 + sin(elapsed * 3.4) * 1.8
		paint_bear("sit", Vector2(663, y), 237)
	draw_texture_rect(tex("desk"),SCREEN,false)
	if hands!="":
		# Only the forepaws cross the desk edge. Keep the legs under it.
		var uv := Rect2(180,209,64,48)
		var factor := 237.0/320.0
		var palms := Rect2(anchor+(uv.position-Vector2(160,300))*factor,uv.size*factor)
		draw_texture_rect_region(tex(hands),palms,uv)
		clothes(hands,palms,uv)
	if timer > 0 or paused or life.panel != "": return
	if life.work < 3:
		chip(Vector2(683,193),"work",life.work_name(),"pc",true)
		hit(Rect2(600,360,300,150),"work")
		if not life.flags.has("lunch"):
			chip(Vector2(520,430),"lunch","吃午饭","food")
		if not life.flags.has("chat"):
			chip(Vector2(280,280),"chat","聊聊天","social")
		chip(Vector2(980,360),"rest","歇一会","energy")
	else:
		chip(Vector2(682,193),"leave","下班回家","right",true)
	paper(Rect2(32,105,206,49),22)
	text_at("今日工作",Vector2(92,129),18)
	for i in 3:
		disk(Vector2(164+i*24,129),8,PALETTE[3] if life.work > i else Color("e2d2bc"),Color("956f55"),1.4)

func street_actor() -> void:
	var p := life.position - Vector2(camera_x,0)
	var h := 184.0 + (p.y-340)*0.10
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
	if animation != "" and CLIPS.has(animation):
		draw_motion(animation, p + Vector2(0, bob), h, flip)
		return
	shadow(p+Vector2(7,-1),h*0.66,35,0.5)
	paint_bear(pose, p + Vector2(0, bob), h, flip)

func draw_vehicles_and_people() -> void:
	var actors: Array = []
	for car in traffic.cars:
		if absf(car.x - camera_x - 640) < 790:
			actors.append(car)
	for npc in traffic.walkers:
		if absf(npc.x - camera_x - 640) < 725:
			actors.append(npc)
	if absf(Traffic.TAXI_X - camera_x - 640) < 730:
		actors.append({"taxi":true,"y":traffic.taxi_y+101.0})
	actors.append({"player":true,"y":life.position.y})
	actors.sort_custom(func(a,b): return a.y < b.y)
	for item in actors:
		if item.has("player"):
			street_actor()
		elif item.has("taxi"):
			var center := Vector2(Traffic.TAXI_X-camera_x,traffic.taxi_y)
			shadow(center+Vector2(2,15),148,221,0.5)
			draw_texture_rect(tex("town/cab_up"),Rect2(center-Traffic.UP_SIZE/2,Traffic.UP_SIZE),false)
		elif item.has("kind"):
			var feet := Vector2(item.x-camera_x,item.y)
			var step := sin(float(item.phase))
			if int(item.get("pet", 2)) < 2:
				draw_pet(feet + Vector2(-float(item.dir) * 36.0, 8.0), int(item.pet), float(item.phase))
			shadow(feet,70,16,0.35)
			image_at("town/pal%d" % item.kind,feet-Vector2(0,3*absf(step)),
				123 if item.y<400 else 139,0.91,Traffic.mirror_walker(item.dir),0.047*step)
		else:
			var wheel := Vector2(item.x-camera_x,item.y)
			shadow(wheel-Vector2(0,6),276,49,0.55)
			draw_set_transform(wheel,0,Vector2(item.dir,1))
			draw_side_vehicle(int(item.get("style", 0)))
			draw_set_transform(Vector2.ZERO)

func draw_side_vehicle(style: int) -> void:
	if style == 0:
		draw_texture_rect(tex("town/cab_side"), Rect2(Vector2(-140, -137), Traffic.SIDE_SIZE), false)
		return
	var body := Color("6f8fbf") if style == 1 else Color("e07a4c")
	var glass := Color("d7eef8")
	disk(Vector2(-78, -8), 16, Color("2b3036"))
	disk(Vector2(78, -8), 16, Color("2b3036"))
	disk(Vector2(-78, -8), 7, Color("d5dde4"), Color("2b3036"), 1.4)
	disk(Vector2(78, -8), 7, Color("d5dde4"), Color("2b3036"), 1.4)
	if style == 1:
		box(Rect2(-128, -86, 246, 70), 12, body, INK, 2)
		box(Rect2(-18, -112, 108, 32), 8, Color("e8eef2"), INK, 2)
		box(Rect2(-6, -104, 36, 18), 3, glass, INK, 1.4)
		box(Rect2(38, -104, 36, 18), 3, glass, INK, 1.4)
	else:
		box(Rect2(-136, -124, 272, 110), 14, body, INK, 2)
		for i in 4:
			box(Rect2(-112 + i * 58, -108, 42, 26), 4, glass, INK, 1.4)
		box(Rect2(108, -78, 22, 52), 4, Color("f3e2c4"), INK, 1.4)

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
		stroke([p + Vector2(-12, -8), p + Vector2(-18, -14)], fur, 3)
	else:
		polygon([p + Vector2(5, -24), p + Vector2(8, -16), p + Vector2(3, -16)], fur)
		polygon([p + Vector2(13, -24), p + Vector2(16, -16), p + Vector2(11, -16)], fur)
		stroke([p + Vector2(-10, -10), p + Vector2(-16, -8), p + Vector2(-12, -4)], fur, 2.4)
	disk(p + Vector2(11, -16), 1.3, INK, INK, 1)

func paint_sky() -> void:
	var kind := posmod(life.day, 4)
	if kind == 0:
		return
	if kind == 1:
		draw_rect(SCREEN, Color(0.72, 0.8, 0.9, 0.1))
		for i in 5:
			var x := fmod(elapsed * 16.0 + i * 280.0, 1500.0) - 90.0
			draw_circle(Vector2(x, 78 + (i % 3) * 16), 26, Color(1, 1, 1, 0.28), true, -1, true)
			draw_circle(Vector2(x + 22, 86 + (i % 3) * 16), 18, Color(1, 1, 1, 0.22), true, -1, true)
	elif kind == 2:
		draw_rect(SCREEN, Color(0.45, 0.55, 0.68, 0.16))
		for i in 42:
			var x := fmod(i * 97.0 + elapsed * 460.0, 1360.0) - 20.0
			var y := fmod(i * 53.0 + elapsed * 520.0, 760.0) - 20.0
			draw_line(Vector2(x, y), Vector2(x - 7, y + 16), Color(0.82, 0.9, 0.98, 0.55), 1.6, true)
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
	chip(Vector2(sx, npc.y - 108), "greet", "打招呼", "social")

func signal_lamp(world_x: float, world_y: float, vertical: bool) -> void:
	var p := Vector2(world_x - camera_x, world_y)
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
	var evening := life.flags.has("off")
	draw_texture_rect(tex("street_west"), Rect2(-2560 - camera_x, 0, 2560, 720), false)
	draw_texture_rect(tex("street"), Rect2(-camera_x, 0, 2560, 720), false)
	for crossing in CROSSINGS:
		signal_lamp(crossing - 78, 300, false)
		signal_lamp(crossing + 78, 470, true)
	draw_vehicles_and_people()
	for origin in [0.0, -2560.0]:
		for pair in [[80,590],[613,547],[761,695],[1557,651],[1932,544],[2431,602],[2565,666]]:
			var wx: float = pair[0] + origin
			var x: float = wx - camera_x
			if x < -160 or x > 1440: continue
			var p := Vector2(x, pair[1])
			var size := 305 + (p.y - 550) * 0.36
			shadow(p + Vector2(6, -2), 148, 39, 0.48)
			var alpha := 0.68 if absf(life.position.x - wx) < 62 and p.y < 575 else 1.0
			image_at("town/fir", p, size, 0.945, false, 0, Color(0.87, 0.88, 0.78, alpha))
	if evening:
		draw_rect(SCREEN, Color("fa833327"))
		for origin in [0.0, -2560.0]:
			for x in [207,611,1096,1470,1873,2364]:
				draw_texture_rect(shade_tex, Rect2(x + origin - camera_x - 125, 60, 250, 290), false, Color("ffb34157"))
	paint_sky()
	if timer > 0 or paused or life.panel != "": return
	facade(Life.CAFES[0], "shop0", "餐厅", "food")
	facade(Life.CAFES[1], "shop1", "咖啡馆", "cup")
	facade(MART.x, "mart", "便利店", "food")
	facade(CLOTH.x, "cloth", "服装店", "heart")
	facade(SNACKBAR.x, "snackbar", "小吃店", "food")
	facade(FLOWER.x, "flower", "花店", "clean")
	var px := PARK.x - camera_x
	if px > 80 and px < 1200:
		hit(Rect2(px - 70, 430, 140, 90), "park")
		chip(Vector2(px, 468), "park", "公园", "heart")
	var tx: float = life.target() - camera_x
	var evening_home := life.flags.has("off")
	if tx > 84 and tx < 1196:
		hit(Rect2(tx - 80, 138, 160, 163), "entrance")
		chip(Vector2(tx, 124), "entrance", "回家" if evening_home else "公司", "home" if evening_home else "pc", true)
	else:
		chip(Vector2(1173 if evening_home else 107, 218), "guide", "回家" if evening_home else "去公司", "right" if evening_home else "left", true, false)
	if life.position.x > 280 and CLOTH.x - camera_x < 60:
		chip(Vector2(107, 312), "west", "西街", "left", false, false)
	if has_route:
		var target_pos := destination - Vector2(camera_x, 0)
		draw_arc(target_pos, 16 + 2 * sin(elapsed * 8), 0, TAU, 28, Color("fff9e3"), 3, true)
		draw_circle(target_pos, 5, GOLD, true, -1, true)
	offer_greet()
	if note_time <= 0:
		var sky_name: String = ["晴天", "多云", "小雨", "小雪"][posmod(life.day, 4)]
		var msg := sky_name + "。沿人行道走，过马路请走斑马线。"
		if not life.flags.has("greet"):
			msg += "靠近路人可以打招呼。"
		if has_route: msg = "正在前往目的地，按方向键可接管"
		strip(msg)

func facade(world_x: float, id: String, title: String, symbol: String) -> void:
	var x := world_x - camera_x
	if x > 67 and x < 1213:
		hit(Rect2(x - 53, 164, 106, 142), id)
		chip(Vector2(x, 136), id, title, symbol)

func strip(msg: String) -> void:
	var width := face.get_string_size(msg,0,-1,18).x + 44
	box(Rect2(640-width/2,546,width,42),21,Color("382b28dc"),Color("ffeac360"),1)
	text_at(msg,Vector2(640,566),18,CREAM)
