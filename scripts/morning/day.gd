extends RefCounted
## One original Life clock. Only a started office action may finish in the background.
const Life = preload("res://scripts/life.gd")
const Catalog = preload("res://scripts/bear3d_lab/life/catalog.gd")
const JOB := Catalog.ORDERS[0]
const CAFE := Vector2(Life.CAFES[1],334)
const GATE := Vector2(Life.OFFICE+126,334)
const GRACE := 90
const LABELS := {"pair_order":"接下这单","pair_pick":"去取咖啡","pair_drop":"送到公司",
	"pair_meet":"约接下班","pair_wait":"去等一二","pair_switch":"切回一二","pair_stop":"停止带路"}
var active := false
var brown := false
var feet := GATE
var money := 0
var order := "none"
var order_id := ""
var accepted := 0
var ready_at := 0
var meet := "none"
var distance := 0.
var right := true
var stride := 0.
var moving := false
var target := ""
var notice := ""
var notice_left := 0.

func end(l) -> int:
	return Life.SHIFTS[l.job_index()].end

func now(c) -> int:
	if c.animation=="work":
		return roundi(lerpf(c.life.minutes,c.acting.target_time,c.acting.progress(c.duration-c.timer)))
	return c.life.minutes

func street_switch(l) -> bool:
	return l.place=="street" and (l.flags.has("off") or (l.flags.get("solo_dispatch")==true and not l.weekend()))

func can_split(c) -> bool:
	if c.life.flags.get("rain_answer")=="rain_yes": return false
	if not active or meet in ["met","home"] or c.paused or c.phone.page!="" or c.life.panel!="": return false
	if c.timer>0 and c.animation!="work": return false
	if c.life.place=="office": return true
	return street_switch(c.life) and c.store.pal.who(c.life)<0 \
		and not c.City.bikes(c.life) and not c.Traffic.in_road(c.life.position.y)

func say(line: String,seconds:=2.5) -> void:
	notice = line
	notice_left = seconds

func stop() -> void:
	target = ""
	moving = false

func next_action(c) -> String:
	if target!="": return "pair_stop"
	if order=="pickup": return "pair_pick"
	if order=="deliver": return "pair_drop"
	if meet=="booked" and feet.distance_to(GATE)>4: return "pair_wait"
	if order=="none" and now(c)<end(c.life): return "pair_order"
	if meet in ["none","cancelled"] and now(c)<=end(c.life)+GRACE: return "pair_meet"
	return "pair_switch"

func command(c,id:String) -> void:
	if not can_split(c): return
	var l = c.life
	match id:
		"pair_switch":
			if not brown and (c.room_dest.x>=0 or c.has_route):
				say("等一二走到目的地，或先停下。")
				return
			if brown: stop()
			brown = not brown
			notice_left = 0.
			c.buttons.clear()
			c.play_cue("pop")
		"pair_meet":
			if meet not in ["none","cancelled"] or now(c)>end(l)+GRACE: return
			meet = "booked"
			say("说好啦！公司门口见，等到 "+l.clock(end(l)+GRACE))
		"pair_unbook":
			if meet!="booked": return
			if target=="pair_wait": stop()
			meet = "cancelled"
			say("已取消接下班，各自回家吧。")
		"pair_order":
			if not brown or order!="none" or now(c)>=end(l): return
			take_order(c)
		"pair_cancel":
			if not brown or order not in ["pickup","deliver"]: return
			stop()
			order = "cancelled"
			say("订单已取消，今天不再派这单。")
		"pair_stop":
			if brown: stop()
		"pair_pick","pair_drop","pair_wait":
			if not brown or id!=next_action(c): return
			target = id
			notice_left = 0.
	reconcile(c)

func take_order(c) -> void:
	if order!="none" or now(c)>=end(c.life): return
	order_id = JOB.id
	accepted = c.life.day
	ready_at = now(c)+JOB.prep
	order = "pickup"
	say("接到啦，先到松果咖啡取热拿铁。")

func finish(c) -> void:
	var action := target
	if action=="pair_pick" and now(c)<ready_at:
		if c.animation=="work": return
		c.life.change(0,ready_at-now(c),[0,0,0,0,0])
	stop()
	if accepted!=c.life.day or order_id!=JOB.id: return
	if action=="pair_pick" and order=="pickup" and feet.distance_to(CAFE)<4:
		# Preparation overlaps any time already spent on the walk.
		order = "deliver"
		say("拿到热拿铁，送去公司吧。")
		c.play_cue("tap")
	elif action=="pair_drop" and order=="deliver" and feet.distance_to(GATE)<4:
		order = "paid"
		money += JOB.fee
		say("送到啦！布布收入 +%d" % JOB.fee)
		c.play_cue("done")

func tick(c,delta:float) -> void:
	notice_left = maxf(0.,notice_left-delta)
	if not brown: return
	walk_route(c,delta,c.axes())

func walk_route(c,delta:float,input:Vector2) -> void:
	moving = false
	var step := Vector2.ZERO
	if input!=Vector2.ZERO:
		stop()
		step = input.normalized()*Vector2(1,.68)*230.*delta
	elif target!="":
		# The whole run is on the straight pavement. Do not replace Yier's navigation.
		var diff: Vector2 = (CAFE if target=="pair_pick" else GATE)-feet
		step = diff*minf(1.,230.*delta/maxf(.001,(diff/Vector2(1,.68)).length()))
	else: return
	# This job stays on the existing north pavement; vehicles retain priority.
	var before := feet
	var at := (feet+step).clamp(Vector2(100,320),Vector2(2680,340))
	feet = c.road.move(c.traffic,feet,at-before)
	var moved := feet-before
	moving = moved.length()>.01
	if moving:
		if absf(moved.x)>.01: right = moved.x>0
		stride = fmod(stride+moved.length()/17.,8.)
		distance += moved.length()
		while distance>=230.:
			distance -= 230.
			# A running work shot is already advancing the shared clock.
			if c.animation!="work": c.life.change(0,3,[0,0,0,0,0])
			for i in 2: c.breakfast.needs[i] = maxi(0,c.breakfast.needs[i]-1)
	reconcile(c)
	if target!="" and feet.distance_to(CAFE if target=="pair_pick" else GATE)<2:
		finish(c)

func reconcile(c) -> void:
	if not active or meet in ["home","met"]: return
	var l = c.life
	if now(c)>end(l)+GRACE or l.place in ["night","report"]:
		if order in ["pickup","deliver"]:
			order = "expired"
			stop()
			say("订单已超时，未计收入。")
		if meet=="booked":
			meet = "missed"
			stop()
			say("错过接下班了，今晚在家见。")
		return
	if meet!="booked" or l.place!="street" or not l.flags.has("off"): return
	if order in ["pickup","deliver"] or c.store.pal.who(l)>=0 or l.panel!="" or c.City.bikes(l): return
	if l.position.distance_to(Vector2(Life.OFFICE,334))>56 or feet.distance_to(GATE)>4: return
	stop()
	brown = false
	meet = "met"
	c.breakfast.accompanied = true
	c.buttons.clear()
	c.play_cue("done")
	c.message("下班啦！布布来接你了，一起回家吧。",4.)
