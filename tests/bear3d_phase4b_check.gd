extends SceneTree
## 04.b car contract. Pass -- /absolute/output/dir for real renderer captures.
const Scene = preload("res://bear3d_phase4b.tscn")
const Drive = preload("res://scripts/bear3d_lab/car_drive.gd")
const Navigation = preload("res://scripts/bear3d_lab/city_navigation.gd")
const DT := 1.0 / 60.0
var p
var checks := 0
var failures := 0
var output := ""

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)

func key(code: Key, echo := false) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	e.echo = echo
	p._unhandled_input(e)

func ticks(count: int, throttle := 0.0, turn := 0.0, brake := false) -> void:
	for i in count:
		p.ride_step(throttle, turn, brake, DT)

func seated(label: String) -> void:
	var driver = p.riders.driver
	var passenger = p.riders.passenger
	check(driver != passenger and driver.pose_name == "driving" and passenger.pose_name == "passenger", label + " roles")
	check(not driver.slot_on("Pack") and not passenger.slot_on("Pack"), label + " bags stowed")
	check(driver.bear.anchor("Seat").origin.distance_to(p.vehicle.driver_seat.global_position) < 0.002, label + " left seat")
	check(passenger.bear.anchor("Seat").origin.distance_to(p.vehicle.passenger_seat.global_position) < 0.002, label + " right seat")
	var separation: float = driver.bear.anchor("Head").origin.distance_to(passenger.bear.anchor("Head").origin)
	check(separation > 2.2, label + " head separation %.4f" % separation)
	for i in 2:
		var side := "GripL" if i == 0 else "GripR"
		var error: float = driver.bear.anchor(side).origin.distance_to(p.vehicle.grips[i].global_position)
		check(error < 0.025, label + " " + side + " wheel offset %.4f" % error)

func parked(label: String) -> void:
	check(p.riders == null and p.camera.target == p.controller.lead(), label + " walking camera")
	var offset: Vector3 = p.yier.position - p.bubu.position
	check(offset.length() >= 2.25, label + " distinct exits")
	check(absf(offset.dot(p.camera.right_flat())) > 2.1, label + " side by side in frame")
	for bear in [p.bubu, p.yier]:
		check(bear.position.y == 0 and bear.pose_name == "rest", label + " standing")
		check(p.world.navigation.project(bear.position).is_equal_approx(bear.position), label + " clear of car, walls and river")
		check(not p.parking_props.any(func(prop: Vector3): return prop.distance_to(bear.position) < 1.22), label + " clear of props")
		check(p.drive.can_board(bear.position, Drive.BOARD_REACH), label + " can reboard")
		for side in ["ArmL", "ArmR"]:
			var rig: Skeleton3D = bear.bear.rig
			check(rig.get_bone_pose_scale(rig.find_bone(side)).is_equal_approx(Vector3.ONE), label + " sleeve restored")

func controls() -> void:
	var car_id: int = p.vehicle.get_instance_id()
	check(p.is_driver() and p.riders.driver == p.bubu and p.riders.passenger == p.yier, "Bubu starts")
	check(p.vehicle.driver_seat.position.x > 0 and p.vehicle.passenger_seat.position.x < 0, "side by side")
	check(p.vehicle.tires.size() == 4 and p.vehicle.knuckles.size() == 2, "four wheels, front steering")
	check("副驾" in p.hud.crew.text and not "头盔" in p.hud.keys.text, "car HUD")
	seated("start")
	key(KEY_F, true)
	check(p.is_driver(), "F echo ignored")
	ticks(64, 1)
	check(p.drive.speed > 4 and p.drive.center.z < 10, "accelerate")
	key(KEY_F)
	check(p.riders != null, "cannot exit moving car")
	key(KEY_TAB)
	check(not p.is_driver() and p.controller.lead() == p.yier and p.riders.driver == p.bubu, "Tab preserves seats")
	ticks(1, 1, -1)
	check(p.drive.braking and p.drive.speed > 0 and p.drive.speed < 5, "progressive passenger stop")
	ticks(66, 1, -1)
	check(p.drive.speed == 0 and absf(p.drive.center.x) < 0.001, "passenger cannot drive")
	seated("after Tab")
	key(KEY_F)
	parked("passenger led")
	check(p.yier.slot_on("Pack") and p.bubu.slot_on("Pack"), "bags back")
	var here: Vector3 = p.yier.position
	p.yier.position = Vector3(-12,0,14)
	check(not p.toggle_ride() and p.riders == null, "no remote entry")
	p.yier.position = here
	var other: Vector3 = p.bubu.position
	p.bubu.position = Vector3(13,0,13)
	check(not p.toggle_ride() and p.riders == null, "wait for companion")
	p.bubu.position = other
	p.yier.set_slot("Pack", false)
	key(KEY_F)
	check(p.riders.driver == p.yier and p.is_driver(), "Yier takes the wheel")
	var stopped_at: Vector3 = p.drive.center
	for s in [1.0, -1.0]:
		ticks(40, 0, s)
		check(absf(p.drive.wheel_angle(s)) > absf(p.drive.wheel_angle(-s)), "inner wheel turns farther")
		check(p.vehicle.wheel.rotation.z * s > 0.3 and p.drive.center == stopped_at, "stationary steering")
		seated("steering %d" % s)
	for i in 10:
		key(KEY_F)
		check(not p.yier.slot_on("Pack") and p.bubu.slot_on("Pack"), "preserve separate clothing")
		key(KEY_TAB)
		key(KEY_F)
		check(p.riders.driver == p.controller.lead() and p.vehicle.get_instance_id() == car_id, "same car after swapping")
	key(KEY_F)
	p.yier.set_slot("Pack", true)
	key(KEY_R)
	ticks(29, 1, 1)
	check(p.drive.center.x < -0.1 and p.drive.steer > 0 and p.drive.roll == 0, "left turn with no lean")
	seated("moving left")
	key(KEY_R)
	ticks(52, -1, -1)
	var facing: Vector3 = p.drive.forward(p.drive.heading)
	var rear: Vector3 = p.drive.center - facing * Drive.AXLE
	check(p.drive.speed < 0 and p.drive.center.z > 12 and facing.x < 0 and rear.x > 0.01, "reverse steers rear to the right")
	seated("reverse")
	key(KEY_R)
	for i in 3:
		key(KEY_V)
		check(p.view_index == i and p.camera.target == p.vehicle, "vehicle camera cycle")
	key(KEY_H)
	check(not p.hud.root.visible, "HUD hidden")
	key(KEY_H)
	key(KEY_R)
	check(p.riders.driver == p.bubu and p.route_index == 1 and p.drive.speed == 0, "reset")

func limits() -> void:
	var nav = p.city_nav
	for sign_x in [-1, 1]:
		var bridge := Drive.new(nav, Vector3(0,0,-3.4))
		check(bridge.can_move(Vector3(sign_x*0.85,0,-3.4), PI), "inside rail")
		check(not bridge.can_move(Vector3(sign_x*0.90,0,-3.4), PI), "side hits rail")
		check(not bridge.can_move(bridge.center, PI + sign_x*0.61), "rotated corner hits rail")
		for i in 24:
			bridge.advance(1, sign_x, false, 0.1)
			if bridge.blocked:
				break
		check(bridge.blocked and bridge.speed == 0 and bridge.can_move(bridge.center, bridge.heading), "swept corner stops")
		var prior: Vector3 = bridge.center
		bridge.advance(-1, sign_x, false, 0.2)
		check(bridge.center.distance_to(prior) > 0.03, "back away from rail")
		var bank := Drive.new(nav, Vector3(12*sign_x,0,7))
		for i in 14:
			bank.advance(1, 0, false, 0.25)
		check(bank.blocked and bank.center.z - Drive.HALF_LENGTH >= -0.7, "cannot cross river beside bridge")
		var edge := Drive.new(nav, Vector3(0,0,0))
		for i in 36:
			edge.advance(sign_x, 0, false, 0.25)
		check(edge.blocked and edge.speed == 0 and absf(edge.center.z) + Drive.HALF_LENGTH <= 18.0, "front and rear limits")
	var fine := Drive.new(nav, Vector3(0,0,11.5))
	var coarse := Drive.new(nav, fine.center)
	for i in 60:
		fine.advance(1, 0.4, false, DT)
	for i in 10:
		coarse.advance(1, 0.4, false, 0.1)
	check(fine.center.distance_to(coarse.center) < 0.025 and absf(fine.heading - coarse.heading) < 0.004, "low FPS turning")
	var wall := Drive.new(nav, Vector3(0,0,11.5))
	wall.heading = -PI/2
	for i in 14:
		wall.advance(1, 0, false, 0.25)
	check(wall.blocked and wall.center.x - Drive.HALF_LENGTH >= -4.1, "home wall")
	var parked_nav := Navigation.new(nav.bounds, nav.footprints, [wall.parking_box()])
	check(wall.exits(parked_nav, p.parking_props).size() == 2, "wall exit")
	var trapped := Navigation.new(AABB(Vector3(-2,-1,-3), Vector3(4,2,6)), [], [])
	var saved = p.city_nav
	p.city_nav = trapped
	var saved_bounds: AABB = p.world.bounds
	p.world.bounds = trapped.bounds
	p.drive = Drive.new(trapped, Vector3.ZERO)
	ticks(1)
	check(not p.toggle_ride() and p.riders != null and p.is_driver(), "no split dismount in tight spot")
	p.city_nav = saved
	p.world.bounds = saved_bounds
	key(KEY_R)

func capture(tag: String, size := Vector2i(1280, 720)) -> void:
	if output.is_empty():
		return
	root.size = size
	DisplayServer.window_set_size(size)
	p.hud.refresh(p)
	for i in 4:
		await process_frame
	await RenderingServer.frame_post_draw
	check(root.get_texture().get_image().get_size() == size, "image size " + tag)
	check(not p.screenshot(output.path_join(tag + ".png")).is_empty(), "write " + tag)
	for card in p.hud.root.get_children():
		if card.visible:
			check(p.hud.root.get_rect().encloses(card.get_rect()), "panel fits " + tag)

func run() -> void:
	if DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().is_empty():
		output = OS.get_cmdline_user_args()[0]
		DirAccess.make_dir_recursive_absolute(output)
	p = Scene.instantiate()
	root.add_child(p)
	p.set_process(false)
	await process_frame
	controls()
	limits()
	check_dressing()
	await capture("start")
	check(not p.try_arrive(), "cannot skip cafe")
	for stop in ["cafe", "bridge", "office"]:
		var target: Vector3 = p.world.get_location(stop).position
		for i in 240:
			if p.drive.center.z - target.z <= p.drive.speed * p.drive.speed / (2.0 * Drive.BRAKE):
				break
			ticks(1, 1)
		if stop == "bridge":
			seated("crossing")
			await capture("crossing")
		ticks(64, 0, 0, true)
		print("CAR ", stop, " ", p.drive.center, " speed ", p.drive.speed)
		check(p.drive.center.distance_to(target) < 0.17 and p.drive.speed == 0, "stop " + stop)
		check(p.try_arrive(), "confirm " + stop)
		if stop == "bridge":
			p._set_view(2)
			await capture("pair")
		check(p.toggle_ride(), "two safe exits " + stop)
		parked(stop)
		if stop == "office":
			await capture("parked")
			break
		if stop == "cafe":
			key(KEY_TAB)
		check(p.toggle_ride() and p.riders.driver == p.yier, "Yier boards " + stop)
		seated(stop)
	check(p.route_index == 4 and not p.try_arrive(), "complete once")
	var cfg := ConfigFile.new()
	check(cfg.load("res://project.godot") == OK and cfg.get_value("application", "run/main_scene") == "res://main.tscn", "F5 unchanged")
	if not output.is_empty() and output.trim_suffix("/").ends_with("replay"):
		await capture_wrap(output.get_base_dir())
	print("BEAR_PHASE4B ", "PASS" if failures == 0 else "FAIL", " / ", checks, " checks")
	quit(1 if failures else 0)

func check_dressing() -> void:
	check(p.get_node_or_null("Phase4bDressing") != null, "car dressing")
	for id in ["ParkingHome", "ParkingCafe", "ParkingOffice"]:
		var bay: Node3D = p.world.get_node_or_null(id)
		check(bay != null, id)
		if bay:
			check(absf(bay.position.x) > 3.9, id + " off lane")
			check(absf(bay.position.z + 3.4) > 2.8, id + " off bridge")
			check(not p.parking_props.any(func(prop: Vector3): return prop.distance_to(bay.position) < 0.35), id + " not a dismount blocker")
	check(p.vehicle.driver_seat.position.is_equal_approx(Vector3(1.01, 0.89, -0.43)), "driver seat frozen")
	check(p.vehicle.passenger_seat.position.is_equal_approx(Vector3(-1.01, 0.89, -0.43)), "passenger seat frozen")
	check(p.vehicle.wheel.position.is_equal_approx(Vector3(1.01, 1.47, 0.13)), "wheel hub frozen")
	check(p.vehicle.wheel.name == "SteeringWheel", "wheel name")
	for part in ["Plate", "HeadlampL", "HeadlampR", "TailL", "TailR", "ArchFL", "ArchFR", "ArchRL", "ArchRR", "Dash", "Console"]:
		var node: Node3D = p.vehicle.get_node_or_null(part)
		check(node != null, "named " + part)
		if node:
			check(absf(node.position.x) < Drive.HALF_WIDTH and absf(node.position.z) < Drive.HALF_LENGTH, part + " inside hull")
	for side in ["L", "R"]:
		check(p.vehicle.get_node_or_null("Front" + side + "/TurnLamp") != null, "turn lamp " + side)
	key(KEY_R)
	ticks(16, 0, 1)
	check(p.vehicle.lamp_l.emission_energy_multiplier > 1.0 and p.vehicle.lamp_r.emission_energy_multiplier < 0.5, "left signal follows A")
	ticks(48, 0, -1)
	check(p.vehicle.lamp_r.emission_energy_multiplier > 1.0 and p.vehicle.lamp_l.emission_energy_multiplier < 0.5, "right signal follows D")
	key(KEY_F)
	p.notice_time = 0.0
	p.hud.refresh(p)
	check("靠近上车" in p.hud.tip.text, "both nearby can board")
	check(not "头盔" in p.hud.keys.text, "no helmet hint")
	var mate: Vector3 = p.controller.partner().position
	p.controller.partner().position = Vector3(13, 0, 13)
	p.notice_time = 0.0
	p.hud.refresh(p)
	check("等另一只熊" in p.hud.tip.text, "wait companion HUD")
	check(not ("靠近上车" in p.hud.tip.text), "no false board prompt")
	p.controller.partner().position = mate
	key(KEY_F)
	check(p.riders != null and p.riders.driver == p.bubu, "remount after HUD check")
	p._set_view(2)

func capture_wrap(folder: String) -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	key(KEY_R)
	p.ui_hidden = false
	p.hud.set_hidden(false)
	p._set_view(2)
	await capture_to(folder, "front")
	p._set_view(1)
	await capture_to(folder, "side")
	p._set_view(0)
	ticks(36, 1)
	await capture_to(folder, "follow")
	ticks(16, 0, 0, true)
	await capture_to(folder, "brake")
	key(KEY_TAB)
	p.hud.refresh(p)
	await capture_to(folder, "passenger")
	key(KEY_TAB)
	ticks(40, 0, 0, true)
	p.camera.yaw = p.drive.heading + PI + 0.92
	p.camera.pitch = 0.32
	p.camera.refresh()
	await capture_to(folder, "park_home")
	key(KEY_R)
	for stop in ["cafe", "bridge", "office"]:
		var target: Vector3 = p.world.get_location(stop).position
		for i in 240:
			if p.drive.center.z - target.z <= p.drive.speed * p.drive.speed / (2.0 * Drive.BRAKE):
				break
			ticks(1, 1)
		ticks(64, 0, 0, true)
		check(p.try_arrive(), "wrap E at " + stop)
		if stop == "cafe":
			p._set_view(1)
			await capture_to(folder, "park_cafe")
			key(KEY_F)
			key(KEY_TAB)
			key(KEY_F)
			check(p.riders.driver == p.yier, "wrap Yier drives")
			p._set_view(0)
			ticks(28, 1)
			await capture_to(folder, "pair_yier")
		if stop == "bridge":
			await capture_to(folder, "bridge_pair")
			ticks(12, 0, 1)
			await capture_to(folder, "rail")
			ticks(12, 0, -1)
		if stop == "office":
			await capture_to(folder, "park_office")
	key(KEY_R)
	ticks(24, -1)
	await capture_to(folder, "reverse")
	p.hud.refresh(p)
	await capture_to(folder, "ui_1280x720")
	await capture_to(folder, "ui_1120x630", Vector2i(1120, 630))
	root.size = Vector2i(1280, 720)
	DisplayServer.window_set_size(Vector2i(1280, 720))

func capture_to(folder: String, tag: String, size := Vector2i(1280, 720)) -> void:
	var previous := output
	output = folder
	await capture(tag, size)
	output = previous
