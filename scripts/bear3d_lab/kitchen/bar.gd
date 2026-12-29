extends RefCounted
const TEAL := Color("214943")
const PAPER := Color("fff5dc")
const GOLD := Color("ffcf75")
const INK := Color("203939ed")

static func _screen(c) -> Vector2:
	var s: Vector2 = c.get_viewport_rect().size
	return s if s.x >= 800.0 and s.y >= 500.0 else Vector2(1280, 720)

static func entry(c) -> void:
	var screen := _screen(c)
	var rect := Rect2(screen.x * 0.5 - 110.0, mini(89, int(screen.y * 0.14)), 220, 42)
	c.box(rect, 21, TEAL if not c.hit(rect, "kitchen8") else Color("357165"), PAPER, 2)
	c.text_at("K    双熊小厨房   ›", rect.get_center(), 19, PAPER)

static func _away(point: Vector2, danger: Vector2, gap: float) -> Vector2:
	if danger.x < -900.0 or point.distance_to(danger) >= gap:
		return point
	var push := point - danger
	if push.length() < 0.001:
		push = Vector2(0, -1)
	return danger + push.normalized() * gap

static func _mark(c, k, world: Vector3, title: String, hot: bool) -> void:
	var screen := _screen(c)
	var point: Vector2 = k.cam.unproject_position(world)
	if k.view == 2:
		point.y -= 18
	if k.view == 1:
		point.y -= 28
	var egg_p := Vector2(-999, -999)
	if k.interior.egg and k.interior.egg.visible:
		egg_p = k.cam.unproject_position(k.interior.egg.global_position)
	point = _away(point, egg_p, 44.0)
	for i in 2:
		var head: Vector2 = k.cam.unproject_position(k.actors[i].position + Vector3.UP * 1.42)
		point = _away(point, head, 58.0)
		var paw: Vector2 = k.cam.unproject_position(k.actors[i].bear.anchor("GripL").origin)
		point = _away(point, paw, 38.0)
	if point.y < 86.0 or point.y > screen.y - 128.0 or point.x < 48.0 or point.x > screen.x - 48.0:
		return
	c.box(Rect2(point - Vector2(40, 16), Vector2(80, 32)), 16, GOLD if hot else INK)
	c.text_at(title, point, 16, TEAL if hot else PAPER)

static func _chip(c, at: Vector2, title: String) -> void:
	var screen := _screen(c)
	at.x = clampf(at.x, 70.0, screen.x - 70.0)
	at.y = clampf(at.y, 96.0, screen.y - 150.0)
	c.box(Rect2(at - Vector2(58, 14), Vector2(116, 28)), 12, GOLD)
	c.text_at(title, at, 14, TEAL)

static func draw(c, k) -> void:
	var screen := _screen(c)
	var compact: bool = screen.x < 1200.0 or screen.y < 700.0
	var item: String = c.flat.ingredient(c.life)
	var hungry: bool = c.flat.hungry(c.life)
	var title := "早餐" if c.life.place == "home" else "晚餐"
	var task := "去冰箱取鸡蛋"
	if item == "hand":
		task = k.NAMES[k.holder] + "拿着鸡蛋 · 去砧板"
	if item == "board":
		task = "鸡蛋已备好 · 去灶台"
	if item == "plate":
		task = "去餐桌吃煎蛋面"
	if not hungry:
		task = "吃饱啦，今天辛苦了"
	c.box(Rect2(20, 16, 250, 56), 22, INK)
	c.disk(Vector2(52, 44), 18, PAPER if k.lead == 0 else Color("c58356"), TEAL, 1)
	c.text_at("一" if k.lead == 0 else "布", Vector2(52, 44), 17, TEAL)
	c.text_at(k.NAMES[k.lead] + "   ·   " + c.life.clock(), Vector2(164, 44), 20 if compact else 22, PAPER)
	var task_w := minf(360.0, screen.x - 300.0)
	c.box(Rect2(screen.x - task_w - 16.0, 16, task_w, 56), 22, PAPER)
	c.text_at(title + "    " + task, Vector2(screen.x - task_w * 0.5 - 16.0, 44), 16 if compact else 18, TEAL)
	var labels := {"fridge": "冰箱", "prep": "砧板", "stove": "灶台", "table": "餐桌"}
	var near: String = k.nearest()
	var goal: String = {"fridge": "fridge", "hand": "prep", "board": "stove", "plate": "table"}.get(item, "")
	for id in labels:
		if id != goal or not hungry:
			continue
		var p: Vector3 = k.STATIONS[id]
		p.y = 2.92 if id != "fridge" else 4.58
		p.z = -3.05 if id != "table" else 1.78
		if id == "table":
			p.x = 4.18
		_mark(c, k, p, labels[id], id == near)
	var extras = k.interior.extras
	if extras:
		var toy: String = extras.nearest(k.actors[k.lead].position)
		if toy == "sink" or extras.tap_on:
			_mark(c, k, Vector3(4.56, 2.28, -3.08), "水槽", toy == "sink")
		if toy == "cup" or extras.cup_held:
			_mark(c, k, extras.CUP_HOME + Vector3(0, 0.28, 0), "杯子", toy == "cup")
	if item == "hand" and k.holder >= 0 and k.interior.egg.visible:
		var egg_at: Vector2 = k.cam.unproject_position(k.interior.egg.global_position) + Vector2(52, -40)
		_chip(c, egg_at, k.NAMES[k.holder] + " · 鸡蛋")
	if extras and extras.cup_held and extras.cup_bearer >= 0:
		var cup_at: Vector2 = k.cam.unproject_position(extras.cup.global_position) + Vector2(48, -36)
		_chip(c, cup_at, k.NAMES[extras.cup_bearer] + " · 杯子")
	var hint := "靠近料理台，按 E 互动"
	if near == "fridge" and item != "plate":
		hint = "E   " + c.flat.caption("fridge", c.life) + ("     F   关门" if c.flat.door_open else "")
	if near == "prep" and item in ["board", "hand"]:
		hint = "E   拿回鸡蛋" if item == "board" else "E   放上砧板"
	if near == "stove" and item == "board":
		hint = "E   煎蛋面   ·   10 分钟"
	if near == "table" and item == "plate":
		hint = "E   吃煎蛋面"
	if item == "hand" and k.holder != k.lead:
		hint = "Tab   切换到" + k.NAMES[k.holder] + "继续备菜"
	if not hungry and near != "fridge":
		hint = "K   回到客厅"
	if extras:
		var toy_hint: String = extras.prompt(k)
		if toy_hint != "" and near == "":
			hint = toy_hint
	if k.can_pass():
		hint += "      G   递给" + k.NAMES[1 - k.lead]
	if k.hint_time > 0:
		hint = k.hint
	if c.resting:
		hint = "已暂停     空格继续"
	var hint_w := minf(560.0, screen.x - 72.0)
	c.box(Rect2((screen.x - hint_w) * 0.5, screen.y - 136.0, hint_w, 50), 24, GOLD)
	c.text_at(hint, Vector2(screen.x * 0.5, screen.y - 111.0), 18 if compact else 20, TEAL)
	c.box(Rect2(36, screen.y - 62.0, screen.x - 72.0, 42), 20, INK)
	var keys: String = "WASD 走动   Tab 换人   V %s   R 水龙头   C 杯子   P 手机   F2/F3 存读档   空格 暂停   K 客厅" % String(k.VIEWS[k.view])
	if compact:
		keys = "WASD 走动  Tab 换人  V 镜头  R 水  C 杯  P 手机  K 客厅   外出安排请回客厅"
	c.text_at(keys, Vector2(screen.x * 0.5, screen.y - 41.0), 14 if compact else 16, PAPER)
