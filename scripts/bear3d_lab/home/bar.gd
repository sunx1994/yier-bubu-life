extends RefCounted
const LENSES := ["跟随","近景","全屋"]
const UI = preload("res://scripts/bear3d_lab/kitchen/bar.gd")
const Layout = preload("res://scripts/bear3d_lab/home/layout.gd")

static func draw(c, k) -> void:
	var screen := UI._screen(c)
	var win: Vector2i = DisplayServer.window_get_size()
	var compact: bool = screen.x < 1200.0 or screen.y < 700.0 or win.x < 1200 or win.y < 700
	var zone: String = k.area(k.actors[k.lead].position)
	var item: String = c.flat.ingredient(c.life)
	var hungry: bool = c.flat.hungry(c.life)
	var id: String = k.nearest()
	var opts: Array = c.flat.options(c.life)
	var task: String = _task(c, k, zone, item, hungry, opts)
	c.box(Rect2(20, 16, 268 if compact else 310, 56), 22, UI.INK)
	c.disk(Vector2(48, 44), 16, UI.PAPER if k.lead == 0 else Color("c58356"), UI.TEAL, 1)
	c.text_at("一" if k.lead == 0 else "布", Vector2(48, 44), 16, UI.TEAL)
	var who: String = k.NAMES[k.lead]
	if k.solo:
		who = "一二 独自"
	c.text_at(who + "  ·  " + zone + "  " + c.life.clock(), Vector2(168 if compact else 186, 44), 16 if compact else 18, UI.PAPER)
	var task_w := minf(380.0, screen.x - 348.0)
	c.box(Rect2(screen.x - task_w - 16.0, 16, task_w, 56), 22, UI.PAPER)
	c.text_at(task, Vector2(screen.x - task_w * 0.5 - 16.0, 44), 15 if compact else 17, UI.TEAL)
	_marks(c, k, zone, item, hungry, id)
	if item == "hand" and k.holder >= 0 and k.interior.egg and k.interior.egg.visible:
		UI._chip(c, k.cam.unproject_position(k.interior.egg.global_position) + Vector2(52, -40), k.NAMES[k.holder] + " · 鸡蛋")
	var extras = k.interior.extras
	if extras and extras.cup_held and extras.cup_bearer >= 0:
		UI._chip(c, k.cam.unproject_position(extras.cup.global_position) + Vector2(48, -36), k.NAMES[extras.cup_bearer] + " · 杯子")
	if k.view == 2:
		var head: Vector2 = k.cam.unproject_position(k.actors[k.lead].position + Vector3.UP * 1.6)
		c.disk(head, 6, UI.GOLD)
	var hint: String = _hint(c, k, zone, item, hungry, id, extras)
	if k.can_pass():
		hint += "      G   递给" + k.NAMES[1 - k.lead]
	if k.hint_time > 0:
		hint = k.hint.replace("按 K 回家", "按 K 切回 2D").replace("K   回到客厅", "K   切回 2D")
	if c.resting:
		hint = "已暂停     空格继续"
	var hint_w := minf(620.0, screen.x - 64.0)
	c.box(Rect2((screen.x - hint_w) * 0.5, screen.y - 136.0, hint_w, 50), 24, UI.GOLD)
	c.text_at(hint, Vector2(screen.x * 0.5, screen.y - 111.0), 16 if compact else 18, UI.TEAL)
	c.box(Rect2(28, screen.y - 62.0, screen.x - 56.0, 42), 20, UI.INK)
	var tab: String = "街上的布布" if k.solo else "换人"
	var keys: String = "WASD 走动   Tab %s   E 互动   V %s   P 手机   F2/F3 存读档   空格 暂停   K 切回 2D" % [tab, LENSES[k.view]]
	if zone == "厨房":
		keys = "WASD 走动   Tab %s   E 互动   V %s   R 水龙头   C 杯子   P 手机   空格 暂停   K 切回 2D" % [tab, LENSES[k.view]]
	if compact:
		keys = "WASD 走动  Tab %s  E 互动  V 镜头  P 手机  空格 暂停  K 切 2D" % tab
		if zone == "厨房":
			keys = "WASD 走动  Tab %s  E 互动  R 水  C 杯  P 手机  K 切 2D" % tab
	c.text_at(keys, Vector2(screen.x * 0.5, screen.y - 41.0), 13 if compact else 15, UI.PAPER)

static func _task(c, k, zone: String, item: String, hungry: bool, opts: Array) -> String:
	if k.solo:
		return "布布在街上  ·  Tab 切过去"
	if item == "hand":
		var carry: String = k.NAMES[k.holder] + "拿着鸡蛋"
		return carry + ("  ·  去砧板" if zone == "厨房" else "  ·  回厨房")
	if item == "board":
		return "鸡蛋已备好  ·  去灶台"
	if item == "plate":
		return "去餐桌吃煎蛋面"
	if hungry:
		return ("早餐" if c.life.place == "home" else "晚餐") + "  ·  去厨房"
	if "wash" in opts:
		return "去浴室洗漱"
	if "out" in opts:
		return "去玄关出门" if c.life.place == "home" else "周末可出门"
	if "event" in opts:
		return "早间电话  ·  今日小事"
	if "visit" in opts:
		return "可邀请朋友"
	if "sleep" in opts:
		return "可以去卧室睡觉"
	return "在家里转转"

static func _marks(c, k, zone: String, item: String, hungry: bool, id: String) -> void:
	if zone == "厨房":
		var labels := {"fridge": "冰箱", "prep": "砧板", "stove": "灶台", "table": "餐桌"}
		var goal: String = {"fridge": "fridge", "hand": "prep", "board": "stove", "plate": "table"}.get(item, "")
		for key in labels:
			if key != goal or not hungry:
				continue
			var p: Vector3 = k.STATIONS[key]
			p.y = 2.92 if key != "fridge" else 4.58
			p.z = -3.05 if key != "table" else 1.78
			if key == "table":
				p.x = 4.18
			UI._mark(c, k, p, labels[key], key == id)
		var extras = k.interior.extras
		if extras:
			var toy: String = extras.nearest(k.actors[k.lead].position)
			if toy == "sink" or extras.tap_on:
				UI._mark(c, k, Vector3(4.56, 2.28, -3.08), "水槽", toy == "sink")
			if toy == "cup" or extras.cup_held:
				UI._mark(c, k, extras.CUP_HOME + Vector3(0, 0.28, 0), "杯子", toy == "cup")
		return
	var feet: Vector3 = k.actors[k.lead].position
	for key in Layout.SPOTS:
		var target: Vector3 = Layout.SPOTS[key]
		if k.area(target) != zone:
			continue
		if feet.distance_to(target) > 3.4 and key != id:
			continue
		UI._mark(c, k, target + Vector3.UP * 1.55, Layout.TITLE[key], key == id)

static func _hint(c, k, zone: String, item: String, hungry: bool, id: String, extras) -> String:
	var hint: String = "靠近家具，按 E 互动"
	if zone == "厨房":
		hint = "靠近料理台，按 E 互动"
		if id == "fridge" and item != "plate":
			hint = "E   " + c.flat.caption("fridge", c.life) + ("     F   关门" if c.flat.door_open else "")
		elif id == "prep" and item in ["board", "hand"]:
			hint = "E   拿回鸡蛋" if item == "board" else "E   放上砧板"
		elif id == "stove" and item == "board":
			hint = "E   煎蛋面   ·   10 分钟"
		elif id == "table" and item == "plate":
			hint = "E   吃煎蛋面"
		if item == "hand" and k.holder != k.lead:
			hint = "Tab   切换到" + k.NAMES[k.holder] + "，靠近后按 G 递蛋"
		if extras:
			var toy_hint: String = extras.prompt(k)
			if toy_hint != "" and id == "":
				hint = toy_hint
		if not hungry and id != "fridge":
			hint = "这顿已经吃过了   ·   去客厅或浴室"
		return hint
	if id == "":
		if k.solo:
			hint = "布布在街上，Tab 切到街区，再按 Tab 回家"
		return hint
	var allowed: bool = k.allowed(c, id)
	var action: String = "今日小事" if k.action_for(c, id) == "event" else String(k.ACTION.get(id, Layout.TITLE[id]))
	match id:
		"wash":
			hint = "E   洗漱  ·  15 分钟" if allowed else "今天已经洗过了"
		"out":
			hint = "E   出门" if allowed else "先去左下方浴室洗漱"
		"visit":
			if c.life.place == "home":
				if allowed:
					hint = "E   接听早间电话小事"
				elif c.life.day < 3:
					hint = "第 3 天起才有早间电话小事"
				else:
					hint = "今天的电话小事已经听过了"
			else:
				hint = "E   邀请朋友来家里" if allowed else "今晚已经邀请过了"
		"relax":
			if allowed:
				hint = "E   沙发小憩  ·  20 分钟"
			elif c.life.place != "night":
				hint = "晚上才能沙发小憩"
			else:
				hint = "今晚已经休息过了"
		"play":
			if allowed:
				hint = "E   玩电脑"
			elif c.life.place != "night":
				hint = "晚上才能玩电脑"
			else:
				hint = "今晚已经玩过电脑了"
		"read":
			if allowed:
				hint = "E   看书"
			elif c.life.library.is_empty() and not c.life.shelf:
				hint = "有藏书或买了书架后可阅读"
			elif c.life.place != "night":
				hint = "晚上才能看书"
			else:
				hint = "今天已经读过了"
		"bath":
			if allowed:
				hint = "E   泡澡  ·  20 分钟"
			elif c.life.place != "night":
				hint = "晚上才能泡澡"
			else:
				hint = "今晚已经泡过澡了"
		"sleep":
			hint = "E   睡觉，进入明日报告" if allowed else "现在还不能睡"
		_:
			hint = "E   " + action if allowed else Layout.TITLE[id] + "   ·   现在不用"
	if item == "hand" or (extras and extras.cup_held and extras.cup_bearer == k.lead):
		hint = "先放下手里的东西"
	return hint
