extends Node3D
const Floor = preload("res://scripts/bear3d_lab/retail/floor.gd")
const Actor = preload("res://scripts/bear3d_lab/actor.gd")
const Follower = preload("res://scripts/companion.gd")
var cam := Camera3D.new()
var player := Actor.new("yier")
var partner := Actor.new("bubu")
var trail := Follower.new()
var venue := ""
var suite: Floor
var guests: Array[Node3D] = []
var carried: Node3D
var hat: Node3D
var scarf: Node3D
var overview := true
var dragging := false
var yaw := 0.
var pitch := 0.74
var zoom := 1.
var focus := Vector3.ZERO
var previous := Vector2.ZERO
var stride := 0.
var clothes := []

func _ready() -> void:
	for actor in [player,partner]:
		add_child(actor)
		actor.apply_light_response(0.045,0.14,0.90,0.50)
	add_child(cam)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("294859")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("fff5e9")
	env.ambient_light_energy = 0.31
	cam.environment = env
	cam.far = 110.
	var key := DirectionalLight3D.new()
	add_child(key)
	key.rotation_degrees = Vector3(-52,-32,0)
	key.light_energy = 0.245
	key.light_color = Color("fff3db")
	key.shadow_enabled = true
	key.directional_shadow_max_distance = 60
	var fill := DirectionalLight3D.new()
	add_child(fill)
	fill.rotation_degrees = Vector3(-25,144,0)
	fill.light_energy = 0.145

func enter(c,id: String) -> void:
	show()
	cam.current = true
	dragging = false
	if venue!=id:
		if suite:
			suite.hide()
			suite.queue_free()
		venue = id
		suite = Floor.new()
		add_child(suite)
		suite.build_venue(c,id)
		if not carried:
			carried = suite.group(self,Vector3.ZERO)
			suite.display_item(carried,Vector3.ZERO,true,0)
			carried.scale = Vector3.ONE*0.6
			hat = suite.group(self,Vector3.ZERO)
			suite.display_item(hat,Vector3.ZERO,false,1)
			hat.scale = Vector3.ONE*0.72
			scarf = suite.group(player,Vector3(0,1.12,0))
			suite.oval(scarf,Vector3.ZERO,Vector3(1.54,0.4,1.5),Floor.BRASS)
			suite.box(scarf,Vector3(0.31,-0.24,0.65),Vector3(0.32,0.71,0.19),Floor.BRASS,0.06)
	previous = c.room_pos
	focus = Floor.world(previous,1.28)
	trail.grid = c.navigator().grid
	trail.reset(Vector2(trail.nearest(previous+Vector2(-1.25,0)))/trail.GRID)
	sync(c,0.)

func _outfit(c) -> void:
	var a = c.district.yier
	var b = c.district.bubu
	var now := [a.slot_on("Top"),a.slot_on("Pack"),b.slot_on("Top"),b.slot_on("Pack"),b.stars_on]
	if clothes==now: return
	clothes = now
	for i in 2:
		var actor := player if i==0 else partner
		actor.set_outfit(now[2*i])
		actor.set_slot("Pack",now[2*i+1])
	partner.set_stars(now[4])

func sync(c,dt: float) -> void:
	_outfit(c)
	var l = c.life
	var moved: Vector2 = c.room_pos-previous
	previous = c.room_pos
	var feet := Floor.world(previous)
	player.position = feet
	var seated: bool = c.animation in ["meal","discuss"] and suite.chair!=null
	var paid: int = l.flags.get("paid_cafe",-1) if venue=="cafe" else -1
	if seated:
		if player.pose_name!="sit": player.set_pose("sit")
		player.seat_to(suite.chair.position+Vector3.UP*0.85,PI/2)
	elif moved.length()>0.0001:
		player.rotation.y = atan2(moved.x,moved.y)
		stride += moved.length()*8.
		player.set_walk_pose(stride,1.)
	elif player.pose_name!="rest":
		player.set_pose("rest")
	if suite.order:
		suite.order.visible = seated and paid>=0
		for sample in suite.order.get_children(): sample.visible = sample.get_index()==paid
	carried.visible = paid==0 and not seated
	if carried.visible:
		player.bear.rotate_joint("ArmL",Vector3(-47,-18,8))
		player.bear.rig.force_update_all_bone_transforms()
		carried.position = player.bear.anchor("GripL").origin+player.basis*Vector3(0.05,0,0.24)
	hat.visible = l.hat
	if hat.visible: hat.position = player.bear.anchor("HatAnchor").origin-Vector3.UP*0.13
	scarf.visible = l.scarf
	# A second path cursor never advances time or mutates either street position.
	partner.visible = c.district.day_state.together
	if partner.visible:
		var old := trail.feet
		if dt>0 and l.panel=="": trail.follow_room(c,minf(dt,0.1),Vector2.INF)
		partner.position = Floor.world(trail.feet)
		if trail.feet.distance_to(old)>0.001:
			partner.rotation.y = atan2(trail.feet.x-old.x,trail.feet.y-old.y)
			partner.set_walk_pose(trail.phase*TAU/5.,1.)
		elif partner.pose_name!="rest": partner.set_pose("rest")
	_population(c)
	if suite.atrium: suite.atrium.animate(self,c.elapsed)
	focus = focus.lerp(feet+Vector3.UP*1.28,1.-exp(-10.*dt))
	camera_pose()

func _guest(index: int,at: Vector2,tint: String) -> void:
	if index>=guests.size():
		var guest := suite.group(self,Vector3.ZERO)
		guests.append(guest)
		suite.oval(guest,Vector3(0,0.72,0),Vector3(1.29,1.44,1.11),tint)
		suite.box(guest,Vector3(0,1.74,0),Vector3(1.62,1.28,1.25),"dca571",0.56)
		for side in [-1.,1.]:
			suite.oval(guest,Vector3(0.54*side,2.29,0),Vector3.ONE*0.47,"ad7348")
			suite.oval(guest,Vector3(0.31*side,1.66,0.61),Vector3.ONE*0.14,"34232a")
	var npc := guests[index]
	npc.visible = true
	npc.position = Floor.world(at)

func _population(c) -> void:
	var count := 0
	var pal = c.store.pal
	if pal.who(c.life)>=0:
		_guest(count,pal.feet,Floor.BRASS)
		count += 1
	elif c.life.place=="mall" and c.DateMeet.visible(c):
		_guest(count,c.DateMeet.MALL_MEET,Floor.BRASS)
		count += 1
	var hall: bool = c.life.place=="mall"
	var crowd = c.mall.guests if hall else c.store.crowd
	if suite.atrium: suite.atrium.people.sync(c)
	for p in ([] if suite.atrium else crowd.patrons):
		if hall and c.mall.Flow.opacity(p)<0.2: continue
		var at: Vector2 = c.mall.Flow.pose(p) if hall else crowd.dining.guest_position(c.store,p)
		_guest(count,at,[Floor.AQUA,Floor.ROSE,"718ccd"][count%3])
		count += 1
	for i in range(count,guests.size()): guests[i].hide()

func camera_pose() -> void:
	cam.far = 180. if suite.atrium else 110.
	if overview and suite.atrium:
		suite.atrium.pose(cam)
		return
	var center := Floor.world(Vector2(10,5.35),0.6) if overview else focus
	var angle := 0.81 if overview else pitch
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL if overview else Camera3D.PROJECTION_PERSPECTIVE
	cam.size = 35.5
	cam.fov = 47.
	var boom := Vector3(0,sin(angle),cos(angle)).rotated(Vector3.UP,0. if overview else yaw)
	cam.position = center+boom*(56. if overview else 17.*zoom)
	cam.look_at(center)

func floor_at(screen: Vector2) -> Vector2:
	var at = Plane(Vector3.UP,0.).intersects_ray(cam.project_ray_origin(screen),cam.project_ray_normal(screen))
	if at==null: return Vector2.INF
	return Vector2(at.x,at.z)/Floor.SCALE

func mouse_event(e: InputEventMouse) -> void:
	if overview and suite.atrium:
		suite.atrium.mouse(self,e)
		return
	if e is InputEventMouseButton:
		if e.button_index==MOUSE_BUTTON_RIGHT: dragging = e.pressed
		elif e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			zoom = clampf(zoom+(0.08 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -0.08),0.68,1.45)
	elif e is InputEventMouseMotion and dragging and not overview:
		yaw = wrapf(yaw-e.relative.x*0.008,-PI,PI)
		pitch = clampf(pitch+e.relative.y*0.006,0.48,1.24)
	camera_pose()
