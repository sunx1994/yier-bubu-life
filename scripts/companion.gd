extends "res://scripts/indoor.gd"
## Two independent cursors. Outdoors we follow actual footsteps, including
## corners of zebras. Indoors we share the floor grid but never the hero's path.
const People = preload("res://scripts/colleagues.gd")
var feet := Vector2.ZERO
var moving := false
var right := false
var phase := 0.0
var steps: Array[Vector2] = []
var distance := 0.0
var cooldown := 0.0
var aim := Vector2.INF

static func who(l) -> int:
	return int(l.flags.get("partner",-1))

static func title(l) -> String:
	return People.PEOPLE[who(l)][0] if who(l)>=0 else ""

func reset(pos: Vector2) -> void:
	clear()
	feet=pos
	steps.clear()
	distance=0.
	moving=false
	aim=Vector2.INF
	cooldown=0.

func meet(c,preferred:=-1) -> void:
	var p:Vector2=c.life.position
	reset(p)
	for side in [preferred,-preferred]:
		var q:Vector2=p+Vector2(123*side,0)
		if c.road.open(q) and not c.traffic.occupied(q) and c.road.move(c.traffic,p,q-p).is_equal_approx(q):
			feet=q
			right=side<0
			steps.append(p)
			distance=q.distance_to(p)
			return

func stride(before: Vector2, unit: float) -> void:
	var delta:=feet-before
	moving=delta.length_squared()>.000001
	if absf(delta.x)>.001: right=delta.x>0
	phase=fmod(phase+delta.length()/unit,5.)

func follow_street(c,dt:float) -> void:
	var before:=feet
	var hero:Vector2=c.life.position
	var last:=feet if steps.is_empty() else steps.back() as Vector2
	if not last.is_equal_approx(hero):
		steps.append(hero)
		distance+=last.distance_to(hero)
	var lag:=116.
	if c.Traffic.in_road(feet.y) and not c.Traffic.in_road(hero.y): lag=0.
	var budget:=minf(dt*433.,distance-lag)
	while budget>.001 and not steps.is_empty():
		var point:Vector2=steps.front()
		var prev:=feet
		feet=c.road.move(c.traffic,feet,feet.move_toward(point,budget)-feet)
		var walked:=prev.distance_to(feet)
		budget-=walked
		distance=maxf(0.,distance-walked)
		if feet.is_equal_approx(point): steps.pop_front()
		else: break
	stride(before,22.)

func follow_room(c,dt:float,goal:Vector2) -> void:
	var before:=feet
	cooldown-=dt
	if goal==Vector2.INF:
		goal=c.room_pos
		if not c.walking:
			# Stay on the nearer side and keep the same endpoint while idle.
			var side:float=1. if feet.x>=goal.x else -1.
			for offset in [Vector2(1.75*side,0),Vector2(-1.75*side,0),Vector2(0,1.625),Vector2(0,-1.625)]:
				var q:Vector2=goal+offset
				if can_stand(q):
					goal=q
					break
		elif feet.distance_to(goal)<1.6:
			clear()
			aim=Vector2.INF
			moving=false
			return
	if cooldown<=0. and aim.distance_to(goal)>.24:
		aim=goal
		plan(feet,goal)
		cooldown=.23
	feet=advance(feet,dt*1.17)
	stride(before,.38)
	if not moving and not c.walking: right=feet.x<c.room_pos.x

func draw_walker(c,p:Vector2,size:float) -> void:
	var i:=who(c.life)
	var frame:=1+int(phase)%5 if moving else 0
	c.shadow(p,size*.43,size*.104,.38)
	c.image_at("hq/people/w%d_%d"%[i,frame],p,size,.89,right)
