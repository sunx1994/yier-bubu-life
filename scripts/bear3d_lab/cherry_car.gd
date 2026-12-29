extends "res://scripts/bear3d_lab/vehicle_mesh.gd"
## A two-seat cherry roadster. +Z at the headlights, +X at the driver door.
const Drive = preload("res://scripts/bear3d_lab/car_drive.gd")
const RADIUS := 0.51
const SEAT_X := 1.01
const HUB := Vector3(SEAT_X, 1.47, 0.13)
var wheel := Node3D.new()
var knuckles: Array[Node3D] = []
var tires: Array[Node3D] = []
var cherry := _paint("df2943", 0.28, 0.18)
var wine := _paint("901c35", 0.36)
var ivory := _paint("fff0ca", 0.32)
var leather := _paint("ac5331", 0.6)
var biscuit := _paint("ffbc70", 0.6)
var trim := _paint("d6dcde", 0.22, 0.62)
var rubber := _paint("21202a", 0.78)
var ink := _paint("322735", 0.45)
var beam := _paint("fff3cf")
var tail := _paint("ff2435")
var reverse := _paint("ebe9ee")
var amber := _paint("ff9c33")
var lamp_l := _paint("ff9c33")
var lamp_r := _paint("ff9c33")
var glass := _paint("fff8e8", 0.08)

func build() -> void:
	name = "CherryRoadster"
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color.a = 0.32
	_emit(beam, Color("ffe9a6"), 0.66)
	_emit(tail, Color("fc122a"), 0.15)
	_emit(reverse, Color("f9ffff"), 0.0)
	_emit(lamp_l, Color("ff9c33"), 0.12)
	_emit(lamp_r, Color("ff9c33"), 0.12)
	var shade := ShaderMaterial.new()
	shade.shader = preload("res://scripts/bear3d_lab/car_shadow.gdshader")
	var ground := PlaneMesh.new()
	ground.size = Vector2(4.6,6.0)
	_part(self, ground, shade, Vector3.UP * 0.033).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_body()
	_cabin()
	for side in [1.0, -1.0]:
		_tire(side, true)
		_tire(side, false)
		_detail(side)

func animate(motion: Motion, height: float) -> void:
	var drive := motion as Drive
	position = drive.center + Vector3.UP * height
	rotation.y = drive.heading
	knuckles[0].rotation.y = drive.wheel_angle(1)
	knuckles[1].rotation.y = drive.wheel_angle(-1)
	for tire in tires:
		tire.rotation.x = fmod(drive.distance / RADIUS, TAU)
	wheel.rotation.z = 0.72 * drive.steer
	# Local +X is the driver's left, matching knuckle[0] / FrontL.
	lamp_l.emission_energy_multiplier = 2.8 if drive.steer > 0.08 else 0.12
	lamp_r.emission_energy_multiplier = 2.8 if drive.steer < -0.08 else 0.12
	tail.emission_energy_multiplier = 3.6 if drive.braking else 0.18
	reverse.emission_energy_multiplier = 2.2 if drive.speed < -0.01 else 0.0

func _body() -> void:
	_shell(self, wine, [Vector4(0.31,0,0,0), Vector4(0.31,1.32,2.23,0),
		Vector4(0.44,1.49,2.52,0), Vector4(0.65,1.51,2.58,0)], 0.44)
	_shell(self, cherry, [Vector4(0.45,1.33,2.45,0), Vector4(0.57,1.54,2.56,0),
		Vector4(0.9,1.58,2.59,0), Vector4(1.14,1.63,2.53,-0.02),
		Vector4(1.24,1.63,2.37,-0.06), Vector4(1.33,1.52,2.08,-0.17),
		Vector4(1.36,1.51,1.78,-0.21), Vector4(1.36,1.54,1.17,-0.36)], 0.41)
	# Rounded lip and a dark inner sill surround the two front seats.
	_shell(self, wine, [Vector4(1.28,1.61,1.25,-0.36), Vector4(1.41,1.58,1.21,-0.36),
		Vector4(1.43,1.53,1.16,-0.36),Vector4(1.39,1.46,1.11,-0.36)], 0.37)
	_shell(self, ink, [Vector4(1.37,1.53,1.14,-0.36), Vector4(1.39,1.48,1.12,-0.36),
		Vector4(0.63,1.45,1.09,-0.36),Vector4(0.62,0,0,-0.36)], 0.37)
	_oval(self, Vector3(0,0.72,2.56), Vector3(1.46,0.43,0.15), trim)
	_oval(self, Vector3(0,0.73,2.588), Vector3(1.34,0.35,0.15), ink)
	for i in [-1, 0, 1]:
		_rod(self, Vector3(-0.48,0.74+i*0.075,2.656), Vector3(0.48,0.74+i*0.075,2.656), 0.012, trim)
	_oval(self, Vector3(0,1.11,2.53), Vector3(0.28,0.22,0.08), ivory)
	_oval(self, Vector3(0,1.11,2.563), Vector3(0.15,0.12,0.055), wine)
	_rod(self, Vector3(-1.05,0.52,-2.5), Vector3(1.05,0.52,-2.5), 0.069, trim)
	_oval(self, Vector3(0,0.82,-2.56), Vector3(0.91,0.41,0.115), wine)
	_oval(self, Vector3(0,0.82,-2.592), Vector3(0.76,0.31,0.095), ivory)
	_plate()

func _detail(s: float) -> void:
	var x := s * 1.02
	var side := "L" if s > 0 else "R"
	_oval(self, Vector3(x,1.02,2.38), Vector3(0.62,0.51,0.32), wine)
	_oval(self, Vector3(x,1.03,2.435), Vector3(0.55,0.46,0.29), trim)
	_oval(self, Vector3(x,1.04,2.49), Vector3(0.45,0.38,0.23), beam)
	_oval_named(self, "Headlamp" + side, Vector3(x,1.04,2.52), Vector3(0.40,0.33,0.11), glass)
	_oval(self, Vector3(x,0.69,2.49), Vector3(0.24,0.10,0.08), amber)
	_oval(self, Vector3(x,0.95,-2.39), Vector3(0.78,0.39,0.34), wine)
	_oval_named(self, "Tail" + side, Vector3(x,0.95,-2.448), Vector3(0.69,0.30,0.30), tail)
	_oval(self, Vector3(s*0.87,0.95,-2.566), Vector3(0.22,0.22,0.13), reverse)
	_oval(self, Vector3(s * 0.78, 1.20, -2.08), Vector3(0.30, 0.10, 0.22), tail)
	_oval(self, Vector3(s*1.60,1.05,-0.26), Vector3(0.086,0.20,2.35), ivory)
	_rod(self, Vector3(s*1.63,1.22,-0.84), Vector3(s*1.63,1.22,-0.52), 0.034, trim)
	_rod(self, Vector3(s*1.4,1.28,0.57), Vector3(s*1.63,1.54,0.62), 0.04, ink)
	_oval(self, Vector3(s*1.64,1.55,0.62), Vector3(0.38,0.22,0.22), cherry)
	_oval(self, Vector3(s*1.64,1.55,0.562), Vector3(0.31,0.16,0.14), trim)
	_arch(s, true)
	_arch(s, false)

func _cabin() -> void:
	for s in [1.0, -1.0]:
		var seat := Vector3(SEAT_X * s,0.89,-0.43)
		if s > 0:
			driver_seat = _marker(self, "DriverSeat", seat)
		else:
			passenger_seat = _marker(self, "PassengerSeat", seat)
		_oval(self, seat + Vector3(0,-0.1,0.03), Vector3(1.04,0.32,1.02), leather)
		_oval(self, seat + Vector3(0,0.43,-0.44), Vector3(1.08,1.31,0.40), leather)
		_oval(self, seat + Vector3(0,0.48,-0.34), Vector3(0.91,1.09,0.37), biscuit)
		_rod(self, Vector3(1.43*s,1.32,0.88), Vector3(1.37*s,1.84,0.61), 0.039, trim)
	var glass := _paint("94ddee", 0.25)
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color.a = 0.26
	var screen := BoxMesh.new()
	screen.size = Vector3(2.76,0.56,0.018)
	var pane := _part(self, screen, glass, Vector3(0,1.59,0.74))
	pane.rotation.x = -0.48
	pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rod(self, Vector3(-1.4,1.84,0.61), Vector3(1.4,1.84,0.61), 0.029, trim)
	_rod(self, Vector3(-1.41,1.39,0.77), Vector3(1.41,1.39,0.77), 0.095, ink)
	_oval_named(self, "Console", Vector3(0,0.78,-0.18), Vector3(0.42,0.28,1.15), ink)
	_oval(self, Vector3(0,0.84,0.08), Vector3(0.30,0.10,0.38), ivory)
	_oval_named(self, "Dash", Vector3(SEAT_X,1.16,0.40), Vector3(0.70,0.14,0.34), ink)
	_oval(self, Vector3(SEAT_X,1.20,0.46), Vector3(0.26,0.08,0.14), ivory)
	_oval_named(self, "Mirror", Vector3(0,1.86,0.58), Vector3(0.24,0.09,0.07), trim)
	_oval_named(self, "BrakeCenter", Vector3(0,1.18,-2.22), Vector3(0.22,0.08,0.06), tail)
	_rod(self, HUB, HUB + Vector3(0,-0.15,0.55), 0.065, ink)
	wheel.name = "SteeringWheel"
	add_child(wheel)
	wheel.position = HUB
	var rim := TorusMesh.new()
	rim.inner_radius = 0.34
	rim.outer_radius = 0.428
	_part(wheel, rim, ink, Vector3.ZERO).rotation.x = PI/2
	_oval(wheel, Vector3.ZERO, Vector3(0.25,0.25,0.12), leather)
	for side in [1.0, -1.0]:
		var at := Vector3(0.385 * side, 0, 0)
		grips.append(_marker(wheel, "GripL" if side > 0 else "GripR", at))
		_rod(wheel, Vector3.ZERO, at, 0.034, trim)

func _tire(s: float, front: bool) -> void:
	var joint := Node3D.new()
	joint.name = ("Front" if front else "Rear") + ("L" if s > 0 else "R")
	add_child(joint)
	joint.position = Vector3(s * Drive.TRACK * 0.5, RADIUS, Drive.AXLE if front else -Drive.AXLE)
	if front:
		knuckles.append(joint)
		var lamp: StandardMaterial3D = lamp_l if s > 0 else lamp_r
		_oval_named(joint, "TurnLamp", Vector3(s * 0.16, 0.22, 0.46), Vector3(0.14, 0.10, 0.09), lamp)
	var tire := Node3D.new()
	joint.add_child(tire)
	tires.append(tire)
	var rubber_ring := TorusMesh.new()
	rubber_ring.inner_radius = 0.212
	rubber_ring.outer_radius = RADIUS
	rubber_ring.rings = 36
	rubber_ring.ring_segments = 14
	_part(tire, rubber_ring, rubber, Vector3.ZERO).rotation.z = PI/2
	var hub := Vector3.RIGHT * s
	_rod(tire, hub * -0.08, hub * 0.14, 0.302, ivory)
	_rod(tire, hub * 0.14, hub * 0.153, 0.247, ink)
	for i in 6:
		var angle := TAU * i / 6.0
		_rod(tire, hub * 0.156, hub * 0.156 + Vector3(0,cos(angle),sin(angle)) * 0.245, 0.037, trim)
	_rod(tire, hub * 0.15, hub * 0.194, 0.102, cherry)

func _arch(s: float, front: bool) -> void:
	var z := Drive.AXLE if front else -Drive.AXLE
	var tag := ("ArchF" if front else "ArchR") + ("L" if s > 0 else "R")
	_oval_named(self, tag, Vector3(s * 1.50, 0.86, z), Vector3(0.32, 0.56, 0.78), cherry)
	_oval(self, Vector3(s * 1.46, 0.70, z), Vector3(0.24, 0.44, 0.64), wine)

func _plate() -> void:
	_box(self, "", Vector3(0.70, 0.24, 0.016), Vector3(0.0, 0.52, -2.602), wine)
	var plate := _box(self, "Plate", Vector3(0.62, 0.18, 0.028), Vector3(0.0, 0.52, -2.62), ivory)
	# Local +Z is forward. The visible rear face is the plate's local −Z.
	for i in 5:
		_box(plate, "Glyph%d" % i, Vector3(0.05, 0.10, 0.01), Vector3(-0.20 + i * 0.10, 0.0, -0.018), ink)

func _box(parent: Node3D, label: String, size: Vector3, at: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := _part(parent, mesh, mat, at)
	if not label.is_empty():
		node.name = label
	return node
