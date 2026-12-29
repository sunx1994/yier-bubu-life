extends SceneTree
## Headless contract for the phase 03 city route skeleton and placeholder look.

const PHASE := preload("res://bear3d_phase3.tscn")
const DT := 1.0 / 60.0
var phase
var checks := 0
var failures: Array[String] = []

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		push_error(description)
		failures.append(description)

func settle(frames := 2) -> void:
	for i in frames:
		await process_frame

func run() -> void:
	phase = PHASE.instantiate()
	root.add_child(phase)
	await settle()
	check(phase.yier != null and phase.bubu != null, "city actors")
	check(phase.world.locations.size() == 4, "four route locations")
	check(phase.world.route_order == ["home", "cafe", "bridge", "office"], "route order")
	check(phase.route_target() == "cafe", "cafe is first target")
	check(phase.world.get_location("bridge").get("title", "") == "滨河大桥", "bridge marker")
	check(phase.world.get_node_or_null("HomeBlock") != null, "home block")
	check(phase.world.get_node_or_null("CafeBlock") != null, "cafe block")
	check(phase.world.get_node_or_null("BridgeDeck") != null, "bridge deck")
	check(phase.world.get_node_or_null("OfficeBlock") != null, "office block")
	check(phase.world.obstacle_boxes.size() == 3, "building collision boxes")
	check(phase.world.get_node_or_null("HomeRoof") != null, "home roof placeholder")
	check(phase.world.get_node_or_null("HomeSign") != null, "home sign")
	check(phase.world.get_node_or_null("CafeSign") != null, "cafe sign")
	check(phase.world.get_node_or_null("CafeAwning") != null, "cafe awning")
	check(phase.world.get_node_or_null("OfficeCanopy") != null, "office canopy")
	check(phase.world.get_node_or_null("OfficeSign") != null, "office sign")
	check(phase.world.get_node_or_null("BridgeRailL") != null, "bridge rail left")
	check(phase.world.get_node_or_null("RiverL") != null, "river left")
	check(phase.world.get_node_or_null("CityTree_0") != null, "roadside tree")
	check(phase.world.get_node_or_null("CafeCrosswalk") != null, "cafe crosswalk")
	check(phase.world.get_node_or_null("CityLamp_0") != null, "street lamp")
	var cafe_label := phase.world.get_node_or_null("CafeSign/Label") as Label3D
	check(cafe_label != null and cafe_label.text == "松果咖啡", "cafe sign text")
	var start: Vector3 = phase.yier.global_position
	phase.controller.step(Vector2(0, 1), 0.6, false)
	await settle()
	check(phase.yier.global_position.distance_to(start) > 0.8, "route movement")
	check(phase.yier.global_position.y == 0.0, "route stays on ground")
	check(phase.world.nearest_location(Vector3(0, 0, 11.5), 2.35) == "home", "home proximity")
	var along := Vector3(0.0, 0.0, 11.5)
	var blocked := false
	for i in 42:
		var nxt := along + Vector3(0.0, 0.0, -0.55)
		var got: Vector3 = phase.world.resolve_actor_motion(along, nxt)
		if got.distance_to(nxt) > 0.16:
			blocked = true
			break
		along = got
	check(not blocked, "road stays open through four stops")
	var into_home: Vector3 = phase.world.resolve_actor_position(Vector3(-6.3, 0.0, 11.5))
	check(into_home.distance_to(Vector3(-6.3, 0.0, 11.5)) > 0.4, "home still collides")
	phase.yier.global_position = phase.world.get_location("cafe").position
	phase.bubu.global_position = phase.yier.global_position + Vector3(1.8, 0, 0)
	check(phase.try_arrive(), "arrive cafe")
	check(phase.route_target() == "bridge", "bridge is second target")
	phase.yier.global_position = phase.world.get_location("bridge").position
	check(phase.try_arrive(), "arrive bridge")
	check(phase.route_target() == "office", "office is final target")
	phase.yier.global_position = phase.world.get_location("office").position
	check(phase.try_arrive(), "arrive office")
	check(phase.route_index == phase.world.route_order.size(), "route completion")
	check(phase.world.resolve_actor_position(Vector3(40, 0, 40)).x < 18.0, "city bounds resolve")
	phase.reset_route()
	check(phase.route_index == 1, "route reset index")
	check(phase.yier.global_position.distance_to(phase.HOME_YIER) < 0.02, "route reset yier")
	check(phase.bubu.global_position.distance_to(phase.HOME_BUBU) < 0.02, "route reset bubu")
	check(phase.camera.camera.current, "city camera active")
	var cfg := ConfigFile.new()
	check(cfg.load("res://project.godot") == OK, "read project.godot")
	check(str(cfg.get_value("application", "run/main_scene", "")).ends_with("main.tscn"), "default launch stays main")
	var wrap := ProjectSettings.globalize_path("res://docs/bear3d_lab/proof/wrap/pair_front.png")
	check(FileAccess.file_exists(wrap), "phase 01 proof kept")
	var phase2a := ProjectSettings.globalize_path("res://docs/bear3d_lab/proof/phase2a/idle.png")
	check(FileAccess.file_exists(phase2a), "phase 02.a proof kept")
	var phase2b := ProjectSettings.globalize_path("res://docs/bear3d_lab/proof/phase2b/handhold.png")
	check(FileAccess.file_exists(phase2b), "phase 02.b proof kept")
	phase.set_process(false)
	check_camera()
	check_walls()
	check_river()
	check_detours()
	check_navigation_samples()
	check_route(false, false)
	check_route(true, false)
	check_route(false, true)
	check_wrap()
	phase.reset_route()
	if DisplayServer.get_name() != "headless" and OS.get_cmdline_user_args().size() > 0:
		await capture_proof(OS.get_cmdline_user_args()[0])
	print("BEAR_PHASE3 ", "PASS" if failures.is_empty() else "FAIL", " / ", checks, " checks")
	if not failures.is_empty():
		for item in failures:
			print(" - ", item)
	quit(0 if failures.is_empty() else 1)

func press(code: Key) -> void:
	var key := InputEventKey.new()
	key.keycode = code
	key.pressed = true
	phase._unhandled_input(key)

func check_camera() -> void:
	for angle in [0.0, 0.42, PI / 4.0, PI / 2.0, -PI / 2.0, PI]:
		phase.reset_route()
		phase.camera.yaw = angle
		phase.camera.refresh()
		var axes: Basis = phase.camera.camera.global_basis
		var forward := -axes.z
		forward.y = 0
		var start: Vector3 = phase.yier.position
		phase.controller.step(Vector2(0, 1), DT)
		var after_w: Vector3 = phase.yier.position
		phase.controller.step(Vector2.RIGHT, DT)
		check((after_w - start).normalized().dot(forward.normalized()) > 0.999, "W follows camera at %s" % angle)
		check((phase.yier.position - after_w).normalized().dot(axes.x) > 0.999, "D follows camera at %s" % angle)
	phase.camera.dragging = true
	press(KEY_R)
	check(not phase.camera.dragging and phase.camera.forward_flat().is_equal_approx(Vector3.FORWARD), "reset looks down the road")

func check_walls() -> void:
	var w = phase.world
	for id in ["home", "cafe", "office"]:
		phase.reset_route()
		var start: Vector3 = w.get_location(id).position
		var into := Vector3.RIGHT if id == "cafe" else Vector3.LEFT
		var door: Vector3 = w.resolve_actor_motion(start, start + into * 14.0)
		check(door.distance_to(w.get_location(id).entrance) < 0.1, "sweep stops at " + id)
		for tangent in [Vector3.FORWARD, Vector3.BACK]:
			var step: Vector3 = tangent * phase.controller.walk_speed * DT
			var next: Vector3 = w.resolve_actor_motion(door, door + step + into * 0.02)
			check(next.is_equal_approx(door + step), "slide along %s %s" % [id, tangent])
		phase.yier.position = door
		phase.route_index = w.route_order.find(id)
		check(phase.try_arrive(), "E works at the door of " + id)
		check(w.nearest_location(start - into * 3.0, 2.35) == "", "opposite sidewalk excluded at " + id)
		var pivot := door + Vector3.UP * 1.28
		var lens: Vector3 = w.camera_safe_position(pivot, pivot + into * 10.0)
		check(lens.distance_to(pivot) > 3.0 and (lens - pivot).dot(into) < 0.62, "camera clears bear and wall at " + id)

func check_river() -> void:
	var w = phase.world
	var bridge: Vector3 = w.get_location("bridge").position
	for side in [-1.0, 1.0]:
		var rail: Vector3 = w.resolve_actor_motion(bridge, bridge + Vector3.RIGHT * side * 14.0)
		check(absf(rail.x * side - 2.19) < 0.001, "rail contact %s" % side)
		var along := rail + Vector3.FORWARD * 2.0
		check(w.resolve_actor_motion(rail, along + Vector3.RIGHT * side).is_equal_approx(along), "slide along rail %s" % side)
		for x in [3.1, 12.0, 17.38]:
			var north := Vector3(side * x, 0, 0.5)
			var south := Vector3(side * x, 0, -8.0)
			check(w.resolve_actor_motion(north, south).z > -0.1, "blocked on near bank %s" % north.x)
			check(w.resolve_actor_motion(south, north).z < -6.7, "blocked on far bank %s" % south.x)
		var edge := Vector3(side * 17.38, 0, 2)
		check(w.resolve_actor_motion(edge, Vector3(side * 22.0, 0, -8)).z > -0.1, "no bypass at map edge %s" % side)

func check_detours() -> void:
	var w = phase.world
	# Force a split across the cafe and then across the river outside the bridge.
	for path in [[Vector3(6, 0, 1), Vector3(6, 0, 8)], [Vector3(10, 0, 1), Vector3(10, 0, -8)]]:
		var pos: Vector3 = path[0]
		var goal: Vector3 = path[1]
		var clear := true
		for tick in 600:
			var waypoint: Vector3 = w.follow_waypoint(pos, goal, goal)
			pos = w.resolve_actor_motion(pos, pos.move_toward(waypoint, 0.08))
			clear = clear and pos.is_equal_approx(w.resolve_actor_position(pos))
			if pos.distance_to(goal) < 0.005:
				break
		check(clear and pos.distance_to(goal) < 0.005, "partner finds a legal detour to %s" % goal)

func check_navigation_samples() -> void:
	var nav = phase.world.navigation
	var rng := RandomNumberGenerator.new()
	rng.seed = 3753
	var invalid := 0
	var stuck := 0
	for i in 10000:
		var start: Vector3 = nav.project(Vector3(rng.randf_range(-21, 21), 0, rng.randf_range(-21, 21)))
		var goal := Vector3(rng.randf_range(-21, 21), 0, rng.randf_range(-21, 21))
		var result: Vector3 = nav.slide(start, goal)
		if result.distance_to(nav.project(result)) > 0.0001 or result.distance_to(start) > goal.distance_to(start) + 0.0001:
			invalid += 1
		if i >= 350:
			continue
		var pos := start
		goal = nav.project(goal)
		for tick in 650:
			if pos.distance_to(goal) < 0.005:
				break
			pos = nav.slide(pos, pos.move_toward(nav.waypoint(pos, goal), 0.15))
		if pos.distance_to(goal) > 0.005:
			stuck += 1
	check(invalid == 0, "random sweep stays legal and within step length")
	check(stuck == 0, "random projected endpoints remain reachable")
	print("CITY_NAV seed=3753 invalid=", invalid, "/10000 unreachable=", stuck, "/350")

# Drive the controller from home without placing either bear at a checkpoint.
func check_route(sprint: bool, swap: bool) -> void:
	press(KEY_R)
	var c = phase.controller
	var label := "run" if sprint else ("swap" if swap else "walk")
	var pace: float = c.run_speed if sprint else c.walk_speed
	var max_gap := 0.0
	var max_step := 0.0
	var valid := true
	check(not phase.try_arrive() and phase.route_target() == "cafe", "out-of-order E " + label)
	for stop in ["cafe", "bridge", "office", "home"]:
		var target: Vector3 = phase.world.get_location(stop).position
		var dz: float = target.z - c.lead().position.z
		for tick in roundi(absf(dz) / (pace * DT)):
			var prev: Vector3 = c.partner().position
			c.step(Vector2(0, -signf(dz)), DT, sprint)
			var pos: Vector3 = c.partner().position
			max_gap = maxf(max_gap, c.lead().position.distance_to(pos))
			max_step = maxf(max_step, prev.distance_to(pos))
			valid = valid and pos.is_equal_approx(phase.world.resolve_actor_position(pos))
		check(phase.world.nearest_location(c.lead().position) == stop, label + " reaches " + stop)
		if stop == "home":
			break
		var index: int = phase.route_index
		press(KEY_E)
		check(phase.route_index == index + 1, label + " advances at " + stop)
		if swap and stop == "cafe":
			press(KEY_TAB)
			check(c.lead_id == "bubu" and phase.camera.target == phase.bubu, "Tab at cafe follows Bubu")
		if stop == "office":
			var message: String = phase.route_message
			check(phase.route_target().is_empty() and not phase.try_arrive() and phase.route_message == message, "finish is final " + label)
			check("路线完成" in phase.hud.label.text, "HUD shows completion " + label)
	check(valid and max_gap < 3.0 and max_step <= 5.11 * DT, "partner stays close without teleporting " + label)
	print("CITY_ROUTE ", label, " max_gap=", max_gap, " max_partner_step=", max_step)

func capture(path: String, expect := Vector2i(1280, 720)) -> void:
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	check(img.get_size() == expect, "capture size " + path.get_file())
	check(img.save_png(path) == OK, "save " + path.get_file())

func frame_stop(at: Vector3, yaw: float, distance: float, pitch := 0.24) -> void:
	phase.yier.global_position = at + Vector3(-0.9, 0.0, 0.0)
	phase.bubu.global_position = at + Vector3(0.9, 0.0, 0.0)
	phase.yier.rotation.y = yaw
	phase.bubu.rotation.y = yaw
	phase.camera.set_target(phase.yier)
	phase.camera.set_partner(phase.bubu)
	phase.camera.yaw = yaw
	phase.camera.pitch = pitch
	phase.camera.distance = distance
	phase.camera.target_distance = distance
	phase.camera.refresh()
	phase.hud.refresh(phase)

func check_wrap() -> void:
	check(is_equal_approx(phase.yier.light_keep, 0.74), "yier day keep")
	check(is_equal_approx(phase.bubu.light_keep, 0.74), "bubu day keep")
	check(is_equal_approx(phase.yier.light_compress, 0.82), "yier day compress")
	check(is_equal_approx(phase.bubu.light_compress, 0.82), "bubu day compress")
	check(is_equal_approx(float(phase.yier.bear.materials["Plush"].get_shader_parameter("highlight_keep")), 0.74), "yier plush keep")
	check(is_equal_approx(float(phase.bubu.bear.materials["Plush"].get_shader_parameter("peak_compress")), 0.82), "bubu plush compress")
	var help := _help_text()
	check("F8 截图" in help and "F8 或 S" not in help, "HUD lists F8 only")
	var manual := ProjectSettings.globalize_path("res://docs/bear3d_lab/proof/phase3/manual")
	var before := _png_names(manual)
	press(KEY_S)
	var echo := InputEventKey.new()
	echo.keycode = KEY_S
	echo.pressed = true
	echo.echo = true
	phase._unhandled_input(echo)
	check(_png_names(manual) == before, "S does not screenshot")
	phase.reset_route()
	var z0: float = phase.yier.global_position.z
	phase.controller.step(Vector2(0, -1), 0.4, false)
	check(phase.yier.global_position.z > z0 + 0.3, "S walks back")
	var deck := phase.world.get_node("BridgeDeck") as MeshInstance3D
	var deck_mesh := deck.mesh as BoxMesh
	check(is_equal_approx(deck_mesh.size.z, phase.world.RIVER_WIDTH), "deck spans river")
	check(is_equal_approx(deck.position.z, phase.world.RIVER_Z), "deck centered on river")
	var south := phase.world.get_node("MainRoadS") as MeshInstance3D
	var south_mesh := south.mesh as BoxMesh
	var gap: float = (deck.position.z - deck_mesh.size.z * 0.5) - (south.position.z + south_mesh.size.z * 0.5)
	print("deck to office gap ", gap)
	check(gap <= 0.001, "no grass gap south of deck")
	var north := phase.world.get_node("MainRoadN") as MeshInstance3D
	var north_mesh := north.mesh as BoxMesh
	var north_gap: float = (north.position.z - north_mesh.size.z * 0.5) - (deck.position.z + deck_mesh.size.z * 0.5)
	check(north_gap <= 0.001, "no grass gap north of deck")
	check(phase.world.get_node_or_null("SidewalkL") == null, "sidewalk no longer spans river")
	var walk_n := phase.world.get_node("SidewalkLN") as MeshInstance3D
	var walk_s := phase.world.get_node("SidewalkLS") as MeshInstance3D
	var walk_n_mesh := walk_n.mesh as BoxMesh
	var walk_s_mesh := walk_s.mesh as BoxMesh
	check(walk_n.position.z - walk_n_mesh.size.z * 0.5 >= phase.world.river_north() - 0.02, "north sidewalk stops at bank")
	check(walk_s.position.z + walk_s_mesh.size.z * 0.5 <= phase.world.river_south() + 0.02, "south sidewalk stops at bank")
	var rail := phase.world.get_node("BridgeRailL/Top") as MeshInstance3D
	var rail_mesh := rail.mesh as BoxMesh
	check(is_equal_approx(rail_mesh.size.z, phase.world.RIVER_WIDTH), "rail spans river")
	var awning := phase.world.get_node("CafeAwning") as MeshInstance3D
	var awning_mesh := awning.mesh as BoxMesh
	check(awning_mesh.size.x <= 0.80 and awning.position.y >= 2.70, "cafe awning shortened and raised")
	for id in ["home", "cafe", "bridge", "office"]:
		var loc: Dictionary = phase.world.get_location(id)
		var ring := loc.node.get_node("ArrivalRing") as MeshInstance3D
		check(ring.mesh is TorusMesh, id + " ring is a hoop")
		var top: float = phase.world.arrival_ring_top(id)
		var surface := 0.11 if id == "bridge" else (0.081 if id == "cafe" or id == "office" else 0.06)
		print("ring ", id, " top ", top, " surface top ", surface)
		check(top > surface + 0.02, id + " ring above local surface")

func _help_text() -> String:
	for child in phase.hud.root.get_children():
		if child is Label:
			return child.text
	return ""

func _png_names(folder: String) -> PackedStringArray:
	var names: PackedStringArray = []
	if not DirAccess.dir_exists_absolute(folder):
		return names
	var dir := DirAccess.open(folder)
	if dir == null:
		return names
	dir.list_dir_begin()
	var item := dir.get_next()
	while item != "":
		if not dir.current_is_dir() and item.ends_with(".png"):
			names.append(item)
		item = dir.get_next()
	names.sort()
	return names

func _write_text(path: String, text: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	check(file != null, "write " + path.get_file())
	if file:
		file.store_string(text)

func _look_down_road() -> void:
	var c = phase.controller
	phase.camera.yaw = 0.0
	phase.camera.pitch = phase.START_PITCH
	phase.camera.distance = phase.START_DISTANCE
	phase.camera.target_distance = phase.START_DISTANCE
	phase.camera.set_target(c.lead())
	phase.camera.set_partner(c.partner())
	phase.camera.refresh()

func walk_to_x(x: float) -> void:
	_look_down_road()
	var c = phase.controller
	for tick in 240:
		if absf(c.lead().position.x - x) < 0.08:
			break
		c.step(Vector2(signf(x - c.lead().position.x), 0.0), DT, false)
	phase.camera.refresh()

func walk_to(stop: String, sprint: bool) -> void:
	_look_down_road()
	walk_to_x(0.0)
	var c = phase.controller
	var pace: float = c.run_speed if sprint else c.walk_speed
	var target: Vector3 = phase.world.get_location(stop).position
	var dz: float = target.z - c.lead().position.z
	var ticks: int = mini(900, maxi(8, roundi(absf(dz) / (pace * DT)) + 12))
	for tick in ticks:
		if is_zero_approx(dz):
			break
		c.step(Vector2(0, -signf(dz)), DT, sprint)
		if phase.world.nearest_location(c.lead().position) == stop:
			break
	phase.camera.refresh()
	phase.hud.refresh(phase)
	check(phase.world.nearest_location(c.lead().position) == stop, "continuous reach " + stop)

func capture_proof(folder: String) -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	if folder.trim_suffix("/").ends_with("wrap"):
		await capture_wrap(folder)
		return
	phase.set_process(false)
	root.size = Vector2i(1280, 720)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	phase.ui_hidden = false
	phase.hud.set_hidden(false)
	phase.reset_route()
	frame_stop(Vector3(0.0, 0.0, 11.5), 0.72, 10.4, 0.26)
	for i in 6:
		await process_frame
	await capture(folder.path_join("home.png"))
	frame_stop(Vector3(0.0, 0.0, 4.2), -2.35, 10.8, 0.28)
	for i in 6:
		await process_frame
	await capture(folder.path_join("cafe.png"))
	frame_stop(Vector3(0.0, 0.0, -3.4), 0.95, 11.4, 0.34)
	for i in 6:
		await process_frame
	await capture(folder.path_join("bridge.png"))
	frame_stop(Vector3(0.0, 0.0, -12.0), 0.78, 10.8, 0.26)
	for i in 6:
		await process_frame
	await capture(folder.path_join("office.png"))
	phase.reset_route()
	phase.hud.refresh(phase)
	for i in 6:
		await process_frame
	await capture(folder.path_join("ui_1280x720.png"))
	DisplayServer.window_set_size(Vector2i(1120, 630))
	root.size = Vector2i(1120, 630)
	phase.hud.refresh(phase)
	for i in 8:
		await process_frame
	await capture(folder.path_join("ui_1120x630.png"), Vector2i(1120, 630))
	root.size = Vector2i(1280, 720)
	DisplayServer.window_set_size(Vector2i(1280, 720))

func capture_wrap(folder: String) -> void:
	phase.set_process(false)
	root.size = Vector2i(1280, 720)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	phase.ui_hidden = false
	phase.hud.set_hidden(false)
	var manual := ProjectSettings.globalize_path("res://docs/bear3d_lab/proof/phase3/manual")
	var before := _png_names(manual)
	_write_text(folder.path_join("manual_before.txt"), "\n".join(before))
	press(KEY_R)
	for i in 8:
		await process_frame
	await capture(folder.path_join("start_day.png"))
	walk_to("cafe", true)
	for i in 6:
		await process_frame
	await capture(folder.path_join("cafe_run.png"))
	press(KEY_E)
	press(KEY_TAB)
	check(phase.controller.lead_id == "bubu" and phase.camera.target == phase.bubu, "Tab at cafe follows Bubu in wrap")
	var cafe_loc: Dictionary = phase.world.get_location("cafe")
	var cafe_door: Vector3 = cafe_loc.entrance
	var toward := Vector2(signf(cafe_door.x - phase.controller.lead().position.x), 0.0)
	for tick in 80:
		phase.controller.step(toward, DT, false)
		if phase.controller.lead().position.distance_to(cafe_door) < 0.16:
			break
	phase.camera.yaw = 1.12
	phase.camera.pitch = 0.16
	phase.camera.distance = 7.4
	phase.camera.target_distance = 7.4
	phase.camera.set_target(phase.controller.lead())
	phase.camera.set_partner(phase.controller.partner())
	phase.camera.refresh()
	phase.hud.refresh(phase)
	for i in 6:
		await process_frame
	await capture(folder.path_join("wall_camera.png"))
	walk_to("bridge", false)
	phase.camera.yaw = 0.0
	phase.camera.pitch = 0.42
	phase.camera.distance = 12.0
	phase.camera.target_distance = 12.0
	phase.camera.refresh()
	phase.hud.refresh(phase)
	for i in 6:
		await process_frame
	await capture(folder.path_join("walking_bridge.png"))
	for side in [1.0, -1.0]:
		for tick in 90:
			phase.controller.step(Vector2(side, 0.0), DT, false)
			if absf(phase.controller.lead().position.x) >= 2.18:
				break
		phase.camera.yaw = -side * 0.35
		phase.camera.pitch = 0.28
		phase.camera.distance = 9.6
		phase.camera.target_distance = 9.6
		phase.camera.refresh()
		for i in 5:
			await process_frame
		await capture(folder.path_join("rail_stop.png" if side > 0.0 else "rail_stop_l.png"))
	for tick in 90:
		phase.controller.step(Vector2(-signf(phase.controller.lead().position.x), 0.0), DT, false)
		if absf(phase.controller.lead().position.x) < 0.2:
			break
	press(KEY_E)
	walk_to("office", false)
	phase.camera.yaw = 0.72
	phase.camera.pitch = 0.26
	phase.camera.distance = 10.8
	phase.camera.target_distance = 10.8
	phase.camera.refresh()
	phase.hud.refresh(phase)
	for i in 6:
		await process_frame
	await capture(folder.path_join("office.png"))
	press(KEY_E)
	var done_message: String = phase.route_message
	press(KEY_E)
	check(phase.route_message == done_message, "repeat E keeps finish")
	walk_to("home", false)
	phase.camera.yaw = 0.0
	phase.camera.pitch = phase.START_PITCH
	phase.camera.distance = phase.START_DISTANCE
	phase.camera.target_distance = phase.START_DISTANCE
	phase.camera.refresh()
	phase.hud.refresh(phase)
	for i in 6:
		await process_frame
	await capture(folder.path_join("home_return.png"))
	press(KEY_R)
	check(phase.controller.lead_id == "yier" and phase.route_index == 1, "R restores yier and first target")
	phase.hud.refresh(phase)
	for i in 8:
		await process_frame
	await capture(folder.path_join("ui_1280x720.png"))
	press(KEY_H)
	for i in 6:
		await process_frame
	await capture(folder.path_join("hud_hidden.png"))
	press(KEY_H)
	DisplayServer.window_set_size(Vector2i(1120, 630))
	root.size = Vector2i(1120, 630)
	phase.hud.refresh(phase)
	for i in 8:
		await process_frame
	await capture(folder.path_join("ui_1120x630.png"), Vector2i(1120, 630))
	root.size = Vector2i(1280, 720)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	for i in 6:
		await process_frame
	press(KEY_F8)
	var echo := InputEventKey.new()
	echo.keycode = KEY_F8
	echo.pressed = true
	echo.echo = true
	phase._unhandled_input(echo)
	var after := _png_names(manual)
	_write_text(folder.path_join("manual_after.txt"), "\n".join(after))
	check(after.size() == before.size() + 1, "F8 saves one screenshot")
