extends RefCounted
## One simulation for both bears. One tick is 3 game seconds, or 25 ms at 1x.
## No wall clock, viewport, actor, input polling or save side effects here.
const Person = preload("res://scripts/bear3d_lab/life/person.gd")
const Catalog = preload("res://scripts/bear3d_lab/life/catalog.gd")
const MINUTE := 20
const DAY := 1440 * MINUTE
const START := 9 * 60 * MINUTE
const CLOSE := 17 * 60 * MINUTE
const DEPART := CLOSE - 30 * MINUTE
const HZ := 40
const SPEED := 2.15
const SHIFT_PAY := 160
const NAMES := {"yier":"一二", "bubu":"布布"}
const ON_SHIFT := ["commute", "early", "working"]
const ON_ORDER := ["pickup", "preparing", "deliver"]
const IDLE := ["free", "stroll", "break"]
const MEET := ["meeting", "waiting"]
var ticks := 510 * MINUTE
var lead_id := "yier"
var manual := false
var together := true
var appointment := -1
var met_day := -1
var yier: Person
var bubu: Person
var event := "按 1 安排一二上班，按 2 让布布接单"
var event_at := 0
var _nav
var _places: Dictionary
var _doors: Dictionary

func _init(city) -> void:
	_nav = city.navigation
	for key in city.locations:
		_places[key] = city.locations[key].position
		_doors[key] = city.locations[key].get("entrance",_places[key])
	yier = Person.new("yier", stop("home","yier"))
	bubu = Person.new("bubu", stop("home","bubu"))
	event_at = ticks

func day() -> int:
	return floori(float(ticks) / DAY)

func time_text() -> String:
	var m := floori(float(ticks % DAY) / MINUTE)
	return "%02d:%02d" % [floori(m/60.0), m%60]

func light_phase() -> float:
	var hour := float(ticks % DAY) / (60 * MINUTE)
	if hour < 8.0:
		return lerpf(2.0, 0.0, clampf((hour - 5.0)/3.0,0,1))
	return clampf((hour - 16.0)/2.0,0,2)

func lead() -> Person:
	return yier if lead_id == "yier" else bubu

func partner() -> Person:
	return bubu if lead_id == "yier" else yier

func stop(place: String, who: String) -> Vector3:
	# Parallel lanes at the shared marker, within the walkable bridge deck.
	return _places[place] + Vector3(-1.14 if who == "yier" else 1.14,0,0)

func announce(text: String) -> void:
	event = text
	event_at = ticks

func switch_lead() -> void:
	lead_id = partner().id
	manual = false
	announce("现在控制%s，另一只熊按日程行动" % NAMES[lead_id])

func toggle_company() -> bool:
	if appointment >= 0 or yier.activity not in IDLE or bubu.activity not in IDLE:
		announce("工作和约定结束后可以同行")
		return false
	together = not together
	for p in [yier,bubu]:
		_begin(p,"free")
	manual = false
	announce("一起走吧" if together else "分头活动，空闲的伙伴会自己安排")
	return true

func _begin(p: Person, action: String, duration := 0) -> void:
	p.activity = action
	p.until = ticks + duration * MINUTE if duration > 0 else 0
	if action not in ["stroll","break"]:
		p.leisure = ""

func _dispatch(p: Person, action: String) -> void:
	together = false
	if p == lead():
		manual = false
	_begin(p,action)

func assign_work() -> bool:
	if yier.activity in ON_SHIFT or yier.paid_day == day() or ticks % DAY >= CLOSE - 60 * MINUTE:
		announce("今天已排班或过了签到时间，明早再安排")
		return false
	yier.assignment_day = day()
	_dispatch(yier,"commute")
	announce("一二出发上班，17:00 下班")
	return true

func accept_order(id: String = "pine_01") -> bool:
	var item := Catalog.order(id)
	if item.is_empty() or not _places.has(item.from) or not _places.has(item.to):
		return false
	if bubu.activity in ON_ORDER or bubu.paid_day == day():
		announce("布布今天已有一单，先完成当前安排")
		return false
	if appointment >= 0 and ticks >= appointment - 30 * MINUTE:
		announce("该赴约了，取消接人后才能接新单")
		return false
	bubu.assignment_day = day()
	bubu.order_id = id
	_dispatch(bubu,"pickup")
	announce("布布接单了，去%s取%s" % [item.shop,item.item])
	return true

func toggle_meeting() -> bool:
	if appointment >= 0:
		appointment = -1
		for p in [yier,bubu]:
			if p.activity in MEET:
				_begin(p,"free")
		announce("已取消接人，原有工作和订单继续")
		return true
	if yier.activity not in ON_SHIFT:
		announce("先安排一二上班，才能约下班见面")
		return false
	appointment = yier.assignment_day * DAY + CLOSE
	announce("约好了，布布 16:30 出发去公司")
	_check_meeting()
	return true

func cancel_task() -> bool:
	var p := lead()
	if p.activity not in ["commute","early","pickup","preparing"]:
		announce("只能取消签到前的通勤或取餐前的订单")
		return false
	if p == yier and appointment >= 0:
		toggle_meeting()
	p.order_id = ""
	p.assignment_day = -1
	_begin(p,"free")
	manual = false
	announce("已取消%s的任务" % NAMES[p.id])
	return true

func destination(p: Person) -> String:
	match p.activity:
		"commute","early","working","meeting","waiting": return "office"
		"pickup","preparing": return Catalog.order(p.order_id).from
		"deliver": return Catalog.order(p.order_id).to
		"stroll","break": return p.leisure
	return ""

func _near(p: Person, place: String) -> bool:
	return p.pos.distance_to(stop(place,p.id)) < 0.12

func at_place(p: Person, place: String) -> bool:
	return p.pos.distance_to(_places[place]) <= 2.35 or p.pos.distance_to(_doors[place]) <= 1.35

func interact() -> void:
	var p := lead()
	if p.activity in ["working","preparing","early","waiting"]:
		announce("当前安排在进行中，可按 Tab 切换")
		return
	var place := destination(p)
	if p.activity == "free":
		for here in ["home","cafe"]:
			if at_place(p,here):
				for member in [p,partner()]:
					if member == p or (together and at_place(member,here)):
						member.leisure = here
						_begin(member,"break",45)
				announce("在家休息 45 分钟" if here=="home" else "在咖啡店加餐 45 分钟")
				return
	if not place.is_empty() and at_place(p,place):
		_arrive(p)
		return
	manual = false
	announce("继续自动前往目的地" if place != "" else "可以自由走动")

func _arrive(p: Person) -> void:
	match p.activity:
		"commute":
			_begin(p,"early")
			announce("一二到了公司，09:00 开始上班" if ticks % DAY < START else "一二到了公司")
		"pickup":
			var item := Catalog.order(p.order_id)
			_begin(p,"preparing",item.prep)
			announce("到店了，等待制作%s" % item.item)
		"deliver":
			var item := Catalog.order(p.order_id)
			_pay(p,item.fee,"送达%s" % item.item)
			p.order_id = ""
		"meeting":
			_begin(p,"waiting")
			announce("布布在公司门口等一二")
		"stroll":
			_begin(p,"break",45)

func _pay(p: Person, amount: int, reason: String) -> void:
	# The workday/acceptance day is immutable even when an order crosses midnight.
	if p.paid_day < p.assignment_day:
		p.income += amount
		p.paid_day = p.assignment_day
		announce("%s · %s  +%d 熊币" % [NAMES[p.id],reason,amount])
	p.work_start = -1
	p.assignment_day = -1
	_begin(p,"free")

func _jobs() -> void:
	var close := yier.assignment_day * DAY + CLOSE
	if yier.activity in ["commute","early"] and ticks >= close:
		cancel_missed_shift()
	elif yier.activity == "early" and ticks >= yier.assignment_day * DAY + START:
		yier.work_start = ticks
		_begin(yier,"working")
		announce("一二已签到，17:00 结算工资")
	if yier.activity == "working" and ticks >= close:
		var wage := maxi(1, roundi(float(close - yier.work_start)*SHIFT_PAY/(CLOSE-START)))
		_pay(yier,wage,"下班")
		if appointment >= 0:
			_begin(yier,"waiting")
	if bubu.activity == "preparing" and ticks >= bubu.until:
		_begin(bubu,"deliver")
		announce("布布已取餐，送往%s" % Catalog.PLACES[destination(bubu)])

func cancel_missed_shift() -> void:
	yier.assignment_day = -1
	_begin(yier,"free")
	if appointment >= 0:
		toggle_meeting()
	announce("已过下班时间，未签到，无工资")

func _check_meeting() -> void:
	if appointment < 0 or ticks < appointment - 30 * MINUTE:
		return
	if ticks >= appointment + 90 * MINUTE:
		toggle_meeting()
		announce("错过了约定，原有订单继续")
		return
	if bubu.activity in IDLE:
		_dispatch(bubu,"meeting")
		announce("布布出发去接一二")
	if ticks >= appointment and yier.activity == "waiting" and bubu.activity == "waiting":
		appointment = -1
		met_day = day()
		_begin(yier,"free")
		_begin(bubu,"free")
		manual = false
		together = true
		announce("下班碰面啦，一起走走吧")

func _idle(p: Person) -> void:
	if p.activity == "break" and ticks >= p.until:
		if p.leisure == "home":
			p.energy = 100
		elif p.leisure == "cafe":
			p.fullness = 100
		_begin(p,"free")
	if p == lead() or together or p.activity != "free":
		return
	if p.energy < 38 or ticks % DAY >= 21*60*MINUTE or ticks % DAY < 7*60*MINUTE:
		p.leisure = "home"
	elif p.fullness < 52:
		p.leisure = "cafe"
	else:
		p.leisure = Catalog.LEISURE[p.id]
	_begin(p,"stroll")

func _walk(p: Person, vector: Vector3, distance: float) -> void:
	var before := p.pos
	p.pos = _nav.slide(before, before + vector.limit_length(distance))
	var moved := p.pos - before
	if moved.length_squared() > 0.00000001:
		p.yaw = lerp_angle(p.yaw,atan2(moved.x,moved.z),0.30)
		p.stride = fposmod(p.stride + moved.length()*3.35,TAU)

func _travel(p: Person, direction: Vector3, running: bool) -> void:
	if p.activity in ["working","preparing","early","waiting"]:
		return
	if p == lead():
		if direction.length_squared() > 0:
			if p.activity in IDLE:
				_begin(p,"free")
			manual = true
			_walk(p,direction,(3.6 if running else SPEED)/HZ)
			return
		if manual:
			return
	if together and p != lead():
		if p.activity == "break" and lead().activity != "break":
			_begin(p,"free")
		var offset := p.pos - lead().pos
		if offset.length() <= 2.20:
			return
		var corner: Vector3 = _nav.waypoint(p.pos,lead().pos)
		_walk(p,corner - p.pos,minf(4.0/HZ,offset.length()-2.20))
		return
	var place := destination(p)
	if place == "":
		return
	if _near(p,place):
		p.yaw = 0
		_arrive(p)
		return
	var target := stop(place,p.id)
	var waypoint: Vector3 = _nav.waypoint(p.pos,target)
	_walk(p,waypoint - p.pos,SPEED/HZ)

func step(direction := Vector3.ZERO, running := false) -> void:
	ticks += 1
	if ticks % (10 * MINUTE) == 0:
		for p in [yier,bubu]:
			p.fullness = maxi(0,p.fullness - 1)
			var working_hard: bool = p.activity == "working" and ticks % (30 * MINUTE) == 0
			p.energy = maxi(0,p.energy - (2 if working_hard else 1))
	_jobs()
	_check_meeting()
	_idle(yier)
	_idle(bubu)
	_travel(lead(),direction,running)
	_travel(partner(),Vector3.ZERO,false)
	_check_meeting()

func advance_minutes(minutes: int) -> void:
	for i in minutes * MINUTE:
		step()
