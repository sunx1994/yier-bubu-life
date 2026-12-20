extends "res://scripts/indoor.gd"
## Seats are held until the customer stands up. Only the order delivered to
## the player's table starts their meal. Crowd orders never touch Life.
const PASS_POINT:=Vector2(12.625,3.125)
const STOVE:=Vector2(9.875,2.875)
const GUEST_Y:=4.75
const PLAYER_Y:=8.125
const CHAIR_X:=[15.125,17.625]
const DESKS:=[Vector2(9.,5.375),Vector2(11.,5.375)]
const LOBBY:=[Vector2(1.25,5.75),Vector2(1.25,7.875)]
const LIFT_TIME:=.54
const LOWER_TIME:=.78
const EAT_TIME:=4.2
const SETTLE:=.54

class Order:
	var customer
	var slot:int
	var chair:int
	var elapsed:=0.
	var cook_time:=3.4
	var cue:=-1

	func _init(person,which:int,index:int):
		customer=person
		slot=which
		chair=index
		if person==null: cook_time=5.15

	func fraction() -> float: return minf(1.,elapsed/cook_time)

var seats:=[-1,-1]
var requests:Array[Order]=[]
var chef:Order
var tray:Order
var staff_pos:=PASS_POINT
var facing:=Vector2.LEFT
var step:=0.
var phase:="idle"
var seconds:=0.
var guest_meals:=0
var served:=0
var player_time:=0.
var player_job:Order
var travel:=0.
var distance:=0.

func reset(s) -> void:
	grid=s.grid
	clear()
	seats=[-1,-1]
	requests.clear()
	chef=null
	tray=null
	player_job=null
	player_time=0.
	guest_meals=0
	served=0
	staff_pos=PASS_POINT
	facing=Vector2.LEFT
	step=0.
	change_phase("idle")

func change_phase(state:String) -> void:
	phase=state
	seconds=0.

func chair(s,index:int) -> Vector2:
	if s.kind=="cinema": return LOBBY[index]
	if s.kind in s.NOOK: return DESKS[index]
	return Vector2(CHAIR_X[index],GUEST_Y)

func approach(s,index:int) -> Vector2:
	var seat:=chair(s,index)
	if s.kind=="cinema": return seat+Vector2(1.125,0)
	if s.kind in s.NOOK: return seat+Vector2(0,.875)
	return seat+Vector2(-.875 if index==0 else 1.,0)

func reserve(s,g) -> bool:
	var i:int=g.id%2
	if seats[i]!=-1: i=1-i
	if seats[i]!=-1: return false
	seats[i]=g.id
	g.chair=i
	g.go("find_seat",approach(s,i))
	# Approach the far chair behind the guest table. The central space
	# between the two tables stays clear for the tray and the companion.
	if i==1 and s.kind in s.Catalog.FOOD:
		g.via([Vector2(13.25,3.25),Vector2(18.625,3.25)])
	return true

func seated_at_open(s,g) -> void:
	reserve(s,g)
	g.feet=g.goal
	g.clear()
	g.picked=true
	g.bought=true
	g.stage="wait_food"
	g.at_table=SETTLE
	requests.append(Order.new(g,g.shelf,g.chair))

func seated(g) -> bool:
	return g.stage in ["settle","wait_food","eat","rise"]

func guest_position(s,g) -> Vector2:
	if not seated(g): return g.feet
	if g.stage in ["wait_food","eat"]: return chair(s,g.chair)
	var k:=smoothstep(0.,SETTLE,g.at_table)
	if g.stage=="rise": k=1.-k
	return g.feet.lerp(chair(s,g.chair),k)

func visit(s,g,dt:float) -> void:
	g.at_table+=dt
	match g.stage:
		"find_seat":
			if g.arrived():
				g.stage="settle"
				g.at_table=0.
		"settle":
			if g.at_table<SETTLE: return
			g.at_table=0.
			if s.kind=="restaurant":
				g.stage="wait_food"
				requests.append(Order.new(g,g.shelf,g.chair))
			else: serve(g,s.kind)
		"eat":
			if g.at_table>=g.stay:
				g.stage="rise"
				g.at_table=0.
				if s.kind in s.Catalog.FOOD: guest_meals+=1
		"rise":
			if g.at_table<SETTLE: return
			var back_aisle:bool=g.chair==1 and s.kind in s.Catalog.FOOD
			seats[g.chair]=-1
			g.chair=-1
			g.finished=true
			g.go("leaving",s.spots.shop_exit-Vector2(.75,0))
			if back_aisle: g.via([Vector2(18.625,3.25),Vector2(13.25,3.25)])

func serve(g,kind:String) -> void:
	g.stage="eat"
	g.at_table=0.
	g.stay=(4.2 if kind=="restaurant" else 5.5)+.45*(g.id%4)

func order_player(s,c) -> void:
	player_job=Order.new(null,s.selection(c.life),0)
	player_time=0.
	requests.append(player_job)
	s.start(c,"table",1.)

func status() -> String:
	if player_job==null: return ""
	if tray==player_job:
		match phase:
			"pickup": return "正在取餐"
			"deliver": return "正在上菜"
			_: return "请慢用"
	if chef!=player_job: return "等候出餐"
	var t:=chef.fraction()
	if t<.31: return "备菜中"
	if t<.76: return ["煮番茄面","翻炒咖喱","拌沙拉"][chef.slot]
	return "装盘中"

func fraction() -> float:
	if player_job==null: return 0.
	if player_job==chef: return .09+.53*chef.fraction()
	if player_job!=tray: return .085*smoothstep(0.,3.,player_time)
	if phase=="pickup": return .62+.07*seconds/LIFT_TIME
	if phase=="deliver": return .69+.19*travel
	return .88+.12*seconds/LOWER_TIME

func begin_walk(target:Vector2,state:String) -> void:
	change_phase(state)
	plan(staff_pos,target)
	travel=0.
	distance=0.
	var last:=staff_pos
	for point in route:
		distance+=point.distance_to(last)
		last=point

func walk(dt:float) -> void:
	var start:=staff_pos
	staff_pos=advance(start,dt*.96)
	var diff:=staff_pos-start
	if diff.length()>.001:
		facing=diff.normalized()
		step=fmod(step+diff.length()/.28,8.)
		travel=minf(1.,travel+diff.length()/maxf(.01,distance))

func collection(c) -> void:
	if chef==null or chef.fraction()<1.: return
	tray=chef
	chef=null
	change_phase("pickup")
	if tray==player_job: c.play_cue("bell")

func tick(s,c,dt:float) -> void:
	if s.kind!="restaurant": return
	if player_job!=null:
		player_time+=dt
		c.timer=clampf(1.-fraction(),.001,1.)
	# Cook the next order even while the waiter is on the floor. The pass
	# holds one finished plate until the waiter physically gets back.
	if chef==null and not requests.is_empty() and phase!="pickup":
		chef=requests.pop_front()
	if chef!=null:
		chef.elapsed+=dt
		if chef==player_job:
			var stage:=2 if chef.fraction()>.76 else 1 if chef.fraction()>.31 else 0
			if stage!=chef.cue:
				chef.cue=stage
				c.play_cue(["chop","toss" if chef.slot!=2 else "mix","cup"][stage])
	seconds+=dt
	match phase:
		"idle": collection(c)
		"pickup":
			if seconds>=LIFT_TIME:
				var x:=14.875 if tray.chair==0 else 17.875
				begin_walk(Vector2(x,6.375),"deliver")
		"deliver":
			walk(dt)
			if cursor>=route.size():
				facing=Vector2.RIGHT if tray.chair==0 else Vector2.LEFT
				if tray.customer==null: facing=Vector2(1.,1.)
				change_phase("present")
		"present":
			if seconds<LOWER_TIME: return
			if tray.customer==null:
				player_job=null
				s.start(c,"meal",EAT_TIME)
				c.play_cue("cup")
			else:
				serve(tray.customer,s.kind)
				served+=1
			tray=null
			begin_walk(PASS_POINT,"return")
		"return":
			walk(dt)
			if cursor>=route.size():
				facing=Vector2.LEFT
				change_phase("idle")
