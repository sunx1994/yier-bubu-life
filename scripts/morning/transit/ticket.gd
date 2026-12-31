extends RefCounted
## One group fare, debited only when both bears reach the destination platform.
const Line = preload("res://scripts/transit.gd")
const BUS_FARE := 2
const STAGES := ["approach","ready","board","travel","arrive","exit","finish"]
var origin: int
var target: int
var rail := false
var phase := "plan"
var elapsed := 0.
var hold := false
var wide := true
var shortcut := false
var stamp := -1.
var start_time := 0
var lead := 0

func _init(c) -> void:
	origin = Line.nearest(c.life.position)
	target = 5 if c.on_date() else 1
	if c.life.flags.has("off") and not c.on_date(): target = 2
	if target==origin: target = 2 if origin!=2 else 3
	lead = int(c.on_date() and c.bubu_first())

func fare() -> int:
	return Line.FARE if rail else BUS_FARE

func duration() -> int:
	return Line.ride_time(origin,target) if rail else 4+6*absi(target-origin)

func valid(l) -> bool:
	return l.place=="street" and target>=0 and target<Line.STOPS.size() and target!=origin and l.coins>=fare()

func depart(l) -> void:
	start_time = l.minutes
	advance()

func length() -> float:
	match phase:
		"approach": return 3.35
		"board","exit": return 4.4
		"travel": return 5.4+1.2*absi(target-origin)
		"finish": return .52
	return INF

func next_stop() -> int:
	return origin+clampi(floori(progress()*absi(target-origin))+1,1,absi(target-origin))*signi(target-origin)

func progress() -> float:
	if phase=="travel": return clampf(elapsed/length(),0.,1.)
	return 1. if phase in ["arrive","exit","finish","done"] else 0.

func clock_minutes() -> int:
	return mini(1439,start_time+roundi(progress()*duration()))

func advance() -> void:
	elapsed = 0.
	var next := STAGES.find(phase)+1
	phase = STAGES[next] if next<STAGES.size() else "done"

func tick(dt:float) -> void:
	elapsed += dt
	stamp -= dt
	if elapsed>=length() or (shortcut and phase=="travel" and elapsed>.42):
		advance()
	if shortcut and phase=="arrive": advance()

func command(id:String) -> void:
	match id:
		"go":
			if phase=="ready" or phase=="arrive": advance()
			elif phase=="travel": elapsed = maxf(elapsed,length()-.75)
		"hand":
			if phase in ["travel","arrive"]: hold = not hold
		"view": wide = not wide
		"skip":
			if phase in ["board","travel","arrive"]: shortcut = true

func settle(c) -> void:
	if phase!="done": return
	phase = "paid"
	var l = c.life
	l.change(fare(),duration(),[0,0,0,0,0])
	l.position = Line.GATES[target]
	l.flags.arrived_at = target
	c.sync_camera()
	c.message("到达%s站  ·  双熊共 %d 币  ·  %d 分钟"%[Line.STOPS[target],fare(),duration()],3.4)
	c.play_cue("done")
	c.save()
