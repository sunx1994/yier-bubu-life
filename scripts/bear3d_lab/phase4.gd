extends "res://scripts/bear3d_lab/vehicle_phase.gd"
## Phase 04.a. Keep the scooter scene and its public bike handle.
const Scooter = preload("res://scripts/bear3d_lab/mint_scooter.gd")
const Drive = preload("res://scripts/bear3d_lab/scooter_drive.gd")
const Riders = preload("res://scripts/bear3d_lab/scooter_riders.gd")

var bike: Scooter:
	get: return vehicle as Scooter

func _make_vehicle() -> Vehicle:
	views = [Vector2(-0.48, 0.365), Vector2(-1.29, 0.235), Vector2(-1.96, 0.21)]
	axles = [Scooter.FRONT, Scooter.REAR]
	return Scooter.new()

func _make_drive(spawn: Vector3) -> Motion:
	return Drive.new(city_nav, spawn)

func _make_seats() -> Seats:
	return Riders.new(bike, controller.lead(), controller.partner())
