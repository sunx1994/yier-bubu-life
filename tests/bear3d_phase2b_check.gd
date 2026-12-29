extends SceneTree
## Headless contract for phase 02.b handhold and hug interactions.

const PHASE := preload("res://bear3d_phase2b.tscn")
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
	check(phase.interaction.mode == "free", "free starts first")
	check(phase.controller.companion_mode == "follow", "free uses follow mode")
	check(phase.camera.partner == phase.bubu, "camera tracks partner")
	check(phase.interaction.toggle_handhold(), "handhold starts near partner")
	await settle()
	check(phase.interaction.mode == "handhold", "handhold mode active")
	check(phase.controller.companion_mode == "handhold", "controller handhold mode active")
	check(phase.yier.pose_name == "handhold" and phase.bubu.pose_name == "handhold", "handhold poses applied")
	check(absf(phase.yier.global_position.distance_to(phase.bubu.global_position) - 1.12) < 0.08, "handhold distance")
	phase.yier.bear.rig.force_update_all_bone_transforms()
	phase.bubu.bear.rig.force_update_all_bone_transforms()
	var grip_y: float = phase.yier.bear.anchor("GripL").origin.y
	var grip_b: float = phase.bubu.bear.anchor("GripR").origin.y
	check(absf(grip_y - grip_b) < 0.28, "handhold grip height")
	check(grip_y > 0.55 and grip_y < 1.55, "handhold paw is mid-height")
	var grip_l: Vector3 = phase.yier.bear.anchor("GripL").origin
	var grip_r: Vector3 = phase.bubu.bear.anchor("GripR").origin
	var paw_gap := grip_l.distance_to(grip_r)
	check(paw_gap < 0.85, "handhold paws meet in the middle")
	check(paw_gap > 0.02, "handhold paws are not fused")
	check(phase.camera.target == phase.interaction.pair_pivot, "handhold camera aims at the pair")
	var before: Vector3 = phase.controller.lead().global_position
	var forward: Vector3 = phase.camera.forward_flat()
	for tick in 60:
		phase.controller.step(Vector2(0, 1), 1.0 / 60.0)
		phase.interaction.refresh()
		phase.camera.step(1.0 / 60.0)
	var travel: Vector3 = phase.controller.lead().global_position - before
	check(travel.dot(forward) > 2.1, "held W stays straight while holding hands")
	before = phase.controller.lead().global_position
	phase.controller.step(Vector2(0, 1), 0.45, false)
	phase.interaction.refresh()
	await settle()
	check(phase.controller.lead().global_position.distance_to(before) > 0.6, "handhold moves together")
	check(phase.yier.pose_name == "handhold" and phase.bubu.pose_name == "handhold", "handhold survives walk")
	phase.controller.switch_lead()
	phase.camera.set_target(phase.controller.lead())
	phase.interaction.refresh()
	check(phase.controller.lead_id == "bubu", "handhold switches lead")
	check(phase.interaction.mode == "handhold", "handhold survives switch")
	check(phase.camera.target == phase.interaction.pair_pivot, "handhold camera stays on the pair")
	check(absf(phase.yier.global_position.distance_to(phase.bubu.global_position) - 1.12) < 0.08, "switched handhold distance")
	check(phase.interaction.toggle_hug(), "hug starts near partner")
	await settle()
	check(phase.interaction.mode == "hug", "hug mode active")
	check(phase.controller.companion_mode == "hug", "controller hug mode active")
	check(phase.yier.pose_name == "hug" and phase.bubu.pose_name == "hug", "hug poses applied")
	check(absf(phase.yier.global_position.distance_to(phase.bubu.global_position) - 0.96) < 0.08, "hug distance")
	check(phase.camera.target == phase.interaction.pair_pivot, "hug camera aims at the pair")
	var toward := Vector3(sin(phase.camera.yaw), 0.0, cos(phase.camera.yaw))
	var yier_face := Vector3(sin(phase.yier.rotation.y), 0.0, cos(phase.yier.rotation.y))
	var bubu_face := Vector3(sin(phase.bubu.rotation.y), 0.0, cos(phase.bubu.rotation.y))
	check(yier_face.dot(toward) > 0.45, "hug yier faces camera")
	check(bubu_face.dot(toward) > 0.45, "hug bubu faces camera")
	var hug_yier: Vector3 = phase.yier.global_position
	phase.controller.step(Vector2(0, 1), 0.5, true)
	check(phase.yier.global_position.distance_to(hug_yier) < 0.02, "hug pauses movement")
	phase.interaction.toggle_hug()
	check(phase.interaction.mode == "free", "hug releases")
	phase.reset_pair()
	check(phase.yier.global_position.distance_to(phase.HOME_YIER) < 0.02, "reset yier")
	check(phase.bubu.global_position.distance_to(phase.HOME_BUBU) < 0.02, "reset bubu")
	check(phase.interaction.mode == "free", "reset clears interaction")
	var wrap := ProjectSettings.globalize_path("res://docs/bear3d_lab/proof/wrap/pair_front.png")
	check(FileAccess.file_exists(wrap), "phase 01 wrap proof kept")
	var phase2a := ProjectSettings.globalize_path("res://docs/bear3d_lab/proof/phase2a/idle.png")
	check(FileAccess.file_exists(phase2a), "phase 02.a proof kept")
	if DisplayServer.get_name() != "headless" and OS.get_cmdline_user_args().size() > 0:
		await capture_proof(OS.get_cmdline_user_args()[0])
	print("BEAR_PHASE2B ", "PASS" if failures.is_empty() else "FAIL", " / ", checks, " checks")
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
	phase.set_process(false)
	root.size = Vector2i(1280, 720)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	phase.ui_hidden = false
	phase.hud.set_hidden(false)
	phase.reset_pair()
	phase.camera.refresh()
	phase.hud.refresh(phase)
	for i in 6:
		await process_frame
	await capture(folder.path_join("free.png"))
	phase.interaction.toggle_handhold()
	phase.camera.refresh()
	phase.hud.refresh(phase)
	for i in 4:
		await process_frame
	await capture(folder.path_join("handhold.png"))
	for i in 14:
		phase.controller.step(Vector2(0.35, 1.0), 0.05, false)
		phase.interaction.refresh()
		phase.camera.step(0.05)
		await process_frame
	for i in 8:
		phase.interaction.refresh()
		phase.camera.step(0.05)
		await process_frame
	phase.hud.refresh(phase)
	await capture(folder.path_join("handhold_turn.png"))
	phase.controller.switch_lead()
	phase.camera.set_target(phase.controller.lead())
	phase.camera.set_partner(phase.controller.partner())
	phase.interaction.refresh()
	phase.camera.refresh()
	phase.hud.refresh(phase)
	for i in 4:
		await process_frame
	await capture(folder.path_join("handhold_switch.png"))
	phase.interaction.toggle_hug()
	phase.camera.refresh()
	phase.hud.refresh(phase)
	for i in 8:
		phase.interaction.refresh()
		phase.camera.step(0.05)
		await process_frame
	phase.hud.refresh(phase)
	await capture(folder.path_join("hug.png"))
	phase.reset_pair()
	phase.camera.refresh()
	phase.hud.refresh(phase)
	for i in 4:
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
