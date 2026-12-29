extends SceneTree
## Phase 04.a contract. Replay the route with real acceleration and brake
## distance. Optional graphical invocation: -- /absolute/capture/directory
const SCENE := preload("res://bear3d_phase4.tscn")
const Drive = preload("res://scripts/bear3d_lab/scooter_drive.gd")
const DT := 1.0 / 60.0
var p
var checks := 0
var failures: Array[String] = []
var output := ""

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, what: String) -> void:
	checks += 1
	if not ok:
		failures.append(what)
		push_error(what)

func key(code: Key, echo := false) -> void:
	var event := InputEventKey.new()
	event.pressed = true
	event.keycode = code
	event.echo = echo
	p._unhandled_input(event)

func ticks(count: int, throttle := 0.0, turn := 0.0, brake := false) -> void:
	for tick in count:
		p.ride_step(throttle, turn, brake, DT)

func seated(label: String) -> void:
	var driver = p.riders.driver
	var rear = p.riders.passenger
	check(driver != rear and driver.pose_name == "riding" and rear.pose_name == "pillion", label + " roles")
	check(not driver.slot_on("Pack"), label + " driver pack stowed")
	check(driver.bear.anchor("Seat").origin.distance_to(p.bike.driver_seat.global_position) < 0.002, label + " front seat")
	check(rear.bear.anchor("Seat").origin.distance_to(p.bike.passenger_seat.global_position) < 0.002, label + " rear seat")
	for i in 2:
		var grip := "GripL" if i == 0 else "GripR"
		var front_error: float = driver.bear.anchor(grip).origin.distance_to(p.bike.grips[i].global_position)
		var rear_error: float = rear.bear.anchor(grip).origin.distance_to(p.riders.waist_target(1 if i == 0 else -1))
		check(front_error < 0.025, label + " handle %s offset %.3f" % [grip, front_error])
		check(rear_error < 0.025, label + " waist %s offset %.3f" % [grip, rear_error])
	check(driver.bear.anchor("Head").origin.distance_to(rear.bear.anchor("Head").origin) > 1.88, label + " head clearance")

func grounded(label: String) -> void:
	check(p.riders == null and p.camera.target == p.controller.lead(), label + " back on foot")
	check(p.yier.position.distance_to(p.bubu.position) > 2.2, label + " separate landings")
	for bear in [p.yier, p.bubu]:
		check(bear.position.y == 0 and bear.pose_name == "rest", label + " feet down")
		check(p.world.resolve_actor_position(bear.position).is_equal_approx(bear.position), label + " outside bike and walls")
		check(not p.parking_props.any(func(point: Vector3): return point.distance_to(bear.position) < 1.22), label + " clear of props")
		var rig: Skeleton3D = bear.bear.rig
		check(rig.get_bone_pose_scale(rig.find_bone("ArmL")).is_equal_approx(Vector3.ONE), label + " restore arms")

func check_controls() -> void:
	var bike_id: int = p.bike.get_instance_id()
	check(p.is_driver() and p.riders.driver == p.bubu, "Bubu drives first")
	seated("start")
	key(KEY_F, true)
	check(p.is_driver(), "ignore held F")
	ticks(72, 1)
	check(p.drive.speed > 4 and p.drive.center.z < 10, "accelerate")
	check(not p.toggle_ride() and p.riders != null, "no moving dismount")
	var at: Vector3 = p.drive.center
	key(KEY_TAB)
	check(p.controller.lead() == p.yier and p.riders.driver == p.bubu, "switch to passenger keeps seats")
	ticks(1, 1, 1)
	check(p.drive.speed > 0 and p.drive.speed < 4.92, "controlled braking, no instant stop")
	ticks(65, 1, 1)
	check(p.drive.speed == 0 and p.drive.center.distance_to(at) < 1.5 and absf(p.drive.center.x) < 0.001, "passenger cannot override brake or steer")
	seated("after tab")
	key(KEY_F)
	grounded("stop")
	check(p.bubu.slot_on("Pack"), "restore Bubu pack")
	p.yier.set_slot("Pack", false)
	key(KEY_F)
	check(p.riders.driver == p.yier, "active bear becomes driver on boarding")
	seated("Yier")
	ticks(38, 1, 1)
	check(p.drive.center.x < -0.03 and p.drive.roll < 0, "left and lean")
	seated("steering")
	ticks(45, 0, 0, true)
	check(p.drive.speed == 0 and p.drive.roll == 0, "space stops and uprights")
	key(KEY_F)
	grounded("turn")
	check(not p.yier.slot_on("Pack"), "initially absent pack stays off")
	p.yier.set_slot("Pack", true)
	key(KEY_R)
	key(KEY_F)
	key(KEY_TAB)
	key(KEY_F)
	check(p.riders.driver == p.yier, "switch driver on foot")
	ticks(40, 1, -1)
	check(p.drive.center.x > 0.04 and p.drive.roll > 0, "right and lean")
	seated("right")
	key(KEY_R)
	ticks(46, -1)
	check(p.drive.center.z > 12 and p.drive.speed < 0, "reverse")
	key(KEY_R)
	check(p.drive.speed == 0 and p.route_index == 1 and p.is_driver(), "reset during ride")
	ticks(24, 0, 1)
	seated("Bubu full lock")
	key(KEY_F)
	key(KEY_TAB)
	key(KEY_F)
	ticks(24, 0, -1)
	seated("Yier full lock")
	key(KEY_R)
	for i in 6:
		key(KEY_F)
		key(KEY_TAB)
		key(KEY_F)
	check(p.riders.driver == p.bubu and p.bike.get_instance_id() == bike_id and p.get_children().filter(func(n): return n.get_script() == p.Scooter).size() == 1, "one bike after repeated swaps")
	key(KEY_F)
	var lead = p.controller.lead()
	var old: Vector3 = lead.position
	for i in 135:
		p.controller.step(Vector2(0,1), DT)
	check(lead.position.distance_to(old) > 4.0 and not p.toggle_ride(), "walk away and no remote boarding")
	key(KEY_R)
	# No valid pair of exits must leave both bears mounted and controllable.
	var saved: Array[Vector3] = p.parking_props.duplicate()
	for x in range(-3, 4):
		for z in range(-3, 4):
			p.parking_props.append(p.drive.center + Vector3(x, 0, z))
	check(not p.toggle_ride() and p.is_driver() and p.world.navigation == p.city_nav, "no partial dismount")
	p.parking_props.assign(saved)
	seated("failed exit")

func check_limits() -> void:
	for side in [-1.0, 1.0]:
		var nav = p.city_nav
		var turning := Drive.new(nav, Vector3(0,0,-3.4))
		for tick in 180:
			turning.advance(1, side, false, DT)
			if turning.blocked:
				break
		check(turning.blocked and turning.speed == 0, "full turn stops on contact even with throttle held")
		var sim := Drive.new(nav, Vector3(0,0,-3.4))
		sim.heading = side * PI/2
		for frame in 12:
			sim.advance(1,0,false,0.25)
		check(sim.blocked and sim.speed == 0 and absf(sim.center.x) < 0.9, "stop at bridge rail")
		sim.advance(-1,0,false,0.20)
		check(sim.speed < 0, "can back away")
		var bank := Drive.new(nav, Vector3(12*side,0,4))
		for frame in 12:
			bank.advance(1,0,false,0.25)
		check(bank.blocked and bank.center.z > 1.2, "bank stops both wheels")
		var edge := Drive.new(nav, Vector3(0,0,0))
		for frame in 28:
			edge.advance(1,0,false,0.25)
		check(edge.blocked and edge.center.z > -16.1, "map boundary")
	# Place a fixture on the bridge facing along the rail. Test each side,
	# then park facing a building. No fixtures are used in the route replay.
	for start in [Vector3(-1.65,0,-3.4), Vector3(1.65,0,-3.4), Vector3(0,0,4.2)]:
		p.reset_ride()
		p.drive.center = start
		if start.z > 0:
			p.drive.heading = PI/2
			ticks(110,1)
			check(p.drive.blocked and p.drive.center.x < 2.0, "stop before cafe")
		ticks(1)
		check(p.toggle_ride(), "safe dismount at %s" % start)
		grounded("tight parking")
		check(p.toggle_ride(), "reboard in place")
	var normal := Drive.new(p.city_nav, Vector3(0,0,11.5))
	var coarse := Drive.new(p.city_nav, normal.center)
	for i in 60:
		normal.advance(1,0.35,false,DT)
	for i in 5:
		coarse.advance(1,0.35,false,0.2)
	check(normal.center.distance_to(coarse.center) < 0.025, "low frame rate trajectory")
	p.reset_ride()

func capture(tag: String, size := Vector2i(1280,720)) -> void:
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
	for item in p.hud.root.get_children():
		if item.visible:
			check(p.hud.root.get_rect().encloses(item.get_rect()), "instruments on screen " + tag)

func run() -> void:
	if DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().is_empty():
		output = OS.get_cmdline_user_args()[0]
		DirAccess.make_dir_recursive_absolute(output)
	p = SCENE.instantiate()
	root.add_child(p)
	p.set_process(false)
	await process_frame
	check_controls()
	check_limits()
	check_dressing()
	await capture("start")
	check(not p.try_arrive(), "cannot skip cafe")
	for stop in ["cafe", "bridge", "office"]:
		var target: Vector3 = p.world.get_location(stop).position
		for i in 240:
			var stopping: float = p.drive.speed * p.drive.speed / 18.0
			if p.drive.center.z - target.z <= stopping:
				break
			ticks(1, 1)
		print("RIDE ", stop, " approach ", p.drive.center, " speed ", p.drive.speed)
		if stop == "bridge":
			seated("crossing")
			await capture("crossing")
		ticks(52, 0, 0, true)
		check(p.drive.center.distance_to(target) < 0.16, "stop at " + stop)
		check(p.try_arrive(), "riding E at " + stop)
		if stop == "cafe":
			key(KEY_F)
			grounded("cafe")
			key(KEY_TAB)
			key(KEY_F)
			check(p.riders.driver == p.yier, "Yier now drives to bridge")
		if stop == "bridge":
			key(KEY_V)
			key(KEY_V)
			key(KEY_H)
			check(p.ui_hidden and not p.hud.root.visible, "hide controls")
			await capture("pair")
			key(KEY_H)
			key(KEY_V)
			check(p.view_index == 0 and p.camera.target == p.bike, "cycle riding views")
	check(p.route_target() == "" and not p.try_arrive(), "finish once")
	key(KEY_F)
	grounded("office")
	await capture("parked", Vector2i(1120,630))
	key(KEY_R)
	check(p.bubu == p.controller.lead() and p.camera.target == p.bike, "reset restores driver and camera")
	var cfg := ConfigFile.new()
	check(cfg.load("res://project.godot") == OK and cfg.get_value("application", "run/main_scene") == "res://main.tscn", "F5 unchanged")
	if not output.is_empty() and output.trim_suffix("/").ends_with("replay"):
		await capture_wrap(output.get_base_dir())
	print("BEAR_PHASE4 ", "PASS" if failures.is_empty() else "FAIL", " / ", checks, " checks")
	quit(0 if failures.is_empty() else 1)

func check_dressing() -> void:
	for side in ["L", "R"]:
		var bar = p.bike.get_node("Chassis/Steering/BarSignal" + side)
		for end in ["F", "R"]:
			var lamp = p.bike.get_node("Chassis/Signal" + end + side)
			check(lamp.material_override == bar.material_override and lamp.position.x * bar.position.x > 0, "turn lamps agree " + end + side)
	check(p.get_node_or_null("Phase4Dressing") != null, "phase 04 dressing node")
	check(p.world.get_node_or_null("ParkingHome") != null, "home parking mark")
	check(p.world.get_node_or_null("ParkingCafe") != null, "cafe parking mark")
	check(p.world.get_node_or_null("ParkingOffice") != null, "office parking mark")
	check(p.bike.get_node_or_null("Chassis/Steering/Headlamp") != null, "named headlamp")
	check(p.bike.get_node_or_null("Chassis/TailLamp") != null, "named tail lamp")
	check(p.bike.get_node_or_null("Chassis/SeatPadFront") != null, "front seat pad")
	check(p.bike.get_node_or_null("Chassis/FootpegL") != null, "left footpeg")
	var yhat: Node = p.yier.bear.rig.get_node_or_null("CoupleHelmet")
	var bhat: Node = p.bubu.bear.rig.get_node_or_null("CoupleHelmet")
	check(yhat != null and bhat != null, "helmet on each bear")
	check(p.yier.bear.rig.find_children("CoupleHelmet", "", true, false).size() == 1, "yier helmet not stacked")
	check(p.bubu.bear.rig.find_children("CoupleHelmet", "", true, false).size() == 1, "bubu helmet not stacked")
	check(yhat.visible and bhat.visible, "helmets follow riding")
	p.hud.refresh(p)
	check("驾驶" in p.hud.identity.text, "HUD names driver")
	check("后座" in p.hud.crew.text, "HUD names passenger")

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
	ticks(40, 0, 0, true)
	p.camera.yaw = p.drive.heading + PI + 0.92
	p.camera.pitch = 0.32
	p.camera.refresh()
	await capture_to(folder, "park_home")
	var dress = p.get_node("Phase4Dressing")
	dress.helmets_on = false
	dress._sync()
	await capture_to(folder, "helmets_off")
	dress.helmets_on = true
	dress._sync()
	await capture_to(folder, "helmets_on")
	key(KEY_R)
	for stop in ["cafe", "bridge", "office"]:
		var target: Vector3 = p.world.get_location(stop).position
		for i in 240:
			var stopping: float = p.drive.speed * p.drive.speed / 18.0
			if p.drive.center.z - target.z <= stopping:
				break
			ticks(1, 1)
		ticks(52, 0, 0, true)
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
			ticks(18, 0, 1)
			ticks(8, 0, 0, true)
			await capture_to(folder, "rail")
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
