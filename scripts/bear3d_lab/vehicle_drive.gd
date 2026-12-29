@abstract
extends RefCounted
## Shared vehicle state and rules for returning both bears to the pavement.
const MAX_STEP := 1.0 / 90.0
var center := Vector3.ZERO
var heading := PI
var speed := 0.0
var steer := 0.0
var roll := 0.0
var distance := 0.0
var blocked := false
var braking := false
var nav

func _init(city_navigation, spawn: Vector3) -> void:
	nav = city_navigation
	center = spawn

func forward(angle: float) -> Vector3:
	return Vector3(sin(angle), 0, cos(angle))

@abstract func advance(throttle: float, turn: float, brake: bool, delta: float) -> void
@abstract func parking_box() -> AABB
@abstract func exits(walking_nav, props: Array[Vector3]) -> Array[Vector3]

func can_board(who: Vector3, reach: float) -> bool:
	var offset := who - center
	offset.y = 0
	if offset.length() > reach:
		return false
	var stop: Vector3 = nav.slide(who, center)
	return stop.is_equal_approx(center)

func _choose_pair(spots: Array[Vector3], walking_nav, props: Array[Vector3]) -> Array[Vector3]:
	var valid: Array[Vector3] = []
	for point in spots:
		if not walking_nav.project(point).is_equal_approx(point):
			continue
		if not nav.slide(center, point, 0.84).is_equal_approx(point):
			continue
		# Props are visual-only in the city, but avoid spawning a bear
		# inside a lamp, bench or location sign on dismount.
		if props.any(func(prop: Vector3): return prop.distance_to(point) < 1.22):
			continue
		for first in valid:
			if first.distance_to(point) >= 2.25:
				return [first, point]
		valid.append(point)
	return []
