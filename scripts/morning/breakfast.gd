extends RefCounted
## One shared ingredient. "bubu" is the only additional location in the original
## fridge -> hand -> board -> plate chain, and only exists in this in-memory game.
const Flat = preload("res://scripts/flat.gd")
const LEFT_CHAIR := Vector2(.625,3.375)
const THRESHOLD := Vector2(5.125,2.625)
const PASS_SECONDS := 1.75
const EAT_SECONDS := 4.2
const MEALS := ["breakfast","cook","dinner"]
const TEXT := {
	"accept_egg":"接过鸡蛋", "decline_egg":"先不递", "offer_egg":"递鸡蛋",
	"eat_alone":"自己吃", "share_meal":"一起吃", "leave_pair":"一起出门",
	"leave_alone":"独自出门", "wait_pair":"稍等一下", "take_egg":"拿鸡蛋",
	"return_egg":"放回鸡蛋", "open_fridge":"开冰箱", "wash_first":"去洗漱"
}
var active := false
var arrival := ""
var sharing := false
var invited_by_bubu := false
var accompanied := false
var needs := [42,72,85,68,78]
var checkpoint := []

func carrying(l) -> bool:
	return Flat.ingredient(l) in ["bubu","hand"]

func holding(c) -> bool:
	return Flat.ingredient(c.life) == ("bubu" if c.lead_bubu else "hand")

func suggested(c) -> String:
	match c.phase:
		c.Phase.OFFER: return "accept_egg"
		c.Phase.PASS: return "wait_pair"
		c.Phase.MEAL: return "share_meal"
		c.Phase.EXIT: return "leave_pair"
	if c.phase != c.Phase.FREE or c.life.place != "home": return ""
	if c.flat.fridge_busy(c): return "to_yier"
	var step := Flat.ingredient(c.life)
	if c.near() and not carrying(c.life) and not active: return ""
	if c.lead_bubu and c.flat.hungry(c.life):
		if step=="fridge": return "take_egg" if c.flat.door_open else "open_fridge"
		if step=="bubu" and c.bubu.distance_to(Flat.SPOTS.fridge)<.15: return "return_egg"
	if step=="bubu" or (step=="hand" and c.lead_bubu): return "offer_egg"
	if active and not c.lead_bubu:
		if step=="board": return "stove"
		if step=="hand": return "prep"
		if step=="plate": return "breakfast"
		if not c.life.flags.has("wash"): return "wash_first"
		if c.life.flags.has("breakfast"): return "out"
	return ""

func tip(c) -> String:
	match c.phase:
		c.Phase.OFFER: return "布布想把鸡蛋递给一二" if Flat.ingredient(c.life)=="bubu" else "把手里的鸡蛋给布布吗？"
		c.Phase.PASS: return "小心接好啦"
		c.Phase.MEAL: return "早餐上桌啦，和布布一起吃吗？"
		c.Phase.EXIT: return "今天一起出门吗？"
		c.Phase.WALK:
			return {"pass":"找块空地递鸡蛋…","table":"走到餐桌两边…","door":"在门口会合…","fridge":"去冰箱拿鸡蛋…"}.get(arrival,"")
	if c.phase != c.Phase.FREE or c.life.place!="home": return ""
	if c.note_time>0: return c.note
	match Flat.ingredient(c.life):
		"bubu": return "点一二递鸡蛋，点冰箱放回"
		"hand": return "点砧板备菜，也可以递回布布"
		"board": return "点灶台煎蛋"
		"plate": return "点餐桌，邀请布布吃早餐"
	if c.life.flags.has("breakfast"):
		return "洗漱好就能一起出门啦" if not c.life.flags.has("wash") else "点玄关，选择一起出门或独自出门"
	if c.lead_bubu: return "再点冰箱拿鸡蛋" if c.flat.door_open else "点冰箱，帮一二拿鸡蛋"
	return "切到布布拿鸡蛋，或点餐桌直接吃早餐"

func at_fridge(c) -> void:
	if not c.flat.hungry(c.life): return
	match Flat.ingredient(c.life):
		"bubu":
			c.life.flags.erase("ingredient")
			c.flat.door_open = false
			c.message("鸡蛋放回冰箱了。")
		"fridge":
			if not c.flat.door_open:
				c.flat.door_open = true
				c.message("再点冰箱或按 E 拿一颗鸡蛋。")
			else:
				c.life.flags.ingredient = "bubu"
				c.flat.door_open = false
				c.message("拿到啦！点一二，把鸡蛋递给她。")
	c.play_cue("tap")

func offer(c) -> void:
	if not c.available() or c.phase!=c.Phase.FREE or c.life.place!="home" or not carrying(c.life): return
	active = true
	c.stop_pair()
	c.phase = c.Phase.OFFER
	c.play_cue("pop")

func approach_pair(c, goal: String, white: Vector2, brown: Vector2) -> bool:
	if not c.flat.can_stand(white) or not c.flat.can_stand(brown): return false
	# A stationary partner must not become a shortcut to the fridge or the door.
	if c.room_pos.distance_to(white)<.07:
		c.flat.clear()
		if not c.around(c.path,c.bubu,brown,c.room_pos) or c.path.route[-1].distance_to(brown)>.07: return false
	elif c.bubu.distance_to(brown)<.07:
		c.path.clear()
		if not c.around(c.flat,c.room_pos,white,c.bubu) or c.flat.route[-1].distance_to(white)>.07: return false
	elif not c.flat.plan(c.room_pos,white) or not c.path.plan(c.bubu,brown):
		return false
	c.phase = c.Phase.WALK
	arrival = goal
	c.cancel_after = c.elapsed+.32
	c.switched = 0
	c.note_time = 0
	c.flat.door_open = false
	return true

func accept(c) -> void:
	# Prefer a free patch close to the giver. The clear strip in front of
	# the worktop is the fallback if the receiver is across a wall or table.
	var origin: Vector2 = c.bubu if Flat.ingredient(c.life)=="bubu" else c.room_pos
	for start in [origin,Vector2(2,2),Vector2(7.125,2.25),Vector2(11.25,4.5)]:
		for side in [1,-1]:
			var left: Vector2 = Vector2(c.flat.cell(start))/Flat.GRID
			if side<0: left -= c.GAP
			var right: Vector2 = left+c.GAP
			if not c.clear_between(left,right): continue
			if left.y>2.25 and left.y<4.6 and left.x<4.2: continue
			var brown_left: bool = c.bubu.x<=c.room_pos.x
			if approach_pair(c,"pass",right if brown_left else left,left if brown_left else right): return
	c.stop_pair()
	c.message("这里太挤了，先到空地上吧。")

func dining(c) -> bool:
	return c.life.place=="night" and (c.shift.active or c.life.flags.get("bubu_date",false))

func meal_id(c) -> String:
	if c.life.place=="home": return "breakfast"
	return "cook" if Flat.ingredient(c.life)=="plate" else "dinner"

func handle(c, id: String) -> bool:
	var l = c.life
	var step := Flat.ingredient(l)
	if c.phase != c.Phase.FREE:
		if id in ["stop_pair","decline_egg"] and c.phase != c.Phase.PASS:
			c.stop_pair()
		elif c.phase == c.Phase.OFFER and id=="accept_egg" and carrying(l):
			accept(c)
		elif c.phase == c.Phase.MEAL and c.flat.hungry(l) and step in ["plate","fridge"]:
			if id=="eat_alone":
				c.stop_pair()
				c.switch_to(false)
				c.single_action(meal_id(c))
			elif id=="share_meal":
				if not approach_pair(c,"table",Flat.SPOTS.breakfast,LEFT_CHAIR): c.stop_pair()
		elif c.phase == c.Phase.EXIT:
			if id=="leave_alone":
				c.stop_pair()
				c.single_action("out")
			elif id=="leave_pair":
				if not approach_pair(c,"door",Flat.DOOR,THRESHOLD): c.stop_pair()
		return true
	if id in ["cook","dinner"] and dining(c):
		if id in c.flat.options(l):
			c.stop_pair()
			c.phase = c.Phase.MEAL
			c.buttons.clear()
			c.play_cue("pop")
		return true
	if id in ["offer_egg","greet_pair"] and carrying(l):
		offer(c)
		return true
	if id in ["open_fridge","take_egg","return_egg","fridge"] and c.lead_bubu:
		if not c.flat.hungry(l) or step not in ["fridge","bubu"]:
			c.message("食材已经取过啦，切回一二继续吧。")
			return true
		active = true
		c.stop_pair()
		if c.bubu.distance_to(Flat.SPOTS.fridge)<.14: at_fridge(c)
		else:
			if c.room_pos.distance_to(Flat.SPOTS.fridge)<c.CLEARANCE:
				c.message("一二在冰箱前，先让她挪一步吧。")
			elif not approach_pair(c,"fridge",c.room_pos,Flat.SPOTS.fridge):
				c.stop_pair()
				c.message("一二挡住路啦，先让她挪一步吧。")
		return true
	if step=="bubu" and id in ["fridge","prep","stove","breakfast"]:
		c.message("鸡蛋还在布布手里，点同伴递过来吧。")
		return true
	if id=="breakfast" and active:
		if not c.flat.hungry(l): return true
		if step not in ["plate","fridge"]:
			c.message("先把鸡蛋做好，或者放回冰箱吧。")
			return true
		c.stop_pair()
		c.phase = c.Phase.MEAL
		return true
	if id=="wash_first":
		c.single_action("wash")
		return true
	return id in TEXT

func arrive(c, target: String) -> void:
	match target:
		"bento": c.start_packing()
		"soup": c.start_soup()
		"care": c.sit_down()
		"film": c.talk_film()
		"diary": c.read_together()
		"nest": c.open_catalogue()
		"fridge": at_fridge(c)
		"pass": c.phase = c.Phase.PASS
		"table":
			if c.flat.hungry(c.life) and Flat.ingredient(c.life) in ["plate","fridge"]:
				invited_by_bubu = c.lead_bubu
				c.switch_to(false)
				sharing = true
				c.single_action(meal_id(c))
		"door":
			accompanied = true
			c.single_action("out")
		_: c.phase = c.Phase.HUG

func finish_pass(c) -> void:
	var brown: bool = Flat.ingredient(c.life)=="hand"
	c.stop_pair()
	if not carrying(c.life): return
	c.life.flags.ingredient = "bubu" if brown else "hand"
	c.switch_to(brown)
	c.play_cue("done")
	c.message("布布接到了，可以放回冰箱。" if brown else "一二接到了，点砧板备菜吧。")

func finish_meal(c, cooked: bool) -> void:
	# The original commit owns the clock and Yier. Only Bubu's needs remain.
	sharing = false
	var gains := [54,10 if c.life.kitchen else 7,-2,0,9] if cooked else [45,5,-2,0,4]
	if c.life.place=="night":
		gains = [58,12 if c.life.kitchen else 9,-3,0,10] if cooked else [48,7,0,0,3]
	for i in gains.size(): needs[i] = clampi(needs[i]+gains[i],0,100)
	c.message("一起吃饱啦！布布饱腹 %d，一二饱腹 %d。" % [needs[0],c.life.needs[0]],3.)

func remember(c, restore: bool) -> void:
	if not c.available() or c.phase!=c.Phase.FREE or c.life.place!="home": return
	if not restore:
		var state := {}
		for key in c.Life.SAVE_FIELDS: state[key] = c.life.get(key)
		checkpoint = [state,c.room_pos,c.bubu,c.lead_bubu,needs,active,c.flat.door_open].duplicate(true)
		c.message("早晨为临时记录，出门前可按 F3 恢复。退出游戏后清除。")
	elif checkpoint.is_empty():
		c.message("还没有临时记录，先按 F2。")
	else:
		c.stop_pair()
		var data := checkpoint.duplicate(true)
		for key in data[0]: c.life.set(key,data[0][key])
		c.flat.setup(c.life)
		c.refresh_nest()
		c.room_pos = data[1]
		c.bubu = data[2]
		c.lead_bubu = data[3]
		needs = data[4]
		active = data[5]
		c.flat.door_open = data[6]
		c.buttons.clear()
		c.message("回到刚才的早晨了。")
