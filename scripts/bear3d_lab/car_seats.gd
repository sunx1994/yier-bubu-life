extends "res://scripts/bear3d_lab/vehicle_seats.gd"
## Keep the full-size plush characters, including the slight size difference.
const Car = preload("res://scripts/bear3d_lab/cherry_car.gd")
var car: Car
var _driver_pack: bool
var _passenger_pack: bool
var _last_turn := INF

func _init(body: Car, first: Actor, second: Actor) -> void:
	car = body
	driver = first
	passenger = second
	_driver_pack = driver.slot_on("Pack")
	_passenger_pack = passenger.slot_on("Pack")
	_pose(driver, 1)
	_pose(passenger, -1)
	sync()

func _pose(actor: Actor, side: int) -> void:
	actor.set_slot("Pack", false)
	actor.set_pose("sit")
	var rig := actor.bear.rig
	# A small outward lean leaves room for the ears. Counter-rotate the
	# head in the bind frame so both faces still look toward the road.
	for joint in ["Spine", "Head"]:
		var bone := rig.find_bone(joint)
		var axis := rig.get_bone_global_rest(bone).basis.inverse() * Vector3.BACK
		var lean := deg_to_rad(-8.0 if joint == "Spine" else 6.0) * side
		var rest := rig.get_bone_rest(bone).basis.get_rotation_quaternion()
		rig.set_bone_pose_rotation(bone, rest * Quaternion(axis.normalized(), lean))
	rig.force_update_all_bone_transforms()
	actor.pose_name = "driving" if actor == driver else "passenger"

func sync() -> void:
	_seat(driver, car.driver_seat)
	_seat(passenger, car.passenger_seat)
	if car.wheel.rotation.z != _last_turn:
		_last_turn = car.wheel.rotation.z
		_reach(driver, "L", car.grips[0].global_position)
		_reach(driver, "R", car.grips[1].global_position)

func release() -> void:
	driver.set_slot("Pack", _driver_pack)
	passenger.set_slot("Pack", _passenger_pack)
	_restore(car.rotation.y)
