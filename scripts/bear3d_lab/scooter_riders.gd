extends "res://scripts/bear3d_lab/vehicle_seats.gd"
## The same two actors stay in the city tree. Their skeletal Seat anchor,
## rather than the standing origin, follows the leaning chassis.
const Scooter = preload("res://scripts/bear3d_lab/mint_scooter.gd")
var bike: Scooter
var _had_pack := false
var _previous_steer := INF

func _init(vehicle: Scooter, first: Actor, second: Actor) -> void:
	bike = vehicle
	driver = first
	passenger = second
	_had_pack = driver.slot_on("Pack")
	driver.set_slot("Pack", false)
	_pose(driver, false)
	_pose(passenger, true)
	sync()
	# Rear paws wrap around the driver's waist, not the stowed backpack.
	for s in [1, -1]:
		_reach(passenger, "L" if s == 1 else "R", waist_target(s))

func waist_target(side: int) -> Vector3:
	return bike.driver_seat.to_global(Vector3(side * 0.385, 0.485, -0.235))

func _pose(actor: Actor, rear: bool) -> void:
	actor.set_pose("sit")
	var bear := actor.bear
	var tilt := -12.0 if rear else 18.0
	bear.rotate_joint("Spine", Vector3(tilt, 0, 0))
	bear.rotate_joint("Head", Vector3(-tilt + 3.0, 0, 0))
	var head := bear.rig.find_bone("Head")
	var rotation := bear.rig.get_bone_pose_rotation(head)
	bear.rig.set_bone_pose_rotation(head, rotation * Quaternion(Vector3.FORWARD, deg_to_rad(-34 if rear else -12)))
	var rig := bear.rig
	for side in ["L", "R"]:
		bear.rotate_joint("Arm" + side, Vector3.ZERO)
		var leg := rig.find_bone("Leg" + side)
		var yaw := (0.91 if rear else 0.36) * (1 if side == "L" else -1)
		var up := rig.get_bone_global_rest(leg).basis.inverse() * Vector3.UP
		var local := Quaternion(up.normalized(), yaw) * Quaternion(Vector3.RIGHT, -1.28)
		rig.set_bone_pose_rotation(leg, rig.get_bone_rest(leg).basis.get_rotation_quaternion() * local)
		bear.rotate_joint("Knee" + side, Vector3(66, 0, 0))
	rig.force_update_all_bone_transforms()
	actor.pose_name = "pillion" if rear else "riding"

func sync() -> void:
	_seat(driver, bike.driver_seat)
	_seat(passenger, bike.passenger_seat)
	if bike.fork.rotation.y != _previous_steer:
		_previous_steer = bike.fork.rotation.y
		_reach(driver, "L", bike.grips[0].global_position)
		_reach(driver, "R", bike.grips[1].global_position)

func release() -> void:
	driver.set_slot("Pack", _had_pack)
	_restore(bike.rotation.y)
