extends Node3D
## Indoor coordinates never replace street or flat feet. Only the presentation
## (bear poses, door angle, camera and which paw) is local to the kitchen.
const Interior = preload("res://scripts/bear3d_lab/kitchen/interior.gd")
const Actor = preload("res://scripts/bear3d_lab/actor.gd")
const Navigation = preload("res://scripts/bear3d_lab/city_navigation.gd")
const NAMES := ["一二","布布"]
const SPAWN := [Vector3(-3.58,0,1.75),Vector3(0.15,0,1.75)]
const STATIONS := {
	"fridge":Vector3(-4.52,0,-0.10),
	"prep":Vector3(-1.42,0,-1.23),
	"stove":Vector3(1.48,0,-1.23),
	"table":Vector3(1.84,0,1.78)
}
const REACH := 1.34
const RADIUS := 0.78
const GAP := 2.24
const VIEWS := ["全景","跟随","俯视"]
var interior := Interior.new()
var cam := Camera3D.new()
var actors: Array[Actor] = []
var nav: Navigation
var lead := 0
var holder := -1
var view := 0
var yaw := 0.0
var pitch := 0.52
var zoom := 1.0
var drag := false
var focus := Vector3.ZERO
var gait := 0.0
var busy := 0.0
var hint := ""
var hint_time := 0.0
var flight := 0.0
var origin := Vector3.ZERO

func _ready() -> void:
	add_child(interior)
	interior.build()
	var bounds := Vector3(Interior.WIDTH-0.62,5,Interior.DEPTH)
	nav = Navigation.new(AABB(Vector3(-bounds.x/2,0,-bounds.z/2),bounds),interior.solids,[])
	for id in ["yier","bubu"]:
		var actor := Actor.new(id)
		add_child(actor)
		actor.apply_light_response(0.045,0.14,0.90,0.50)
		actors.append(actor)
	add_child(cam)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("325a70")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("fff3e3")
	env.ambient_light_energy = 0.34
	cam.environment = env
	cam.near = 0.05
	cam.far = 60.0

func wardrobe(s) -> void:
	for i in 2:
		var source = s.yier if i==0 else s.bubu
		actors[i].set_outfit(source.slot_on("Top"))
		actors[i].set_slot("Pack",source.slot_on("Pack"))
		actors[i].set_stars(source.stars_on)

func enter(c) -> void:
	visible = true
	cam.current = true
	wardrobe(c.district)
	var evening: bool = c.life.minutes>=18*60 or c.life.minutes<6*60
	interior.set_evening(evening)
	cam.environment.background_color = Color("213650" if evening else "325a70")
	cam.environment.ambient_light_energy = 0.22 if evening else 0.34
	var data: Dictionary = c.life.flags.get("kitchen8",{})
	lead = data.get("lead",0)
	view = data.get("view",0)
	var lens: Vector3 = data.get("lens",Vector3(0,0.52,1))
	yaw = lens.x
	pitch = lens.y
	zoom = lens.z
	for i in 2:
		var a := actors[i]
		a.position = data.get("p"+str(i),SPAWN[i])
		a.rotation.y = data.get("r"+str(i),0.0)
		a.set_pose("rest")
	# A layout change may leave old feet inside new furniture.
	if not valid_pair(actors[0].position,actors[1].position):
		for i in 2: actors[i].position = SPAWN[i]
	holder = maxi(0,data.get("holder",0)) if c.flat.ingredient(c.life)=="hand" else -1
	c.flat.door_open = data.get("door",c.flat.door_open)
	interior.doors = float(c.flat.door_open)
	drag = false
	busy = 0
	flight = 0
	hint_time = 0
	focus = actors[lead].position
	advance(c,0,Vector3.ZERO)

func valid_pair(a: Vector3,b: Vector3) -> bool:
	return a.distance_to(b) >= GAP-0.001 and nav.project(a,RADIUS).is_equal_approx(a) and nav.project(b,RADIUS).is_equal_approx(b)

func remember(c) -> void:
	var data := {"lead":lead,"holder":holder,"door":c.flat.door_open,"view":view,"lens":Vector3(yaw,pitch,zoom)}
	for i in 2:
		data["p"+str(i)] = actors[i].position
		data["r"+str(i)] = actors[i].rotation.y
	c.life.flags.kitchen8 = data

func say(line: String) -> void:
	hint = line
	hint_time = 1.6

func nearest() -> String:
	var best := REACH
	var station := ""
	for id in STATIONS:
		var distance := actors[lead].position.distance_to(STATIONS[id])
		if distance < best:
			best = distance
			station = id
	return station

func can_pass() -> bool:
	return holder==lead and actors[0].position.distance_to(actors[1].position) <= GAP+0.68

func _animate_item() -> void:
	origin = interior.egg.position
	flight = 0.39
	busy = 0.43

func hand_over(c) -> void:
	if busy>0 or not can_pass() or c.flat.ingredient(c.life)!="hand": return
	_animate_item()
	holder = 1-lead
	for i in 2:
		var diff := actors[1-i].position-actors[i].position
		actors[i].rotation.y = atan2(diff.x,diff.z)
	say("鸡蛋交给了"+NAMES[holder]+"，Tab 换人")
	c.play_cue("tap")

func use(c) -> void:
	if busy>0: return
	var id := nearest()
	var item: String = c.flat.ingredient(c.life)
	if id=="": return
	if item=="hand" and holder!=lead:
		say(NAMES[holder]+"正拿着鸡蛋，换人后靠近按 G 递过去")
		return
	if not c.flat.hungry(c.life) and id!="fridge":
		say("这顿已经吃过啦")
		return
	var a := actors[lead]
	a.rotation.y = PI/2 if id=="table" else PI
	match id:
		"fridge":
			if item=="plate":
				say("面已经做好了，去餐桌吧")
				return
			c.flat.use(c,"fridge")
			busy = 0.42
		"prep":
			if item not in ["hand","board"]:
				say("先到冰箱拿鸡蛋" if item=="fridge" else "煎蛋面在餐桌上")
				return
			c.flat.use(c,"prep")
		"stove":
			if item!="board":
				say("先把鸡蛋放上砧板")
				return
			c.commit("stove")
			say("煎蛋面出锅了，去餐桌吧")
			busy = 0.65
		"table":
			if item!="plate":
				say("去灶台做好煎蛋面再来吧")
				return
			c.commit("breakfast" if c.life.place=="home" else "cook")
			say("吃饱啦！按 K 回家")
			busy = 0.55
	var next: String = c.flat.ingredient(c.life)
	if item!=next:
		holder = lead if next=="hand" else -1
		if "hand" in [item,next]: _animate_item()
	if id in ["table","stove"]: c.play_cue("done")

func _move(motion: Vector3) -> void:
	var a := actors[lead]
	var other := actors[1-lead].position
	var count := maxi(1,ceili(motion.length()/0.06))
	for i in count:
		var goal := nav.slide(a.position,a.position+motion/count,RADIUS)
		if other.distance_squared_to(goal)<GAP*GAP:
			# If the partner blocks the path, keep the tangent only, then
			# sweep again so sliding cannot push us through a cupboard.
			var tangent := (goal-a.position).slide((a.position-other).normalized())
			goal = nav.slide(a.position,a.position+tangent,RADIUS)
			if other.distance_to(goal)<GAP-0.0001: break
		a.position = goal

func advance(c, delta: float, direction: Vector3, running := false) -> void:
	hint_time = maxf(0,hint_time-delta)
	busy = maxf(0,busy-delta)
	var active := actors[lead]
	var from := active.position
	if busy<=0 and not direction.is_zero_approx():
		var motion := direction.normalized().rotated(Vector3.UP,yaw)
		active.rotation.y = lerp_angle(active.rotation.y,atan2(motion.x,motion.z),1.0-exp(-16*delta))
		_move(motion*delta*(4.65 if running else 2.9))
	var traveled := active.position.distance_to(from)
	gait += traveled*5.6
	for i in 2:
		var actor := actors[i]
		if i==lead and traveled>0.0001:
			actor.set_walk_pose(gait,1.0)
		elif actor.pose_name!="rest" and actor.pose_name!="holding":
			actor.set_pose("rest")
		if i==holder or (i==lead and busy>0):
			actor.pose_name = "holding" if actor.pose_name!="walk" else "walk"
			actor.bear.rotate_joint("ArmL",Vector3(-49,-23,8))
			actor.bear.rig.force_update_all_bone_transforms()
		elif actor.pose_name=="holding":
			actor.set_pose("rest")
	var item: String = c.flat.ingredient(c.life)
	_camera(delta)
	interior.animate(delta,c.flat.door_open,cam.position)
	interior.egg.visible = item in ["fridge","hand","board"]
	interior.supper.visible = item=="plate"
	var end := Vector3(-4.86,1.925,-2.86)
	if item=="board": end = Vector3(-1.42,1.78,-2.98)
	if holder>=0:
		var bearer := actors[holder]
		end = bearer.bear.anchor("GripL").origin + bearer.basis*Vector3(0.08,0.06,0.12)
	flight = maxf(0,flight-delta)
	var f := 1.0-flight/0.39
	interior.egg.position = origin.lerp(end,smoothstep(0,1,f))+Vector3.UP*0.38*sin(f*PI)

func mouse_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
			drag = event.pressed
		elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			zoom = clampf(zoom+(0.08 if event.button_index==MOUSE_BUTTON_WHEEL_DOWN else -0.08),0.75,1.28)
	elif event is InputEventMouseMotion and drag:
		yaw = wrapf(yaw-event.relative.x*0.006,-PI,PI)
		pitch = clampf(pitch+event.relative.y*0.005,0.30,1.12)

func _camera(delta: float) -> void:
	focus = focus.lerp(actors[lead].position,1-exp(-7*delta))
	var center := Vector3(0,1.62,0)
	var tilt := pitch
	var dist := 14.6
	if view==1:
		center = focus+Vector3.UP*1.22
		dist = 7.0
	elif view==2:
		tilt = 1.13
		dist = 15
		center.y = 0.6
	# When looking through the tall appliances, raise the cutaway view.
	if cos(yaw)<-0.2: tilt = maxf(tilt,1.02)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL if view==2 else Camera3D.PROJECTION_PERSPECTIVE
	cam.size = 10.5*zoom
	cam.fov = 46
	cam.position = center + Vector3(0,sin(tilt),cos(tilt)).rotated(Vector3.UP,yaw)*dist*zoom
	cam.look_at(center)
