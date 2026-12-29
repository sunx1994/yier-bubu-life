extends RefCounted
## Reuse the original HUD shapes, typography and existing portrait crops.
const NAVY := Color("163943f5")
const MINT := Color("abdfd3")

static func latte(c, center: Vector2, scale := 1.0) -> void:
	c.local_frame(center, 0, Vector2.ONE * scale)
	c.box(Rect2(-11, -13, 22, 27), 6, Color("fff6e4"), c.INK, 1.6)
	c.box(Rect2(-11, -5, 22, 13), 3, Color("3f8f86"))
	c.box(Rect2(-13, -17, 26, 6), 3, Color("5a4034"))
	c.draw_circle(Vector2(0, -15), 3.1, Color("f0d2a0"), true, -1, true)
	c.local_frame()
	for j in 2:
		var u := fmod(c.elapsed * 1.15 + j * 0.42, 1.)
		c.draw_arc(center + Vector2(-3 + j * 6, -20 * scale - 11 * u), 2.5 + j * 0.3,
			-2.05, 0.65, 8, Color(1, 1, 0.98, 0.58 * sin(u * PI)), 1.3, true)

static func courier(c) -> void:
	var s = c.shift
	var p: Vector2 = s.feet - Vector2(c.camera_x, c.camera_y)
	var bob := -3. * absf(sin(s.stride * PI / 4.)) if s.moving else 1.6 * sin(c.elapsed * 3.)
	var frame := "walk%d" % int(s.stride) if s.moving else "front"
	c.shadow(p, 109, 30, .48)
	c.image_at("morning/" + frame, p + Vector2(0, bob), 188, .936, s.moving and s.right)
	if s.order == "deliver":
		var swing := 2.2 * sin(s.stride * PI / 4.) if s.moving else 0.
		var side := 42. if (s.right or not s.moving) else -42.
		latte(c, p + Vector2(side + swing, bob - 46))

static func meters(c, goal_x: float) -> int:
	return ceili(absf(c.shift.feet.x - goal_x) / 23.)

static func destination(c) -> void:
	var s = c.shift
	if s.order == "deliver":
		var mark: Vector2 = s.feet - Vector2(c.camera_x, c.camera_y) + Vector2(58, -108)
		if mark.x > 24 and mark.x < 1256:
			latte(c, mark, 0.62)
	if s.order not in ["pickup", "deliver"] and s.meet != "booked":
		return
	var pick: bool = s.order == "pickup"
	var goal_x: float = s.CAFE.x if pick else s.GATE.x
	var x: float = goal_x - c.camera_x
	var at := Vector2(clampf(x, 158, 1122), 148)
	var symbol := "cup" if pick else "pc"
	if x < 106: symbol = "left"
	if x > 1174: symbol = "right"
	var dist := meters(c, goal_x)
	var text := "松果咖啡" if pick else "公司门口"
	if dist <= 1:
		text = "到了 · " + text
	elif absf(x - at.x) > 15 or dist > 1:
		text += "  %d 米" % dist
	c.chip(at, s.next_action(c), text, symbol, true, absf(x - at.x) < 15)

static func toggle(c, center: Vector2) -> void:
	var s = c.shift
	var r := Rect2(center - Vector2(102, 22), Vector2(204, 44))
	var hot: bool = c.hit(r, "pair_switch")
	c.box(r, 22, c.GOLD if hot else c.CREAM, c.INK, 1.8, 3)
	c.flat.portrait(c, not s.brown, center - Vector2(76, 0), 17)
	c.text_at("切回一二" if s.brown else "切到布布", center - Vector2(12, 0), 18)
	c.box(Rect2(center + Vector2(40, -14), Vector2(49, 28)), 10, Color("efdfc7"))
	c.text_at("Tab", center + Vector2(64, 0), 15)
	if c.slot.allowed(c, false):
		var save := Rect2(267, center.y - 18, 115, 36)
		var over: bool = c.hit(save, "pair_save")
		c.box(save, 18, NAVY, MINT if over else Color("fff1d77a"), 1.5)
		c.text_at("F2 独立档", save.get_center(), 15, c.GOLD if over else c.CREAM)

static func meeting(c, at: Vector2) -> void:
	var s = c.shift
	if s.meet == "booked":
		c.chip(at, "pair_unbook", "取消接下班", "close", false, false)
	elif s.now(c) <= s.end(c.life) + s.GRACE:
		c.chip(at, "pair_meet", "约接下班", "heart", true, false)

static func yier_state(c) -> String:
	if c.animation == "work":
		return "一二正在" + c.life.work_name()
	if c.life.place == "street" and c.life.flags.has("off"):
		return "一二已下班，在街上"
	if c.life.work >= 3:
		return "一二做完今天的工作"
	return "一二在办公室 · %d / 3" % c.life.work

static func bubu_state(c) -> String:
	var s = c.shift
	match s.order:
		"pickup":
			return "布布去取餐" if s.target == "pair_pick" else "布布已接单，待取餐"
		"deliver":
			return "布布拿着热拿铁" if s.target != "pair_drop" else "布布正送往公司"
		"paid":
			return "布布已送达 +%d" % s.JOB.fee
		"cancelled", "expired":
			return "今天的配送已结束"
	if s.meet == "booked" and s.feet.distance_to(s.GATE) <= 4:
		return "布布在公司门口等"
	if s.meet == "booked":
		return "布布还没到门口"
	return "布布在公司楼下"

static func office_line(c) -> String:
	var s = c.shift
	if s.notice_left > 0:
		return s.notice
	if s.meet == "missed":
		return "错过碰面了，今晚在家见"
	if s.meet == "booked":
		return "门口见 · 等到 " + c.life.clock(s.end(c.life) + s.GRACE) + " · " + bubu_state(c)
	if c.animation == "work":
		return yier_state(c) + " · Tab 切布布"
	return bubu_state(c)

static func office_bar(c) -> void:
	var s = c.shift
	toggle(c, Vector2(150, 558))
	if c.animation != "work":
		meeting(c, Vector2(1142, 558))
	if c.life.place != "office" and c.note_time > 0:
		return
	c.strip(office_line(c))

static func route_help(c) -> String:
	var s = c.shift
	if s.target != "":
		return "正在带路 · Esc 只停下，不会取消订单"
	match s.order:
		"pickup":
			return "去松果咖啡取餐 · 方向键自己走 · Esc 停下"
		"deliver":
			return "热拿铁在手里 · 送到公司门口 · 取消请点右侧"
		"paid":
			return "配送费已进布布钱包 · Tab 切回一二"
		"cancelled":
			return "订单已取消，今天不再派这单"
		"expired":
			return "这单已超时，没有收取配送费"
	if s.meet == "booked":
		if s.feet.distance_to(s.GATE) <= 4:
			return "已在门口等一二 · 等到 " + c.life.clock(s.end(c.life) + s.GRACE)
		return "去公司门口等一二 · Esc 停下带路"
	if s.order == "none" and s.now(c) >= s.end(c.life):
		return "今日接单已结束 · 可预约碰面或切回一二"
	return "接单后按 E 自动带路，方向键可以自己走"

static func route_desc(c) -> String:
	var s = c.shift
	match s.order:
		"paid":
			return "热拿铁已送达，配送费已存入布布的钱包"
		"cancelled":
			return "订单已取消"
		"expired":
			return "这单已超时"
		"deliver":
			return "热拿铁   /   送到公司门口  ·  %d 米" % meters(c, s.GATE.x)
		"pickup":
			return "热拿铁   /   去松果咖啡取餐  ·  %d 米" % meters(c, s.CAFE.x)
	if s.order == "none" and s.now(c) >= s.end(c.life):
		return "今日接单已结束"
	return "热拿铁   /   松果咖啡  →  公司门口"

static func route_bar(c) -> void:
	var s = c.shift
	c.header()
	c.paper(Rect2(959, 25, 112, 57), 27)
	c.icon("coin", Vector2(985, 54), .85)
	c.text_at(str(s.money), Vector2(1030, 54), 22, c.INK, 1, true)
	c.box(Rect2(305, 20, 631, 62), 26, NAVY, Color("fff1d87d"), 1.5, 3)
	c.icon("cup", Vector2(346, 51), 1.04, c.CREAM)
	c.text_at("松果咖啡", Vector2(425, 51), 21, c.CREAM)
	var step: int = ["none", "pickup", "deliver", "paid"].find(s.order)
	for i in 3:
		var at := Vector2(559 + i * 138, 51)
		if i:
			c.stroke([at - Vector2(67, 0), at - Vector2(41, 0)], MINT, 2)
		var done := i < step
		var ink: Color = c.GOLD if i == step else (MINT if done else c.CREAM)
		c.disk(at - Vector2(20, 0), 12, ink, ink, 1)
		c.text_at("✓" if done else str(i + 1), at - Vector2(20, 0), 15, NAVY)
		c.text_at(["接单", "取餐", "送达"][i], at + Vector2(21, 0), 18, ink)
	toggle(c, Vector2(151, 556))
	meeting(c, Vector2(1144, 556))
	if s.order in ["pickup", "deliver"]:
		c.chip(Vector2(1143, 495), "pair_cancel", "取消订单", "close", false, false)
	var line := yier_state(c) + " · " + bubu_state(c)
	if s.meet == "booked":
		line = "门口见 · 等到 " + c.life.clock(s.end(c.life) + s.GRACE)
	if s.notice_left > 0:
		line = s.notice
	c.strip(line)
	c.paper(Rect2(26, 603, 986, 92), 29)
	c.flat.portrait(c, true, Vector2(82, 648), 36)
	c.text_at("布布", Vector2(166, 634), 21)
	c.text_at("主控", Vector2(166, 665), 15, c.TEAL)
	c.stroke([Vector2(222, 621), Vector2(222, 678)], Color("dcc5ac"), 2)
	c.text_at(route_desc(c), Vector2(255, 632), 20, c.INK, HORIZONTAL_ALIGNMENT_LEFT)
	c.text_at(route_help(c), Vector2(255, 665), 16, c.FAINT, HORIZONTAL_ALIGNMENT_LEFT)
	c.text_at("布布余额  %d" % s.money, Vector2(907, 667), 16, c.TEAL)
	if s.order not in ["expired", "cancelled"]:
		c.icon("coin", Vector2(855, 633), .78)
		c.text_at("+%d" % s.JOB.fee, Vector2(915, 633), 23)
	var id: String = s.next_action(c)
	c.cta(Rect2(1032, 604, 222, 88), s.LABELS[id], id, "E", false, 24)
