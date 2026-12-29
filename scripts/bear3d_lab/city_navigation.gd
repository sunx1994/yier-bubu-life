extends RefCounted
## Flat XZ navigation for the city. Expand each footprint by the bear radius.
## The edges themselves are walkable, so a bear can slide along a wall.

const RADIUS := 0.62
const EPS := 0.0001
const CORNER_CLEARANCE := 0.035

var bounds: AABB
var footprints: Array[AABB] = []
var _graph := AStar3D.new()
var _corners := 0

func _init(area: AABB, buildings: Array[AABB], banks: Array[AABB]) -> void:
	bounds = area
	footprints.append_array(buildings)
	footprints.append_array(banks)
	_build_corners()

func _limit(point: Vector3, radius: float) -> Vector3:
	point.x = clampf(point.x, bounds.position.x + radius, bounds.end.x - radius)
	point.z = clampf(point.z, bounds.position.z + radius, bounds.end.z - radius)
	return point

# Recovery for spawns and explicit placement only. Never push a moving bear
# to the nearest end of a wall or outside the map at the end of a river.
func project(point: Vector3, radius := RADIUS) -> Vector3:
	point = _limit(point, radius)
	for box in footprints:
		var b := box.grow(radius)
		if point.x <= b.position.x or point.x >= b.end.x or point.z <= b.position.z or point.z >= b.end.z:
			continue
		var best := point
		var distance := INF
		for axis in [Vector3.AXIS_X, Vector3.AXIS_Z]:
			for edge in [b.position[axis], b.end[axis]]:
				var candidate := point
				candidate[axis] = edge
				if _limit(candidate, radius) == candidate and point.distance_squared_to(candidate) < distance:
					best = candidate
					distance = point.distance_squared_to(candidate)
		point = best
	return point

# Sweep against entering faces, resolving the earliest contact first. A hit
# removes just the normal component, leaving at most one more axis to clip.
func slide(start: Vector3, goal: Vector3, radius := RADIUS) -> Vector3:
	var pos := start
	for pass_index in 2:
		var motion := goal - pos
		var first := 1.0
		var normal_axis := -1
		var stop := 0.0
		# Hit the map limit before sliding along it. Clamping only the
		# endpoint would allow diagonal steps around the ends of the river.
		var bounded := _limit(goal, radius)
		for axis in [Vector3.AXIS_X, Vector3.AXIS_Z]:
			if bounded[axis] != goal[axis] and motion[axis] != 0.0:
				var t := (bounded[axis] - pos[axis]) / motion[axis]
				if t >= 0.0 and t < first:
					first = t
					normal_axis = axis
					stop = bounded[axis]
		for box in footprints:
			var b := box.grow(radius)
			for axis in [Vector3.AXIS_X, Vector3.AXIS_Z]:
				var speed: float = motion[axis]
				if speed == 0.0:
					continue
				var edge: float = b.position[axis] if speed > 0.0 else b.end[axis]
				var t := (edge - pos[axis]) / speed
				if t < 0.0 or t >= first:
					continue
				var other := Vector3.AXIS_Z if axis == Vector3.AXIS_X else Vector3.AXIS_X
				var at := pos[other] + motion[other] * t
				if at < b.position[other] - EPS or at > b.end[other] + EPS:
					continue
				# At a corner, grazing or moving away from the other face is legal.
				if at <= b.position[other] and motion[other] <= 0.0:
					continue
				if at >= b.end[other] and motion[other] >= 0.0:
					continue
				first = t
				normal_axis = axis
				stop = edge
		if normal_axis < 0:
			break
		pos += motion * first
		pos[normal_axis] = stop
		goal[normal_axis] = stop
	return _limit(goal, radius)

func _clear(a: Vector3, b: Vector3) -> bool:
	for box in footprints:
		if box.grow(RADIUS - EPS).intersects_segment(a, b) != null:
			return false
	return true

# Precompute the visible corners once. Only the two endpoints change when
# following around a building or through the bridge opening.
func _build_corners() -> void:
	for box in footprints:
		var b := box.grow(RADIUS + CORNER_CLEARANCE)
		for x in [b.position.x, b.end.x]:
			for z in [b.position.z, b.end.z]:
				var point := Vector3(x, 0.0, z)
				if project(point) == point:
					_connect_point(_corners, point)
					_corners += 1

func _connect_point(id: int, point: Vector3) -> void:
	_graph.add_point(id, point)
	for i in _corners:
		if _clear(point, _graph.get_point_position(i)):
			_graph.connect_points(i, id)

func waypoint(start: Vector3, target: Vector3) -> Vector3:
	if _clear(start, target):
		return target
	_connect_point(_corners, start)
	_connect_point(_corners + 1, target)
	var path := _graph.get_point_path(_corners, _corners + 1)
	_graph.remove_point(_corners)
	_graph.remove_point(_corners + 1)
	return path[1] if path.size() > 1 else start
