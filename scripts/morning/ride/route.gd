extends RefCounted
## One express lane between the same two street doors. Navigation and the
## bridge parapets share limits. The vehicle never touches a 3D save system.
const Nav = preload("res://scripts/bear3d_lab/city_navigation.gd")
const Drive = preload("res://scripts/bear3d_lab/scooter_drive.gd")
const Life = preload("res://scripts/life.gd")
const City = preload("res://scripts/transit.gd")
const DOOR := 44.
const END := 53.
const EDGE := 7.8
const BAY := -4.5
const BRIDGE := 14.
const SCALE := (Life.HOME - Life.OFFICE) / (2. * DOOR)
const AREA := AABB(Vector3(-END,-1,-EDGE), Vector3(END*2,2,EDGE*2))
var drive: Drive
var home: bool
var dusk: bool
var direction: float
var parking: Vector3
var stops: Array[Vector3]
var mounted := false
var guided := false
var parked := false
var braking := false
var travelled := false
var hint := ""
var hint_time := 0.
var fare_key: String

func _init(l) -> void:
	home = l.flags.has("off")
	dusk = home and (not l.flags.has("pair_early") or l.minutes>=1080)
	direction = 1. if home else -1.
	fare_key = "commute_return" if home else "commute_out"
	parking = Vector3(direction*DOOR,0,BAY)
	var x := clampf((l.position.x-Life.OFFICE)/SCALE-DOOR,-DOOR,DOOR)
	drive = Drive.new(Nav.new(AREA,[],[]),Vector3(x,0,BAY))
	drive.heading = direction * PI/2.
	stops = exits()

func exits() -> Array[Vector3]:
	var walk := Nav.new(AREA,[],[drive.parking_box()])
	var along := drive.forward(drive.heading)
	var pair: Array[Vector3] = [drive.center+along*2.95,drive.center-along*2.95]
	if pair.all(func(p): return walk.project(p,.95).is_equal_approx(p)):
		return pair
	return drive.exits(walk,[])

func fee(l) -> int:
	return 0 if l.flags.get(fare_key,0)==l.day else City.RENT

func tell(line: String) -> void:
	hint = line
	hint_time = 2.2

func board(l) -> bool:
	if mounted or stops.size()!=2 or not drive.can_board(stops[0],3.5) or not drive.can_board(stops[1],4.8): return false
	var cost := fee(l)
	if l.coins<cost:
		tell("租车需要 %d 币，可继续走 2D。" % cost)
		return false
	if cost:
		l.change(cost,0,[0,0,0,0,0])
		l.flags[fare_key] = l.day
	mounted = true
	parked = false
	hint_time = 0.
	return true

func ready_to_park() -> bool:
	return mounted and is_zero_approx(drive.speed) and absf(remaining())<2.9 and absf(drive.center.z-BAY)<2.25

func park() -> bool:
	if not ready_to_park(): return false
	var safe := exits()
	if safe.size()!=2:
		tell("留点下车的空位，再停一下。")
		return false
	stops = safe
	parked = true
	mounted = false
	guided = false
	hint_time = 0.
	return true

func remaining() -> float:
	return (parking.x-drive.center.x)*direction

func progress() -> float:
	return clampf(1.-remaining()/(2.*DOOR),0,1)

func street_x() -> float:
	return lerpf(Life.OFFICE,Life.HOME,progress()) if home else lerpf(Life.HOME,Life.OFFICE,progress())

func brake() -> void:
	guided = false
	braking = true

func needs_alignment() -> bool:
	var yaw := wrapf(drive.heading-direction*PI/2.,-PI,PI)
	return drive.blocked or absf(yaw)>1.15 or absf(drive.center.z)>6.2 or (remaining()<8. and absf(drive.center.z-BAY)>2.)

func align() -> void:
	# Explicit roadside help at the CURRENT longitudinal position, never skip a leg.
	if not mounted or not is_zero_approx(drive.speed): return
	drive.center.z = BAY
	drive.center.x = clampf(drive.center.x,-END+2.2,END-2.2)
	drive.heading = direction*PI/2.
	drive.roll = 0.
	drive.steer = 0.
	drive.blocked = false
	braking = false
	hint_time = 0.

func tick(l, delta: float, axes: Vector2, hold: bool) -> void:
	hint_time = maxf(0.,hint_time-delta)
	if not mounted: return
	if hold: brake()
	elif axes!=Vector2.ZERO:
		guided = false
		braking = false
		hint_time = 0.
	var throttle := -axes.y
	var turn := -axes.x
	var left := remaining()
	if guided:
		braking = false
		# Smoothly merge out of the parking lane, cross the river, then pull in.
		var lane := -1.85 if not home else 1.85
		var blend := smoothstep(4.,29.,minf(2.*DOOR-left+5.,left-5.))
		var goal_z := lerpf(BAY,lane,blend)
		var error := atan2(direction*6.,goal_z-drive.center.z)-drive.heading
		turn = clampf(wrapf(error,-PI,PI)*2.6,-1.,1.)
		throttle = clampf(left*.24,-.8,1.)
		if left<0.: turn *= -1.
		if absf(left)<.24 or (left>0. and drive.speed>0 and left<=drive.speed*drive.speed/18.+.08):
			braking = true
	var before := drive.center
	drive.advance(throttle,turn,braking,delta)
	var meters := before.distance_to(drive.center)
	if meters>0.:
		travelled = true
		City.ride_step(l,meters*SCALE)
	if drive.blocked:
		guided = false
		tell("靠边了，按 S 倒车或点「扶正车头」。")
	if is_zero_approx(drive.speed):
		if braking or ready_to_park(): guided = false
		braking = false
