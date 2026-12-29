extends "res://scripts/bear3d_lab/vehicle_drive.gd"
## Rear axle bicycle model. The public origin stays midway between the axles.
## All dimensions are metres. Local +X is the driver's left, +Z is forward.
# Include mirrors and the inner front tire at full steering lock.
const HALF_WIDTH := 1.93
const HALF_LENGTH := 2.66
const AXLE := 1.61
const TRACK := 3.02
const TOP_SPEED := 8.0
const REVERSE := 2.6
const BRAKE := 9.0
const BOARD_REACH := 4.45

func _extent(f: Vector3) -> Vector3:
	return f.abs() * HALF_LENGTH + Vector3(absf(f.z), 0, absf(f.x)) * HALF_WIDTH

# Separate on both street axes AND both car axes. A nose or rear corner
# can clip a bridge rail even when the wheels and the car centre are clear.
func can_move(to: Vector3, angle: float) -> bool:
	var f := forward(angle)
	var side := Vector3(f.z, 0, -f.x)
	var extent := _extent(f)
	var area: AABB = nav.bounds
	if to.x - extent.x < area.position.x or to.x + extent.x > area.end.x:
		return false
	if to.z - extent.z < area.position.z or to.z + extent.z > area.end.z:
		return false
	for box: AABB in nav.footprints:
		var gap := box.get_center() - to
		var half := box.size * 0.5
		if absf(gap.x) >= extent.x + half.x or absf(gap.z) >= extent.z + half.z:
			continue
		if absf(gap.dot(f)) >= HALF_LENGTH + half.dot(f.abs()):
			continue
		if absf(gap.dot(side)) >= HALF_WIDTH + half.dot(side.abs()):
			continue
		return false
	return true

func wheel_angle(side: float) -> float:
	# Inner front wheel describes the smaller circle.
	var tangent := tan(steer)
	return atan2(2.0 * AXLE * tangent, 2.0 * AXLE - side * TRACK * 0.5 * tangent)

func advance(throttle: float, turn: float, brake: bool, delta: float) -> void:
	var remaining := clampf(delta, 0.0, 0.25)
	blocked = false
	braking = brake or throttle * speed < 0
	var target := clampf(throttle, -1, 1) * (TOP_SPEED if throttle > 0 else REVERSE)
	while remaining > 0:
		var dt := minf(remaining, MAX_STEP)
		remaining -= dt
		var stopping := brake or speed * target < 0
		var rate := BRAKE if stopping else (1.9 if is_zero_approx(target) else 4.7)
		var next_speed := move_toward(speed, 0.0 if stopping else target, rate * dt)
		var travel := (speed + next_speed) * 0.5 * dt
		var limit := lerpf(0.58, 0.32, absf(speed) / TOP_SPEED)
		steer = move_toward(steer, limit * clampf(turn, -1, 1), dt * 2.2)
		var arc := travel * tan(steer) / (2.0 * AXLE)
		var next := center + forward(heading + arc * 0.5) * travel
		next += (forward(heading + arc) - forward(heading)) * AXLE
		if travel != 0 and not can_move(next, heading + arc):
			blocked = true
			braking = true
			speed = 0
			break
		center = next
		heading = wrapf(heading + arc, -PI, PI)
		distance += travel
		speed = next_speed

func parking_box() -> AABB:
	var extent := _extent(forward(heading))
	return AABB(center - extent, 2.0 * extent + Vector3.UP * 1.75)

func exits(walking_nav, props: Array[Vector3]) -> Array[Vector3]:
	# Walkers route around the projected parked car. Prefer two adjacent
	# spots on one free face so the partner can't be stranded across a bridge.
	var f := forward(heading)
	var half := _extent(f)
	var across := Vector3(f.z, 0, -f.x)
	var fallback: Array[Vector3] = []
	for normal in [across, -across, -f, f]:
		var spots: Array[Vector3] = []
		var axis := Vector3(signf(normal.x), 0, 0) if absf(normal.x) >= absf(normal.z) else Vector3(0, 0, signf(normal.z))
		var tangent := Vector3(axis.z, 0, -axis.x)
		for extra in [1.10, 0.82]:
			var edge: Vector3 = center + axis * (half.dot(axis.abs()) + extra)
			for offset in [1.17, -1.17, 1.11, -1.11, 0.0, 1.8, -1.8]:
				var point: Vector3 = edge + tangent * offset
				if point.distance_to(center) <= BOARD_REACH:
					spots.append(point)
		var pair := _choose_pair(spots, walking_nav, props)
		if pair.size() == 2:
			return pair
		fallback.append_array(spots)
	return _choose_pair(fallback, walking_nav, props)
