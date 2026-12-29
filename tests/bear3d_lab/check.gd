extends SceneTree
## Observation-room contract. Headless checks actors, wardrobe, poses and lights.
## Graphics mode with -- /absolute/output captures the 144-shot grid and extras.
const LAB := preload("res://bear3d_lab.tscn")
const Bear = preload("res://scripts/bear3d_core/bear.gd")
const Actor = preload("res://scripts/bear3d_lab/actor.gd")
const Lab = preload("res://scripts/bear3d_lab/lab.gd")
const WHITE_RECT := Rect2i(510, 100, 260, 120)
var lab: Lab
var failures: Array[String] = []
var checks := 0
var output := ""
var white_rows: Array = []

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, description: String) -> void:
	checks += 1
	if not ok:
		push_error(description)
		failures.append(description)

func _ready_lab() -> void:
	lab = LAB.instantiate() as Lab
	root.add_child(lab)
	await process_frame
	await process_frame

func python3() -> String:
	return "python3"

func run_python(args: PackedStringArray, label: String) -> void:
	var captured: Array = []
	var code := OS.execute(python3(), args, captured, true)
	for line in captured:
		print(line)
	check(code == 0, label)

func check_tools() -> void:
	var export_py := ProjectSettings.globalize_path("res://art_src/bear3d_lab/export_lab.py")
	var inspect_py := ProjectSettings.globalize_path("res://art_src/bear3d_lab/inspect_assets.py")
	run_python(PackedStringArray([export_py, "--self-test"]), "safe export self-test")
	run_python(PackedStringArray([inspect_py, "--self-test"]), "inspect self-test")
	run_python(PackedStringArray([inspect_py]), "inspect inventory")

func check_actor(actor: Actor) -> void:
	var bear: Bear = actor.bear
	check(bear.rig.get_bone_count() == Bear.JOINTS.size(), actor.actor_id + " skeleton")
	for joint in Bear.JOINTS:
		check(bear.rig.find_bone(joint) >= 0, actor.actor_id + " missing " + joint)
		check(bear.anchor(joint).is_finite(), actor.actor_id + " bad anchor " + joint)
	check(actor.quality == "B", actor.actor_id + " starts in B")
	check(bear.materials["Cheeks"].next_pass != null, actor.actor_id + " B fringe")
	check(str(bear.materials["Cotton"].shader.resource_path).ends_with("velour_lab.gdshader"), actor.actor_id + " lab shader")
	check(bear.materials["Leather"].get_shader_parameter("grain_only") > 0.5, actor.actor_id + " leather samples nap")
	var top: MeshInstance3D = bear.parts["Top"]
	var paw_ok := false
	for i in top.mesh.get_surface_count():
		if String(top.mesh.surface_get_material(i).resource_name) == "Plush":
			check(top.get_surface_override_material(i) == actor.paw_mat, actor.actor_id + " dressed paw nap")
			paw_ok = true
	check(paw_ok, actor.actor_id + " top has paw surface")
	var grip := bear.anchor("GripR")
	actor.set_pose("hello")
	bear.rig.force_update_all_bone_transforms()
	check(bear.anchor("GripR").origin.distance_to(grip.origin) > 0.18, actor.actor_id + " hello moves")
	actor.set_pose("rest")
	bear.rig.force_update_all_bone_transforms()
	check(bear.anchor("GripR").origin.distance_to(grip.origin) < 0.03, actor.actor_id + " rest restores")

func check_slots(actor: Actor, other: Actor) -> void:
	for mask in range(16):
		for i in Bear.SLOTS.size():
			actor.set_slot(Bear.SLOTS[i], bool(mask & (1 << i)))
		for i in Bear.SLOTS.size():
			var key: String = Bear.SLOTS[i]
			var equipped := bool(mask & (1 << i))
			check(actor.slot_on(key) == equipped, actor.actor_id + " " + key)
			check(other.slot_on(key), "partner changed " + key)
		check(actor.bear.parts.Body.visible, "body stays")
		check(actor.bear.parts.Belly.visible == (mask & 3 == 0), "belly")
		check(actor.bear.parts.Tucked.visible == (mask & 3 == 2), "tucked")
	actor.set_outfit(true)

func check_quality(actor: Actor) -> void:
	actor.set_quality("A")
	check(actor.bear.materials["Cheeks"].next_pass == null, "A has no fringe")
	check(actor.bear.materials["Plush"].next_pass == null, "A plush has no shell")
	actor.set_quality("B")
	check(actor.bear.materials["Cheeks"].next_pass != null, "B fringe")
	check(actor.bear.materials["Plush"].next_pass == null, "B plush has no extra shell")
	actor.set_quality("C")
	var fringe := actor.bear.materials["Cheeks"].next_pass as ShaderMaterial
	check(fringe != null and fringe.next_pass != null, "C stacked cheek shells")
	check(actor.bear.materials["Plush"].next_pass != null, "C plush shells")
	actor.set_quality("B")

func skin_points(part: MeshInstance3D, rig: Skeleton3D, frame: Node3D) -> PackedVector3Array:
	# Evaluate the actual skinned vertices in the bench coordinate system. A
	# bone-anchor check alone cannot catch a shoe or trouser vertex drifting
	# through the seat after the knee was added.
	var skin := part.skin
	var joints: Array[Transform3D] = []
	for i in skin.get_bind_count():
		var bone := skin.get_bind_bone(i)
		if bone < 0:
			bone = rig.find_bone(skin.get_bind_name(i))
		assert(bone >= 0)
		joints.append(frame.global_transform.affine_inverse() * rig.global_transform * rig.get_bone_global_pose(bone) * skin.get_bind_pose(i))
	var points := PackedVector3Array()
	for surface in part.mesh.get_surface_count():
		var arrays := part.mesh.surface_get_arrays(surface)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		var stride := int(weights.size() / float(vertices.size()))
		for v in vertices.size():
			var posed := Vector3.ZERO
			for k in range(v * stride, (v + 1) * stride):
				if weights[k] > 0.0:
					posed += (joints[bones[k]] * vertices[v]) * weights[k]
			points.append(posed)
	return points

func check_sit_mesh_contact() -> void:
	# Seat top is local Y=.46 and the front edge is local Z=.605. The belly
	# may compress into the cushion by a few centimetres, while shoes and the
	# backpack must stay outside the wood and backrest volumes.
	for actor: Actor in [lab.yier, lab.bubu]:
		actor.bear.rig.force_update_all_bone_transforms()
		for part_name in ["Pants", "BarePants", "Belly", "Tucked"]:
			var part: MeshInstance3D = actor.bear.parts[part_name]
			if not part.visible:
				continue
			var points := skin_points(part, actor.bear.rig, lab.park.bench)
			var on_seat := PackedVector3Array()
			for p in points:
				if p.z <= 0.605:
					on_seat.append(p)
			check(on_seat.size() > 0, actor.actor_id + " " + part_name + " reaches seat")
			if on_seat.size() > 0:
				var min_y := on_seat[0].y
				for p in on_seat:
					min_y = minf(min_y, p.y)
				check(min_y > 0.39 and min_y < 0.51, actor.actor_id + " " + part_name + " cushion contact")
		for part_name in ["Shoes", "BareShoes"]:
			var part: MeshInstance3D = actor.bear.parts[part_name]
			if not part.visible:
				continue
			var points := skin_points(part, actor.bear.rig, lab.park.bench)
			for p in points:
				check(not (p.z <= 0.605 and p.y < 0.30), actor.actor_id + " " + part_name + " below seat")
		var pack_points := skin_points(actor.bear.parts["Pack"], actor.bear.rig, lab.park.bench)
		var pack_min_z := pack_points[0].z
		for p in pack_points:
			pack_min_z = minf(pack_min_z, p.z)
		check(pack_min_z > -0.38, actor.actor_id + " pack clears backrest")

func check_stars() -> void:
	var shader := FileAccess.get_file_as_string("res://scripts/bear3d_lab/velour_lab.gdshader")
	check(shader.contains("flower_mask"), "stars skip painted flowers")
	check(shader.contains("cell_keep"), "stars skip some UV cells")
	lab.set_suit("couple")
	check(lab.bubu.bear.materials["Cotton"].get_shader_parameter("pattern_amount") > 0.5, "couple turns stars on")
	check(lab.yier.slot_on("Top") and lab.bubu.slot_on("Top"), "couple dresses both")
	lab.set_focus("bubu")
	lab.set_suit("pajamas")
	check(lab.bubu.bear.materials["Cotton"].get_shader_parameter("pattern_amount") < 0.01, "pajamas restore stars off")
	check(lab.bubu.slot_on("Top"), "pajamas keep outfit")
	lab.set_suit("base")
	check(not lab.bubu.slot_on("Top"), "base undresses focused")
	check(lab.bubu.stars_on == false, "base stars off")
	lab.set_suit("pajamas")
	lab.set_focus("yier")

func _fill(actor: Actor) -> float:
	return float(actor.bear.materials["Cheeks"].get_shader_parameter("night_fill"))

func check_material_state() -> void:
	lab.set_light("dusk")
	lab.set_quality("B")
	lab.set_nap_size(2048)
	var dusk_fill: float = _fill(lab.yier)
	check(dusk_fill > 0.01, "dusk fill is on")
	lab.set_quality("C")
	check(is_equal_approx(_fill(lab.yier), dusk_fill), "dusk fill survives quality")
	var shell := lab.yier.bear.materials["Cheeks"].next_pass as ShaderMaterial
	check(shell != null, "C shell exists at dusk")
	if shell:
		check(is_equal_approx(float(shell.get_shader_parameter("night_fill")), dusk_fill), "dusk fill reaches shells")
	lab.set_nap_size(512)
	check(is_equal_approx(_fill(lab.yier), dusk_fill), "dusk fill survives nap size")
	lab.set_light("night")
	var night_fill: float = _fill(lab.yier)
	check(night_fill > dusk_fill, "night fill stronger than dusk")
	lab.set_nap_size(1024)
	lab.set_quality("A")
	lab.set_quality("B")
	lab.set_nap_size(2048)
	check(is_equal_approx(_fill(lab.yier), night_fill), "night fill order independent")
	lab.set_light("studio")
	check(is_equal_approx(_fill(lab.yier), 0.0), "studio fill off")
	lab.set_quality("C")
	check(is_equal_approx(_fill(lab.yier), 0.0), "studio fill stays off")
	lab.set_quality("B")
	lab.set_light("day")

func check_sit_reach() -> void:
	lab.set_mode("pair")
	lab.set_pose("rest")
	lab.yier.bear.rig.force_update_all_bone_transforms()
	lab.bubu.bear.rig.force_update_all_bone_transforms()
	var rest_gap: float = lab.yier.bear.anchor("GripL").origin.distance_to(lab.bubu.bear.anchor("GripR").origin)
	lab.set_pose("reach")
	lab.yier.bear.rig.force_update_all_bone_transforms()
	lab.bubu.bear.rig.force_update_all_bone_transforms()
	var y_hand: Vector3 = lab.yier.bear.anchor("GripL").origin
	var b_hand: Vector3 = lab.bubu.bear.anchor("GripR").origin
	print("Reach grip distance ", y_hand.distance_to(b_hand), " rest ", rest_gap)
	check(y_hand.distance_to(b_hand) < rest_gap - 0.15, "reach hands are toward each other")
	lab.set_mode("yier")
	lab.set_pose("rest")
	lab.yier.reset_joints()
	lab.yier.rotation = Vector3.ZERO
	lab.yier.position = Vector3.ZERO
	lab.yier.bear.rig.force_update_all_bone_transforms()
	var rest_leg: Transform3D = lab.yier.bear.anchor("LegL")
	var rest_z: float = lab.yier.shoe_local_z()
	lab.yier.set_pose("sit")
	var sit_leg: Transform3D = lab.yier.bear.anchor("LegL")
	var sit_z: float = lab.yier.shoe_local_z()
	print("Rest LegL origin ", rest_leg.origin, " x ", rest_leg.basis.x, " y ", rest_leg.basis.y, " z ", rest_leg.basis.z)
	print("Sit  LegL origin ", sit_leg.origin, " x ", sit_leg.basis.x, " y ", sit_leg.basis.y, " z ", sit_leg.basis.z)
	print("Sit shoe local z ", sit_z, " rest ", rest_z)
	check(sit_z > rest_z + 0.05, "sit legs swing forward")
	lab.set_mode("pair")
	lab.set_pose("sit")
	lab.yier.bear.rig.force_update_all_bone_transforms()
	lab.bubu.bear.rig.force_update_all_bone_transforms()
	var y_seat: Vector3 = lab.yier.bear.anchor("Seat").origin
	var b_seat: Vector3 = lab.bubu.bear.anchor("Seat").origin
	var head_gap: float = lab.yier.bear.anchor("Head").origin.distance_to(lab.bubu.bear.anchor("Head").origin)
	print("Sit seats ", y_seat, " ", b_seat, " bench ", lab.park.sit_left, " ", lab.park.sit_right)
	print("Sit head gap ", head_gap, " seat gap ", y_seat.distance_to(b_seat))
	check(y_seat.distance_to(lab.park.sit_left) < 0.12, "yier seat on bench")
	check(b_seat.distance_to(lab.park.sit_right) < 0.12, "bubu seat on bench")
	check(head_gap > 1.85, "sit heads are not intersecting")
	check(y_seat.distance_to(b_seat) > 2.0, "sit spacing near standing gap")
	lab.set_pose("together")
	print("Together head yaw yier ", lab.yier.local_head_yaw(), " bubu ", lab.bubu.local_head_yaw())
	check(lab.yier.local_head_yaw() > 8.0, "yier turns toward bubu")
	check(lab.bubu.local_head_yaw() < -8.0, "bubu turns toward yier")
	lab.set_pose("sit")
	check_sit_mesh_contact()
	lab.set_pose("rest")

func check_mode_pose_outfit() -> void:
	lab.set_mode("pair")
	lab.set_pose("sit")
	lab.set_mode("yier")
	check(lab.yier.visible and not lab.bubu.visible, "sit to single hides partner")
	check(lab.yier.pose_name == "sit", "single keeps sitting")
	check(lab.yier.bear.anchor("Seat").origin.distance_to(lab.park.sit_left) < 0.15, "single sit stays on bench")
	check(lab.bubu.pose_name == "rest", "hidden partner stands")
	lab.set_mode("pair")
	check(lab.yier.visible and lab.bubu.visible, "back to pair shows both")
	check(lab.yier.pose_name == "sit" and lab.bubu.pose_name == "sit", "pair sit restored")
	lab.set_light("studio")
	check(lab.yier.pose_name == "rest" and lab.bubu.pose_name == "rest", "studio exits sit")
	check(lab.park.studio_floor.visible, "studio floor after sit")
	check(not lab.park.park_root.visible, "park hidden in studio")
	lab.set_light("day")
	lab.set_mode("yier")
	lab.set_pose("hello")
	lab.set_mode("pair")
	check(lab.yier.pose_name == "hello", "pair keeps standing pose")
	check(lab.yier.home.x < -1.0 and lab.bubu.home.x > 1.0, "pair homes restored")
	lab.set_mode("yier")
	lab.set_focus("bubu")
	check(lab.mode == "bubu", "single focus switches visible bear")
	check(lab.bubu.visible and not lab.yier.visible, "bubu shown in single")
	lab.set_suit("base")
	check(not lab.bubu.slot_on("Top"), "single base undresses bubu")
	check(lab.yier.slot_on("Top"), "hidden yier outfit unchanged")
	lab.set_suit("pajamas")
	lab.set_mode("pair")
	lab.set_pose("rest")

func check_camera_buttons() -> void:
	lab.set_mode("pair")
	lab.set_pose("sit")
	lab.set_camera("front")
	var button_yaw: float = lab.rig.yaw
	check(abs(angle_difference(button_yaw, lab.park.sit_yaw)) < 0.08, "sit front uses facing")
	lab.next_camera()
	check(abs(angle_difference(lab.rig.yaw, lab.park.sit_yaw + PI * 0.25)) < 0.08, "sit left45 uses facing")
	for i in 5:
		lab.next_camera()
	check(abs(angle_difference(lab.rig.yaw, button_yaw)) < 0.08, "space and button share sit front")
	lab.set_pose("rest")
	lab.set_camera("front")
	var stand_yaw: float = lab.rig.yaw
	check(abs(angle_difference(stand_yaw, 0.0)) < 0.08, "stand front yaw is 0")
	lab.set_auto_rotate(true)
	check(lab.rig.auto, "auto on")
	lab.set_camera("follow")
	check(not lab.rig.auto, "preset stops auto")
	check(lab.rig.current == "follow", "follow selected")
	var wheel := InputEventMouseButton.new()
	wheel.button_index = MOUSE_BUTTON_WHEEL_UP
	wheel.pressed = true
	lab.rig.handle_input(wheel)
	check(lab.rig.current == "free", "wheel enters free")
	lab.set_camera("front")
	check(lab.rig.current == "front", "button leaves free")
	lab.set_mode("pair")
	lab.set_camera("follow")
	check(lab.rig.distance > 7.0, "pair follow shows full bodies")
	lab.set_mode("yier")
	lab.set_camera("follow")
	check(lab.rig.distance < 7.0, "single follow is closer")
	lab.set_mode("pair")
	lab.set_camera("close")
	check(lab.rig.distance > 4.8, "pair close is a two-shot")
	lab.set_mode("yier")
	lab.set_camera("close")
	check(lab.rig.distance > 3.4, "single close keeps ears in frame")
	lab.set_mode("pair")
	lab.set_pose("sit")
	lab.set_camera("left45")
	check(lab.rig.distance > 7.6, "sit left45 shows both bears")
	lab.set_pose("rest")

func check_scene() -> void:
	check(lab.yier != null and lab.bubu != null, "actors")
	check(lab.park != null and lab.rig != null and lab.lights != null, "room")
	lab.set_light("studio")
	check(lab.park.studio_floor.visible, "studio floor")
	lab.set_light("day")
	check(lab.park.park_root.visible, "park visible")
	lab.set_camera("front")
	check(lab.rig.current == "front", "front camera")
	lab.set_mode("yier")
	check(lab.yier.visible and not lab.bubu.visible, "single yier")
	lab.set_mode("pair")
	var ratio: float = lab.bubu.bear.parts.Body.get_aabb().end.y / lab.yier.bear.parts.Body.get_aabb().end.y
	print("Crown ratio ", ratio)
	check(absf(ratio - 1.03) < 0.003, "relative height")

func count_white(img: Image, rect: Rect2i) -> int:
	var n := 0
	for y in range(rect.position.y, rect.position.y + rect.size.y):
		for x in range(rect.position.x, rect.position.x + rect.size.x):
			var c := img.get_pixel(x, y)
			if c.r >= 0.995 and c.g >= 0.995 and c.b >= 0.995:
				n += 1
	return n

func record_white(img: Image, label: String) -> int:
	var n := count_white(img, WHITE_RECT)
	white_rows.append({"label": label, "white": n, "pixels": WHITE_RECT.size.x * WHITE_RECT.size.y})
	print("WHITE ", label, " ", n, " / ", WHITE_RECT.size.x * WHITE_RECT.size.y)
	return n

func capture(label: String, expect := Vector2i(1280, 720)) -> Image:
	for i in 2:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	check(img.get_size() == expect, "capture resolution " + label)
	var path := output.path_join(label + ".png")
	check(img.save_png(path) == OK, "save " + label)
	return img

func samples(label: String) -> Dictionary:
	for i in 20:
		await process_frame
	var times := PackedFloat64Array()
	var draws := PackedFloat64Array()
	var start := Time.get_ticks_usec()
	var before := start
	for i in 120:
		await process_frame
		var now := Time.get_ticks_usec()
		times.append((now - before) / 1000.0)
		before = now
		draws.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	times.sort()
	var avg_draw := 0.0
	for v in draws:
		avg_draw += v
	avg_draw /= draws.size()
	var fps := 120000000.0 / (before - start)
	var result: Dictionary = {
		"label": label,
		"fps": fps,
		"p95": times[113],
		"max": times[times.size() - 1],
		"draw": avg_draw,
		"quality": lab.quality,
		"light": lab.lights.current,
		"mode": lab.mode,
		"camera": lab.rig.current,
		"nap": lab.nap_size,
	}
	print("%s / cap %d / FPS %.2f, p95 %.2f ms, max %.2f ms, draws %.1f" % [
		label, Engine.max_fps, fps, result["p95"], result["max"], avg_draw
	])
	return result

func capture_grid() -> void:
	var shots := output.path_join("shots")
	DirAccess.make_dir_recursive_absolute(shots)
	var previous := output
	output = shots
	var bears := ["yier", "bubu"]
	var qualities := ["A", "B", "C"]
	var lights := ["studio", "day", "dusk", "night"]
	var cameras := ["front", "left45", "side", "back", "close", "follow"]
	var n := 0
	for bear_id in bears:
		lab.set_mode(bear_id)
		lab.set_pose("rest")
		lab.focused().set_outfit(true)
		for q in qualities:
			lab.set_quality(q)
			for light in lights:
				lab.set_light(light)
				for cam in cameras:
					lab.set_camera(cam)
					var img := await capture("%s_%s_%s_%s" % [bear_id, q, light, cam])
					if bear_id == "yier" and cam == "front" and light in ["day", "studio"] and q in ["B", "C"]:
						var white := record_white(img, "%s_%s_%s_%s" % [bear_id, q, light, cam])
						if light == "day":
							check(white < 6000, "yier %s day front is not clipped white" % q)
						elif q == "B":
							check(white < 50, "yier studio B front stays unclipped")
					n += 1
					if n % 24 == 0:
						print("captured ", n, "/144")
	output = previous
	check(n == 144, "144 single-bear shots")

func capture_extras() -> void:
	var folder := output.path_join("extras")
	DirAccess.make_dir_recursive_absolute(folder)
	var previous := output
	output = folder
	lab.set_mode("pair")
	lab.set_quality("B")
	lab.set_light("day")
	lab.set_pose("rest")
	lab.yier.set_outfit(true)
	lab.bubu.set_outfit(true)
	lab.set_camera("front")
	await capture("pair_B_day_front")
	lab.set_camera("left45")
	await capture("pair_B_day_left45")
	lab.set_light("studio")
	lab.set_camera("front")
	await capture("pair_B_studio_front")
	lab.set_light("dusk")
	lab.set_camera("close")
	await capture("pair_B_dusk_close")
	lab.set_light("night")
	lab.set_camera("front")
	await capture("pair_B_night_front")
	lab.set_quality("C")
	lab.set_light("day")
	lab.set_camera("close")
	await capture("pair_C_day_close")
	lab.set_mode("yier")
	lab.set_quality("A")
	lab.set_light("studio")
	lab.set_camera("close")
	await capture("yier_A_studio_close")
	lab.set_quality("B")
	await capture("yier_B_studio_close")
	lab.set_quality("C")
	await capture("yier_C_studio_close")
	lab.set_mode("bubu")
	lab.set_quality("C")
	lab.set_light("night")
	lab.set_camera("close")
	await capture("bubu_C_night_close")
	lab.set_light("day")
	lab.set_mode("pair")
	lab.set_quality("B")
	lab.yier.set_outfit(false)
	lab.bubu.set_outfit(false)
	lab.set_camera("front")
	await capture("pair_base_day_front")
	lab.apply_mix_demo()
	lab.set_camera("left45")
	await capture("pair_mix_day_left45")
	lab.yier.set_outfit(true)
	lab.bubu.set_outfit(true)
	lab.set_pose("reach")
	lab.set_camera("front")
	await capture("pair_reach_day_front")
	lab.set_pose("sit")
	lab.set_camera("front")
	await capture("pair_sit_day_front")
	lab.set_camera("left45")
	await capture("pair_sit_day_left45")
	lab.set_camera("side")
	await capture("pair_sit_day_side")
	lab.set_camera("back")
	await capture("pair_sit_day_back")
	lab.set_camera("follow")
	await capture("pair_sit_day_follow")
	lab.set_mode("yier")
	await capture("sit_to_single_yier")
	lab.set_mode("pair")
	await capture("sit_back_to_pair")
	lab.set_light("studio")
	await capture("sit_to_studio_rest")
	lab.set_light("day")
	lab.set_pose("together")
	lab.set_camera("front")
	await capture("pair_together_day_front")
	lab.bubu.set_stars(true)
	lab.set_pose("rest")
	lab.set_mode("bubu")
	lab.set_light("day")
	lab.set_quality("B")
	lab.set_camera("front")
	await capture("bubu_stars_day_front")
	lab.set_camera("close")
	await capture("bubu_stars_day_close")
	lab.set_mode("yier")
	lab.set_suit("base")
	lab.set_camera("front")
	await capture("single_yier_base_front")
	lab.set_suit("pajamas")
	lab.set_light("studio")
	lab.set_quality("B")
	lab.set_camera("close")
	lab.set_nap_size(512)
	await capture("yier_B_studio_close_nap512")
	lab.set_nap_size(1024)
	await capture("yier_B_studio_close_nap1024")
	lab.set_nap_size(2048)
	await capture("yier_B_studio_close_nap2048")
	lab.set_mode("pair")
	lab.set_camera("follow")
	var orbit := previous.path_join("orbit")
	DirAccess.make_dir_recursive_absolute(orbit)
	lab.set_quality("B")
	lab.set_light("day")
	lab.yier.set_outfit(true)
	lab.bubu.set_outfit(true)
	lab.bubu.set_stars(true)
	for i in 72:
		lab.frame_orbit(float(i) / 72.0)
		var saved := output
		output = orbit
		await capture("%03d" % i)
		output = saved
	output = previous

func capture_wrap() -> void:
	var folder := output.path_join("wrap")
	DirAccess.make_dir_recursive_absolute(folder)
	var previous := output
	output = folder
	lab.ui_hidden = true
	lab.hud.set_hidden(true)
	root.size = Vector2i(1280, 720)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	lab.set_mode("pair")
	lab.set_quality("B")
	lab.set_light("day")
	lab.set_nap_size(2048)
	lab.yier.set_outfit(true)
	lab.bubu.set_outfit(true)
	lab.bubu.set_stars(true)
	lab.set_pose("rest")
	lab.set_camera("front")
	await capture("pair_front")
	lab.set_pose("together")
	await capture("pair_together")
	lab.set_pose("sit")
	lab.set_camera("front")
	await capture("sit_front")
	lab.set_camera("left45")
	await capture("sit_left45")
	lab.set_pose("rest")
	lab.set_mode("bubu")
	lab.bubu.set_outfit(true)
	lab.bubu.set_stars(true)
	lab.set_light("day")
	# Same framing as wrap_before/bubu_stars_day_close.png (old close preset).
	lab.rig.current = "free"
	lab.rig.auto = false
	lab.rig.yaw = 0.12
	lab.rig.pitch = 0.05
	lab.rig.distance = 3.15
	lab.rig.pivot = lab.bubu.global_position + Vector3(0, 1.62, 0)
	lab.rig.refresh()
	await capture("bubu_stars_after")
	lab.bubu.set_outfit(false)
	lab.rig.current = "free"
	lab.rig.auto = false
	lab.rig.yaw = 0.85
	lab.rig.pitch = 0.20
	lab.rig.distance = 2.60
	lab.rig.pivot = lab.bubu.global_position + Vector3(0.35, 2.20, 0)
	lab.rig.refresh()
	await capture("bubu_ear_close")
	lab.bubu.set_outfit(true)
	lab.rig.yaw = PI
	lab.rig.pitch = 0.06
	lab.rig.distance = 3.20
	lab.rig.pivot = lab.bubu.global_position + Vector3(0, 1.08, 0)
	lab.rig.refresh()
	await capture("bubu_tail_pack_close")
	lab.set_mode("pair")
	lab.set_pose("rest")
	lab.yier.set_outfit(false)
	lab.bubu.set_outfit(false)
	lab.set_camera("front")
	await capture("pair_base")
	lab.yier.set_outfit(true)
	lab.bubu.set_outfit(true)
	lab.bubu.set_stars(false)
	await capture("pair_pajamas")
	lab.set_light("dusk")
	lab.set_camera("front")
	await capture("pair_dusk_front")
	lab.set_light("night")
	await capture("pair_night_front")
	lab.set_mode("bubu")
	lab.set_camera("close")
	await capture("bubu_night_close")
	lab.set_light("day")
	lab.set_mode("pair")
	lab.ui_hidden = false
	lab.hud.set_hidden(false)
	lab.set_camera("follow")
	DisplayServer.window_set_size(Vector2i(1120, 630))
	root.size = Vector2i(1120, 630)
	for i in 8:
		await process_frame
	await capture("ui_1120x630", Vector2i(1120, 630))
	root.size = Vector2i(1280, 720)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	for i in 4:
		await process_frame
	lab.ui_hidden = false
	lab.hud.set_hidden(false)
	lab.set_camera("follow")
	await capture("ui_1280x720")
	output = previous

func capture_window_ui() -> void:
	lab.set_mode("pair")
	lab.set_quality("B")
	lab.set_light("day")
	lab.set_pose("rest")
	lab.set_camera("follow")
	lab.ui_hidden = false
	lab.hud.set_hidden(false)
	DisplayServer.window_set_size(Vector2i(1120, 630))
	root.size = Vector2i(1120, 630)
	for i in 8:
		await process_frame
	var previous := output
	output = previous.path_join("extras")
	DirAccess.make_dir_recursive_absolute(output)
	await capture("ui_1120x630", Vector2i(1120, 630))
	root.size = Vector2i(1280, 720)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	for i in 4:
		await process_frame
	output = previous

func try_orbit_video() -> void:
	var orbit := output.path_join("orbit")
	var movie := output.path_join("orbit.mp4")
	var args := PackedStringArray([
		"-y", "-framerate", "24", "-i", orbit.path_join("%03d.png"),
		"-c:v", "libx264", "-pix_fmt", "yuv420p", movie
	])
	var captured: Array = []
	var code := OS.execute("ffmpeg", args, captured, true)
	if code != 0:
		code = OS.execute("/opt/homebrew/bin/ffmpeg", args, captured, true)
	if code != 0:
		code = OS.execute("/usr/local/bin/ffmpeg", args, captured, true)
	print("orbit video ", "PASS" if code == 0 else "skip", " ", movie)

func write_perf(rows: Array) -> void:
	var path := output.path_join("perf.json")
	var file := FileAccess.open(path, FileAccess.WRITE)
	check(file != null, "write perf.json")
	if file:
		file.store_string(JSON.stringify({
			"machine": OS.get_processor_name(),
			"os": OS.get_name() + " " + OS.get_version(),
			"adapter": RenderingServer.get_video_adapter_name(),
			"renderer": RenderingServer.get_current_rendering_method(),
			"resolution": "1280x720",
			"msaa": "4x",
			"max_fps": Engine.max_fps,
			"samples": 120,
			"camera": "follow",
			"light": "day",
			"rows": rows,
			"white_pixels": white_rows,
		}, "\t"))
		file.close()

func run() -> void:
	await _ready_lab()
	check_tools()
	check_actor(lab.yier)
	check_actor(lab.bubu)
	check_slots(lab.yier, lab.bubu)
	check_slots(lab.bubu, lab.yier)
	check_quality(lab.yier)
	check_quality(lab.bubu)
	check_stars()
	check_material_state()
	check_sit_reach()
	check_mode_pose_outfit()
	check_camera_buttons()
	check_scene()
	if DisplayServer.get_name() != "headless" and OS.get_cmdline_user_args().size() > 0:
		output = OS.get_cmdline_user_args()[0]
		check(DirAccess.make_dir_recursive_absolute(output) == OK, "output directory")
		lab.set_mode("pair")
		lab.set_quality("B")
		lab.set_light("day")
		lab.set_camera("follow")
		lab.ui_hidden = false
		lab.hud.set_hidden(false)
		for i in 12:
			await process_frame
		DirAccess.make_dir_recursive_absolute(output.path_join("extras"))
		var previous_out := output
		output = previous_out.path_join("extras")
		await capture("ui_pair_B_day_follow")
		output = previous_out
		await capture_window_ui()
		lab.ui_hidden = true
		lab.hud.set_hidden(true)
		root.size = Vector2i(1280, 720)
		DisplayServer.window_set_size(Vector2i(1280, 720))
		var rows: Array = []
		lab.set_mode("pair")
		lab.set_pose("rest")
		lab.set_light("day")
		lab.set_camera("follow")
		lab.set_nap_size(2048)
		for q in ["A", "B", "C"]:
			lab.set_quality(q)
			rows.append(await samples("pair %s day follow nap2048" % q))
		lab.set_quality("B")
		for nap in [512, 1024, 2048]:
			lab.set_nap_size(nap)
			rows.append(await samples("pair B day follow nap%d" % nap))
		lab.set_nap_size(2048)
		lab.set_mode("yier")
		rows.append(await samples("single B day follow nap2048"))
		lab.set_mode("pair")
		lab.set_light("night")
		rows.append(await samples("pair B night follow nap2048"))
		lab.set_light("day")
		lab.set_camera("follow")
		await capture_grid()
		await capture_extras()
		await capture_wrap()
		try_orbit_video()
		write_perf(rows)
	print("BEAR_LAB ", "PASS" if failures.is_empty() else "FAIL", " / ", checks, " checks")
	if not failures.is_empty():
		for item in failures:
			print(" - ", item)
	quit(0 if failures.is_empty() else 1)
