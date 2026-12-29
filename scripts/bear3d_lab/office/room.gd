extends Node3D
## A camera and a presentation of HQ. The game keeps room_pos and owns time.
const Floor = preload("res://scripts/bear3d_lab/office/floor.gd")
const Actor = preload("res://scripts/bear3d_lab/actor.gd")
var suite := Floor.new()
var cam := Camera3D.new()
var player := Actor.new("yier")
var overview := false
var yaw := 0.
var pitch := 0.76
var zoom := 1.
var dragging := false
var focus := Vector3.ZERO
var gait := 0.
var previous := Vector2.ZERO

func _ready() -> void:
	add_child(suite)
	suite.furnish()
	add_child(player)
	player.apply_light_response(0.045,0.14,0.9,0.5)
	add_child(cam)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("34576a")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("fff4e5")
	env.ambient_light_energy = 0.32
	cam.environment = env
	cam.far = 130.

func outfit(c) -> void:
	var source = c.district.yier
	player.set_outfit(source.slot_on("Top"))
	player.set_slot("Pack",source.slot_on("Pack"))
	player.set_stars(source.stars_on)

func enter(c) -> void:
	show()
	cam.current = true
	outfit(c)
	previous = c.room_pos
	focus = Floor.world(previous,1.13)
	sync(c,0.)

func sync(c,delta: float) -> void:
	suite.sync_staff(c)
	var diff: Vector2 = c.room_pos-previous
	previous = c.room_pos
	var feet := Floor.world(previous)
	player.position = feet
	var typing: bool = c.animation in ["work","bonus"] and c.timer>0.
	suite.chair.visible = typing
	if typing:
		suite.chair.position = feet+Vector3(0,0,2.12)
		if player.pose_name!="sit": player.set_pose("sit")
		player.seat_to(suite.chair.position+Vector3.UP*0.84,0.)
		var tap := 6.*sin(c.timer*15.)
		player.bear.rotate_joint("ArmL",Vector3(-54+tap,-19,8))
		player.bear.rotate_joint("ArmR",Vector3(-54-tap,19,-8))
	elif diff.length()>0.0001 and delta>0:
		player.rotation.y = atan2(diff.x,diff.y)
		gait += diff.length()*Floor.SCALE*3.2
		player.set_walk_pose(gait,1.)
	else:
		var pose := "hello" if c.animation in ["chat","team","meeting","assist"] else "rest"
		if player.pose_name!=pose: player.set_pose(pose)
	focus = focus.lerp(feet+Vector3.UP*1.13,1.-exp(-10.*delta))
	camera_pose()

func camera_pose() -> void:
	var center := Floor.world(Vector2(10,5)) if overview else focus
	var angle := 1.0 if overview else pitch
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL if overview else Camera3D.PROJECTION_PERSPECTIVE
	cam.size = 37.
	cam.fov = 47.
	var boom := Vector3(0,sin(angle),cos(angle)).rotated(Vector3.UP,0. if overview else yaw)
	cam.position = center+boom*(57. if overview else 17.*zoom)
	cam.look_at(center)
	for panel in suite.partitions:
		var x: float = panel.position.x
		panel.visible = not overview and (cam.position.x-x)*(center.x-x)>0 and absf(center.x-x)>1.6

func floor_at(screen: Vector2) -> Vector2:
	var at = Plane(Vector3.UP,0.).intersects_ray(cam.project_ray_origin(screen),cam.project_ray_normal(screen))
	if at==null: return Vector2.INF
	return Vector2(at.x,at.z)/Floor.SCALE

func mouse_event(e: InputEventMouse) -> void:
	if e is InputEventMouseButton:
		if e.button_index==MOUSE_BUTTON_RIGHT: dragging = e.pressed
		elif e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			zoom = clampf(zoom+(0.08 if e.button_index==MOUSE_BUTTON_WHEEL_DOWN else -0.08),0.68,1.45)
	elif e is InputEventMouseMotion and dragging and not overview:
		yaw = wrapf(yaw-e.relative.x*0.008,-PI,PI)
		pitch = clampf(pitch+e.relative.y*0.006,0.48,1.24)
	camera_pose()
