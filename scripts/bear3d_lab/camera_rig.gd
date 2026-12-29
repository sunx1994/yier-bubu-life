extends Node3D
## Orbit, zoom, auto-rotate and the six fixed observation cameras.

var camera: Camera3D
var yaw := 0.0
var pitch := 0.10
var distance := 5.6
var pivot := Vector3(0, 1.38, 0)
var auto := false
var dragging := false
var current := "follow"
var facing_yaw := 0.0
var profile := "single"
const PRESETS := {
	"front": {"yaw": 0.0, "pitch": 0.08, "distance": 5.15, "pivot_y": 1.38},
	"left45": {"yaw": PI * 0.25, "pitch": 0.10, "distance": 5.35, "pivot_y": 1.40},
	"side": {"yaw": PI * 0.5, "pitch": 0.10, "distance": 5.05, "pivot_y": 1.38},
	"back": {"yaw": PI, "pitch": 0.10, "distance": 5.15, "pivot_y": 1.38},
	"close": {"yaw": 0.12, "pitch": 0.02, "distance": 3.75, "pivot_y": 1.48},
	"follow": {"yaw": 0.38, "pitch": 0.18, "distance": 6.35, "pivot_y": 1.28},
}
const ORDER := ["front", "left45", "side", "back", "close", "follow"]
const DIST := {
	"single": {"front": 5.25, "left45": 5.45, "side": 5.15, "back": 5.25, "close": 3.75, "follow": 6.45},
	"pair": {"front": 6.90, "left45": 7.15, "side": 6.70, "back": 6.90, "close": 5.20, "follow": 7.85},
	"sit": {"front": 7.05, "left45": 8.05, "side": 8.55, "back": 7.05, "close": 5.10, "follow": 8.00},
}

func build() -> void:
	camera = Camera3D.new()
	camera.name = "OrbitCamera"
	camera.current = true
	camera.fov = 34.0
	camera.near = 0.08
	camera.far = 90.0
	add_child(camera)
	apply_preset("follow")

func apply_preset(name: String, next_facing: float = 0.0, next_profile: String = "single") -> void:
	auto = false
	current = name
	facing_yaw = next_facing
	profile = next_profile
	var spec: Dictionary = PRESETS[name]
	var dists: Dictionary = DIST.get(next_profile, DIST["single"])
	yaw = spec["yaw"] + next_facing
	pitch = spec["pitch"]
	distance = dists[name]
	pivot.y = spec["pivot_y"]
	if next_profile == "sit":
		pivot.y = 1.42
		if name == "close":
			pivot.y = 1.58
	elif next_profile == "pair" and name == "close":
		pivot.y = 1.42
		yaw = next_facing
	refresh()

func next_preset() -> void:
	var idx := ORDER.find(current)
	var name: String = "front" if idx < 0 else ORDER[(idx + 1) % ORDER.size()]
	apply_preset(name, facing_yaw, profile)

func orbit_to(t: float) -> void:
	auto = false
	current = "free"
	yaw = t * TAU
	pitch = 0.12
	distance = 6.4 if profile == "pair" else 5.5
	pivot.y = 1.4
	refresh()

func refresh() -> void:
	pitch = clampf(pitch, -0.55, 0.72)
	distance = clampf(distance, 1.35, 16.0)
	var cp := cos(pitch)
	var offset := Vector3(sin(yaw) * cp, sin(pitch), cos(yaw) * cp) * distance
	camera.look_at_from_position(pivot + offset, pivot)

func _process(delta: float) -> void:
	if auto:
		yaw += delta * 0.42
		refresh()

func handle_input(event: InputEvent) -> bool:
	var changed := false
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.button_index == MOUSE_BUTTON_LEFT:
			dragging = mouse.pressed
		elif mouse.button_index == MOUSE_BUTTON_WHEEL_UP and mouse.pressed:
			distance *= 0.90
			current = "free"
			auto = false
			changed = true
			refresh()
		elif mouse.button_index == MOUSE_BUTTON_WHEEL_DOWN and mouse.pressed:
			distance *= 1.11
			current = "free"
			auto = false
			changed = true
			refresh()
	elif event is InputEventMouseMotion and dragging:
		var motion := event as InputEventMouseMotion
		yaw -= motion.relative.x * 0.0055
		pitch -= motion.relative.y * 0.0045
		current = "free"
		auto = false
		changed = true
		refresh()
	return changed
