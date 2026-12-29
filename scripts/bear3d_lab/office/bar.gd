extends RefCounted
const UI = preload("res://scripts/bear3d_lab/kitchen/bar.gd")
const Floor = preload("res://scripts/bear3d_lab/office/floor.gd")
const HQ = preload("res://scripts/hq.gd")

static func draw(c, r) -> void:
	if not r or c.paused or c.life.panel != "" or c.phone.page != "":
		return
	var screen := UI._screen(c)
	var win: Vector2i = DisplayServer.window_get_size()
	var compact: bool = screen.x < 1200.0 or screen.y < 700.0 or win.x < 1200 or win.y < 700
	var l = c.life
	var task: String = l.primary()
	var title: String = l.TEAMS[l.job_index()] + "    ·    " + str(l.work) + " / 3    ·    " + c.hq.caption(c, task)
	if compact:
		title = l.TEAMS[l.job_index()] + "  ·  " + str(l.work) + "/3  ·  " + c.hq.caption(c, task)
	var title_w := 430.0 if compact else 510.0
	c.box(Rect2(screen.x * 0.5 - title_w * 0.5, 24, title_w, 48), 24, UI.INK)
	c.text_at(title, Vector2(screen.x * 0.5, 48), 16 if compact else 20, UI.PAPER)
	if c.timer <= 0:
		_marks(c, r, task, screen)
		_desk(c, r, screen)
	var tip := "E 行动    V 切镜头    右键环绕    C 同事    P 手机    Tab 布布    K 切回 2D"
	if compact:
		tip = "E 行动  V 镜头  右键环绕  C 同事  P 手机  Tab 布布  K 切 2D"
	if c.note_time > 0 and c.note != "":
		tip = c.note
	var tip_w := minf(720.0 if compact else 836.0, screen.x - 88.0)
	var tip_y := screen.y - (168.0 if compact else 173.0)
	c.box(Rect2((screen.x - tip_w) * 0.5, tip_y, tip_w, 40), 20, UI.INK)
	c.text_at(tip, Vector2(screen.x * 0.5, tip_y + 20.0), 15 if compact else 17, UI.PAPER)

static func _heads(r) -> Array:
	var pts: Array[Vector2] = []
	var player: Vector3 = r.player.position + Vector3.UP * 1.55
	if not r.cam.is_position_behind(player):
		pts.append(r.cam.unproject_position(player))
	for pal in r.suite.colleagues:
		if not pal.visible:
			continue
		var head: Vector3 = pal.global_position + Vector3.UP * 2.05
		if r.cam.is_position_behind(head):
			continue
		pts.append(r.cam.unproject_position(head))
	return pts

static func _safe(loc: Vector2, screen: Vector2, heads: Array) -> Vector2:
	for head in heads:
		loc = UI._away(loc, head, 54.0)
	return loc

static func _on_hud(loc: Vector2, screen: Vector2) -> bool:
	if loc.y < 96.0 or loc.y > screen.y - 140.0:
		return true
	if loc.x < 48.0 or loc.x > screen.x - 48.0:
		return true
	if loc.x > screen.x - 250.0 and loc.y > screen.y - 140.0:
		return true
	if loc.x < 290.0 and loc.y < 96.0:
		return true
	return false

static func _marks(c, r, task: String, screen: Vector2) -> void:
	var l = c.life
	var heads := _heads(r)
	for id in c.hq.options(l):
		var goal: Vector2 = c.hq.spot(id, l)
		var pt := Floor.world(goal, 2.95)
		if r.cam.is_position_behind(pt):
			continue
		var loc: Vector2 = r.cam.unproject_position(pt)
		if id != task and not r.overview and goal.distance_to(c.room_pos) > 4.2:
			continue
		loc = _safe(loc, screen, heads)
		if _on_hud(loc, screen):
			continue
		var title_button: String = c.hq.caption(c, id)
		var w := maxf(86.0, title_button.length() * 16.0 + 32.0)
		var rect := Rect2(loc - Vector2(w / 2.0, 17.0), Vector2(w, 34.0))
		var active: bool = c.hit(rect, id) or id == task
		c.box(rect, 17, UI.GOLD if active else UI.INK)
		c.text_at(title_button, loc, 16, UI.TEAL if active else UI.PAPER)

static func _desk(c, r, screen: Vector2) -> void:
	if r.overview:
		return
	var desk := Vector2(HQ.DESKS[c.life.job_index()], 7.55)
	var pt := Floor.world(desk, 1.72)
	if r.cam.is_position_behind(pt):
		return
	var loc: Vector2 = r.cam.unproject_position(pt) + Vector2(0, -28)
	loc = _safe(loc, screen, _heads(r))
	if _on_hud(loc, screen):
		return
	UI._chip(c, loc, "当前工位")
