extends RefCounted
## Distances are metres along the road. Offset and steering are relative to the driver.
const Journal = preload("res://scripts/morning/diary/journal.gd")
const NAMES := ["薄荷小圆","蜜糖跑跑","山野伙伴"]
const NOTES := ["圆灯配白边轮胎，我们去兜风吧！","敞篷的！听得见风从耳朵旁边吹过。","后面还能绑行李，去露营也装得下。"]
const COST := [42,78,120]
const SPEED := [13.,17.,14.5]
const PAINT := ["50bfa9","ffae3f","f56b60","719de4"]
const COLORS := ["薄荷绿","蜂蜜黄","草莓红","晴空蓝"]
const PICKS := ["mini","sport","trail"]
const END := 216.
const BAY := 3.12
const EDGE := 5.95
const FARE_TIME := 30
const LAST := 20*60
const WHEELBASE := 3.24
const Camp = preload("res://scripts/morning/camp/night.gd")
var camp:Camp
var mode := "shop"
var kind := 0
var color_id := 0
var split := false
var brown := false
var own := false
var homeward := false
var snap := ""
var clock := 0.
var note := ""
var ttl := 0.
var close := false
var asking := false
var auto := false
var distance := 0.
var offset := BAY
var speed := 0.
var heading := 0.
var steer := 0.
var roll := 0.
var brakes := false
var celebrate := 0.
var brake_lock := false

static func data(l) -> Dictionary:
	var d = l.souvenirs.get("motor")
	if not d is Dictionary: return {}
	for k in ["model","paint","bought","trips"]:
		if not d.get(k) is int: return {}
	if d.model not in range(NAMES.size()) or d.paint not in range(PAINT.size()): return {}
	if d.bought<1 or d.bought>l.day or d.trips<0 or d.trips>l.day*24: return {}
	return d

func _init(l) -> void:
	var d := data(l)
	if d.is_empty(): return
	own = true
	kind = d.model
	color_id = d.paint
	mode = "ready"
	var prev = Journal.clean(l).days.get(l.day,{}).get("drive",[])
	if prev.size()==3: snap = prev[2]

func enter(next:String) -> void:
	mode = next
	clock = 0.
	ttl = 0.
	close = false
	asking = false
	auto = false
	brakes = false

func say(words:String,seconds:=2.7) -> void:
	note = words
	ttl = seconds

func bill() -> Vector2i:
	var share := int(COST[kind]*.5) if split else 0
	return Vector2i(COST[kind]-share,share)

func buy(c) -> void:
	var l = c.life
	if mode!="pay" or own or not data(l).is_empty(): return
	var due := bill()
	if l.coins<due.x or c.shift.money<due.y:
		say("一二还差 %d 币，先回去攒攒吧。"%(due.x-l.coins) if l.coins<due.x else "布布还差 %d 币。试试一二付款吧。"%(due.y-c.shift.money))
		return
	l.coins -= due.x
	c.shift.money -= due.y
	l.souvenirs.motor = {"model":kind,"paint":color_id,"bought":l.day,"trips":0}
	own = true
	enter("ready")
	remember(l)
	celebrate = 2.3
	say("钥匙拿到啦！第一站，去风车湖看花吧。")
	c.play_cue("bell")

func remember(l) -> void:
	var d := data(l)
	if d.is_empty(): return
	var row := [kind,d.trips]
	if snap!="": row.append(snap)
	Journal.note(l,l.day,"drive",row)

func travel(c) -> void:
	if not own or data(c.life).is_empty(): return
	if mode=="ready" and c.life.minutes>LAST:
		say("有点晚了，明天早点来吧。")
		return
	homeward = mode=="lake" and not camp
	offset = -BAY if homeward else BAY
	distance = 0.
	speed = 0.
	heading = 0.
	steer = 0.
	brake_lock = false
	celebrate = 0.
	enter("board")

func remaining() -> float:
	return length_m()-distance

func length_m() -> float:
	return Camp.LENGTH if camp else END

func parked() -> bool:
	return absf(remaining())<=1.18 and absf(offset-BAY)<=.68 and absf(heading)<.125 and absf(speed)<.22

func park(c) -> void:
	if not parked():
		if absf(remaining())>1.18 or absf(offset-BAY)>.68: say("对准黄色车位。按 G 可以辅助入位。")
		elif absf(heading)>=.125: say("车头还没摆正，按 G 调整。")
		else: say("按住空格刹停，再按 E 停车。")
		return
	distance = length_m()
	offset = BAY
	heading = 0.
	steer = 0.
	speed = 0.
	if camp:
		enter("camp")
		camp.arrive(c.life)
		c.play_cue("bell")
		return
	c.life.change(0,FARE_TIME,[0,0,0,0,0])
	if homeward:
		enter("finish")
	else:
		enter("lake")
		c.life.flags.date_visited = true
		var d := data(c.life)
		if not d.is_empty():
			d.trips += 1
			remember(c.life)
		celebrate = 2.
	c.play_cue("bell")

func command(c,id:String) -> void:
	if asking:
		if id=="go":
			# A shortcut back from the lake still includes the return journey.
			if camp or homeward or mode=="lake" or (mode=="drive" and distance>1.):
				c.life.change(0,45 if camp else FARE_TIME,[0,0,0,0,0])
			enter("exit")
		elif id=="back": asking = false
		return
	if mode=="camp":
		if id=="back" and camp.stable(): asking = true
		elif id=="view": close = not close
		else: camp.command(c,self,id)
		return
	if mode=="lake" and id=="camp" and clock>=1.25:
		if c.life.minutes>1140:
			say("山路要天黑了，下次 19:00 前来吧。")
			return
		camp = Camp.new()
		travel(c)
		return
	if id=="back":
		if mode=="pay": enter("shop")
		elif mode in ["board","drive","lake"]:
			asking = true
			auto = false
		else: enter("exit")
		return
	if mode in ["lake","finish"] and clock<1.12: return
	if id=="view" and mode!="board":
		close = not close
		return
	match mode:
		"shop":
			if id in PICKS:
				kind = PICKS.find(id)
				color_id = kind
				ttl = 0.
			elif id=="paint":
				color_id = (color_id+1)%PAINT.size()
				say("这身"+COLORS[color_id]+"，在花田边拍照一定好看。")
			elif id=="pick":
				kind = 2 if c.life.coins>=120 else 1 if c.life.coins>=78 else 0
				color_id = (kind+1)%PAINT.size()
				say("我选"+COLORS[color_id]+"的「"+NAMES[kind]+"」！"+("先存点钱吧。" if c.life.coins<COST[kind] else "你喜欢吗？"))
			elif id=="go":
				split = false
				enter("pay")
		"pay":
			if id in ["solo","half"]:
				split = id=="half"
				ttl = 0.
			elif id=="go": buy(c)
		"ready","lake":
			if id=="swap":
				brown = not brown
				say("这次我来开，你坐好啦。" if brown else "一二来开，我帮你看路。")
			elif id=="go": travel(c)
		"drive":
			if id=="auto":
				auto = not auto
				brake_lock = false
				ttl = 0.
			elif id=="go": park(c)
		"finish":
			if id=="go": enter("exit")

# An S bend flattens out at the bridge and both car parks.
static func bend(z:float) -> float:
	return 14.*(smoothstep(21.,67.,z)-smoothstep(74.,108.,z))-12.*(smoothstep(136.,162.,z)-smoothstep(166.,201.,z))

static func bearing(z:float) -> float:
	return atan((bend(z+.1)-bend(z-.1))*5.)

static func point(z:float,right:float) -> Vector3:
	var yaw := bearing(z)
	return Vector3(bend(z)-right*cos(yaw),0.,z+right*sin(yaw))

func z_pos() -> float:
	return remaining() if homeward else distance

func zone() -> String:
	if camp: return "星松营地" if distance>66. else "环湖松径"
	var z := z_pos()
	if z<34.: return "松果镇"
	if z<102.: return "向日葵花田"
	if z<139.: return "蓝溪桥"
	if z<192.: return "杉树林"
	return "风车湖"

func guide() -> String:
	if ttl>0.: return note
	if parked(): return "停稳啦！按 E 拉手刹。"
	if remaining()<24.: return "靠右对准车位，刹停后按 E。"
	if auto and distance<33.: return "我在领航，随时可以接手。"
	if absf(offset)>3.81: return "小心路肩，往中间靠一点。"
	if distance<14.: return "慢慢起步吧，我陪着你。"
	if camp: return "跟着小灯串走，前面就是我们的营地。"
	match zone():
		"向日葵花田": return "你看，好多向日葵！"
		"蓝溪桥": return "桥下有小帆船！"
		"杉树林": return "风里都是松针的味道。"
	return "沿着路走，快到啦。"

func advance(dt:float,axis:Vector2,stop:bool) -> void:
	if asking: return
	clock += dt
	ttl = maxf(0.,ttl-dt)
	celebrate = maxf(0.,celebrate-dt)
	if mode=="board" and clock>=1.52: enter("drive")
	if mode!="drive": return
	if stop or axis!=Vector2.ZERO:
		auto = false
		brake_lock = false
	# Bound the integration step so slower machines use the same steering limits.
	while dt>0.000001:
		var step := minf(dt,1./90.)
		_drive(step,axis,stop)
		dt -= step

func _drive(dt:float,axis:Vector2,stop:bool) -> void:
	var top:float = SPEED[kind]
	var left := remaining()
	var turn := axis.x
	var target := 0.
	var accel := 3.5
	if auto:
		var err := BAY-offset
		# Back up for a second approach when there isn't enough room to turn.
		if left<absf(err)*2.7+1. and absf(err)>.4: brake_lock = true
		if left>absf(err)*2.7+4.: brake_lock = false
		var aim := 0. if brake_lock else clampf(atan2(err,3.4),-.5,.5)
		turn = clampf((aim-heading)*3.8,-1.,1.)
		target = -3.1 if brake_lock else minf(top,sqrt(maxf(0.,left)*9.))
		if left<.35 and not brake_lock: target = clampf(left*2.,-1.5,.7)
		if absf(left)<.07 and absf(err)<.4: target = 0.
		accel = 7.
	elif axis.y!=0.:
		target = top if axis.y<0. else -4.2
		accel = 9. if speed*target<0. else 6.
	brakes = stop or speed>target+.2
	speed = move_toward(speed,0. if stop else target,dt*(15. if stop else accel))
	steer = move_toward(steer,turn,dt*3.7)
	var ds := speed*dt
	# Heading is relative to the bend. Relax to the tangent when the wheel is released.
	var direction := -1. if ds<0. else 1.
	var lock := .48-.21*absf(speed)/top
	if auto:
		var aim := 0. if brake_lock else clampf(atan2(BAY-offset,3.4),-.5,.5)
		heading = move_toward(heading,aim,dt*(.55+absf(speed)*.09))
	else:
		heading += ds*tan(steer*lock)/WHEELBASE
		heading = move_toward(heading,0.,dt*(.85 if absf(turn)<.015 else .18*absf(heading)))
	heading = clampf(heading,-.56,.56)
	var old := distance
	distance = clampf(distance+ds*cos(heading),0.,length_m()+3.2)
	if distance==old and ds!=0.:
		speed = 0.
		brakes = true
		return
	var margin := EDGE-(1.68*cos(heading)+2.68*absf(sin(heading)))
	offset += ds*sin(heading)
	if absf(offset)>margin:
		offset = clampf(offset,-margin,margin)
		if signf(heading)*direction==signf(offset): heading = 0.
		speed = clampf(speed,-2.4,3.6)
	roll += ds/.535
