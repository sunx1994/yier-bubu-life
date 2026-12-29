extends "res://scripts/bear3d_lab/vehicle_phase.gd"
## Phase 04.b. The scooter and the car share controls but remain separate scenes.
const Car = preload("res://scripts/bear3d_lab/cherry_car.gd")
const Drive = preload("res://scripts/bear3d_lab/car_drive.gd")
const Crew = preload("res://scripts/bear3d_lab/car_seats.gd")
const CarHud = preload("res://scripts/bear3d_lab/phase4b_hud.gd")

func _create_hud() -> Hud:
	return CarHud.new()

func _make_vehicle() -> Vehicle:
	views = [Vector2(-0.22, 0.45), Vector2(-1.26, 0.255), Vector2(-2.73, 0.20)]
	axles = [Drive.AXLE, -Drive.AXLE]
	sight.focus_radius = 1.82
	view_distance = 11.5
	minimum_distance = 8.4
	board_distance = Drive.BOARD_REACH
	passenger_label = "副驾"
	vehicle_label = "汽车"
	capture_folder = "phase4b"
	return Car.new()

func _make_drive(spawn: Vector3) -> Motion:
	return Drive.new(city_nav, spawn)

func _make_seats() -> Seats:
	return Crew.new(vehicle as Car, controller.lead(), controller.partner())

func _frame_exits(exits: Array[Vector3]) -> void:
	# When both occupants leave by the same door the chase view lines them
	# up one behind the other. Frame across the pair, from outside the car.
	var line := exits[0] - exits[1]
	var outward := Vector3(-line.z, 0, line.x).normalized()
	if outward.dot((exits[0] + exits[1]) * 0.5 - drive.center) < 0:
		outward = -outward
	var yaw := atan2(outward.x, outward.z)
	camera.yaw = yaw + 0.30
	yier.rotation.y = yaw
	bubu.rotation.y = yaw
