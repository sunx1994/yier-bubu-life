extends Node
## Core phase 02.a movement state. The active bear is player controlled and
## the other bear follows with stable spacing. No original 2D state is read.

const Actor = preload("res://scripts/bear3d_lab/actor.gd")

var yier: Actor
var bubu: Actor
var camera
var world
var lead_id := "yier"
var walk_speed := 2.15
var run_speed := 3.60
var follow_speed := 2.55
var follow_distance := 1.75
var follow_side := 0.92
var _use_waypoints := false
var _partner_phase := 0.0
var companion_mode := "follow"
var locomotion_phase := 0.0
var locomotion_amount := 0.0
var state := "idle"

func setup(first: Actor, second: Actor, next_camera, next_world) -> void:
	yier = first
	bubu = second
	camera = next_camera
	world = next_world
	_use_waypoints = world != null and world.has_method("follow_waypoint")
	lead_id = "yier"
	state = "idle"
	companion_mode = "follow"

func set_companion_mode(next_mode: String) -> void:
	companion_mode = next_mode if next_mode in ["follow", "handhold", "hug"] else "follow"

func companion_target() -> Vector3:
	var leader := lead()
	var forward := Vector3(sin(leader.rotation.y), 0.0, cos(leader.rotation.y)).normalized()
	var side := Vector3(forward.z, 0.0, -forward.x)
	if companion_mode == "handhold":
		var sign := 1.0 if leader.actor_id == "yier" else -1.0
		return leader.global_position + side * 1.12 * sign
	# Stay on the nearer side when turning or switching bears. A fixed
	# left-hand slot would shift the pair out of the bridge lane on Tab.
	if _use_waypoints and side.dot(partner().global_position - leader.global_position) < 0.0:
		side = -side
	return leader.global_position - forward * follow_distance + side * follow_side

func lead() -> Actor:
	return yier if lead_id == "yier" else bubu

func partner() -> Actor:
	return bubu if lead_id == "yier" else yier

func switch_lead() -> void:
	lead_id = "bubu" if lead_id == "yier" else "yier"
	state = "idle"
	lead().set_pose("rest")
	partner().set_pose("rest")
	if camera:
		camera.set_target(lead())

func step(input_vector: Vector2, delta: float, running := false) -> void:
	if not is_instance_valid(lead()) or not is_instance_valid(partner()):
		return
	if companion_mode == "hug":
		return
	var input := input_vector
	if input.length() > 1.0:
		input = input.normalized()
	var direction := Vector3.ZERO
	if camera:
		direction = camera.right_flat() * input.x + camera.forward_flat() * input.y
	if direction.length_squared() > 0.0001:
		direction = direction.normalized()
		var speed := run_speed if running else walk_speed
		var actor := lead()
		var next := actor.global_position + direction * speed * delta
		if world:
			next = world.resolve_actor_motion(actor.global_position, next)
		actor.global_position = next
		var target_yaw := atan2(direction.x, direction.z)
		actor.rotation.y = lerp_angle(actor.rotation.y, target_yaw, 1.0 - exp(-delta * 14.0))
		locomotion_phase += delta * (10.0 if running else 7.2)
		locomotion_amount = lerpf(locomotion_amount, 1.0, 1.0 - exp(-delta * 12.0))
		state = "run" if running else "walk"
		actor.set_walk_pose(locomotion_phase, locomotion_amount)
	else:
		locomotion_amount = lerpf(locomotion_amount, 0.0, 1.0 - exp(-delta * 12.0))
		if locomotion_amount < 0.03 and state != "idle":
			lead().set_pose("rest")
			state = "idle"
	_follow_partner(delta)

func _follow_partner(delta: float) -> void:
	var actor := partner()
	var leader := lead()
	var target := companion_target()
	var city_follow := companion_mode == "follow" and _use_waypoints
	if city_follow:
		target = world.follow_waypoint(actor.global_position, leader.global_position, target)
	var offset := target - actor.global_position
	var distance := offset.length()
	if distance < (0.005 if city_follow else 0.08):
		if actor.pose_name != "rest":
			actor.set_pose("rest")
		return
	var speed := follow_speed
	if city_follow:
		# Keep pace during a sprint, then close a gap gradually after a turn.
		var pace := run_speed if state == "run" else walk_speed
		speed = maxf(follow_speed, pace) + clampf((distance - pace * delta) * 2.0, 0.0, 1.5)
	var step_distance := minf(distance, speed * delta)
	var previous := actor.global_position
	var next := actor.global_position + offset.normalized() * step_distance
	if world:
		next = world.resolve_actor_motion(actor.global_position, next)
	actor.global_position = next
	var facing := leader.global_position - actor.global_position
	if city_follow and state != "idle":
		facing = next - previous
	facing.y = 0.0
	if facing.length_squared() > 0.000001:
		actor.rotation.y = lerp_angle(actor.rotation.y, atan2(facing.x, facing.z), 1.0 - exp(-delta * 10.0))
	if city_follow:
		var moved := previous.distance_to(next)
		if moved < 0.0001:
			actor.set_pose("rest")
		else:
			# The partner can still be moving around a corner after the
			# player stops. Advance its stride by its own travelled distance.
			if actor.pose_name == "rest":
				_partner_phase = 0.0
			_partner_phase = fmod(_partner_phase + moved * 7.2 / walk_speed, TAU)
			actor.set_walk_pose(_partner_phase + PI, clampf(moved / maxf(walk_speed * delta, 0.001), 0.0, 1.0))
	elif distance > 0.14:
		actor.set_walk_pose(locomotion_phase + PI, clampf(distance / 1.8, 0.0, 1.0))

func snap_companion_to_target(reset_pose := true) -> void:
	var actor := partner()
	var target := companion_target()
	if world:
		target = world.resolve_actor_position(target)
	actor.global_position = target
	if companion_mode == "handhold":
		actor.rotation.y = lead().rotation.y
	else:
		var facing := lead().global_position - actor.global_position
		facing.y = 0.0
		if facing.length_squared() > 0.001:
			actor.rotation.y = atan2(facing.x, facing.z)
	if reset_pose:
		actor.set_pose("rest")

func handle_input(delta: float) -> void:
	var vector := Vector2.ZERO
	if Input.is_key_pressed(KEY_A):
		vector.x -= 1.0
	if Input.is_key_pressed(KEY_D):
		vector.x += 1.0
	if Input.is_key_pressed(KEY_W):
		vector.y += 1.0
	if Input.is_key_pressed(KEY_S):
		vector.y -= 1.0
	step(vector, delta, Input.is_key_pressed(KEY_SHIFT))
