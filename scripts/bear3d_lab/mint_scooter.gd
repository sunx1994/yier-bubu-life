extends "res://scripts/bear3d_lab/vehicle_mesh.gd"
## Mint two-seater. Local +Z points towards the headlight. Seat and grip
## markers form the contract between the replaceable bodywork and the rig.
const Drive = preload("res://scripts/bear3d_lab/scooter_drive.gd")
const RADIUS := 0.39
const REAR := -1.03
const FRONT := REAR + Drive.WHEELBASE
var chassis := Node3D.new()
var fork := Node3D.new()
var front_wheel: Node3D
var rear_wheel: Node3D
var mint := _paint("53cfaf", 0.32)
var deep := _paint("197667")
var cream := _paint("fff0c9")
var metal := _paint("b1c7c1", 0.28, 0.54)
var rubber := _paint("24323a")
var saddle := _paint("954d33")
var trim := _paint("f4b678")
var lens := _paint("fff1be")
var tail := _paint("dd3d37")
var lamp_l := _paint("ffae48")
var lamp_r := _paint("ffae48")
var glass := _paint("f8fbff", 0.12, 0.22)

func build() -> void:
	name = "MintScooter"
	chassis.name = "Chassis"
	add_child(chassis)
	fork.name = "Steering"
	chassis.add_child(fork)
	fork.position.z = FRONT
	driver_seat = _marker(chassis, "DriverSeat", Vector3(0, 1.07, 0.32))
	passenger_seat = _marker(chassis, "PassengerSeat", Vector3(0, 1.16, -0.72))
	rear_wheel = _wheel(chassis, Vector3(0, RADIUS, REAR), "RearWheel")
	front_wheel = _wheel(fork, Vector3.UP * RADIUS, "FrontWheel")
	_body()
	_handlebars()
	_lights()

func animate(drive: Motion, height: float) -> void:
	position = drive.center + Vector3.UP * height
	rotation.y = drive.heading
	chassis.rotation.z = drive.roll
	fork.rotation.y = drive.steer
	front_wheel.rotation.x = fmod(drive.distance / RADIUS, TAU)
	rear_wheel.rotation.x = front_wheel.rotation.x
	tail.emission_energy_multiplier = 2.4 if drive.braking else 0.22
	lens.emission_energy_multiplier = 1.15 if drive.speed > 0.15 else 0.72
	lamp_l.emission_energy_multiplier = 2.2 if drive.steer > 0.10 else 0.16
	lamp_r.emission_energy_multiplier = 2.2 if drive.steer < -0.10 else 0.16

func _wheel(parent: Node3D, at: Vector3, label: String) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = label
	pivot.position = at
	parent.add_child(pivot)
	var tire := TorusMesh.new()
	tire.inner_radius = 0.18
	tire.outer_radius = RADIUS
	tire.rings = 36
	tire.ring_segments = 14
	_part(pivot, tire, rubber, Vector3.ZERO).rotation.z = PI / 2.0
	var sidewall := TorusMesh.new()
	sidewall.inner_radius = 0.26
	sidewall.outer_radius = 0.33
	sidewall.rings = 28
	sidewall.ring_segments = 10
	var wall := _part(pivot, sidewall, deep, Vector3.ZERO)
	wall.name = "Sidewall"
	wall.rotation.z = PI / 2.0
	for disc in [[0.273, 0.11, cream], [0.229, 0.119, metal], [0.17, 0.126, deep], [0.092, 0.142, mint]]:
		_rod(pivot, Vector3.LEFT * disc[1], Vector3.RIGHT * disc[1], disc[0], disc[2])
	for side in [-1, 1]:
		for i in 5:
			var angle := TAU * i / 5
			_oval(pivot, Vector3(side * 0.128, sin(angle) * 0.135, cos(angle) * 0.135), Vector3.ONE * 0.033, metal)
		var cap := SphereMesh.new()
		cap.radius = 0.07
		cap.height = 0.09
		var hub := _part(pivot, cap, mint, Vector3.RIGHT * side * 0.14)
		hub.name = "Hubcap"
		hub.scale = Vector3(0.55, 1.0, 1.0)
	return pivot

func _body() -> void:
	_shell(chassis, deep, [Vector4(0.22,0.01,0.01,0.34), Vector4(0.25,0.44,0.71,0.31),
		Vector4(0.38,0.54,0.91,0.25), Vector4(0.44,0.01,0.01,0.27)])
	_shell(chassis, mint, [Vector4(0.33,0.48,0.79,0.25), Vector4(0.40,0.58,0.92,0.28),
		Vector4(0.49,0.58,0.90,0.28), Vector4(0.51,0.01,0.01,0.28)])
	_shell(chassis, mint, [Vector4(0.36,0.14,0.46,-0.46), Vector4(0.45,0.48,0.91,-0.53),
		Vector4(0.62,0.53,1.00,-0.54), Vector4(0.84,0.48,1.00,-0.50),
		Vector4(0.94,0.40,0.90,-0.43), Vector4(0.95,0.01,0.01,-0.45)])
	_shell(chassis, trim, [Vector4(0.885,0.43,0.93,-0.42), Vector4(0.94,0.455,0.96,-0.42),
		Vector4(0.97,0.43,0.93,-0.42)])
	_shell(chassis, saddle, [Vector4(0.93,0.43,0.94,-0.42), Vector4(1.00,0.46,0.96,-0.42),
		Vector4(1.065,0.40,0.89,-0.42), Vector4(1.07,0.01,0.01,-0.42)])
	_oval(chassis, Vector3(0,1.064,-0.79), Vector3(0.86,0.20,1.02), saddle)
	_oval_named(chassis, "SeatPadRear", Vector3(0,1.088,-0.74), Vector3(0.78,0.12,0.72), saddle)
	_oval_named(chassis, "SeatPadFront", Vector3(0,1.052,0.22), Vector3(0.70,0.10,0.58), saddle)
	_oval(chassis, Vector3(0,1.078,-0.74), Vector3(0.62,0.07,0.48), cream)
	_oval(chassis, Vector3(0,1.046,0.22), Vector3(0.54,0.06,0.38), cream)
	# Front leg shield and curved mudguard.
	_shell(chassis, mint, [Vector4(0.39,0.43,0.105,1.02), Vector4(0.63,0.51,0.15,1.03),
		Vector4(1.02,0.56,0.20,1.21), Vector4(1.33,0.44,0.19,1.23),
		Vector4(1.46,0.21,0.12,1.24), Vector4(1.47,0.01,0.01,1.24)])
	_oval(chassis, Vector3(0,1.06,1.395), Vector3(0.23,0.46,0.085), cream)
	for y in [1.01, 1.08, 1.15]:
		_rod(chassis, Vector3(-0.067,y,1.435), Vector3(0.067,y,1.435), 0.014, deep)
	_oval(fork, Vector3(0,0.79,0.05), Vector3(0.44,0.27,0.93), mint)
	for s in [-1, 1]:
		_rod(fork, Vector3(s*0.16,0.39,0), Vector3(s*0.16,1.12,-0.11), 0.044, metal)
		_rod(chassis, Vector3(s*0.17,0.39,REAR), Vector3(s*0.22,0.43,-0.38), 0.075, deep)
		_oval(chassis, Vector3(s*0.49,0.68,-0.79), Vector3(0.165,0.35,1.12), cream)
		_oval(chassis, Vector3(s*0.54,0.68,-0.88), Vector3(0.085,0.10,0.45), deep)
		_rod_named(chassis, "Footpeg%s" % ("L" if s < 0 else "R"), Vector3(s*0.36,0.99,-0.55), Vector3(s*0.87,0.99,-0.55), 0.058, rubber)
		_rod(chassis, Vector3(s*0.38,1.03,-0.55), Vector3(s*0.82,1.03,-0.55), 0.036, cream)
		_rod(chassis, Vector3(s*0.34,0.45,0.48), Vector3(s*0.34,0.87,0.70), 0.043, metal)
		_oval(chassis, Vector3(s*0.40,0.89,0.72), Vector3(0.56,0.105,0.56), rubber)
		_oval(chassis, Vector3(s*0.40,0.925,0.72), Vector3(0.42,0.04,0.42), cream)
		_rod(chassis, Vector3(s*0.31,1.04,-1.19), Vector3(s*0.31,1.19,-1.43), 0.032, metal)
	_rod(chassis, Vector3(-0.31,1.19,-1.43), Vector3(0.31,1.19,-1.43), 0.032, metal)

func _handlebars() -> void:
	_rod(fork, Vector3(0,1.2,-0.05), Vector3(0,1.65,-0.09), 0.105, deep)
	for s in [1, -1]:
		var grip := Vector3(s*0.56,1.55,-0.24)
		_rod(fork, Vector3(0,1.63,-0.08), grip, 0.04, metal)
		_rod(fork, grip - Vector3.RIGHT*0.16, grip + Vector3.RIGHT*0.16, 0.062, rubber)
		grips.append(_marker(fork, "GripL" if s == 1 else "GripR", grip))
		var mirror := Vector3(s*0.96,1.96,0.19)
		_rod(fork, Vector3(s*0.36,1.64,-0.18), mirror, 0.021, metal)
		_oval(fork, mirror, Vector3(0.28,0.236,0.111), deep)
		_oval(fork, mirror - Vector3.BACK*0.031, Vector3(0.24,0.20,0.081), metal)
		_oval_named(fork, "BarSignal%s" % ("L" if s > 0 else "R"), grip + Vector3(s*0.12, 0.07, 0.04), Vector3(0.09, 0.07, 0.07), lamp_l if s > 0 else lamp_r)

func _lights() -> void:
	lens.emission_enabled = true
	lens.emission = Color("fff4c7")
	lens.emission_energy_multiplier = 0.72
	tail.emission_enabled = true
	tail.emission = Color("ff3924")
	glass.emission_enabled = true
	glass.emission = Color("eef6ff")
	glass.emission_energy_multiplier = 0.35
	_emit(lamp_l, Color("ffb14a"), 0.16)
	_emit(lamp_r, Color("ffb14a"), 0.16)
	_oval(fork, Vector3(0,1.63,-0.01), Vector3(0.63,0.51,0.53), mint)
	_rod(fork, Vector3(0,1.63,0.12), Vector3(0,1.63,0.24), 0.225, metal)
	_oval_named(fork, "Headlamp", Vector3(0,1.63,0.23), Vector3(0.39,0.39,0.10), lens)
	_oval_named(fork, "HeadlampGlass", Vector3(0,1.63,0.255), Vector3(0.28,0.28,0.05), glass)
	_oval(chassis, Vector3(0,0.76,-1.495), Vector3(0.50,0.22,0.13), deep)
	_oval_named(chassis, "TailLamp", Vector3(0,0.76,-1.54), Vector3(0.43,0.145,0.11), tail)
	_oval(chassis, Vector3(-0.12,0.76,-1.56), Vector3(0.16,0.09,0.06), lens)
	_oval(chassis, Vector3(0.12,0.76,-1.56), Vector3(0.16,0.09,0.06), lens)
	for s in [-1, 1]:
		var mat: StandardMaterial3D = lamp_l if s > 0 else lamp_r
		_oval_named(chassis, "SignalF%s" % ("L" if s > 0 else "R"), Vector3(s*0.35,1.15,1.334), Vector3(0.124,0.12,0.095), mat)
		_oval_named(chassis, "SignalR%s" % ("L" if s > 0 else "R"), Vector3(s*0.30,0.755,-1.45), Vector3(0.13,0.106,0.115), mat)
	_oval_named(fork, "Dash", Vector3(0,1.58,-0.18), Vector3(0.36,0.16,0.08), deep)
	_oval_named(fork, "DashGlass", Vector3(0,1.58,-0.155), Vector3(0.26,0.10,0.04), glass)
