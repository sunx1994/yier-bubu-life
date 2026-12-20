extends RefCounted
## World pixels, independent of the scrolling camera. y is the wheel contact line.
const JUNCTIONS := [-1280.0, 1280.0]
const ZEBRAS := [-1452.0,-1108.0,1108.0,1452.0]
const NORTH := 340.0
const SOUTH := 496.0
const TAXI_X := 1280.0
const SIDE_SIZE := Vector2(280,140)
const UP_SIZE := Vector2(140,224)
const EDGE := 3080.0
const FOOT_ROOM := 28.0
const HALF_CAR := SIDE_SIZE.x * 0.47 + FOOT_ROOM
const TALK_RANGE := 146.0
var talking := {}
var talk_left := 0.0
var talk_x := 0.0
var taxi_y := 840.0
var cars := []
var walkers := []

func _init() -> void:
	# style is paint-only. Every body keeps the same wheelbase, so footprint and yielding stay shared.
	for item in [[240,1,155,0],[1680,-1,135,1],[-590,1,160,2],[-1880,-1,125,0],[980,1,118,1]]:
		var east: bool = item[1] > 0
		cars.append({"x":float(item[0]), "y":395.0 if east else 455.0,
			"dir":float(item[1]), "speed":float(item[2]), "style":int(item[3])})
	for i in 8:
		var x := -2300.0+i*640.0
		walkers.append({"x":x, "y":321.0 if i%2==0 else terrace_path(x),
			"dir":1.0 if i%2==0 else -1.0, "speed":40.0+(i%3)*11.0,
			"kind":i%3, "phase":i*0.8, "pet":0 if i%4==0 else 1 if i%4==1 else 2})

	# Pedestrian promenades and the waterside have no cars.
	for i in 16:
		walkers.append({"x":-2320.+i%8*635., "y":(-527. if i%4<2 else -615.) if i<8 else (995. if i%4<2 else 1221.),
			"dir":1. if i%2==0 else -1., "speed":32.+(i%3)*12.,
			"kind":i%3,"phase":i*.84,"pet":0 if i%6==0 else 1 if i%5==0 else 2,"walkway":true})

	for i in 4:
		walkers.append({"x":2730.+i*415., "y":-505. if i%2 else -605.,
			"dir":1. if i<2 else -1., "speed":38.+i*6., "kind":i%3,
			"phase":i*.93, "pet":2, "walkway":true})

static func terrace_path(x: float) -> float:
	# Walk in front of the cafe furniture, including its copy on West Street.
	var gap := absf(fposmod(x,2560.0)-878.0)
	return lerpf(582,508,smoothstep(182,301,gap))

func nearest_walker(p: Vector2) -> Dictionary:
	if in_road(p.y): return {}
	var best := {}
	var best_d := TALK_RANGE
	for npc in walkers:
		var gap := Vector2(npc.x, npc.y).distance_to(p)
		if gap < best_d:
			best_d = gap
			best = npc
	return best

func greet(npc: Dictionary, feet: Vector2, seconds: float) -> void:
	talking = npc
	talk_left = seconds
	# Give both people space to face each other instead of talking through the bear.
	var side := 1.0 if npc.x >= feet.x else -1.0
	if absf(feet.x) > 2340: side = -signf(feet.x)
	talk_x = feet.x + side * 107.0

static func mirror_walker(direction: float) -> bool:
	# pal0, pal1 and pal2 all face left in their source textures.
	return direction > 0

static func in_road(y: float) -> bool:
	return y > NORTH and y < SOUTH

static func pavement(y: float) -> float:
	if not in_road(y): return y
	return 334.0 if y < (NORTH+SOUTH)*0.5 else 506.0

static func on_zebra(x: float) -> bool:
	for z in ZEBRAS:
		if absf(x-z) <= 30.0: return true
	return false

# On a route, prefer the nearest crossing that lies along the way. A click in the roadway is snapped to the curb.
static func waypoint(p: Vector2, dest: Vector2) -> Vector2:
	if in_road(p.y):
		return Vector2(p.x, dest.y)
	if (p.y <= NORTH) == (dest.y <= NORTH): return dest
	if on_zebra(p.x): return Vector2(p.x,dest.y)
	var best := INF
	var at := 0.0
	for z in ZEBRAS:
		var cost := 1.01*absf(p.x-z) + absf(dest.x-z)
		if cost < best:
			best = cost
			at = z
	return Vector2(at, 334 if p.y <= NORTH else 506)

static func footprint(car: Dictionary) -> Rect2:
	# Width includes the bear's shoes. The roof projects above the wheelbase.
	return Rect2(car.x-HALF_CAR,car.y-52,2.0*HALF_CAR,84)

func upright() -> Rect2:
	return Rect2(TAXI_X-96,taxi_y-118,192,236)

func occupied(p: Vector2) -> bool:
	if p.y<886 and p.y> -385 and upright().has_point(p): return true
	for c in cars:
		if footprint(c).has_point(p): return true
	return false

func move_feet(p: Vector2, wish: Vector2) -> Vector2:
	# Both keyboard and guided walking use the same test. Resolve each axis
	# separately so sliding along a kerb or reversing out of a crossing works.
	var pos := p
	var end := wish.clamp(Vector2(-2460,320),Vector2(2490,640))
	if not in_road(p.y) or (on_zebra(end.x) and absf(end.x-p.x)<=40):
		if not occupied(Vector2(end.x,p.y)): pos.x = end.x
	if not on_zebra(pos.x):
		end.y = minf(end.y,NORTH) if p.y <= NORTH else maxf(end.y,SOUTH)
	if not occupied(Vector2(pos.x,end.y)): pos.y = end.y
	return pos

func tick(delta: float, time: float, feet: Vector2, companion:=Vector2.INF) -> void:
	var group:=[feet]
	if companion.is_finite(): group.append(companion)
	var cycle := fmod(time,18.0)
	var ns := cycle >= 10 and cycle < 16
	var advance := 183.0 * delta
	# A vehicle that has crossed the stop line finishes clearing the junction.
	var busy := false
	for car in cars:
		if absf(car.x-TAXI_X) < 215: busy = true
	var north_stop := 645.0
	for pedestrian in group:
		if taxi_y >= north_stop and (not ns or busy or
				(absf(pedestrian.x-TAXI_X)<175 and pedestrian.y >= 310 and pedestrian.y <= SOUTH+24)):
			advance = minf(advance,taxi_y-north_stop)
		if absf(pedestrian.x-TAXI_X) <= 96 and pedestrian.y < taxi_y:
			advance = minf(advance,maxf(0,taxi_y-pedestrian.y-120))
	taxi_y -= advance
	if taxi_y < -251: taxi_y = 850
	for c in cars:
		var distance: float = c.speed*delta
		for crossing in JUNCTIONS:
			var waiting := absf(feet.x-crossing) <= 214 and in_road(feet.y)
			if absf(companion.x-crossing)<=214 and in_road(companion.y): waiting=true
			var taxi_inside: bool = crossing == TAXI_X and taxi_y < north_stop and taxi_y > 211
			var before: float = (crossing-c.x)*c.dir - 370.0
			if before >= 0 and (cycle >= 8 or waiting or taxi_inside):
				distance = minf(distance,before)
		# Keep separation between cars, including at the off-screen wrap.
		for other in cars:
			if other.dir != c.dir or other == c: continue
			var gap := fposmod((other.x-c.x)*c.dir,2.0*EDGE)
			distance = minf(distance,maxf(0,gap-290))
		for pedestrian in group:
			if pedestrian.y >= c.y-52 and pedestrian.y <= c.y+32:
				var ahead: float = (pedestrian.x-c.x)*c.dir
				if ahead > 0: distance = minf(distance,maxf(0,ahead-HALF_CAR-2))
		c.x = wrapf(c.x+c.dir*distance,-EDGE,EDGE)
	talk_left = maxf(0.0,talk_left-delta)
	if talk_left <= 0: talking = {}
	for npc in walkers:
		if is_same(npc,talking):
			var step := move_toward(float(npc.x),talk_x,delta*185.0)
			npc.phase += absf(step-npc.x)/9.0
			npc.x = step
			continue
		# Pause before entering a crosswalk if the northbound cab is passing.
		var curb: float = TAXI_X-npc.dir*132
		var ahead: float = (curb-npc.x)*npc.dir
		if ahead>=0 and ahead<=delta*npc.speed and absf(taxi_y-npc.y)<140:
			npc.x = curb
			npc.phase = 0.0
			continue
		var limit:=4370 if npc.y<0 else 2500
		npc.x = clampf(npc.x+npc.dir*npc.speed*delta,-2480,limit)
		if npc.y >= SOUTH and not npc.has("walkway"): npc.y = terrace_path(npc.x)
		if npc.x <= -2480: npc.dir = 1.0
		elif npc.x >= limit: npc.dir = -1.0
		npc.phase += delta*npc.speed/7.0
