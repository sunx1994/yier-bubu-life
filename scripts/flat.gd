extends "res://scripts/indoor.gd"
## Continuous 16 × 8 m home. In plan space x goes right, y goes towards camera.
## One set of footprints for manual movement, click navigation and action stand points.
const ORIGIN := Vector2(640,381)
const CENTER := Vector2(8,4)
const PX := 64.0
const TILT := 0.615661475
const RISE := 50.43269
const YAW := 0.122173048
const START := Vector2(12.5,4.25)
const DOOR := Vector2(6.5,1.625)
const SPOTS := {
	"wash":Vector2(2.625,6.875), "out":DOOR, "event":Vector2(8.5,1.625),
	"fridge":Vector2(0.875,1.875), "prep":Vector2(3.125,1.875), "stove":Vector2(4.375,1.875),
	"breakfast":Vector2(4.5,3.375), "dinner":Vector2(4.5,3.375), "cook":Vector2(4.5,3.375),
	"visit":Vector2(6,4.375), "relax":Vector2(10,4.75),
	"read":Vector2(11.625,6.25), "play":Vector2(14.125,7),
	"sleep":START, "bath":Vector2(2.0,7.125),
}
const FIXED := [
	Rect2(0,0,5.26,1.43),Rect2(4.95,0,.72,2.22),Rect2(7.28,0,3.1,1.18),
	Rect2(10.34,0,.71,2.22),Rect2(10.76,0,1.73,1.33),
	Rect2(.84,2.24,3.25,2.28),Rect2(0,4.64,3.75,1.77),Rect2(0,5.33,1.88,2.6),
	Rect2(4.94,3.88,.72,2.20),Rect2(4.94,7.13,.72,.87),
	Rect2(6.08,3.15,3.84,1.92),Rect2(6.78,5.32,2.44,1.36),
	Rect2(6.55,7.02,2.9,.98),Rect2(5.36,6.95,.91,1.05),
	Rect2(10.34,3.98,.69,2.10),Rect2(10.34,7.12,.69,.88),
	Rect2(11.55,0,4.45,4.03),Rect2(12.60,4.73,3.4,1.82),
	Rect2(14.98,6.87,1.02,1.13),Rect2(0,4.08,1.04,.98)
]
const OPTIONAL := {"shelf":Rect2(10.63,4.74,2.03,1.22),"lamp":Rect2(11.06,3.03,.56,.73),"plant":Rect2(5.36,0,.82,1.18)}
var signature := -1
var door_open := false
var guest_time := 0.0

static func screen(p: Vector2, height := 0.0) -> Vector2:
	var a := (p-CENTER).rotated(YAW)
	return ORIGIN+Vector2(a.x*PX,a.y*PX*TILT-height*RISE)

static func floor_at(p: Vector2) -> Vector2:
	var a := (p-ORIGIN)/PX
	return CENTER+Vector2(a.x,a.y/TILT).rotated(-YAW)

func click_floor(p:Vector2) -> Vector2:
	var goal := floor_at(p)
	var size := Vector2(grid.region.size-Vector2i.ONE)/GRID
	return goal if Rect2(Vector2.ZERO,size).has_point(goal) else Vector2.INF

static func room(p: Vector2) -> String:
	if p.x<5.3: return "浴室" if p.y>5 else ("餐厅" if p.y>2.4 else "厨房")
	if p.x>10.7: return "书房" if p.y>5 else "卧室"
	return "玄关" if p.y<2.25 else "客厅"

# The entry and bedside share two fixed footprints. Both bears and the
# checkpoint use the same obstacles for the selected home.
static func furniture_spot(id:String,swapped:bool) -> String:
	if swapped and id in ["lamp","plant"]: return "plant" if id=="lamp" else "lamp"
	return id

static func swapped_spots(l) -> bool:
	var layout = l.souvenirs.get("nest")
	return layout is Dictionary and layout.get("swap") is bool and layout.swap

func setup(l) -> void:
	var swapped := swapped_spots(l)
	var state := int(l.shelf)+2*int(l.lamp)+4*int(l.plant)+8*int(swapped)
	if state==signature: return
	signature=state
	var blocks := FIXED.duplicate()
	for key in OPTIONAL:
		if l.get(key): blocks.append(OPTIONAL[furniture_spot(key,swapped)])
	build_grid(Vector2i(16,8), YAW, Rect2(.45,.53,15.11,7.09), blocks)

static func ingredient(l) -> String:
	return str(l.flags.get("ingredient","fridge"))

func hungry(l) -> bool:
	if l.place=="home": return not l.flags.has("breakfast")
	return l.place=="night" and not l.flags.has("cook") and not l.flags.has("dinner")

func options(l) -> Array:
	var ids := []
	if l.place=="home":
		ids.append("out" if l.flags.has("wash") else "wash")
		if l.day>=3 and not l.flags.has("event"): ids.append("event")
	elif l.place=="night":
		ids.append("sleep")
		if l.weekend(): ids.append("out")
		for key in ["play","visit","bath","relax"]:
			if not l.flags.has(key): ids.append(key)
		if not l.library.is_empty() or (l.shelf and not l.flags.has("read")): ids.append("read")
	else: return []
	var step := ingredient(l)
	if step!="plate": ids.append("fridge")
	if hungry(l):
		if step in ["fridge","plate"]:
			ids.append("breakfast" if l.place=="home" else ("cook" if step=="plate" else "dinner"))
		if step in ["hand","board"]: ids.append("prep")
		if step=="board": ids.append("stove")
	return ids

func spot_for(id:String) -> Vector2:
	return SPOTS[id]

func primary(c) -> String:
	var answer: String = c.life.primary()
	if c.life.place not in ["home","night"]: return answer
	if c.room_action!="": return c.room_action
	match ingredient(c.life):
		"hand": return "prep"
		"board": return "stove"
		"plate": return "breakfast" if c.life.place=="home" else "cook"
	var d := .78
	for key in options(c.life):
		var gap: float = c.room_pos.distance_to(spot_for(key))
		if gap<d:
			d=gap
			answer=key
	return answer

func caption(id: String, l) -> String:
	var step := ingredient(l)
	match id:
		"out":
			if l.weekend(): return "出门逛街"
		"fridge":
			if not hungry(l): return "关冰箱" if door_open else "查看冰箱"
			if step=="hand": return "放回鸡蛋"
			if step=="board": return "查看冰箱"
			return "取鸡蛋" if door_open else "开冰箱"
		"prep": return "拿回鸡蛋" if step=="board" else "备菜"
		"stove": return "煎鸡蛋"
		"breakfast", "cook":
			if step=="plate": return "吃煎蛋面"
		"bath": return "泡个澡"
		"read": return "读书"
		"relax": return "窝沙发"
	return ""

func use(c, id: String) -> void:
	var l = c.life
	var step := ingredient(l)
	if id=="fridge":
		if not hungry(l):
			door_open=not door_open
			c.message("冰箱还有牛奶和鸡蛋，这一顿已经吃过啦。" if door_open else "冰箱关好了。")
		elif step=="hand":
			l.flags.erase("ingredient")
			door_open=false
			c.message("鸡蛋放回去了。")
		elif step=="board":
			door_open=not door_open
			if door_open: c.message("鸡蛋已备好，点灶台就能开火。")
		elif not door_open:
			door_open=true
			c.message("冰箱里还有鸡蛋。按 E 拿一颗，F 关门。")
		else:
			l.flags.ingredient="hand"
			door_open=false
			c.message("拿到鸡蛋了，去砧板备菜。")
	elif id=="prep":
		l.flags.ingredient="hand" if step=="board" else "board"
		c.message("去灶台煎鸡蛋吧。" if step=="hand" else "拿回鸡蛋了。")
	c.play_cue("tap")
	c.save()
