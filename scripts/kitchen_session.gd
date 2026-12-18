extends RefCounted
## Where food is, whether the door is open, and what the player can do from here.
## The 3D room only performs the action this allows.

const FOOD := {
	"egg": {"name": "鸡蛋", "count": 6, "take": true},
	"milk": {"name": "牛奶", "count": 1, "take": false},
	"tomato": {"name": "番茄", "count": 2, "take": false},
	"greens": {"name": "青菜", "count": 1, "take": false},
	"meat": {"name": "肉片", "count": 1, "take": false},
}
const REACH := 0.78

var door_open := false
var inspecting := false
var held := ""
var where := {}
var notice := ""
var note_left := 0.0
var player := Vector2(0.3, -2.3)
var facing := Vector2(0, 1)
var stand := {
	"fridge": Vector2(-1.55, -1.25),
	"prep": Vector2(-0.25, -1.2),
	"stove": Vector2(0.55, -1.2),
	"sink": Vector2(1.25, -1.2),
}


func _init() -> void:
	for id in FOOD.keys():
		where[id] = "fridge"


func nearest() -> String:
	var best := ""
	var best_d := REACH
	for id in stand.keys():
		var point: Vector2 = stand[id]
		var gap := player.distance_to(point)
		if gap < best_d and _facing(point):
			best = id
			best_d = gap
	return best


func prompt() -> String:
	if note_left > 0.0:
		return notice
	if inspecting:
		if held == "":
			return "点鸡蛋拿起来。E 退出查看，人还站在原地。"
		return "手里已经有东西。E 退出查看。"
	var near := nearest()
	if near == "fridge":
		if not door_open:
			return "E 打开冰箱"
		if held != "":
			return "E 放回冰箱    F 关上门"
		return "E 查看食材    F 关上门"
	if near == "prep":
		if held != "":
			return "E 放下"
		if _on_prep() != "":
			return "E 拿起"
		return "砧板是空的。"
	if near == "stove":
		return "灶台现在还不能开火。"
	if near == "sink":
		return "水槽现在还不能洗。"
	return "WASD 或方向键走动。靠近家具再按 E。"


func tick_note(delta: float) -> void:
	note_left = maxf(0.0, note_left - delta)


func use_primary() -> void:
	if inspecting:
		inspecting = false
		_say("回到厨房里了。")
		return
	var near := nearest()
	if near == "":
		_say("再靠近一点。")
		return
	if near == "fridge":
		_use_fridge()
		return
	if near == "prep":
		_use_prep()
		return
	if near == "stove":
		_say("灶台现在还不能开火。")
		return
	if near == "sink":
		_say("水槽现在还不能洗。")


func use_close() -> void:
	if inspecting or nearest() != "fridge" or not door_open:
		return
	door_open = false
	_say("冰箱关上了。")


func click_food(id: String) -> void:
	if not inspecting or not FOOD.has(id):
		return
	var info: Dictionary = FOOD[id]
	if held != "":
		_say("手里已经有东西了。")
		return
	if str(where[id]) != "fridge":
		_say("%s不在冰箱里。" % info.name)
		return
	if not bool(info.take):
		_say("%s × %d，这版先拿鸡蛋。" % [info.name, int(info.count)])
		return
	held = id
	inspecting = false
	_say("拿着%s。走到砧板前按 E 放下。" % info.name)


func _use_fridge() -> void:
	if not door_open:
		door_open = true
		_say("冰箱开了。可以查看，也可以走开。")
		return
	if held != "":
		where[held] = "fridge"
		held = ""
		_say("放回冰箱了。")
		return
	inspecting = true
	_say("点鸡蛋拿起来。E 退出查看，人还站在原地。")


func _use_prep() -> void:
	if held != "":
		var info: Dictionary = FOOD[held]
		where[held] = "prep"
		held = ""
		_say("%s放在砧板上了。" % info.name)
		return
	var item := _on_prep()
	if item == "":
		_say("砧板上没有能拿的东西。")
		return
	held = item
	_say("拿起了%s。" % FOOD[item].name)


func _on_prep() -> String:
	for id in where.keys():
		if str(where[id]) == "prep" and held != id:
			return id
	return ""


func _facing(point: Vector2) -> bool:
	var to := point - player
	if to.length() < 0.08:
		return true
	return facing.normalized().dot(to.normalized()) > 0.2


func _say(text: String) -> void:
	notice = text
	note_left = 1.7
