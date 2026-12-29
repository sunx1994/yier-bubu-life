extends Camera3D
## Dedicated lens. Orbit, framing and zoom never write to the gameplay rig.
var pivot := Vector3.ZERO
var yaw := 0.0
var pitch := 0.0
var distance := 0.0
var shot := 0
var _front := 0.0
var _radius := 0.0
var _dragging := false
var _saved_visibility: Dictionary = {}
var _sight

func open(host) -> void:
	fov = 36.0
	near = 0.08
	far = 95.0
	_sight = host.sight
	_dragging = false
	# Keep decorative signs, trees and cutaway buildings exactly as they
	# were, including anything already hidden by the chase camera.
	for node in host.world.get_children():
		if node is Node3D:
			_saved_visibility[node] = node.visible
			if node.name.begins_with("Location_") or node.name.begins_with("Parking"):
				node.visible = false
	if host.riders:
		pivot = host.vehicle.global_position + Vector3.UP * 1.76
		_front = host.drive.heading + 0.395
		_radius = 11.6
	else:
		var one: Vector3 = host.yier.global_position
		var two: Vector3 = host.bubu.global_position
		pivot = (one + two) * 0.5 + Vector3.UP * 1.40
		var line := one - two
		var side := Vector3(-line.z, 0, line.x)
		if side.dot(host.controller.lead().global_basis.z) < 0:
			side = -side
		_front = atan2(side.x, side.z)
		_radius = maxf(8.1, 4.4 + line.length()*1.05)
	preset(0)
	make_current()

func close(host) -> void:
	for node in _saved_visibility:
		if is_instance_valid(node):
			node.visible = _saved_visibility[node]
	_saved_visibility.clear()
	_dragging = false
	_sight = null
	host.camera.camera.make_current()

func preset(index: int) -> void:
	shot = index % 3
	yaw = _front + [0.0, -0.86, 2.6][shot]
	pitch = [0.037, 0.18, 0.46][shot]
	distance = _radius * [1.0, 0.94, 1.2][shot]
	_frame()

func handle(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			_dragging = event.pressed
		elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			var step := -0.52 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 0.52
			distance = clampf(distance + step, 4.2, maxf(18.0,_radius*1.3))
			_frame()
	elif event is InputEventMouseMotion and _dragging:
		yaw -= event.relative.x * 0.005
		pitch = clampf(pitch - event.relative.y * 0.004, -0.15, 0.94)
		_frame()

func _frame() -> void:
	var arm := Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))
	var desired := pivot + arm * distance
	look_at_from_position(_sight.camera_safe_position(pivot,desired), pivot)
