extends RefCounted
## Lifetime: one visit to the catalogue. Draft positions are in floor metres.
const Plan = preload("res://scripts/morning/moving/plan.gd")
const Flat = preload("res://scripts/flat.gd")
var plan:Plan
var gifts := false
var light_override := -1
var undo := []
var redo := []
var comparing := false
var reviewing := false
var held := ""
var toy := ""
var perch := ""
var warning := ""
var pointer := Vector2.ZERO
var grab := Vector2.ZERO
var start := Vector2.ZERO
var proposed := {}
var target := Vector2.INF
var pressing := false
var moved := false
var hints:Array[Vector2] = []

func _init(large:bool) -> void:
	plan = Plan.new(large)

func view() -> Transform2D:
	return Transform2D(0.,Vector2(.807,.807),0.,Vector2(30,23)) if plan.large else Transform2D.IDENTITY

func snapshot(s) -> Dictionary:
	return {"points":s.points.duplicate(),"tones":s.tones.duplicate(),"basket":s.basket.duplicate(),"toys":s.toys.duplicate(),"swap":s.swap}

func record(s,before:Dictionary) -> void:
	if before==snapshot(s): return
	if undo.size()>=60: undo.pop_front()
	undo.append(before)
	redo.clear()

func travel(s,back:bool) -> void:
	var source := undo if back else redo
	if source.is_empty(): return
	var dest := redo if back else undo
	dest.append(snapshot(s))
	var state:Dictionary = source.pop_back()
	s.points = state.points
	s.tones = state.tones
	s.basket = state.basket
	s.toys = state.toys
	s.swap = state.swap
	warning = ""
	s.say("上一步已经撤销啦。" if back else "好，还是放在这里。")

func cancel(s) -> void:
	held = ""
	perch = ""
	pressing = false
	moved = false
	warning = ""
	s.say("先放回原处，我们再看看。")

func lighting(ordinary:bool) -> bool:
	return ordinary if light_override<0 else light_override==1

func command(s,id:String) -> void:
	if held!="":
		cancel(s)
		return
	warning = ""
	if id.begins_with("nest_color_"):
		var parts := id.trim_prefix("nest_color_").split("_")
		if parts.size()!=2 or parts[0] not in Plan.GIFTS or parts[1] not in ["0","1","2"]: return
		var before := snapshot(s)
		var key := parts[0]
		var idx := int(parts[1])
		if idx==Plan.DEFAULTS[key]: s.tones.erase(key)
		else: s.tones[key] = idx
		record(s,before)
		s.say(Plan.FINISHES[idx]+"的"+Plan.NAMES[key]+"，你喜欢吗？")
		return
	if id.begins_with("nest_store_"):
		var key := id.trim_prefix("nest_store_")
		if key not in Plan.GIFTS or not s.points.has(key): return
		var before := snapshot(s)
		s.points.erase(key)
		record(s,before)
		s.say(Plan.NAMES[key]+"收好啦，想摆再拿出来。")
		return
	match id:
		"nest_gifts","nest_basics":
			gifts = id=="nest_gifts"
			s.say("我带了四件礼物，点色块换个颜色吧。" if gifts else "拖动家具试摆，绿色能放，红色会挡路。")
		"nest_undo": travel(s,true)
		"nest_redo": travel(s,false)
		"nest_reset":
			var before := snapshot(s)
			s.points.clear()
			s.tones.clear()
			record(s,before)
			s.say("家具已归位，新摆件也收好啦。")

func begin(c,s,id:String,at:Vector2) -> void:
	var from_shop := id.begins_with("nest_tray_")
	hints.clear()
	held = id.trim_prefix("nest_tray_").trim_prefix("nest_grab_")
	pressing = true
	moved = false
	start = at
	pointer = at
	target = Vector2.INF
	warning = ""
	perch = ""
	toy = ""
	grab = Vector2.ZERO
	if held.begins_with("toy"):
		toy = s.selected if from_shop else s.toys.get(held.trim_prefix("toy_"),"")
		if toy=="": cancel(s)
		return
	if held not in Plan.NAMES:
		cancel(s)
		return
	if from_shop:
		grab = Vector2.ZERO if held=="rug" else Vector2(0,-40)
	else:
		grab = view().affine_inverse()*at-Flat.screen(Plan.point(held,s.points,s.swap))
	proposed = s.points.duplicate()
	# A few tested landing spots, not a whitelist. All other floor tiles remain draggable.
	var options := [Vector2(7.25,2.5),Vector2(9.5,2.25),Vector2(4.25,6.),Vector2(11.75,5.25)]
	if held in Plan.GIFTS:
		options = [Vector2(6.75,2.),Vector2(9.25,2.25),Vector2(4.25,5.5),Vector2(11.75,5.25),Vector2(3.75,7.25)]
	if plan.large:
		options += [Vector2(3.5,7.5),Vector2(7.75,7.5),Vector2(13.25,8.5),
			Vector2(17.75,4.5),Vector2(18.25,8.),Vector2(17.5,6.)]
		if held in Plan.GIFTS: options.append_array([Vector2(9.5,7.5),Vector2(14.25,8.5)])
	var keys := Plan.bought(c.life,s.basket)
	if held not in keys: keys.append(held)
	var sample:Dictionary = s.points.duplicate()
	for p in options:
		if p.distance_to(Plan.point(held,s.points,s.swap))<1.: continue
		sample[held] = p
		if not hints.any(func(q): return q.distance_to(p)<1.5) and plan.check(keys,sample,s.swap)=="": hints.append(p)

func hint_at(p:Vector2) -> Vector2:
	# Behind the couch the floor is hidden. Keep markers above the seated pair.
	var offset := grab
	if p.y<3.15: offset.y = minf(offset.y,-108.)
	return Flat.screen(p)+offset

func aim(c,s,at:Vector2) -> void:
	pointer = at
	if not moved and start.distance_to(at)<4.: return
	moved = true
	var world := view().affine_inverse()*at
	if toy!="":
		perch = ""
		var nearest := 74.
		for k in s.PERCH:
			if k=="shelf" and not s.placed(c.life,"shelf"): continue
			var dist := world.distance_to(c.flat.perch_at(k,s.points,true))
			if dist<nearest:
				nearest = dist
				perch = k
		warning = "把玩偶放在发亮的位置" if perch=="" else ""
		return
	var goal := Flat.floor_at(world-grab).snapped(Plan.SNAP)
	for p in hints:
		# A floor marker already matches the grab offset. During a drag the
		# adjacent quarter-metre rows must remain selectable, even in overview.
		if pressing and p.y>=3.15: continue
		if world.distance_to(hint_at(p))<12.:
			goal = p
			break
	if target==goal: return
	target = goal
	proposed = s.points.duplicate()
	proposed[held] = goal
	if goal.distance_to(Plan.base(held,s.swap))<.2: proposed.erase(held)
	var keys := Plan.bought(c.life,s.basket)
	if held not in keys: keys.append(held)
	warning = plan.check(keys,proposed,s.swap)

func drop(c,s,at:Vector2) -> void:
	aim(c,s,at)
	pressing = false
	if not moved: return # Click once to pick up, then click the intended floor tile.
	if at.y<75 or at.y>=580: warning = "放回去啦，拖到房间里试试"
	if warning!="":
		s.say(warning)
		c.play_cue("tap")
	else:
		var before := snapshot(s)
		if toy!="":
			s.selected = toy
			s.display(c,"nest_set_"+perch)
		else:
			if held not in Plan.GIFTS and not s.placed(c.life,held): s.basket.append(held)
			s.points = proposed.duplicate()
			match held:
				"rug": s.say("软软的小爪印，踩上去也能走。")
				"cloud": s.say("试试夜景，看看小云朵亮起来的样子。")
				"cart": s.say("一壶热茶，两只杯子，刚刚好。")
				"tulip": s.say("让花儿在这里晒晒太阳吧。")
				"shelf": s.say("书架搬好啦，书也一起过来啦。")
				_: s.say("这里放"+Plan.NAMES[held]+"，走起来也方便。")
		record(s,before)
		c.play_cue("pop")
	held = ""
	perch = ""
	moved = false

func input(c,s,event:InputEvent,id:String) -> bool:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_Z,KEY_Y]:
			command(s,"nest_undo" if event.keycode==KEY_Z and not event.shift_pressed else "nest_redo")
			return true
		if held!="":
			if event.keycode==KEY_ESCAPE: cancel(s)
			return true
	if event is InputEventMouseMotion and held!="":
		aim(c,s,event.position)
		return true
	if not event is InputEventMouseButton: return false
	if event.button_index==MOUSE_BUTTON_RIGHT and event.pressed:
		if held!="": cancel(s)
		return true
	if event.button_index!=MOUSE_BUTTON_LEFT: return false
	if event.pressed:
		if held!="" and not pressing and event.position.y>=75 and event.position.y<580:
			moved = true
			drop(c,s,event.position)
			return true
		if held!="": cancel(s)
		if id.begins_with("nest_grab_") or id.begins_with("nest_tray_"):
			begin(c,s,id,event.position)
			return true
	elif held!="" and pressing:
		drop(c,s,event.position)
		return true
	return false
