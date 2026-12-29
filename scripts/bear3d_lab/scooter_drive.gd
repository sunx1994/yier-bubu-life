extends "res://scripts/bear3d_lab/vehicle_drive.gd"
## Flat bicycle model. Yaw 0 faces +Z in vehicle space, positive steering turns left.
const MAX_SPEED := 6.5
const REVERSE_SPEED := 1.7
const WHEELBASE := 2.32
# Longitudinal offset and clearance. The two larger samples protect the riders.
const PROFILE := [Vector2(-1.23, 0.58), Vector2(-1.01, 1.10), Vector2(0, 0.85),
	Vector2(0.83, 1.10), Vector2(1.35, 0.54)]

func can_move(to: Vector3, angle: float) -> bool:
	var old_dir := forward(heading)
	var new_dir := forward(angle)
	for sample in PROFILE:
		var start: Vector3 = center + old_dir * sample.x
		var goal: Vector3 = to + new_dir * sample.x
		var end: Vector3 = nav.slide(start, goal, sample.y)
		if end.distance_squared_to(goal) > 0.0000000001:
			return false
	return true

func advance(throttle: float, turn: float, brake: bool, delta: float) -> void:
	var remaining := clampf(delta, 0.0, 0.25)
	blocked = false
	braking = brake or throttle * speed < 0.0
	while remaining > 0:
		var dt := minf(MAX_STEP, remaining)
		remaining -= dt
		var target := clampf(throttle, -1, 1) * (MAX_SPEED if throttle > 0 else REVERSE_SPEED)
		var rate := 1.65 if is_zero_approx(throttle) else 4.1
		if brake or target * speed < 0:
			target = 0.0
			rate = 9.0
		var next_speed := move_toward(speed, target, rate * dt)
		var travel := (speed + next_speed) * 0.5 * dt
		var limit := lerpf(0.76, 0.39, absf(speed) / MAX_SPEED)
		steer = move_toward(steer, clampf(turn, -1, 1) * limit, dt * 2.9)
		var arc := travel * tan(steer) / WHEELBASE
		var next := center + forward(heading + arc * 0.5) * travel
		if travel != 0.0 and not can_move(next, heading + arc):
			speed = 0.0
			blocked = true
			braking = true
			# Never reapply the held throttle in the remaining substeps
			# of the same frame or F can reject a visibly stopped bike.
			roll = move_toward(roll, 0.0, (remaining + dt) * 0.48)
			break
		speed = next_speed
		center = next
		heading = wrapf(heading + arc, -PI, PI)
		distance += travel
		roll = move_toward(roll, -steer * absf(speed) * 0.027, dt * 0.48)

func parking_box() -> AABB:
	# Conservative projection of the parked body. Walking uses the same corner
	# graph as the city so that the other bear can route around the scooter.
	var f := forward(heading).abs()
	var half := f * 1.73 + Vector3(f.z, 0, f.x) * 0.69
	return AABB(center - half, 2.0 * half + Vector3.UP * 1.7)

func exits(walking_nav, props: Array[Vector3]) -> Array[Vector3]:
	# Check both endpoints before committing either. Try opposite sides,
	# then a shared free side or end if the vehicle is against a wall.
	var f := forward(heading)
	var side := Vector3(f.z, 0, -f.x)
	var spots: Array[Vector3] = []
	for along in [0.0, 0.55, -0.55, 1.10, -1.10]:
		for lateral in [1.52, -1.52]:
			spots.append(center + side * lateral + f * along)
	for lateral in [1.69, -1.69, 2.18, -2.18]:
		for along in [1.17, -1.17, 0.0]:
			spots.append(center + side * lateral + f * along)
	for along in [2.73, -2.73]:
		spots.append(center + f * along)
	return _choose_pair(spots, walking_nav, props)
