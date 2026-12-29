extends "res://scripts/bear3d_lab/life/day.gd"
## The original office owns check-in, work, salary and calendar rollover.
## Phase 06 still owns both street positions and every delivery tick.
var inside := true
var mounted := false
var meet_at := -1
var off_duty := false
var _catching_up := false

func assign_work() -> bool:
	# Never start the independent 17:00 paid shift in a hybrid game.
	return false

func guide_to(place: String) -> void:
	if inside or mounted or yier.activity not in IDLE:
		return
	yier.leisure = place
	_begin(yier,"stroll")
	if lead() == yier:
		manual = false
	announce("一二前往%s，到达后按 E" % Catalog.PLACES[place])

func _arrive(p: Person) -> void:
	if p == yier and p.activity == "stroll":
		var label: String = Catalog.PLACES[p.leisure]
		_begin(p,"free")
		announce("到%s了，按 E 进门" % label)
		return
	super._arrive(p)

func plan_pickup(end_minute: int) -> void:
	if meet_at >= 0:
		_end_pickup()
		announce("取消接人，原有订单继续")
		return
	meet_at = day()*DAY + end_minute*MINUTE
	together = false
	announce("约在 %02d:%02d 公司门口见" % [end_minute/60, end_minute%60])
	_check_meeting()

func _end_pickup() -> void:
	meet_at = -1
	if bubu.leisure == "office":
		_begin(bubu,"free")

func _check_meeting() -> void:
	if meet_at < 0 or ticks < meet_at - 30*MINUTE:
		return
	if ticks >= meet_at + 90*MINUTE:
		_end_pickup()
		announce("错过了下班约定，原有订单继续")
		return
	if bubu.activity not in IDLE:
		return
	if bubu.leisure != "office":
		bubu.leisure = "office"
		_dispatch(bubu,"stroll")
		announce("布布出发接一二")
	if off_duty and not inside and ticks >= meet_at and at_place(yier,"office") and at_place(bubu,"office"):
		_end_pickup()
		met_day = day()
		together = true
		manual = false
		announce("下班碰面啦，一起回家吧")

func accept_order(id: String = "pine_01") -> bool:
	if mounted or (meet_at >= 0 and ticks >= meet_at - 30*MINUTE):
		announce("先下车或取消接人，再接新单")
		return false
	return super.accept_order(id)

func toggle_company() -> bool:
	if inside or mounted or meet_at >= 0:
		announce("两只熊在街上且没有约定时可同行")
		return false
	return super.toggle_company()

func _idle(p: Person) -> void:
	# A room visit or a character switch must not send Yier wandering off.
	if p == yier and (inside or p.activity == "free"):
		return
	if p == bubu and meet_at >= 0 and bubu.leisure == "office" and p.activity == "break":
		p.until = meet_at + 90*MINUTE
		return
	super._idle(p)

func _travel(p: Person, direction: Vector3, running: bool) -> void:
	if mounted or (inside and (p == yier or together)):
		return
	super._travel(p,direction,running)

func step(direction := Vector3.ZERO, running := false) -> void:
	# At 23:59 keep the streets playable. Only sleep -> next may change date.
	if not _catching_up and ticks % DAY == DAY - 1:
		_travel(lead(),direction,running)
		_travel(partner(),Vector3.ZERO,false)
		return
	super.step(direction,running)

func from_room(room) -> void:
	off_duty = room.flags.has("off")
	var target: int = (room.day-1)*DAY + room.minutes*MINUTE
	var days_changed: bool = day() != room.day-1
	_catching_up = true
	# Preserve sub-minute ticks. An indoor cutscene may advance hours at once.
	for i in maxi(0,target - ticks + (ticks % MINUTE)):
		step()
	_catching_up = false
	if days_changed:
		ticks = target
		# The follower stands 2.2 m behind Yier, just outside the trigger
		# when the parked bike pushes the home marker sideways.
		if together and at_place(yier,"home") and bubu.pos.distance_to(yier.pos) <= 3.6:
			bubu.energy = maxi(bubu.energy,85)
			bubu.fullness = maxi(bubu.fullness,45)
	# Room actions already applied their own costs to Yier.
	yier.fullness = room.needs[0]
	yier.energy = room.needs[1]

func to_room(room) -> void:
	var minute := floori(float(ticks % DAY)/MINUTE)
	if room.minutes != minute:
		room.minutes = minute
		room.Phone.expire(room)
	room.needs[0] = yier.fullness
	room.needs[1] = yier.energy

func stop(place: String, who: String) -> Vector3:
	# A parked scooter may occupy the normal stopping point.
	if place in ["cloth","mall"] and who == "yier": return _nav.project(_places[place])
	return _nav.project(super.stop(place,who))

func set_navigation(nav) -> void:
	_nav = nav
