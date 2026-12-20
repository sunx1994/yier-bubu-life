extends RefCounted
## One visitor object moves between galleries and real shop queues. Each branch
## keeps its own till, chairs and orders even when the camera is elsewhere.
const Branch=preload("res://scripts/shops.gd")
const Crowd=preload("res://scripts/shop_crowd.gd")
const Plan=preload("res://scripts/hq.gd")
const HALF_RIDE:=2.35
const FADE:=.40
const BAGS:=["cloth","mart","flower","books","record","gallery"]

class Visitor extends Crowd.Shopper:
	var floor_no:=0
	var stop:=0
	var rounds:=0
	var up:=true
	var bag:=-1
	var elapsed:=0.
	var purchases:=0
	var trips:=0
	var last_shop:=""

# Offscreen tills never see, charge or move a player.
class EmptyRoom:
	var room_pos:=Vector2(-100,-100)
	var walking:=false
	var animation:=""
	var room_action:=""

var branches:={}
var roster:Array[Visitor]=[]
var empty:=EmptyRoom.new()
var day:=-1
var background:=0.
var weekend:=false
var session_id:=0

func prepare(m,l) -> void:
	if session_id==l.get_instance_id() and day==l.day and weekend==l.weekend(): return
	session_id=l.get_instance_id()
	day=l.day
	weekend=l.weekend()
	branches.clear()
	roster.clear()
	background=0.
	for n in 3:
		var hall=m.visitors[n]
		hall.patrons.clear()
		hall.clock=0.
		hall.look_offset=0
		for i in (5 if weekend else 3):
			var g:=create(n)
			g.stop=[0,3,2,4,1][i]
			g.grid=m.grid
			g.feet=m.STOPS[g.stop]
			g.direction=Vector2.UP
			g.delay=.45+i*.6
			g.go("mall_window",g.feet)
			hall.patrons.append(g)
		for i in [1,2,0]:
			var s:=Branch.new()
			s.kind=m.LEVELS[n][i]
			s.layout(l)
			s.crowd.linked=true
			s.crowd.reset(s,day)
			branches[s.kind]=s
			var g:=create(n)
			g.stop=i
			s.crowd.admit(s,g,(day+i)%3,true,Vector2.ZERO)
			if s.kind=="restaurant": s.crowd.dining.seated_at_open(s,g)

func create(n:int) -> Visitor:
	var g:=Visitor.new()
	g.id=roster.size()+day%5
	g.floor_no=n
	g.up=n==0 or (n==1 and g.id%2==0)
	roster.append(g)
	return g

func tick(m,c,dt:float,inside:="") -> void:
	background+=dt
	# Keep visible movement smooth. Advance hidden stores ten times a second.
	var slow:=background
	if slow>=.1: background=0.
	for shop in branches:
		var s=branches[shop]
		if shop!=inside and slow>=.1: s.crowd.tick(s,empty,slow)
		for g in s.crowd.leaving:
			come_out(m,g,shop)
		s.crowd.leaving.clear()
	# Iterate by identity. A passenger moving to another floor ticks only once.
	for hall in m.visitors: hall.clock+=dt
	for g in roster:
		if not g.stage.begins_with("mall_"): continue
		var hall=m.visitors[g.floor_no]
		var here:bool=inside=="" and m.level==g.floor_no+1
		if here or slow>=.1 or c.animation=="mall_ride":
			advance(m,hall,g,c if here else empty,dt if here or c.animation=="mall_ride" else slow)

func come_out(m,g:Visitor,shop:String) -> void:
	if g.bought:
		g.purchases+=1
		if shop in BAGS: g.bag=4+g.id%2
	g.last_shop=shop
	g.grid=m.grid
	g.feet=m.DOORS[g.stop]
	g.direction=Vector2.DOWN
	g.moving=false
	g.elapsed=0.
	g.go("mall_exit",g.feet)
	m.visitors[g.floor_no].patrons.append(g)

func browse(m,hall,g:Visitor,first:int) -> void:
	for offset in 6:
		var index:=(first+offset)%6
		var point:Vector2=m.STOPS[index]
		if hall.patrons.any(func(o): return o!=g and o.goal==point): continue
		g.stop=index
		g.delay=1.65+.42*(g.id%4)
		g.grid=m.grid
		g.go("mall_window",point)
		return
	# A crowded floor can still clear via the escalator.
	approach(m,g)

func approach(m,g:Visitor) -> void:
	if g.floor_no==0: g.up=true
	if g.floor_no==2: g.up=false
	g.grid=m.grid
	g.go("mall_board",m.UP if g.up else m.DOWN)

func advance(m,hall,g:Visitor,context,dt:float) -> void:
	if not g.arrived():
		hall.navigate(g,context,dt)
		return
	g.moving=false
	g.elapsed+=dt
	match g.stage:
		"mall_window":
			g.direction=Vector2.UP
			g.delay-=dt
			if g.delay>0.: return
			if g.stop==3:
				approach(m,g)
			elif g.stop>2:
				browse(m,hall,g,(g.id+g.rounds)%3)
			else:
				var s=branches[m.LEVELS[g.floor_no][g.stop]]
				if s.crowd.patrons.size()>=3 or hall.patrons.any(func(o): return o!=g and o.goal==m.DOORS[g.stop]):
					approach(m,g)
					return
				g.elapsed=0.
				g.go("mall_door",m.DOORS[g.stop])
		"mall_door":
			g.direction=Vector2.UP
			if g.elapsed<FADE: return
			var s=branches[m.LEVELS[g.floor_no][g.stop]]
			var slots:=[0,1,2]
			for other in s.crowd.patrons:
				if other.stage in ["arriving","browse"]: slots.erase(other.shelf)
			if slots.is_empty():
				approach(m,g)
				return
			var slot:int=slots[(g.id+g.rounds)%slots.size()]
			hall.patrons.erase(g)
			s.crowd.admit(s,g,slot,false,s.spots.shop_exit+Vector2(1.,0))
		"mall_exit":
			if g.elapsed<FADE+.32: return
			g.rounds+=1
			if g.rounds%2==1: approach(m,g)
			else: browse(m,hall,g,(g.stop+1)%3)
		"mall_board":
			if hall.patrons.any(func(o): return o.stage=="mall_ride" and o.up==g.up and o.elapsed<1.25): return
			g.stage="mall_ride"
			g.elapsed=0.
		"mall_ride":
			if g.elapsed<HALF_RIDE: return
			hall.patrons.erase(g)
			g.floor_no+=1 if g.up else -1
			g.trips+=1
			m.visitors[g.floor_no].patrons.append(g)
			g.elapsed=0.
			g.feet=m.DOWN if g.up else m.UP
			g.go("mall_land",g.feet)
		"mall_land":
			if g.elapsed<HALF_RIDE: return
			browse(m,hall,g,(g.id+g.trips)%3)

static func pose(g:Visitor) -> Vector2:
	var p:=Plan.screen(g.feet)
	if g.stage=="mall_door" and g.arrived(): p.y-=smoothstep(0.,FADE,g.elapsed)*20.
	if g.stage=="mall_exit": p.y-=(1.-smoothstep(0.,FADE,g.elapsed))*20.
	if g.stage not in ["mall_ride","mall_land"]: return p
	var k:=clampf(g.elapsed/HALF_RIDE,0.,1.)
	if g.stage=="mall_land": k=1.-k
	return Plan.screen(g.feet+Vector2(.75+3.5*maxf(0.,(k-.16)/.84),0.)*minf(1.,k/.16),1.74*maxf(0.,(k-.16)/.84))

static func opacity(g:Visitor) -> float:
	if g.stage=="mall_door" and g.arrived(): return 1.-smoothstep(.05,FADE,g.elapsed)
	if g.stage=="mall_exit" or g.stage=="mall_land": return smoothstep(0.,FADE,g.elapsed)
	if g.stage=="mall_ride": return 1.-smoothstep(HALF_RIDE-FADE,HALF_RIDE,g.elapsed)
	return 1.
