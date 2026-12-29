extends RefCounted
## A short, optional loop from the office. Coordinates are in the bridge's world.
const Route = preload("res://scripts/morning/ride/route.gd")
const START := 16.
const END := 35.9
const SEAT := Vector3(-15.2,.86,34.76)
const FLOOR_Y := .25
const JOIN := 2.11
const APART := 2.94
const WALK := 1.95
var z := START
var lane := 0.
var center := Vector3(-10.55,FLOOR_Y,START)
var yaw := 0.
var hand := false
var reach := 0.
var together := 0.
var guide := false
var speed := 0.
var side := 0.
var clock := 0.
var resting := false
var sit := 0.
var approach := 0.
var talk := -1
var line_time := 0.
var angle := 0.
var zoom := 0.
var wide := false
var photo := false
var pose := 0
var flash := 0.
var notice := ""
var notice_time := 0.
var metres := 0.

func near_seat() -> bool:
	return z>=END-.24

func switching() -> bool:
	return (hand and reach<1.) or (not hand and reach>0.) or (resting and sit<1.) or (not resting and approach>0.)

func tell(line:String) -> void:
	notice = line
	notice_time = 2.5

func toggle() -> void:
	if photo or switching(): return
	hand = not hand
	notice_time = 0.

func action() -> String:
	if photo: return "walk_snap"
	if resting: return "walk_talk"
	if guide: return "walk_stop"
	if near_seat(): return "walk_sit"
	return "walk_go"

func command(id:String) -> void:
	if photo:
		match id:
			"walk_pose": pose = (pose+1)%3
			"walk_photo":
				photo = false
				pose = 0
				angle = 0.
				zoom = 0.
		return
	match id:
		"walk_hand": toggle()
		"walk_go":
			if not resting and approach<=0. and not near_seat(): guide = true
		"walk_stop": guide = false
		"walk_view": wide = not wide
		"walk_photo":
			if switching(): return
			photo = true
			guide = false
			speed = 0.
			side = 0.
			line_time = 0.
			notice_time = 0.
		"walk_sit":
			if near_seat() and not switching() and not resting:
				resting = true
				guide = false
		"walk_up":
			if sit>=1.:
				resting = false
				line_time = 0.
		"walk_talk":
			if sit>=1.:
				talk += 1
				line_time = 4.2

func gap() -> float:
	return lerpf(APART,JOIN,smoothstep(0.,.77,reach))

func _point() -> Vector3:
	var u := (z-START)/(END-START)
	# Taper the two-body corridor between the bench arm and the planters.
	# Reserve enough room to let go even at the outermost steering position.
	var bend := -10.55+.69*sin(TAU*u)+lane*.69
	var x := lerpf(bend,-10.03+lane*.34,smoothstep(28.,33.1,z))
	return Vector3(x,FLOOR_Y,z)

func tick(c,dt:float,input:Vector2) -> void:
	flash = maxf(0.,flash-dt)
	notice_time = maxf(0.,notice_time-dt)
	if photo: return
	clock += dt
	line_time = maxf(0.,line_time-dt)
	reach = move_toward(reach,1. if hand else 0.,dt*1.08)
	together = smoothstep(.32,1.,reach)
	var old := center
	var on_deck := not resting and approach==0.
	if resting or approach>0.:
		# Move in front of the seat first, then ease backwards onto the cushion.
		speed = 0.
		side = 0.
		if resting:
			approach = move_toward(approach,1.,dt*.46)
			if approach==1.: sit = move_toward(sit,1.,dt*1.05)
		else:
			sit = move_toward(sit,0.,dt*1.05)
			if sit==0.: approach = move_toward(approach,0.,dt*.46)
		center = _point().lerp(Vector3(SEAT.x,FLOOR_Y,END),smoothstep(0.,1.,approach))
		center.z = lerpf(center.z,SEAT.z,smoothstep(0.,1.,sit))
		yaw = -.48*sin(PI*approach)
	else:
		if input!=Vector2.ZERO: guide = false
		var target := WALK if guide else -input.y*WALK
		if guide: target = minf(target,sqrt(2.*5.*maxf(0.,END-z)))
		speed = move_toward(speed,target,dt*6.)
		side = move_toward(side,input.x*1.12,dt*5.)
		lane = clampf(lane+side*dt,-.65,.65)
		if guide: lane = move_toward(lane,0.,dt*.75)
		z = clampf(z+speed*dt,START,END)
		if z>=END or (guide and END-z<.02):
			z = END
			guide = false
			speed = minf(speed,0.)
		if z==START: speed = maxf(speed,0.)
		center = _point()
		var turn := clampf((center.x-old.x)/maxf(dt,.001)*.52,-.47,.47)
		yaw = lerpf(yaw,turn,1.-exp(-dt*5.))
	# Use the existing travel accumulator once. Bubu pays her own effort only.
	if not on_deck: return
	var amount := center.distance_to(old)
	metres += amount
	c.life.travel(amount*Route.SCALE,false)
	c.shift.distance += amount*Route.SCALE
	while c.shift.distance>=230.:
		c.shift.distance -= 230.
		for i in 2: c.breakfast.needs[i] = maxi(0,c.breakfast.needs[i]-1)

func key(code:Key) -> String:
	match code:
		KEY_E,KEY_ENTER,KEY_KP_ENTER: return action()
		KEY_H: return "walk_hand"
		KEY_C: return "walk_photo"
		KEY_G: return "walk_pose"
		KEY_V: return "walk_view"
		KEY_K: return "walk_back"
		KEY_ESCAPE:
			if photo: return "walk_photo"
			return "walk_stop" if guide else "walk_back"
		KEY_F2,KEY_F3,KEY_TAB,KEY_P: tell("回到街上再使用手机或双熊档。")
	return ""

func frame(event:InputEvent) -> void:
	if event is InputEventMouseMotion and event.button_mask&(MOUSE_BUTTON_MASK_LEFT|MOUSE_BUTTON_MASK_RIGHT):
		angle = clampf(angle-event.relative.x*.004,-.54,.82)
	if event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_WHEEL_UP: zoom = maxf(-.72,zoom-.24)
		if event.button_index==MOUSE_BUTTON_WHEEL_DOWN: zoom = minf(2.,zoom+.24)
