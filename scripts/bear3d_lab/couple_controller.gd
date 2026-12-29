extends Node
## First shared-interaction core for phase 02.b.

const Actor = preload("res://scripts/bear3d_lab/actor.gd")

var yier: Actor
var bubu: Actor
var controller
var camera
var mode := "free"
var message := ""
var _saved_yaw := 0.42
var _saved_pitch := 0.22
var _saved_distance := 8.6
var _camera_stored := false
var pair_pivot: Node3D

func setup(first: Actor, second: Actor, pair_controller, next_camera) -> void:
	yier = first
	bubu = second
	controller = pair_controller
	camera = next_camera
	mode = "free"
	message = "自由同行"

func toggle_handhold() -> bool:
	if mode == "handhold":
		release()
		return true
	if mode == "hug":
		release()
	if _distance() > 3.3:
		message = "请先走近对方"
		return false
	mode = "handhold"
	controller.set_companion_mode("handhold")
	controller.snap_companion_to_target()
	_apply_handhold()
	_aim_at_pair(8.8, true)
	message = "牵手同行"
	return true

func toggle_hug() -> bool:
	if mode == "hug":
		release()
		return true
	if _distance() > 3.0:
		message = "请先走近对方"
		return false
	mode = "hug"
	controller.set_companion_mode("hug")
	_arrange_hug()
	yier.set_hug_pose()
	bubu.set_hug_pose()
	_aim_at_pair(8.4, false)
	message = "拥抱中，按 E 结束"
	return true

func release() -> void:
	mode = "free"
	controller.set_companion_mode("follow")
	yier.set_pose("rest")
	bubu.set_pose("rest")
	_restore_camera()
	message = "自由同行"

func refresh() -> void:
	if mode == "handhold":
		controller.snap_companion_to_target(false)
		_apply_handhold()
		_keep_pair_camera()
	elif mode == "hug":
		_arrange_hug()
		yier.set_hug_pose()
		bubu.set_hug_pose()
		_keep_pair_camera()

func _apply_handhold() -> void:
	var phase := 0.0
	var amount := 0.0
	if controller:
		phase = controller.locomotion_phase
		amount = controller.locomotion_amount
	yier.apply_handhold_pose(phase, amount)
	bubu.apply_handhold_pose(phase, amount)

func _arrange_hug() -> void:
	var center := (yier.global_position + bubu.global_position) * 0.5
	center.y = 0.0
	var right := _camera_right()
	yier.global_position = center - right * 0.48
	bubu.global_position = center + right * 0.48
	var face_yaw := 0.0
	if camera:
		face_yaw = camera.yaw
	# Yier is camera-left, Bubu camera-right; a small wrap keeps both faces on lens.
	yier.rotation.y = face_yaw - 0.10
	bubu.rotation.y = face_yaw + 0.10
	if camera:
		camera.refresh()

func _camera_right() -> Vector3:
	if camera == null:
		return Vector3.RIGHT
	if camera.camera:
		var axis: Vector3 = camera.camera.global_transform.basis.x
		axis.y = 0.0
		if axis.length_squared() > 0.0001:
			return axis.normalized()
	return Vector3(cos(camera.yaw), 0.0, -sin(camera.yaw)).normalized()

func _desired_pair_yaw() -> float:
	var pair: Vector3 = bubu.global_position - yier.global_position
	pair.y = 0.0
	if pair.length_squared() < 0.0001:
		var yaw := 0.42
		if camera:
			yaw = camera.yaw
		return yaw
	var pair_n := pair.normalized()
	var facing := Vector3(sin(yier.rotation.y), 0.0, cos(yier.rotation.y))
	if facing.length_squared() < 0.0001:
		facing = Vector3(0, 0, 1)
	else:
		facing = facing.normalized()
	var perp := Vector3(-pair_n.z, 0.0, pair_n.x)
	if perp.dot(facing) < 0.0:
		perp = -perp
	var offset_dir := (perp * 0.92 + pair_n * 0.40).normalized()
	return atan2(offset_dir.x, offset_dir.z)

func _ensure_pivot() -> void:
	if pair_pivot != null or yier == null:
		return
	pair_pivot = Node3D.new()
	pair_pivot.name = "PairPivot"
	yier.get_parent().add_child(pair_pivot)

func _update_pair_pivot() -> void:
	_ensure_pivot()
	if pair_pivot == null:
		return
	var mid: Vector3 = (yier.global_position + bubu.global_position) * 0.5
	pair_pivot.global_position = mid + Vector3.UP * 1.22

func _keep_pair_camera() -> void:
	_update_pair_pivot()
	if camera == null or pair_pivot == null:
		return
	# Frame the pair once on entry. Rotating with the lead every tick
	# also rotates camera-relative input and makes held W run in circles.
	camera.set_target(pair_pivot)
	camera.set_partner(null)

func _aim_at_pair(distance: float, snap_yaw: bool) -> void:
	if camera == null:
		return
	if not _camera_stored:
		_saved_yaw = camera.yaw
		_saved_pitch = camera.pitch
		_saved_distance = camera.target_distance
		_camera_stored = true
	_update_pair_pivot()
	camera.set_target(pair_pivot)
	camera.set_partner(null)
	if mode == "hug":
		camera.pitch = 0.14
	if snap_yaw:
		camera.yaw = _desired_pair_yaw()
	camera.distance = distance
	camera.target_distance = distance
	camera.refresh()

func _restore_camera() -> void:
	if camera == null:
		return
	if _camera_stored:
		camera.yaw = _saved_yaw
		camera.pitch = _saved_pitch
		camera.distance = _saved_distance
		camera.target_distance = _saved_distance
		_camera_stored = false
	if controller:
		camera.set_target(controller.lead())
		camera.set_partner(controller.partner())
	camera.refresh()

func _distance() -> float:
	return yier.global_position.distance_to(bubu.global_position)
