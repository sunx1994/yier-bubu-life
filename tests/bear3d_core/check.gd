extends SceneTree
## No main scene or player state. Headless checks the rig/wardrobe contract.
## In a graphics window, supply -- /absolute/output to capture the evidence.
const STUDIO := preload("res://bear3d_core.tscn")
const Bear = preload("res://scripts/bear3d_core/bear.gd")
var studio
var failures: Array[String] = []
var checks := 0
var output := ""

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		push_error(description)
		failures.append(description)

func check_rig(actor: Bear) -> void:
	check(actor.rig.get_bone_count() == Bear.JOINTS.size(), "skeleton contract")
	for joint in Bear.JOINTS:
		check(actor.rig.find_bone(joint) >= 0, "missing " + joint)
		check(actor.anchor(joint).is_finite(), "bad anchor " + joint)
	for part: MeshInstance3D in actor.parts.values():
		check(part.skin != null, "unskinned " + str(part.name))
		for i in part.mesh.get_surface_count():
			check(part.get_surface_override_material(i) is ShaderMaterial, "unbound shader")
	check(actor.detailed and actor.materials.Cheeks.next_pass != null, "start in B")
	check(actor.anchor("GripR").origin.y < actor.anchor("Head").origin.y, "grip below head")
	var grip := actor.anchor("GripR")
	actor.set_hello(true)
	actor.rig.force_update_all_bone_transforms()
	check(actor.anchor("GripR").origin.distance_to(grip.origin) > 0.20, "hand moves")
	actor.set_hello(false)
	actor.rig.force_update_all_bone_transforms()
	check(actor.anchor("GripR").is_equal_approx(grip), "restores rest pose")

func check_slots(actor: Bear, other: Bear) -> void:
	for mask in range(16):
		for i in Bear.SLOTS.size():
			actor.set_slot(Bear.SLOTS[i], bool(mask & (1 << i)))
		for i in Bear.SLOTS.size():
			var key: String = Bear.SLOTS[i]
			var equipped := bool(mask & (1 << i))
			check(actor.parts[key].visible == equipped, key + " selection")
			if key != "Pack":
				check(actor.parts["Bare"+key].visible != equipped, key + " coverage")
			check(other.parts[key].visible, "partner changed " + key)
		check(actor.parts.Body.visible, "face, ears and tail stay visible")
		check(actor.parts.Belly.visible == (mask & 3 == 0), "complete belly")
		check(actor.parts.Tucked.visible == (mask & 3 == 2), "tucked belly")
	actor.set_outfit(true)
	actor.set_detail(false)
	check(actor.materials.Cheeks.next_pass == null, "A has no extra pass")
	check(other.materials.Cheeks.get_shader_parameter("detailed") == true, "independent materials")
	actor.set_detail(true)

func input_key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	studio._unhandled_key_input(event)

func capture(label: String) -> Image:
	for i in 3: await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	check(img.get_size() == Vector2i(1280, 720), "capture resolution")
	check(img.save_png(output.path_join(label+".png")) == OK, "save " + label)
	return img

func samples() -> void:
	for i in 20: await process_frame
	var times := PackedFloat64Array()
	var start := Time.get_ticks_usec()
	var before := start
	for i in 120:
		await process_frame
		var now := Time.get_ticks_usec()
		times.append((now - before)/1000.0)
		before = now
	times.sort()
	print("Static pair, B / 120 intervals / cap ", Engine.max_fps,
		" / FPS %.2f, p95 %.2f ms, max %.2f ms" % [120000000.0/(before-start),times[113],times[-1]])

func run() -> void:
	studio = STUDIO.instantiate()
	root.add_child(studio)
	await process_frame
	var y: Bear = studio.yier
	var b: Bear = studio.bubu
	check_rig(y)
	check_rig(b)
	check_slots(y, b)
	check_slots(b, y)
	var ratio: float = b.parts.Body.get_aabb().end.y / y.parts.Body.get_aabb().end.y
	print("Crown ratio ", ratio)
	check(absf(ratio - 1.03) < 0.003, "relative height")
	input_key(KEY_1)
	check(not y.parts.Top.visible and b.parts.Top.visible, "key 1")
	input_key(KEY_2)
	check(not b.parts.Pack.visible, "key 2")
	input_key(KEY_1)
	input_key(KEY_2)
	input_key(KEY_T)
	check(studio.hello, "shared pose")
	input_key(KEY_T)
	input_key(KEY_SPACE)
	check(studio.shot == 1, "next viewpoint")
	studio.frame_pair(0)
	if DisplayServer.get_name() != "headless" and OS.get_cmdline_user_args().size() > 0:
		output = OS.get_cmdline_user_args()[0]
		check(DirAccess.make_dir_recursive_absolute(output) == OK, "output directory")
		await samples()
		var detail := await capture("pair_b")
		input_key(KEY_B)
		var baseline := await capture("pair_a")
		check(detail.get_data() != baseline.get_data(), "detail visibly changes pixels")
		input_key(KEY_B)
		studio.frame_pair(1)
		y.set_outfit(false)
		b.set_outfit(false)
		await capture("base")
		y.set_outfit(true)
		b.set_outfit(true)
		b.set_slot("Top", false)
		b.set_slot("Pack", false)
		input_key(KEY_T)
		await capture("pose")
		input_key(KEY_T)
		b.set_outfit(true)
		studio.frame_pair(3)
		await capture("back")
		studio.frame_pair(2)
		await capture("three_quarter")
		# Keep the single-bear orthographic close-up clear of the second bear.
		b.visible = false
		studio.frame_at(Vector3(y.position.x,1.46,0),3.39)
		await capture("yier_45")
		studio.frame_pair(1)
		studio.frame_at(Vector3(y.position.x,1.93,0),2.10)
		await capture("yier_face")
		y.visible = false
		b.visible = true
		studio.frame_pair(1)
		studio.frame_at(Vector3(b.position.x,1.99,0),2.10)
		await capture("bubu_face")
	print("BEAR_CORE ", "PASS" if failures.is_empty() else "FAIL", " / ", checks, " checks")
	quit(0 if failures.is_empty() else 1)
