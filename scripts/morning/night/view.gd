extends "res://scripts/morning/breakfast_view.gd"
## Original room and furniture. Only the two paired cut-ins use new transparent poses.
const Bento = preload("res://scripts/morning/lunch/box.gd")
const COUCH_CENTER := Vector2(639,298)
const MATTRESS := Vector2(1008,295)
const NIGHT := "morning/night/"
const WARM := Color("ffdfc9")
var bedside_seen := false
var hug_again := false

func caption(id:String,l) -> String:
	if id=="wake_pair": return "一起起床"
	if id=="night_tuck": return "一起入睡"
	return super.caption(id,l)

# Sleeping together is the normal bedroom pose, even on day one or an old save.
# shared_bed only remembers whether the player chose the longer goodnight scene.
func in_bed(c) -> bool:
	return c.life.place in ["bed","report"] or c.animation in ["wake","sleep","snooze"]

func draw(c) -> void:
	if c.evening.resting or in_bed(c):
		close_up(c)
		if c.life.place=="bed" and c.timer<=0 and not c.paused and c.phone.page=="":
			c.hit(Rect2(875,183,291,209),"wake_pair")
			c.chip(Vector2(989,176),"wake","自己起床","clock",false,false)
			if not c.life.flags.has("snooze"): c.chip(Vector2(1040,398),"snooze","再睡半小时","moon",false,false)
			c.chip(Vector2(828,176),"wake_pair","一起起床","heart",true)
		return
	super.draw(c)
	if c.life.place!="night" or not c.available(): return
	if c.phase==c.Phase.FREE:
		if "relax" in options(c.life):
			c.chip(sofa_chip(c),"night_sofa","靠一会儿","heart",true)
		c.chip(Vector2(1042,148),"night_bed","道晚安","moon",true)
	elif c.phase==c.Phase.BEDSIDE:
		c.chip(Vector2(478,548),"night_again","再抱一下","heart",false,false)
		c.chip(Vector2(640,548),"night_tuck","一起入睡","moon",true,false)
		c.chip(Vector2(802,548),"stop_pair","先不睡","close",false,false)

func decorate(c,night:bool,front:bool) -> void:
	super.decorate(c,night,front)
	mementos(c,night,front)

func mementos(c,night:bool,front:bool) -> void:
	if not c.life.souvenirs.has("display_toy"): return
	if front and c.room_pos.y>=4.12: return
	if not front and c.room_pos.y<4.12 and c.together() and not c.evening.resting: return
	c.mall.machine.display_toy(c)

func sofa_chip(c) -> Vector2:
	# Leave the doorway, the framed photo and the original solo tooltip usable.
	var face_a := screen(c.room_pos)-Vector2(0,71)
	var face_b := screen(c.bubu)-Vector2(0,71)
	for pos in [Vector2(588,201),Vector2(752,239),Vector2(522,239)]:
		var area := Rect2(pos-Vector2(112,63),Vector2(224,126))
		if not area.has_point(face_a) and not area.has_point(face_b): return pos
	return Vector2(414,498)

func ate(c) -> bool:
	return c.life.flags.has("cook") or c.life.flags.has("dinner")

func sofa_open(c) -> String:
	if c.life.flags.has("rain_dried"): return "刚才一路上，你那边的肩膀都在伞外面。"
	var b := Bento.today(c.life)
	if not b.is_empty(): return Bento.evening(b)[0]
	if c.life.flags.get("shared_cake",false): return "那颗草莓，还是分着吃最甜。"
	if c.memories.print_image and c.memories.framed.begins_with("cafe-"): return "又想去松果咖啡坐坐了。"
	if c.life.flags.has("date_toy"): return "今晚，让%s也坐我们旁边吧。"%c.life.flags.date_toy
	if c.memories.print_image and c.memories.framed.begins_with("mall-"): return "看，我们在商场拍的那张。"
	if c.memories.print_image and c.memories.framed.begins_with("style-"): return "今天那身衣服，穿在你身上真好看。"
	if c.memories.print_image and c.memories.framed.begins_with("swing-"): return "坐上沙发，还觉得脚底下在晃呢。"
	if c.memories.print_image and c.memories.framed.begins_with("kite-"): return "你把线轴递过来时，风筝还在往上飞呢。"
	if c.memories.print_image and c.memories.framed.begins_with("disc-"): return "下次玩飞盘，我们能一直接住吗？"
	if c.memories.print_image and c.memories.framed.begins_with("lake-"): return "你看，照片里咱俩靠得好近。"
	if c.memories.print_image and c.memories.framed.begins_with("picnic-"): return "下次野餐，我还要带上那两个杯子。"
	if c.memories.print_image: return "那张晚霞里，你正好在看我。"
	if c.life.flags.has("cook"): return "晚上的面好香，汤也喝完了。"
	if c.life.flags.has("dinner"): return "刚才那顿饭，吃得好暖。"
	if c.life.flags.has("pair_leave"): return "休息的时候就想靠着你。"
	if c.life.weekend(): return "周末就想靠着你。"
	if c.shift.order=="paid" or c.life.flags.has("off"): return "今天跑了一天，终于能歇歇脚了。"
	return "沙发这边，给你留了个位置。"

func sofa_mid(c) -> String:
	if c.life.flags.has("rain_dried"): return "下次你再靠近一点，就都淋不到了。"
	var b := Bento.today(c.life)
	if not b.is_empty(): return Bento.evening(b)[1]
	if c.life.flags.has("shared_cake"): return "嗯，明明只吃了一半，却好像更甜了。"
	if c.life.weekend(): return "今天不用早起，再靠一会儿。"
	if ate(c): return "吃饱了，往这边挪一点。"
	return "往这边挪一点，借我靠一会儿。"

func sofa_end(c) -> String:
	if c.life.flags.has("rain_dried"): return "像这样？那我先练习一下。"
	if c.memories.print_image: return "看着那张合影，困意都来了。"
	return "嗯，困了就叫我。"

func bedside_line(c) -> String:
	if hug_again: return "再抱一会儿，还是关灯？"
	if c.memories.print_image: return "看着相框，再抱一下好不好？"
	if ate(c): return "吃饱了，要不要关灯？"
	if c.life.flags.has("pair_leave"): return "今天玩够啦，早点休息吧。"
	if c.life.weekend(): return "周末也早点休息吧。"
	return "关灯吗？还是再抱一下？"

func hug_open(c) -> String:
	if not c.evening.bedtime_hug: return "今天辛苦啦。"
	return "再抱一下。" if hug_again else "睡前抱一下。"

func hug_close(c) -> String:
	if not c.evening.bedtime_hug: return "你也是呀。"
	return "嗯，再靠近一点。" if hug_again else "明天醒来，我还在这儿。"

func sleep_open(c) -> String:
	if c.memories.print_image and c.memories.framed.begins_with("cafe-"): return "把咖啡店的阳光也带进梦里吧。"
	if c.memories.print_image and c.memories.framed.begins_with("mall-"): return "窗边的我们也要睡啦。"
	if c.memories.print_image and c.memories.framed.begins_with("style-"): return "明天换我帮你挑衣服吧。"
	if c.memories.print_image and c.memories.framed.begins_with("swing-"): return "梦里再陪我荡一会儿秋千吧。"
	if c.memories.print_image and c.memories.framed.begins_with("lake-"): return "闭上眼，还能听见船桨拨水的声音。"
	if c.memories.print_image and c.memories.framed.get_slice("-",0) in ["kite","disc","picnic"]: return "晚安，梦里也一起去草地上玩吧。"
	if c.memories.print_image: return "晚霞还在窗边，安心睡吧。"
	if ate(c): return "吃饱了，被角给你掖好啦。"
	if c.life.flags.has("pair_leave"): return "今天没白请假，睡个好觉吧。"
	if c.life.weekend(): return "周末也要好好睡。"
	return "被角给你掖好啦。"

func header(c) -> void:
	var t:float = c.duration-c.timer
	if c.life.place=="night" and c.phase==c.Phase.FREE and not c.evening.resting:
		bedside_seen = false
		hug_again = false
	if c.phase==c.Phase.BEDSIDE: bedside_seen = true
	if c.phase==c.Phase.HUG and c.evening.bedtime_hug: hug_again = bedside_seen
	if c.evening.resting:
		if t<2.6: banner(c,"布布",sofa_open(c),"heart")
		elif t<5.9: banner(c,"一二",sofa_mid(c),"heart")
		else: banner(c,"布布",sofa_end(c),"moon")
		return
	if in_bed(c):
		if c.animation=="sleep":
			if not c.evening.shared_bed: banner(c,"布布","被子盖好啦，晚安。","moon")
			elif t<2.6: banner(c,"布布",sleep_open(c),"moon")
			else: banner(c,"一二","晚安，布布。明天见。","moon")
		elif c.animation=="wake":
			if t<c.duration*.52: banner(c,"一二","布布，听，窗外下雨啦。" if c.life.flags.has("rain_day") else "布布，太阳晒到被子上啦。","heart")
			else: banner(c,"布布","早呀，今天也一起。" if not c.life.weekend() else "早呀，今天慢慢来。","heart")
		elif c.animation=="snooze": banner(c,"布布","再眯一会儿……","moon")
		elif c.life.place=="report": banner(c,"卧室","晚安，明天见。","moon")
		else: banner(c,"卧室","天亮了，叫布布一起起床吧。","clock")
		return
	if c.life.place=="night":
		if c.phase==c.Phase.BEDSIDE:
			banner(c,"布布",bedside_line(c),"moon")
			return
		if c.phase==c.Phase.HUG:
			if c.gesture<1.55: banner(c,"一二",hug_open(c),"heart")
			else: banner(c,"布布",hug_close(c),"heart")
			return
		if c.breakfast.arrival in ["night_sofa","night_bed","sleep"]:
			var place:String = {"night_sofa":"去沙发坐坐","night_bed":"到床边说晚安","sleep":"回床上睡觉"}[c.breakfast.arrival]
			banner(c,"一起",place+"  ·  Esc 取消","heart")
			return
		if not night_light(c.life) and c.phase==c.Phase.FREE and c.note_time<=0 and not c.walking and c.animation=="" and c.room_action=="":
			banner(c,"在家","趁着天亮，靠在沙发上聊聊，或再出门逛逛。","home")
			return
	super.header(c)

func close_up(c) -> void:
	var t:float = c.duration-c.timer
	var sofa:bool = c.evening.resting
	var waking:bool = c.animation=="wake"
	var sleeping:bool = c.animation=="sleep"
	var point := COUCH_CENTER if sofa else MATTRESS
	var focus := 0.
	var remaining:float = c.timer
	# Play the full quilt and stretch sequence on the original quick-action clock.
	if waking or sleeping:
		var span:float = c.Evening.RISE if waking else c.Evening.SETTLE
		remaining = c.timer*span/c.duration
		t = span-remaining
	if sofa or sleeping or waking:
		focus = smoothstep(0,1.1,minf(t,remaining))
	var zoom := 1.+focus*(1.42 if sofa else 1.53)
	var offset := (Vector2(640,336)-point)*focus+point*(1.-zoom)
	c.lens = Transform2D(0,Vector2.ONE*zoom,0,offset.clamp(Vector2(1280,720)*(1.-zoom),Vector2.ZERO))
	c.local_frame()
	var day := 0. if c.life.place in ["report","night"] else smoothstep(0,1.25,c.elapsed-c.evening.dawn)
	if c.life.place=="night" and not night_light(c.life): day = 1.
	var dark := 0. if sofa else (smoothstep(2.45,4.33,t) if sleeping else 1.-day)
	if day<1: backdrop(c,true)
	if day>0: backdrop(c,false,Color(1,1,1,day))
	decorate(c,day<.5,false)
	kitchen(c,day<.5)
	guest(c)
	if not sofa: decorate(c,day<.5,true)
	if dark>0: c.draw_rect(room_canvas(),Color(.065,.09,.26,dark*.52))
	if sofa:
		sofa_pose(c,minf(t,c.timer))
	else:
		bed_pose(c,t,waking,sleeping,day,dark)
	c.lens = Transform2D.IDENTITY
	c.local_frame()

func room_canvas() -> Rect2:
	return Rect2(0,0,1280,720)

func hop(c,point:Vector2,sofa:bool,u:float,tint:Color) -> void:
	# Stagger the two little hops. Both finish exactly at the standing pose.
	for brown in [true,false]:
		var start: Vector2 = c.Evening.COUCH if sofa else c.Evening.BEDSIDE
		if not brown: start = SPOTS.relax if sofa else START
		if c.animation=="wake": start = c.Evening.landing(c.life,brown)
		var feet := screen(start)
		var step := smoothstep(0,.85,u if brown else u-.15)
		var landing := point+Vector2(-49 if brown else 49,FRAME*(FOOT-.5))
		var p := feet.lerp(landing,step)
		c.shadow(p,82,22,.42-.30*sin(step*PI))
		c.image_at("morning/front" if brown else "bear/front",p-Vector2(0,31*sin(step*PI)),FRAME,FOOT,false,0,tint)

func sofa_pose(c,t:float,night:bool=night_light(c.life)) -> void:
	var tint := WARM if night else Color.WHITE
	if t<.69:
		hop(c,COUCH_CENTER,true,t/.69,tint)
		return
	var i := roundi(6*smoothstep(.69,1.13,t)+3*smoothstep(1.31,1.69,t)+9*smoothstep(2.02,2.86,t))
	var slow := smoothstep(2.6,3.2,t)*sin(c.elapsed*2.9)
	c.shadow(COUCH_CENTER+Vector2(0,49),212,43,.52)
	c.local_frame(COUCH_CENTER+Vector2(0,slow),.036)
	c.daily.frame(c,NIGHT+"sofa%02d"%i,Rect2(-FRAME,-FRAME*.5,2*FRAME,FRAME),tint)
	c.local_frame()
	if t>2.42:
		var love := smoothstep(2.42,2.83,t)
		c.icon("heart",COUCH_CENTER+Vector2(0,-65-8*love+slow),love*.73)

func bed_pose(c,t:float,waking:bool,sleeping:bool,day:float,dark:float) -> void:
	var tint := WARM.lerp(Color.WHITE,day).lerp(Color("bfbbdb"),dark)
	var slide:float = t if sleeping else (c.Evening.RISE-t if waking else 9.)
	if slide<.8:
		hop(c,MATTRESS,false,slide/.8,tint)
		return
	var i := 24
	var frame := ""
	if sleeping:
		i = roundi(5*smoothstep(.8,1.19,t)+9*smoothstep(1.34,2.16,t)+8*smoothstep(2.22,3.13,t)+2*smoothstep(3.16,3.63,t))
	elif waking:
		i = 24-roundi(3*smoothstep(.32,.78,t)+7*smoothstep(.81,1.48,t)+9*smoothstep(1.56,2.24,t)+5*smoothstep(3.18,3.6,t))
		if t>=2.24 and t<3.18:
			var stretch := roundi(12*smoothstep(2.24,3.18,t))
			if stretch>0 and stretch<12: frame = "rise%02d"%stretch
	if frame=="": frame = "bed%02d"%i
	var rest := smoothstep(19,24,i)
	var breath := rest*sin(c.elapsed*2.23)
	var width := FRAME*8.12/3.47
	c.shadow(MATTRESS+Vector2(0,42),247,99,.42)
	c.local_frame(MATTRESS+Vector2(0,breath*.76),.076*smoothstep(2,14,i),Vector2(1,1.-.009*breath))
	c.draw_texture_rect(c.tex(NIGHT+frame),Rect2(-width*.5,-width*.25,width,width*.5),false,tint)
	c.local_frame()
	if c.life.place=="bed":
		for j in 3:
			var u := fmod(c.elapsed*.42+j/3.,1.)
			var p := MATTRESS+Vector2(72+u*23,-68-u*48)
			var alpha := sin(u*PI)
			c.text_at("Z",p+Vector2(1,2),18,Color(.16,.16,.2,alpha),1,true)
			c.text_at("Z",p,18,Color(1,.99,.86,alpha),1,true)
