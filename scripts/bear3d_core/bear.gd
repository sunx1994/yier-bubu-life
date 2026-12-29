extends Node3D
## One independent actor. Mesh and Skin resources are shared, but wardrobe,
## skeleton poses and per-surface look overrides are local to this instance.
const MODELS := {
	"yier": preload("res://assets/bear3d_core/yier.glb"),
	"bubu": preload("res://assets/bear3d_core/bubu.glb"),
}
const VELOUR := preload("res://scripts/bear3d_core/velour.gdshader")
const NAP := preload("res://assets/bear3d_core/nap.png")
const REGION_NAP := {
	"EarFur": preload("res://assets/bear3d_core/nap_ear.png"),
	"InnerEar": preload("res://assets/bear3d_core/nap_inner.png"),
	"TailFur": preload("res://assets/bear3d_core/nap_tail.png"),
	"Plush": preload("res://assets/bear3d_core/nap_paw.png"),
}
const SLOTS := ["Top", "Pants", "Shoes", "Pack"]
const JOINTS := [
	"Root", "Spine", "Head", "ArmL", "ArmR", "LegL", "LegR", "Tail",
	"GripL", "GripR", "Seat", "PackAnchor", "HatAnchor", "KneeL", "KneeR",
]
# texture strength, roughness, specular, groom UV scale
const RESPONSES := {
	"Cheeks": Vector4(1.0, 0.92, 0.12, 1.0),
	"Plush": Vector4(0.88, 0.93, 0.12, 1.0),
	"EarFur": Vector4(0.94, 0.94, 0.10, 1.0),
	"InnerEar": Vector4(0.82, 0.97, 0.08, 1.0),
	"TailFur": Vector4(0.96, 0.94, 0.11, 1.0),
	"Cotton": Vector4(0.53, 0.89, 0.13, 0.75),
	"Leather": Vector4(0.0, 0.68, 0.24, 1.0),
	"Beads": Vector4(0.0, 0.46, 0.18, 1.0),
	"Stitch": Vector4(0.0, 0.84, 0.1, 1.0),
}
var rig: Skeleton3D
var parts := {}
var materials := {}
var fringe: ShaderMaterial
var actor_id: String
var detailed := true

func _init(id: String = "yier") -> void:
	actor_id = id
	name = id.capitalize()
	var model: Node = MODELS[id].instantiate()
	add_child(model)
	rig = model.find_child("Skeleton3D", true, false)
	for joint in JOINTS:
		assert(rig.find_bone(joint) >= 0, "Missing bone " + joint)
	for mesh: MeshInstance3D in rig.find_children("*", "MeshInstance3D", true, false):
		parts[str(mesh.name)] = mesh
		for i in mesh.mesh.get_surface_count():
			var kind := mesh.mesh.surface_get_material(i).resource_name
			if not materials.has(kind):
				materials[kind] = _make_material(kind)
			mesh.set_surface_override_material(i, materials[kind])
	set_outfit(true)

func _make_material(kind: String) -> ShaderMaterial:
	var response: Vector4 = RESPONSES[kind]
	var mat := ShaderMaterial.new()
	mat.shader = VELOUR
	mat.set_shader_parameter("nap", REGION_NAP.get(kind, NAP))
	mat.set_shader_parameter("detailed", detailed)
	mat.set_shader_parameter("facial_uv", kind == "Cheeks")
	mat.set_shader_parameter("fabric", response.x)
	mat.set_shader_parameter("roughness", response.y)
	mat.set_shader_parameter("specular", response.z)
	mat.set_shader_parameter("scale_uv", response.w)
	if kind == "Cheeks":
		fringe = mat.duplicate()
		fringe.set_shader_parameter("fringe", 0.005)
		mat.next_pass = fringe
	return mat

func set_detail(enabled: bool) -> void:
	detailed = enabled
	materials["Cheeks"].next_pass = fringe if enabled else null
	for mat: ShaderMaterial in materials.values():
		mat.set_shader_parameter("detailed", enabled)

func set_slot(slot: String, equipped: bool) -> void:
	assert(slot in SLOTS, "Unknown wardrobe slot " + slot)
	parts[slot].visible = equipped
	if parts.has("Bare" + slot):
		parts["Bare" + slot].visible = not equipped
	# Accessory changes (e.g. hiding a pack on the scooter) must not reset a custom outfit.
	if slot not in ["Top","Pants"]: return
	# Keep the full round belly for the plush look, taper it into the waistband
	# only when the shirt is off and the trousers are on.
	parts.Belly.visible = not parts.Top.visible and not parts.Pants.visible
	parts.Tucked.visible = not parts.Top.visible and parts.Pants.visible

func set_outfit(enabled: bool) -> void:
	for slot in SLOTS:
		set_slot(slot, enabled)

func set_hello(enabled: bool) -> void:
	# Positive X is the bear's left. Rotation is local to the imported joint.
	rotate_joint("ArmR", Vector3(-24, 52, 0) if enabled else Vector3.ZERO)
	rotate_joint("Head", Vector3(0, -6, 0) if enabled else Vector3.ZERO)

func rotate_joint(joint: String, degrees: Vector3) -> void:
	var idx := rig.find_bone(joint)
	assert(idx >= 0)
	var local := Quaternion.from_euler(degrees * (PI / 180.0))
	rig.set_bone_pose_rotation(idx, rig.get_bone_rest(idx).basis.get_rotation_quaternion() * local)

## Direction of the posed joint in the character's bind axes (+Z forward).
## Remove the Blender bone basis before interpreting rotation as body yaw.
func joint_direction(joint: String, axis: Vector3 = Vector3.BACK) -> Vector3:
	var idx := rig.find_bone(joint)
	assert(idx >= 0)
	return rig.get_bone_global_pose(idx).basis * (rig.get_bone_global_rest(idx).basis.inverse() * axis)

func turn_joint(joint: String, yaw_degrees: float) -> void:
	var idx := rig.find_bone(joint)
	assert(idx >= 0)
	var axis := (rig.get_bone_global_rest(idx).basis.inverse() * Vector3.UP).normalized()
	var rest := rig.get_bone_rest(idx).basis.get_rotation_quaternion()
	rig.set_bone_pose_rotation(idx, rest * Quaternion(axis, deg_to_rad(yaw_degrees)))

## Hip and knee are X hinges. Shoes follow the shin, including in bare mode.
func bend_leg(side: String, hip_degrees: float, knee_degrees: float) -> void:
	assert(side == "L" or side == "R")
	rotate_joint("Leg" + side, Vector3(-hip_degrees, 0, 0))
	rotate_joint("Knee" + side, Vector3(knee_degrees, 0, 0))

func sit() -> void:
	for side in ["L", "R"]:
		bend_leg(side, 78.0, 63.0)
	rotate_joint("Spine", Vector3(3, 0, 0))
	rotate_joint("ArmL", Vector3(-20, -12, 0))
	rotate_joint("ArmR", Vector3(-20, 12, 0))
	rotate_joint("Head", Vector3(-3, 0, 0))
	rotate_joint("Tail", Vector3(12, 0, 0))

func anchor(joint: String) -> Transform3D:
	return rig.global_transform * rig.get_bone_global_pose(rig.find_bone(joint))
