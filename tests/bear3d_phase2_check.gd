extends SceneTree
## Headless contract for the independent phase 02.a walking sandbox.

const PHASE := preload("res://bear3d_phase2.tscn")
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
	check(phase.yier != null and phase.bubu != null, "phase actors")
	check(phase.controller.lead_id == "yier", "yier starts as lead")
	check(phase.yier.global_position.distance_to(phase.bubu.global_position) < 2.7, "pair starts together")
	var start: Vector3 = phase.yier.global_position
	phase.controller.step(Vector2(0, 1), 0.5, false)
	await settle()
	check(phase.yier.global_position.distance_to(start) > 0.7, "W movement advances lead")
	check(phase.controller.state == "walk", "walking state")
	check(phase.yier.pose_name == "walk", "walking pose applied")
	check(phase.yier.global_position.y == 0.0, "walk stays on ground")
	var partner_gap: float = phase.yier.global_position.distance_to(phase.bubu.global_position)
	check(partner_gap < 3.2, "partner follows lead")
	var yier_before: Vector3 = phase.yier.global_position
	var bubu_before: Vector3 = phase.bubu.global_position
	phase.controller.switch_lead()
	check(phase.controller.lead_id == "bubu", "Tab switches lead")
	check(phase.yier.global_position.distance_to(yier_before) < 0.02, "switch keeps yier position")
	check(phase.bubu.global_position.distance_to(bubu_before) < 0.02, "switch keeps bubu position")
	check(phase.camera.target == phase.bubu, "camera follows new lead")
	phase.controller.step(Vector2(0, 1), 0.5, true)
	await settle()
	check(phase.controller.state == "run", "run state")
	check(phase.bubu.global_position.distance_to(bubu_before) > 0.9, "run advances new lead")
	phase.controller.lead_id = "yier"
	phase.camera.set_target(phase.yier)
	phase.yier.global_position = Vector3(0, 0, -1.0)
	phase.bubu.global_position = Vector3(2.0, 0, -1.0)
	phase.controller.step(Vector2(0, 1), 1.5, false)
	await settle()
	check(phase.yier.global_position.z > -2.95, "wall blocks lead movement")
	check(phase.world.resolve_actor_position(Vector3(20, 0, 20)).x < 12.0, "world bounds resolve")
	phase.camera.refresh()
	check(phase.camera.camera.global_position.is_finite(), "camera position finite")
	check(phase.camera.camera.current, "third person camera active")
	check(phase.world.obstacle_boxes.size() == 3, "three sandbox obstacles")
	check(phase.world.get_node_or_null("LowWall") != null, "low wall visual")
	check(phase.world.get_node_or_null("TreeBlock") != null, "tree visual")
	check(phase.world.get_node_or_null("Planter") != null, "planter visual")
	check(phase.world.get_node_or_null("ParkSign") != null, "park sign")
	check(phase.world.get_node_or_null("LampNorthL") != null, "path lamp")
	check(phase.camera.target_distance >= 8.0, "opening camera shows the pair")
	check(phase.hud != null and phase.hud.label != null, "hud exists")
	check(phase.hud.label.text.contains("低墙"), "hud names obstacle zone")
	var moved: Vector3 = phase.yier.global_position
	phase.set_process(false)
	phase.reset_pair()
	check(phase.controller.lead_id == "yier", "reset restores yier lead")
	check(phase.yier.global_position.distance_to(phase.HOME_YIER) < 0.02, "reset restores yier")
	check(phase.bubu.global_position.distance_to(phase.HOME_BUBU) < 0.02, "reset restores bubu")
	check(phase.yier.global_position.distance_to(moved) > 0.4, "reset is not a no-op")
	phase.set_process(true)
	var cfg := ConfigFile.new()
	check(cfg.load("res://project.godot") == OK, "read project.godot")
	var main_scene := str(cfg.get_value("application", "run/main_scene", ""))
	check(main_scene.ends_with("main.tscn"), "default launch stays main.tscn")
	var wrap := ProjectSettings.globalize_path("res://docs/bear3d_lab/proof/wrap/pair_front.png")
	check(FileAccess.file_exists(wrap), "phase 01 wrap proof kept")
	if DisplayServer.get_name() != "headless" and OS.get_cmdline_user_args().size() > 0:
		await capture_proof(OS.get_cmdline_user_args()[0])
	print("BEAR_PHASE2 ", "PASS" if failures.is_empty() else "FAIL", " / ", checks, " checks")
	if not failures.is_empty():
		for item in failures:
			print(" - ", item)
	quit(0 if failures.is_empty() else 1)

func capture(path: String, expect := Vector2i(1280, 720)) -> void:
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	check(img.get_size() == expect, "capture size " + path.get_file())
	check(img.save_png(path) == OK, "save " + path.get_file())

func capture_proof(folder: String) -> void:
	DirAccess.make_dir_recursive_absolute(folder)
	DirAccess.make_dir_recursive_absolute(folder.path_join("frames"))
	phase.set_process(false)
	root.size = Vector2i(1280, 720)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	phase.ui_hidden = false
	phase.hud.set_hidden(false)
	phase.reset_pair()
	phase.camera.refresh()
	phase.hud.refresh(phase)
	for i in 8:
		await process_frame
	await capture(folder.path_join("idle.png"))
	for i in 18:
		phase.controller.step(Vector2(0, 1), 0.05, true)
		phase.camera.step(0.05)
		await process_frame
	phase.hud.refresh(phase)
	await capture(folder.path_join("walk.png"))
	phase.controller.switch_lead()
	phase._bind_camera()
	phase.camera.refresh()
	phase.hud.refresh(phase)
	for i in 6:
		await process_frame
	await capture(folder.path_join("switched.png"))
	phase.reset_pair()
	for i in 16:
		phase.controller.step(Vector2(0, 1), 0.04, false)
		phase.camera.step(0.04)
		phase.hud.refresh(phase)
		await process_frame
		if i % 2 == 0:
			await capture(folder.path_join("frames/%02d.png" % (i / 2)))
	phase.reset_pair()
	phase.camera.refresh()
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
