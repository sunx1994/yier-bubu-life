extends RefCounted
const UI = preload("res://scripts/bear3d_lab/kitchen/bar.gd")
const Floor = preload("res://scripts/bear3d_lab/retail/floor.gd")

static func draw(c,r) -> void:
	var hall: bool = c.life.place=="mall"
	var owner = c.mall if hall else c.store
	if hall: c.mall.header(c)
	else: c.store.top(c)
	if c.paused or c.phone.page!="" or c.life.panel!="" or c.timer>0.: return
	if r.suite.atrium and r.overview and r.suite.atrium.original_angle():
		_first_floor(c)
		return
	var active: String = c.suggested()
	var used: Array[Rect2] = []
	for actor in [r.player,r.partner]:
		if not actor.visible: continue
		var head: Vector3 = actor.position+Vector3.UP*2.1
		if r.cam.is_position_behind(head): continue
		var size := Vector2(60,76) if r.overview else Vector2(150,172)
		used.append(Rect2(r.cam.unproject_position(head)-size/2.,size))
	for id in owner.spots:
		var p: Vector2 = owner.spots[id]
		var name: String = owner.caption(c,id)
		if id=="cash" and active=="quit_line": continue
		if id in c.store.RACKS: name += "  "+str(c.store.cost(c,c.store.Catalog.ITEMS[r.venue][c.store.RACKS.find(id)]))
		var at := Floor.world(p,2.93)
		if id in ["shop_exit","mall_exit"]: at.y = 0.6
		if r.cam.is_position_behind(at): continue
		var loc: Vector2 = r.cam.unproject_position(at)
		if not Rect2(57,89,1166,485).has_point(loc): continue
		if not r.overview and p.distance_to(c.room_pos)>4.75: continue
		var w := maxf(94.,name.length()*17.+24.)
		var rect := Rect2(Vector2(clampf(loc.x-w/2.,12.,1268.-w),clampf(loc.y-17,93.,505.)),Vector2(w,34))
		var origin := rect.position
		for offset in [Vector2.ZERO,Vector2(0,-48),Vector2(0,-88),Vector2(w+32,0),Vector2(-w-32,0),Vector2(0,54)]:
			var trial := Rect2(origin+offset,rect.size)
			if not Rect2(10,90,1260,454).encloses(trial): continue
			if used.any(func(other): return other.intersects(trial.grow(2))): continue
			rect = trial
			break
		used.append(rect)
		var selected: bool = c.hit(rect,id) or id==active
		c.box(rect,17,UI.GOLD if selected else UI.INK)
		c.text_at(name,rect.get_center(),16,UI.TEAL if selected else UI.PAPER)
	if hall:
		c.mall.plans.draw(c,c.mall)
		if c.mall.plans.destination!="" or c.mall.plans.idea!="": return
		if r.suite.atrium: return
	var tip := "点击目标或按 E 互动    V 切镜头    右键旋转    K 切回 2D    P 手机    F2 / F3 存读档"
	if c.note_time>0 and c.note!="": tip = c.note
	c.box(Rect2(226,549,828,39),19,UI.INK)
	c.text_at(tip,Vector2(640,568),17,UI.PAPER)

# Reuse the original pill styling and placements, one clickable target per action.
# Any camera displacement uses projected buttons instead of the old 2D hit areas.
static func _first_floor(c) -> void:
	var m = c.mall
	if m.plans.destination=="":
		var active: String = m.primary(c)
		for i in 3:
			var shop: String = m.LEVELS[0][i]
			var id := "visit_"+shop
			var p: Vector2 = m.Plan.screen(m.DOORS[i])
			c.city.pill(c,Vector2(p.x,114+15*i),m.caption(c,id),id,m.SYMBOLS[shop],active==id)
		c.city.pill(c,Vector2(1095,147),"电梯","mall_lift","left",active=="mall_lift")
		c.city.pill(c,Vector2(221,453),m.caption(c,"service"),"service","coin",active=="service")
		c.city.pill(c,Vector2(908,489),"上 2 楼","es_up","right",active=="es_up")
		c.city.pill(c,Vector2(617,556),"回广场","mall_exit","left",active=="mall_exit")
	m.plans.draw(c,m)
