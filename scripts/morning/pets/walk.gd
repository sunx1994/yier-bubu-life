extends RefCounted
## Borrow the furniture grid, never the bears' route, cursor or collision state.
const STOPS := [Vector2(10.125,3.75),Vector2(5.875,3.125),Vector2(5.875,5.5),Vector2(4.5,3.25)]
var feet:Vector2
var path := PackedVector2Array()
var next := 0
var stop := 0
var wait := 0.
var age := 0.
var t := 0.
var yaw := 0.
var action := ""
var greeting := false
var at_home := ""
var label := ""
var kind := ""

func _init(c,p:Dictionary) -> void:
	at_home = c.life.place
	label = p.name
	kind = p.kind
	greeting = at_home=="night"
	var start:Vector2 = Vector2(5.875,2.625) if greeting else STOPS[0]
	feet = Vector2(c.flat.nearest(start))/c.flat.GRID
	wait = 4.8 if greeting else 2.2
	advance(c,p,0.)

func advance(c,p:Dictionary,dt:float) -> void:
	var flat = c.flat
	if not flat.can_stand(feet):
		feet = Vector2(flat.nearest(feet))/flat.GRID
		path.clear()
		next = 0
	age += dt
	wait -= dt
	var pose := "idle"
	var aim := 0.
	if p.last==c.life.day and p.asleep:
		pose = "sleep"
		greeting = false
	elif wait>0.:
		if greeting or age<1.6: pose = "hello"
		aim = clampf((c.room_pos.x-feet.x)*.28,-.68,.68)
	else:
		greeting = false
		if next>=path.size():
			stop = (stop+1)%STOPS.size()
			path = flat.grid.get_point_path(flat.cell(feet),flat.nearest(STOPS[stop]))
			next = 1
		if next<path.size() and flat.can_stand(path[next]):
			var dir := path[next]-feet
			aim = atan2(dir.x,dir.y)
			feet = feet.move_toward(path[next],dt*1.95)
			pose = "walk"
			if feet.is_equal_approx(path[next]): next += 1
		else: path.clear()
		if next>=path.size(): wait = 2.6+stop*.7
	yaw = lerp_angle(yaw,aim,1.-exp(-dt*11.))
	if pose!=action:
		action = pose
		t = 1.2 if pose=="sleep" else 0.
	t += dt
