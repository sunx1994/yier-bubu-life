extends "res://scripts/indoor.gd"

const Social = preload("res://scripts/colleagues.gd")
const YAW := 0.0872664626
const PX := 53.0
const TILT := 0.6427876097
const ORIGIN := Vector2(640,378)
const CENTER := Vector2(10,5)
const ENTRY := Vector2(7.625,1.875)
const DESKS := [3.25,10.0,16.75]
const ROOMS := {"meeting":Vector2(4.75,3.5), "director":Vector2(15.625,3.625),
	"raise":Vector2(15.625,3.625), "lunch":Vector2(11.25,3.125),
	"rest":Vector2(11.625,1.625), "leave":ENTRY}
const ACTIONS := ["work","chat","assist","meeting","lunch","rest","director","raise","bonus","team","leave"]
const BASE := [
	Rect2(0,0,4.5,3.98),Rect2(0,3.91,4.27,.72),Rect2(4.4,0,1.35,1.44),
	Rect2(5.44,0,.62,4.62), Rect2(5.7,0,.95,1.18), Rect2(8.52,0,1.29,1.29),
	Rect2(9.48,0,.64,4.62),Rect2(9.88,0,4.28,1.55),
	Rect2(11.51,2.06,2.74,2.21),Rect2(11.41,3.92,2.89,.71),
	Rect2(13.93,0,.64,4.62),Rect2(14.28,0,5.72,1.49),
	Rect2(15.48,1.43,4.52,1.88),Rect2(15.93,3.92,4.07,.71)
]

func _init() -> void:
	var blocks := BASE.duplicate()
	for center in DESKS:
		blocks.append(Rect2(center-3.03,6.56,6.06,2.58))
	build_grid(Vector2i(20,10),YAW,Rect2(.37,.6,19.26,9.04),blocks)

static func screen(p: Vector2, height:=0.) -> Vector2:
	var a := (p-CENTER).rotated(YAW)
	return ORIGIN+Vector2(a.x*PX,a.y*PX*TILT-height*40.60036)

static func floor_at(p: Vector2) -> Vector2:
	var a := (p-ORIGIN)/PX
	return CENTER+Vector2(a.x,a.y/TILT).rotated(-YAW)

static func where(p: Vector2) -> String:
	if p.y<4.42:
		if p.x<5.75: return "会议室"
		if p.x<9.8: return "电梯厅"
		if p.x<14.25: return "茶水间"
		return "老板办公室"
	if p.y<5.83: return "办公区"
	return ["行政部","设计部","编辑部"][clampi(roundi((p.x-3.25)/6.75),0,2)]

func spot(id: String, l) -> Vector2:
	var x: float = DESKS[l.job_index()]
	match id:
		"topic","smalltalk","invite":
			var i:=Social.who(l)
			return Vector2(DESKS[i/2]+(-2.75 if i%2==0 else 2.75),5.875)
		"meal_pair": return ROOMS.lunch
		"work","bonus": return Vector2(x,6.375)
		"chat": return Vector2(x-2.75,5.875)
		"assist": return Vector2(DESKS[l.help_dept()]+2.75,5.875)
		"team": return Vector2(DESKS[l.partner_dept()]-2.75,5.875)
	return ROOMS[id]

func options(l) -> Array:
	var ids := []
	if l.work==3:
		if l.raised < l.rank and not l.flags.has("raise"): ids.append("raise")
		ids.append("leave")
		return ids
	ids.append("rest")
	if not l.flags.has("lunch"): ids.append("lunch")
	if not l.flags.has("chat"): ids.append("chat")
	if l.work>0 and not l.flags.has("assist"): ids.append("assist")
	ids.append(l.office_task())
	return ids

func primary(c) -> String:
	if c.room_action!="": return c.room_action
	var recommended: String = c.life.primary()
	if c.timer>0 or c.life.panel!="": return recommended
	var d := .65
	# Prefer an available interaction in reach, never trap E at the snack bar.
	for id in options(c.life):
		if id=="work" and recommended=="rest": continue
		if id=="rest" and c.life.flags.has("office_coffee"): continue
		var gap: float=c.room_pos.distance_to(spot(id,c.life))
		if gap<d:
			d=gap
			recommended=id
	return recommended
