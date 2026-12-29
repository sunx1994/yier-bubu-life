@abstract
extends RefCounted
const Actor = preload("res://scripts/bear3d_lab/actor.gd")
var driver: Actor
var passenger: Actor

@abstract func sync() -> void
@abstract func release() -> void

# The plush arms have a single shoulder joint. Solve it in its rest frame
# and stretch along the sleeve only. Always start from bind length, even
# after steering for thousands of frames.
func _reach(actor: Actor, side: String, goal: Vector3) -> void:
	var rig := actor.bear.rig
	var arm := rig.find_bone("Arm" + side)
	var paw := rig.find_bone("Grip" + side)
	var shoulder := rig.global_transform * rig.get_bone_global_pose(rig.get_bone_parent(arm)) * rig.get_bone_rest(arm)
	var target := shoulder.affine_inverse() * goal
	var bind := rig.get_bone_rest(paw).origin
	var stretch := sqrt(maxf(0.0, target.length_squared() - bind.x*bind.x - bind.y*bind.y)) / absf(bind.z)
	var scale := Vector3(1, 1, clampf(stretch, 0.48, 2.45))
	var turn := Quaternion((bind * scale).normalized(), target.normalized())
	rig.set_bone_pose_scale(arm, scale)
	rig.set_bone_pose_rotation(arm, rig.get_bone_rest(arm).basis.get_rotation_quaternion() * turn)
	rig.force_update_all_bone_transforms()

func _seat(actor: Actor, point: Marker3D) -> void:
	var anchor := actor.to_local(actor.bear.anchor("Seat").origin)
	actor.global_transform = point.global_transform.translated_local(-anchor)

func _restore(heading: float) -> void:
	for actor: Actor in [driver, passenger]:
		for side in ["L", "R"]:
			var rig := actor.bear.rig
			var joint := rig.find_bone("Arm" + side)
			rig.set_bone_pose_scale(joint, rig.get_bone_rest(joint).basis.get_scale())
		actor.set_pose("rest")
		actor.rotation = Vector3(0, heading, 0)
