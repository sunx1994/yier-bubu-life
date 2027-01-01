extends RefCounted
## Metres. X is right, positive Z is the front glass. The drawer is a hole
## in the floor, never a reward triggered by the trolley reaching a waypoint.
const DT := 1./120.
const R := .51
const TOP := 2.52
const LIMIT := Vector2(2.5,1.32)
const EXIT := Vector2(-2.26,.98)
const HOLE := .68
const OPEN := .8
const CLOSED := .34
const START := [Vector2(-1.47,-.73),Vector2(0.,.7),Vector2(1.63,-.58)]
var pos:Array[Vector3] = []
var vel:Array[Vector3] = []
var roll:Array[Vector3] = []
var rail := Vector2(0,-.9)
var speed := Vector2.ZERO
var swing := Vector2.ZERO
var sway := Vector2.ZERO
var height := TOP
var radius := OPEN
var phase := "aim"
var elapsed := 0.
var balance := 0.
var grip := -1
var received := -1
var slip := 0.
var lifted := false
var attempts := 0
var result := ""
var pickup := Vector2.ZERO
var offset := Vector2.ZERO
var accumulator := 0.

func _init() -> void:
	for at in START:
		pos.append(world(at,R))
		vel.append(Vector3.ZERO)
		roll.append(Vector3.ZERO)

static func flat(p:Vector3) -> Vector2:
	return Vector2(p.x,p.z)

static func world(p:Vector2,y:float) -> Vector3:
	return Vector3(p.x,y,p.y)

func axis() -> Vector2:
	return rail+swing

func finger(j:int) -> Vector2:
	return Vector2.from_angle(PI*.5+j*TAU/3.)

func nearest(want:int=-1) -> int:
	if want in [0,1,2] and pos[want].y>=0.: return want
	var best := 0
	for i in 3:
		if flat(pos[i]).distance_squared_to(axis())<flat(pos[best]).distance_squared_to(axis()): best=i
	return best

func change(to:String) -> void:
	phase = to
	elapsed = 0.

func drop() -> void:
	if phase!="aim": return
	result = ""
	lifted = false
	attempts += 1
	change("lower")

# Three tips under the equator form a moving support triangle. The smallest
# signed clearance to an edge controls how fast an eccentric load slides out.
func close_grip() -> void:
	var i := nearest()
	offset = flat(pos[i])-axis()
	balance = radius*.5
	for j in 3: balance = minf(balance,radius*.5+offset.dot(finger(j)))
	if balance>-.105 and offset.length()<.315 and pos[i].y<.75:
		grip = i
		slip = 0.
		lifted = true
	change("lift")

func trolley(input:Vector2) -> void:
	var prev := speed
	if phase=="carry":
		var t := elapsed/1.78
		var dest := pickup.lerp(EXIT,smoothstep(0.,1.,t))
		speed = (dest-rail)/DT
	else:
		var target := input.limit_length()*2.32 if phase=="aim" else Vector2.ZERO
		speed = speed.move_toward(target,DT*(13. if target==Vector2.ZERO else 10.))
	rail = (rail+speed*DT).clamp(-LIMIT,LIMIT)
	# Damped pendulum under the carriage, including acceleration and braking.
	sway -= (speed-prev)*.42
	sway -= (swing*70.+sway*6.4)*DT
	swing = (swing+sway*DT).limit_length(.23)

func bodies() -> void:
	for i in 3:
		if i==grip:
			var stress := (speed+sway).length()*.012
			slip += maxf(0.,.095-balance+stress)*DT*5.8
			var fall := offset.normalized()*slip*.27
			var goal := world(axis()+offset+fall,height+.27-.18*slip)
			vel[i] += ((goal-pos[i])*400.-vel[i]*29.-Vector3.UP*12.)*DT
			if slip>=1. or pos[i].distance_to(goal)>.57: grip = -1
		else:
			vel[i].y -= 12.*DT
		pos[i] += vel[i]*DT
		if phase in ["lower","close"] and pos[i].y>=0.:
			for j in 3:
				var d := pos[i]-world(axis()+finger(j)*radius,height)
				var penetration := R+.044-d.length()
				if penetration<=0.: continue
				var normal := d.normalized()
				# Soft stuffing compresses near the centre. A prong on the
				# outside pushes a missed toy away along the bed.
				if flat(pos[i]).distance_to(axis())>.30:
					vel[i] += normal*penetration*101.*DT
		for j in i:
			var delta := pos[i]-pos[j]
			if delta.length()>=2.*R: continue
			var normal := delta.normalized()
			var push := normal*(2.*R-delta.length())*.5
			pos[i] += push
			pos[j] -= push
			var impulse := normal*minf(0.,(vel[i]-vel[j]).dot(normal))*.61
			vel[i] -= impulse
			vel[j] += impulse
		var xz := flat(pos[i])
		var wall := xz.clamp(-LIMIT,LIMIT)
		if wall.x!=xz.x: vel[i].x *= -.26
		if wall.y!=xz.y: vel[i].z *= -.26
		pos[i].x = wall.x
		pos[i].z = wall.y
		if pos[i].y<R and wall.distance_to(EXIT)>=HOLE:
			pos[i].y = R
			vel[i].y = maxf(0.,-vel[i].y*.18)
			vel[i].x *= .95
			vel[i].z *= .95
			roll[i] += Vector3(vel[i].z,0,-vel[i].x)*DT/R
		if pos[i].y<-.44 and received<0:
			received=i
			grip = -1
			change("won")
			return

func advance(delta:float,input:Vector2) -> void:
	accumulator += minf(.25,delta)
	while accumulator+1e-9>=DT and phase!="won":
		accumulator -= DT
		elapsed += DT
		trolley(input)
		match phase:
			"lower":
				height = move_toward(height,.22,2.4*DT)
				if height<=.22: change("close")
			"close":
				radius = move_toward(radius,CLOSED,DT*.95)
				if radius<=CLOSED: close_grip()
			"lift":
				height = move_toward(height,TOP,1.79*DT)
				if height>=TOP:
					pickup = rail
					change("carry" if grip>=0 else "release")
			"carry":
				if elapsed>=1.78: change("release")
			"release":
				radius = move_toward(radius,OPEN,DT*1.45)
				if radius>.48: grip = -1
				if elapsed>1.15:
					result = "滑掉了！等爪子停稳再来。" if lifted else "差一点，换个角度看看。"
					change("aim")
		bodies()
