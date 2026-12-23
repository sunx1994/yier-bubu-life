extends RefCounted
## Accepted invitations become a person waiting at the meeting place.
## Greeting sets the companion; finishing the matching activity sets kept.
const Dates = preload("res://scripts/dates.gd")
const Catalog = preload("res://scripts/shop_catalog.gd")
const City = preload("res://scripts/transit.gd")
const People = preload("res://scripts/colleagues.gd")
const WAIT := 30
const MALL_MEET := Vector2(8.75, 8.875)
const REACH_STREET := 96.0
const REACH_MALL := 1.85

static func booked(l) -> bool:
	return not l.phone.is_empty() and l.phone.get("status", "") == "accepted"

static func who(l) -> int:
	return int(l.phone.get("contact", -1))

static func name_of(l) -> String:
	var i := who(l)
	return People.PEOPLE[i][0] if i >= 0 and i < People.PEOPLE.size() else ""

static func mall_date(l) -> bool:
	return str(l.phone.get("place", "")).contains("商场")

static func waiting(l) -> bool:
	Dates.expire(l)
	if not booked(l) or l.phone.get("met", false) or l.phone.get("left", false):
		return false
	return l.day == int(l.phone.day) and l.minutes >= int(l.phone.minute) and l.minutes <= int(l.phone.minute) + WAIT

static func early(l) -> bool:
	Dates.expire(l)
	if not booked(l) or l.phone.get("met", false) or l.phone.get("left", false):
		return false
	return l.day == int(l.phone.day) and l.minutes < int(l.phone.minute)

static func street_spot(c) -> Vector2:
	var shop := Dates.scene(c.life.phone)
	if shop in City.HIGHLIGHTS:
		return City.HIGHLIGHTS[shop][0]
	if shop in Catalog.MAIN:
		return Vector2(Catalog.MAIN[shop], 334)
	return c.store.entrance(c, shop) if shop in Catalog.TITLES else Vector2.ZERO

static func waiter_street(c) -> Vector2:
	return street_spot(c) + Vector2(72, 8)

static func near_street(c) -> bool:
	return c.life.place == "street" and c.life.position.distance_to(waiter_street(c)) <= REACH_STREET

static func near_mall(c) -> bool:
	return c.life.place == "mall" and c.mall.level == 1 and c.room_pos.distance_to(MALL_MEET) <= REACH_MALL

static func near(c) -> bool:
	return near_mall(c) if mall_date(c.life) else near_street(c)

static func visible(c) -> bool:
	if not waiting(c.life) or int(c.life.flags.get("partner", -1)) == who(c.life):
		return false
	if mall_date(c.life):
		return c.life.place == "mall" and c.mall.level == 1
	return c.life.place == "street"

static func action(c) -> String:
	if c.paused or c.timer > 0 or c.life.panel != "":
		return ""
	if mall_date(c.life):
		if not (c.life.place == "mall" and c.mall.level == 1):
			return ""
		if early(c.life) and near_mall(c):
			return "date_wait"
		if waiting(c.life) and near_mall(c):
			return "date_meet"
		return ""
	if c.life.place != "street":
		return ""
	if early(c.life) and near_street(c):
		return "date_wait"
	if waiting(c.life) and near_street(c):
		return "date_meet"
	return ""

static func wait_here(l) -> String:
	if not early(l):
		return ""
	var gap: int = int(l.phone.minute) - int(l.minutes)
	if gap <= 0:
		return ""
	l.change(0, gap, [0, -1, 0, 0, 0])
	return name_of(l) + "到了。"

static func greet(c) -> String:
	var l = c.life
	if not waiting(l) or not near(c):
		return ""
	var i := who(l)
	l.flags.partner = i
	l.phone.met = true
	c.City.park(l)
	var pal = c.store.pal
	if l.place == "mall":
		pal.grid = c.mall.grid
		pal.reset(MALL_MEET + Vector2(1.4, 0))
		lead_mall(c)
	else:
		pal.meet(c, 1)
	c.save()
	return str(Dates.talk(i, "meet").get("line", name_of(l) + "：你来啦。"))

static func lead_mall(c) -> void:
	var shop := Dates.scene(c.life.phone)
	var m = c.mall
	if shop in ["cinema", "restaurant", "cafe"]:
		m.plans.destination = shop
		m.command(c, "lift_to3" if m.level != 3 else "visit_" + shop)
	elif shop == "photo":
		m.command(c, "lift_to3" if m.level != 3 else "photo")

static func handle(c, id: String) -> void:
	if c.timer > 0 or c.paused or c.life.panel != "":
		return
	if mall_date(c.life):
		if c.life.place != "mall":
			return
		if c.room_pos.distance_to(MALL_MEET) > REACH_MALL:
			c.target_floor(MALL_MEET, id)
			return
	elif c.life.place == "street":
		var feet := waiter_street(c)
		if c.life.position.distance_to(feet) > REACH_STREET:
			c.route(feet.x, feet.y, id)
			return
	else:
		return
	c.stop_route()
	c.buttons.clear()
	c.note_time = 0
	if id == "date_wait":
		c.message(wait_here(c.life))
		c.save()
		return
	c.play_cue("tap")
	c.duration = c.action_time("greet")
	c.timer = c.duration
	c.animation = "greet"
	c.pending = "date_meet"

static func during(c, shop: String) -> void:
	var l = c.life
	if int(l.flags.get("partner", -1)) != who(l) or not l.phone.get("met", false):
		return
	if Dates.scene(l.phone) != shop:
		return
	var line := str(Dates.talk(who(l), "during").get("line", ""))
	if line != "":
		c.message(line, 3.0)

static func after_line(l) -> String:
	return str(Dates.talk(who(l), "after").get("line", ""))

static func draw_waiter(c, at: Vector2, size: float) -> void:
	var i := who(c.life)
	if i < 0:
		return
	c.shadow(at, size * .43, size * .104, .38)
	c.image_at("hq/people/w%d_0" % i, at, size, .89, true)
	var mark := at - Vector2(0, size * .72 + sin(c.elapsed * 4.) * 3)
	c.disk(mark, 16, Color("ffda88"), Color("173b46"), 2)
	c.text_at("!", mark, 21, Color("173b46"))
