extends RefCounted
## World pixels, independent of the scrolling camera. y is the wheel contact line.
const JUNCTIONS := [-1280.0, 1280.0]
const ZEBRAS := [-1452.0,-1108.0,1108.0,1452.0]
const NORTH := 340.0
const SOUTH := 496.0
const TAXI_X := 1280.0
const SIDE_SIZE := Vector2(280,140)
const UP_SIZE := Vector2(140,224)
const EDGE := 2740.0
const FOOT_ROOM := 28.0
const HALF_CAR := SIDE_SIZE.x * 0.47 + FOOT_ROOM
const TALK_RANGE := 86.0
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
		walkers.append({"x":-2300.0+i*640.0, "y":321.0 if i%2==0 else 508.0,
			"dir":1.0 if i%2==0 else -1.0, "speed":40.0+(i%3)*11.0,
			"kind":i%3, "phase":i*0.8, "pet":0 if i%4==0 else 1 if i%4==1 else 2})

func nearest_walker(p: Vector2) -> Dictionary:
	var best := {}
	var best_d := TALK_RANGE
	for npc in walkers:
		var gap := Vector2(npc.x, npc.y).distance_to(p)
		if gap < best_d:
			best_d = gap
			best = npc
	return best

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
	if upright().has_point(p): return true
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

func tick(delta: float, time: float, feet: Vector2) -> void:
	var cycle := fmod(time,18.0)
	var ns := cycle >= 10 and cycle < 16
	var advance := 183.0 * delta
	# A vehicle that has crossed the stop line finishes clearing the junction.
	var busy := false
	for car in cars:
		if absf(car.x-TAXI_X) < 215: busy = true
	var north_stop := 645.0
	if taxi_y >= north_stop and (not ns or busy or
			(absf(feet.x-TAXI_X)<175 and feet.y <= SOUTH+24)):
		advance = minf(advance,taxi_y-north_stop)
	if absf(feet.x-TAXI_X) <= 96 and feet.y < taxi_y:
		advance = minf(advance,maxf(0,taxi_y-feet.y-120))
	taxi_y -= advance
	if taxi_y < -124: taxi_y = 850
	for c in cars:
		var distance: float = c.speed*delta
		for crossing in JUNCTIONS:
			var waiting := absf(feet.x-crossing) <= 214 and feet.y >= 320 and feet.y <= 520
			var taxi_inside: bool = crossing == TAXI_X and taxi_y < north_stop and taxi_y > 211
			var before: float = (crossing-c.x)*c.dir - 370.0
			if before >= 0 and (cycle >= 8 or waiting or taxi_inside):
				distance = minf(distance,before)
		# Keep separation between cars, including at the off-screen wrap.
		for other in cars:
			if other.dir != c.dir or other == c: continue
			var gap := fposmod((other.x-c.x)*c.dir,2.0*EDGE)
			distance = minf(distance,maxf(0,gap-290))
		if feet.y >= c.y-52 and feet.y <= c.y+32:
			var ahead: float = (feet.x-c.x)*c.dir
			if ahead > 0: distance = minf(distance,maxf(0,ahead-HALF_CAR-2))
		c.x = wrapf(c.x+c.dir*distance,-EDGE,EDGE)
	for npc in walkers:
		npc.x = clampf(npc.x+npc.dir*npc.speed*delta,-2480,2500)
		if npc.x <= -2480: npc.dir = 1.0
		elif npc.x >= 2500: npc.dir = -1.0
		npc.phase += delta*npc.speed/7.0
