extends RefCounted
## Only the opt-in 2D home. Movement belongs to the two indoor planners.
## Life still owns relax/sleep/next/wake, including the original report.
const Flat = preload("res://scripts/flat.gd")
const COUCH := Vector2(5.875,4.75)
const BEDSIDE := Vector2(11.125,4.375)
const REST := 7.4
const SETTLE := 5.5
const RISE := 4.4
var resting := false
var bedtime_hug := false
var shared_bed := false
var dawn := -10.0

static func landing(l,brown:bool) -> Vector2:
	# The shelf closes the passage behind the desk. Land side by side in
	# the doorway instead, leaving the route around the sofa clear.
	if l.shelf: return Vector2(10.125,3.875) if brown else Vector2(11.5,3.875)
	return BEDSIDE if brown else Flat.START

func request(c,id:String) -> void:
	if not c.available() or c.life.place!="night": return
	if c.phase==c.Phase.BEDSIDE:
		match id:
			"night_tuck":
				c.stop_pair()
				c.switch_to(false)
				shared_bed = true
				c.single_action("sleep")
			"night_again":
				begin_hug(c)
			"stop_pair":
				c.stop_pair()
		return
	if c.phase!=c.Phase.FREE or id not in ["night_sofa","night_bed","sleep"]: return
	var couch := id=="night_sofa"
	if couch and "relax" not in c.flat.options(c.life): return
	if id!="sleep" and c.breakfast.carrying(c.life):
		c.message("手里还拿着鸡蛋，先放回冰箱吧。")
		return
	c.stop_pair()
	var spot:Vector2 = Flat.SPOTS.relax if couch else Flat.START
	if not c.breakfast.approach_pair(c,id,spot,COUCH if couch else BEDSIDE):
		c.stop_pair()
		c.message("这边有点挤，挪一步再试试吧。")

func arrive(c,target:String) -> bool:
	match target:
		"night_sofa":
			c.switch_to(false)
			resting = true
			c.single_action("relax")
		"night_bed":
			begin_hug(c)
		"sleep":
			c.switch_to(false)
			c.single_action("sleep")
		_: return false
	return true

func begin_hug(c) -> void:
	bedtime_hug = true
	c.phase = c.Phase.HUG
	c.gesture = 0.
	c.play_cue("pop")

func after_hug(c) -> void:
	if bedtime_hug:
		bedtime_hug = false
		c.phase = c.Phase.BEDSIDE
		# The same key which closed the preceding action must not end the day.
		c.cancel_after = c.elapsed+.32
	else:
		c.message("辛苦啦，抱抱你。" if c.life.place=="night" else "早安呀！",1.5)

func finish(c,id:String) -> void:
	if id=="relax" and resting:
		resting = false
		var gains := [-3,23 if c.life.sofa else 15,0,0,8]
		for i in 5:
			c.breakfast.needs[i] = clampi(c.breakfast.needs[i]+gains[i],0,100)
		c.message("靠着你，困意都来了。点床边的「道晚安」吧。",3.)
	if id in ["sleep","next","wake"]:
		c.fade = 0.
		if id=="next": dawn = c.elapsed
		if id=="wake":
			c.bubu = landing(c.life,true)
			c.right = false
			c.direction = 0
			c.vertical = 0

func sofa_line(c) -> String:
	if c.memories.print_image: return "那张晚霞里，你正好在看我。"
	if c.life.flags.has("cook"): return "晚上的面好香，我连汤都喝完了。"
	if c.shift.order=="paid": return "今天跑了一天，终于能歇歇脚了。"
	return "沙发这边，给你留了个位置。"
