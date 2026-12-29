extends Node3D
## Third-person camera for the phase 02 walking sandbox.

var camera: Camera3D
var world
var target: Node3D
var partner: Node3D
var yaw := 0.42
var pitch := 0.22
var distance := 8.6
var target_distance := 8.6
var pivot_height := 1.28
var dragging := false

func build(host_world) -> void:
	world = host_world
	camera = Camera3D.new()
	camera.name = "WalkCamera"
	camera.current = true
	camera.fov = 36.0
	camera.near = 0.08
	camera.far = 90.0
	add_child(camera)
	refresh()

func set_target(actor: Node3D) -> void:
	target = actor
	refresh()

func set_partner(actor: Node3D) -> void:
	partner = actor
	refresh()

func set_distance(value: float) -> void:
	target_distance = clampf(value, 4.6, 12.0)

func step(delta: float) -> void:
	if target == null or camera == null:
		return
	distance = lerpf(distance, target_distance, 1.0 - exp(-delta * 8.0))
	refresh()

func refresh() -> void:
	if target == null or camera == null:
		return
	var pivot := target.global_position + Vector3.UP * pivot_height
	if partner != null and is_instance_valid(partner) and partner != target:
		var mid: Vector3 = (target.global_position + partner.global_position) * 0.5
		pivot = mid.lerp(target.global_position, 0.42) + Vector3.UP * pivot_height
	var cp := cos(pitch)
	var offset := Vector3(sin(yaw) * cp, sin(pitch), cos(yaw) * cp) * distance
	var desired := pivot + offset
	if world != null:
		desired = world.camera_safe_position(pivot, desired)
	camera.look_at_from_position(desired, pivot)

func forward_flat() -> Vector3:
	# The orbit offset points from the pivot towards the lens. Forward is
	# the opposite vector, projected onto the ground even when looking down.
	return Vector3(-sin(yaw), 0.0, -cos(yaw))

func right_flat() -> Vector3:
	return Vector3(cos(yaw), 0.0, -sin(yaw))

func handle_input(event: InputEvent) -> bool:
	var changed := false
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.button_index == MOUSE_BUTTON_LEFT:
			dragging = mouse.pressed
		elif mouse.button_index == MOUSE_BUTTON_WHEEL_UP and mouse.pressed:
			set_distance(target_distance - 0.55)
			changed = true
		elif mouse.button_index == MOUSE_BUTTON_WHEEL_DOWN and mouse.pressed:
			set_distance(target_distance + 0.55)
			changed = true
	elif event is InputEventMouseMotion and dragging:
		var motion := event as InputEventMouseMotion
		yaw -= motion.relative.x * 0.0055
		pitch = clampf(pitch - motion.relative.y * 0.0045, -0.28, 0.68)
		changed = true
	if changed:
		refresh()
	return changed
