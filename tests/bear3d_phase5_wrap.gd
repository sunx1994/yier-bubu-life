extends SceneTree
## Extra 05 dressing, poses, plate and wrap shots. Does not replace the core 83/157.
const Scene = preload("res://bear3d_phase5.tscn")
const Drive = preload("res://scripts/bear3d_lab/car_drive.gd")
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

func key(code: Key) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	p._unhandled_input(e)

func hold(code: Key, down: bool) -> void:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = down
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func frames(n := 3) -> void:
	for i in n:
		await process_frame
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw

func capture(tag: String, size := Vector2i(1280, 720)) -> void:
	if output.is_empty():
		return
	root.size = size
	DisplayServer.window_set_size(size)
	p.hud.refresh(p)
	await frames(4)
	check(root.get_texture().get_image().get_size() == size, "size " + tag)
	check(not p.screenshot(output.path_join(tag + ".png")).is_empty(), "write " + tag)

var _shot: Camera3D

func look(from: Vector3, to: Vector3) -> void:
	if p.sight:
		p.sight.restore()
	if p.camera:
		p.camera.set_process(false)
		p.camera.camera.current = false
	if _shot == null:
		_shot = Camera3D.new()
		_shot.fov = 40.0
		_shot.near = 0.08
		_shot.far = 90.0
		p.add_child(_shot)
	_shot.look_at_from_position(from, to)
	_shot.make_current()

func restore_cam() -> void:
	if _shot:
		_shot.current = false
	if p.camera:
		p.camera.set_process(true)
		p.camera.camera.make_current()

func check_dressing() -> void:
	var dress = p.get_node_or_null("Phase5Dressing")
	check(dress != null, "phase5 dressing")
	check(not dress.weather_on and dress._rain != null and not dress._rain.emitting, "weather default off")
	check(dress.find_children("*", "OmniLight3D", true, false).is_empty(), "no extra omni lights")
	for id in ["PhotoSpotBridge", "PhotoSpotBank"]:
		var spot: Node3D = p.world.get_node_or_null(id)
		check(spot != null, id)
		if spot:
			check(p.world.navigation.project(spot.position).is_equal_approx(spot.position), id + " walkable")
			check(absf(spot.position.x) > 2.9, id + " off lane")
	for part in ["HomeWindowNFrame", "CafeWindowNFrame", "OfficeWindow_1_0Frame", "HomeLampSign", "CafeLampSign", "OfficeLampSign"]:
		check(p.world.find_child(part, true, false) != null, "named " + part)
	var plate: Node3D = p.vehicle.get_node("Plate")
	var glyphs := 0
	for child in plate.get_children():
		if child is MeshInstance3D:
			check(child.position.z < 0.0, child.name + " faces rear")
			glyphs += 1
	check(glyphs >= 5, "five rear glyphs")
	check(absf(plate.position.z) < Drive.HALF_LENGTH, "plate inside hull")

func check_poses() -> void:
	key(KEY_F)
	check(p.riders == null, "dismount for poses")
	var rest_y: String = p.yier.pose_name
	var rest_b: String = p.bubu.pose_name
	key(KEY_P)
	await frames(3)
	check(p.photographing and p.yier.pose_name == "hello" and p.bubu.pose_name == "hello", "wave pose")
	hold(KEY_G, true)
	await frames(2)
	hold(KEY_G, false)
	await frames(1)
	check(p.yier.pose_name == "together" and p.bubu.pose_name == "together", "look pose")
	await capture("pose_together")
	hold(KEY_G, true)
	await frames(2)
	hold(KEY_G, false)
	await capture("pose_wave")
	key(KEY_ESCAPE)
	await frames(2)
	check(not p.photographing, "left photo")
	check(p.yier.pose_name == rest_y and p.bubu.pose_name == rest_b, "poses restored")
	check(p.yier.position.y == 0 and p.bubu.position.y == 0, "no pose teleport")
	key(KEY_F)
	check(p.riders != null, "remount")

func travel(stop: String) -> void:
	var dest: Vector3 = p.world.get_location(stop).position
	for i in 245:
		if p.drive.center.z - dest.z <= p.drive.speed * p.drive.speed / (2.0 * Drive.BRAKE):
			break
		p.ride_step(1, 0, false, DT)
		p.city_time.step(DT)
	for i in 68:
		p.ride_step(0, 0, true, DT)
		p.city_time.step(DT)
	key(KEY_E)
	check(p.drive.speed == 0 and p.drive.center.distance_to(dest) < 0.18, "wrap stop " + stop)

func run() -> void:
	if DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().is_empty():
		output = OS.get_cmdline_user_args()[0]
		DirAccess.make_dir_recursive_absolute(output)
	p = Scene.instantiate()
	root.add_child(p)
	p.set_process(false)
	await process_frame
	await process_frame
	check_dressing()
	p.city_time.automatic = false
	p.city_time.set_phase(0)
	p._set_view(2)
	await capture("day_front")
	var back: Vector3 = -p.drive.forward(p.drive.heading)
	look(p.vehicle.global_position + back * 4.3 + Vector3.UP * 1.05, p.vehicle.global_position + back * 2.5 + Vector3.UP * 0.52)
	await capture("plate_rear")
	restore_cam()
	p.city_time.set_phase(1)
	p._set_view(2)
	await capture("dusk_front")
	p.city_time.set_phase(2)
	await capture("night_front")
	look(Vector3(-1.55, 1.72, 9.35), Vector3(-4.08, 1.58, 11.6))
	await capture("night_home")
	look(Vector3(-0.45, 2.05, 4.2), Vector3(3.88, 1.82, 4.2))
	await capture("night_cafe")
	look(Vector3(-0.45, 2.45, -12.0), Vector3(-3.96, 2.35, -12.0))
	await capture("night_office")
	key(KEY_Q)
	look(Vector3(-1.55, 1.72, 9.35), Vector3(-4.08, 1.58, 11.6))
	await capture("night_light_home")
	key(KEY_Q)
	restore_cam()
	p.city_time.set_phase(0)
	p.reset_ride()
	await process_frame
	await check_poses()
	p.city_time.automatic = false
	p.city_time.set_phase(2)
	look(Vector3(6.4, 2.2, 0.4), Vector3(3.25, 0.4, 0.35))
	await capture("spot_bridge")
	look(Vector3(-1.35, 1.65, -5.15), Vector3(-3.25, 0.35, -7.20))
	await capture("spot_bank")
	var dress = p.get_node("Phase5Dressing")
	if p.city_time.detailed:
		dress.weather_on = true
	look(Vector3(4.2, 2.4, -3.4), Vector3(8.4, 1.6, -3.4))
	await capture("weather_on")
	dress.weather_on = false
	await capture("weather_off")
	restore_cam()
	p.reset_ride()
	p.city_time.automatic = false
	p.city_time.set_phase(0)
	travel("cafe")
	key(KEY_F)
	key(KEY_TAB)
	key(KEY_F)
	check(p.riders.driver == p.yier, "yier drives wrap")
	travel("bridge")
	p.city_time.set_phase(2)
	p._set_view(0)
	await capture("night_follow", Vector2i(1280, 720))
	travel("office")
	key(KEY_F)
	p.city_time.set_phase(2)
	await capture("office_1280")
	await capture("office_1120", Vector2i(1120, 630))
	root.size = Vector2i(1280, 720)
	DisplayServer.window_set_size(root.size)
	key(KEY_R)
	check(p.riders.driver == p.bubu and not p.photographing, "reset after wrap")
	print("BEAR_PHASE5_WRAP ", "PASS" if failures == 0 else "FAIL", " / ", checks, " checks")
	quit(1 if failures else 0)
