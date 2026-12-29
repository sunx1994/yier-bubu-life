extends Node3D
## Lab wrapper around the core Bear. Adds quality C shells, region nap, star
## stamps and static poses without editing the core actor script or GLB.
const Bear = preload("res://scripts/bear3d_core/bear.gd")
const VELOUR_LAB := preload("res://scripts/bear3d_lab/velour_lab.gdshader")
const NAP_CORE := preload("res://assets/bear3d_core/nap.png")
const NAP_1024 := preload("res://assets/bear3d_lab/nap_1024.png")
const NAP_512 := preload("res://assets/bear3d_lab/nap_512.png")
const SHELL_SURFACES := ["Plush", "EarFur", "TailFur"]
const NAP_COTTON := preload("res://assets/bear3d_lab/nap_cotton.png")
const NAP_LEATHER := preload("res://assets/bear3d_lab/nap_leather.png")
const BODY_JOINTS := ["Spine", "Head", "ArmL", "ArmR", "LegL", "LegR", "KneeL", "KneeR", "Tail"]

var bear: Bear
var actor_id: String
var quality := "B"
var nap_size := 2048
var stars_on := false
var pose_name := "rest"
var home := Vector3.ZERO
var home_yaw := 0.0
var extras: Array[ShaderMaterial] = []
var paw_mat: ShaderMaterial
var light_fill := 0.0
var light_wrap := 0.0
var light_keep := 0.92
var light_compress := 0.0

func _init(id: String = "yier") -> void:
	actor_id = id
	name = id.capitalize() + "Lab"
	bear = Bear.new(id)
	add_child(bear)
	_install_lab_shader()
	_apply_region_textures()
	set_quality("B")

func _install_lab_shader() -> void:
	for kind in bear.materials.keys():
		var old: ShaderMaterial = bear.materials[kind]
		var mat: ShaderMaterial = old.duplicate()
		mat.shader = VELOUR_LAB
		bear.materials[kind] = mat
		if kind == "Cheeks":
			var fringe: ShaderMaterial = mat.duplicate()
			fringe.set_shader_parameter("fringe", 0.005)
			mat.next_pass = fringe
			bear.fringe = fringe
		elif kind == "Leather":
			mat.set_shader_parameter("grain_only", 1.0)
			mat.set_shader_parameter("nap", NAP_LEATHER)
			mat.set_shader_parameter("scale_uv", 1.35)
	for mesh: MeshInstance3D in bear.parts.values():
		for i in mesh.mesh.get_surface_count():
			var kind := String(mesh.mesh.surface_get_material(i).resource_name)
			mesh.set_surface_override_material(i, bear.materials[kind])

func _apply_region_textures() -> void:
	var face: Texture2D = NAP_CORE
	if nap_size == 1024:
		face = NAP_1024
	elif nap_size == 512:
		face = NAP_512
	bear.materials["Cheeks"].set_shader_parameter("nap", face)
	if bear.fringe:
		bear.fringe.set_shader_parameter("nap", face)
	# Only the recessed ear faces have planar grooming coordinates.
	for kind in ["InnerEar", "EarFur", "TailFur"]:
		bear.materials[kind].set_shader_parameter("nap", Bear.REGION_NAP[kind])
	bear.materials["Plush"].set_shader_parameter("nap", face)
	bear.materials["Plush"].set_shader_parameter("depth_velvet", 0.85 if actor_id == "bubu" else 0.35)
	bear.materials["Plush"].set_shader_parameter("scale_uv", 0.45)
	bear.materials["Cotton"].set_shader_parameter("nap", NAP_COTTON)
	bear.materials["Leather"].set_shader_parameter("nap", NAP_LEATHER)
	bear.materials["Leather"].set_shader_parameter("scale_uv", 1.35)
	bear.materials["Leather"].set_shader_parameter("grain_only", 1.0)
	_bind_paws()
	_apply_stars()

func _bind_paws() -> void:
	extras.clear()
	paw_mat = bear.materials["Plush"].duplicate()
	paw_mat.set_shader_parameter("nap", Bear.REGION_NAP.Plush)
	paw_mat.set_shader_parameter("scale_uv", 1.0)
	paw_mat.next_pass = null
	extras.append(paw_mat)
	for part_name in ["BareShoes", "BareTop", "Top", "Shoes"]:
		if not bear.parts.has(part_name):
			continue
		var mesh: MeshInstance3D = bear.parts[part_name]
		for i in mesh.mesh.get_surface_count():
			var kind := String(mesh.mesh.surface_get_material(i).resource_name)
			if kind == "Plush":
				mesh.set_surface_override_material(i, paw_mat)
			elif kind == "Leather":
				mesh.set_surface_override_material(i, bear.materials["Leather"])

func set_nap_size(size: int) -> void:
	nap_size = size
	set_quality(quality)

func set_stars(enabled: bool) -> void:
	stars_on = enabled
	_apply_stars()

func _apply_stars() -> void:
	var cotton: ShaderMaterial = bear.materials["Cotton"]
	cotton.set_shader_parameter("pattern_tint", Vector3(0.72, 0.88, 0.97))
	cotton.set_shader_parameter("pattern_amount", 1.0 if stars_on and actor_id == "bubu" else 0.0)

func set_quality(level: String) -> void:
	quality = level
	_clear_extra_shells()
	match level:
		"A":
			bear.set_detail(false)
			_tune(0.57, 0.085, 1.0)
		"B":
			bear.set_detail(true)
			_tune(0.57, 0.085, 1.0)
		"C":
			bear.set_detail(true)
			_tune(0.66, 0.17, 1.12)
		_:
			push_error("unknown quality " + level)
	_apply_region_textures()
	if level == "C":
		_add_c_shells()
	_push_light_params()

func _tune(strength: float, sheen: float, boost: float) -> void:
	for mat: ShaderMaterial in _all_materials():
		mat.set_shader_parameter("strength", strength)
		mat.set_shader_parameter("sheen", sheen)
		mat.set_shader_parameter("pile_boost", boost)

func apply_light_response(fill: float, wrap: float, keep: float, compress: float) -> void:
	light_fill = fill
	light_wrap = wrap
	light_keep = keep
	light_compress = compress
	_push_light_params()

func set_night_fill(amount: float) -> void:
	light_fill = amount
	_push_light_params()

func _quality_keep() -> float:
	return 0.64 if quality == "C" else 0.92

func _push_light_params() -> void:
	var keep: float = minf(_quality_keep(), light_keep)
	for mat: ShaderMaterial in _all_materials():
		var fill := light_fill
		if light_fill > 0.0:
			if mat == bear.materials.get("InnerEar"):
				fill += 0.045
			elif mat == bear.materials.get("EarFur") or mat == bear.materials.get("TailFur"):
				fill += 0.018
		mat.set_shader_parameter("night_fill", fill)
		mat.set_shader_parameter("wrap_mix", light_wrap)
		mat.set_shader_parameter("highlight_keep", keep)
		mat.set_shader_parameter("peak_compress", light_compress)
	if bear.materials.has("Beads"):
		bear.materials["Beads"].set_shader_parameter("night_fill", light_fill * 1.6)
	if bear.materials.has("Stitch"):
		bear.materials["Stitch"].set_shader_parameter("night_fill", light_fill * 1.2)

func _all_materials() -> Array[ShaderMaterial]:
	var seen := {}
	var rows: Array[ShaderMaterial] = []
	for mat: ShaderMaterial in bear.materials.values():
		_collect_mat(mat, seen, rows)
	if bear.fringe:
		_collect_mat(bear.fringe, seen, rows)
	for mat in extras:
		_collect_mat(mat, seen, rows)
	if paw_mat:
		_collect_mat(paw_mat, seen, rows)
	return rows

func _collect_mat(mat: ShaderMaterial, seen: Dictionary, rows: Array[ShaderMaterial]) -> void:
	var walk: ShaderMaterial = mat
	while walk != null and not seen.has(walk):
		seen[walk] = true
		rows.append(walk)
		walk = walk.next_pass as ShaderMaterial

func _clear_extra_shells() -> void:
	if bear.fringe:
		bear.fringe.next_pass = null
	for kind in SHELL_SURFACES:
		bear.materials[kind].next_pass = null
	bear.materials["Cheeks"].next_pass = bear.fringe if bear.detailed else null

func _add_c_shells() -> void:
	var f1: ShaderMaterial = bear.fringe
	if f1 == null:
		return
	var f2: ShaderMaterial = f1.duplicate()
	f2.set_shader_parameter("fringe", 0.009)
	f2.set_shader_parameter("shell_layer", 2.0)
	f2.set_shader_parameter("sheen", 0.18)
	var f3: ShaderMaterial = f1.duplicate()
	f3.set_shader_parameter("fringe", 0.0145)
	f3.set_shader_parameter("shell_layer", 3.0)
	f3.set_shader_parameter("sheen", 0.22)
	f1.next_pass = f2
	f2.next_pass = f3
	bear.materials["Cheeks"].next_pass = f1
	for kind in SHELL_SURFACES:
		_add_short_shells(bear.materials[kind])

func _add_short_shells(plush: ShaderMaterial) -> void:
	var s1: ShaderMaterial = plush.duplicate()
	s1.set_shader_parameter("fringe", 0.0036)
	s1.set_shader_parameter("shell_layer", 1.0)
	s1.set_shader_parameter("sheen", 0.14)
	var s2: ShaderMaterial = plush.duplicate()
	s2.set_shader_parameter("fringe", 0.0072)
	s2.set_shader_parameter("shell_layer", 2.0)
	s2.set_shader_parameter("sheen", 0.17)
	plush.next_pass = s1
	s1.next_pass = s2

func set_slot(slot: String, enabled: bool) -> void:
	bear.set_slot(slot, enabled)

func set_outfit(enabled: bool) -> void:
	bear.set_outfit(enabled)

func slot_on(slot: String) -> bool:
	return bear.parts[slot].visible

func reset_joints() -> void:
	for joint in BODY_JOINTS:
		bear.rotate_joint(joint, Vector3.ZERO)

func local_head_yaw() -> float:
	var facing := bear.joint_direction("Head")
	return rad_to_deg(atan2(facing.x, facing.z))

func shoe_local_z() -> float:
	# Follow a point on the front of the slipper through the actual skin joint.
	bear.rig.force_update_all_bone_transforms()
	var idx := bear.rig.find_bone("KneeL")
	var bind := bear.rig.get_bone_global_rest(idx)
	var toe := Vector3(bind.origin.x, 0.08, 0.35)
	return (bear.rig.get_bone_global_pose(idx) * (bind.affine_inverse() * toe)).z

func set_pose(pose: String) -> void:
	pose_name = pose
	reset_joints()
	match pose:
		"rest":
			pass
		"hello":
			bear.set_hello(true)
		"reach":
			# Yier stands on -X, Bubu on +X. The bear's left is +X, so Yier
			# reaches with ArmL and Bubu with ArmR.
			if actor_id == "yier":
				bear.rotate_joint("ArmL", Vector3(-28, -58, 0))
				bear.rotate_joint("Head", Vector3(6, -14, 0))
				bear.rotate_joint("Spine", Vector3(0, -10, 0))
			else:
				bear.rotate_joint("ArmR", Vector3(-28, 58, 0))
				bear.rotate_joint("Head", Vector3(6, 14, 0))
				bear.rotate_joint("Spine", Vector3(0, 10, 0))
		"sit":
			bear.sit()
		"together":
			var toward := 1.0 if actor_id == "yier" else -1.0
			bear.turn_joint("Spine", 9.0 * toward)
			bear.turn_joint("Head", 36.0 * toward)
			if actor_id == "yier":
				bear.rotate_joint("ArmL", Vector3(-10, -20, 0))
			else:
				bear.rotate_joint("ArmR", Vector3(-10, 20, 0))
		_:
			push_error("unknown pose " + pose)
	bear.rig.force_update_all_bone_transforms()

func set_walk_pose(phase: float, amount: float) -> void:
	# Lightweight procedural gait for the phase 02 sandbox. It stays in the
	# lab wrapper so the static observation-room poses remain unchanged.
	pose_name = "walk"
	var swing := sin(phase) * 18.0 * clampf(amount, 0.0, 1.0)
	reset_joints()
	bear.rotate_joint("LegL", Vector3(-swing, 0, 0))
	bear.rotate_joint("LegR", Vector3(swing, 0, 0))
	bear.rotate_joint("ArmL", Vector3(swing * 0.42, 0, 0))
	bear.rotate_joint("ArmR", Vector3(-swing * 0.42, 0, 0))
	bear.rotate_joint("Spine", Vector3(0, 0, sin(phase * 2.0) * 2.0 * amount))
	bear.rig.force_update_all_bone_transforms()

func apply_handhold_pose(phase := 0.0, amount := 0.0) -> void:
	# Side-by-side gait stays in phase. The inner paw reaches across; the
	# outer arm keeps a smaller walk swing. No IK, just a matched first pass.
	pose_name = "handhold"
	reset_joints()
	var swing := sin(phase) * 16.0 * clampf(amount, 0.0, 1.0)
	bear.rotate_joint("LegL", Vector3(-swing, 0, 0))
	bear.rotate_joint("LegR", Vector3(swing, 0, 0))
	if actor_id == "yier":
		bear.rotate_joint("ArmL", Vector3(-8, 8, 6))
		bear.rotate_joint("ArmR", Vector3(swing * 0.22, 8, 0))
		bear.rotate_joint("Head", Vector3(4, -8, 0))
		bear.rotate_joint("Spine", Vector3(0, -3, 0))
	else:
		bear.rotate_joint("ArmR", Vector3(-8, -8, -6))
		bear.rotate_joint("ArmL", Vector3(-swing * 0.22, -8, 0))
		bear.rotate_joint("Head", Vector3(4, 8, 0))
		bear.rotate_joint("Spine", Vector3(0, 3, 0))
	bear.rig.force_update_all_bone_transforms()

func set_hug_pose() -> void:
	# Side-by-side wrap facing the camera. Heads turn in so both faces stay
	# readable; arms go around the partner instead of through the chest.
	pose_name = "hug"
	reset_joints()
	if actor_id == "yier":
		bear.rotate_joint("ArmL", Vector3(-24, 6, 12))
		bear.rotate_joint("ArmR", Vector3(-22, -4, 8))
		bear.rotate_joint("Spine", Vector3(4, -5, 0))
		bear.rotate_joint("Head", Vector3(2, -10, 0))
	else:
		bear.rotate_joint("ArmR", Vector3(-24, -6, -12))
		bear.rotate_joint("ArmL", Vector3(-22, 4, -8))
		bear.rotate_joint("Spine", Vector3(4, 5, 0))
		bear.rotate_joint("Head", Vector3(2, 10, 0))
	bear.rig.force_update_all_bone_transforms()

func go_home() -> void:
	position = home
	rotation = Vector3(0, home_yaw, 0)

func seat_to(world_point: Vector3, yaw: float) -> void:
	rotation.y = yaw
	bear.rig.force_update_all_bone_transforms()
	var seat: Vector3 = bear.anchor("Seat").origin
	global_position += world_point - seat
