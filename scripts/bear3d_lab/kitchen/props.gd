extends Node3D
## Sink, cups and two chairs. Toys reset when leaving and never touch the egg save.
const Interior := preload("res://scripts/bear3d_lab/kitchen/interior.gd")
const REACH := 1.18
const CUP_REACH := 1.08
const SINK_STAND := Vector3(4.56, 0.0, -1.18)
const CUP_STAND := Vector3(5.12, 0.0, -1.20)
const CUP_HOME := Vector3(5.12, 1.52, -2.62)
const CHAIRS := {
	"default": [Vector3(3.18, 0.0, 3.22), Vector3(4.78, 0.0, 3.22)],
	"gather": [Vector3(3.48, 0.0, 3.08), Vector3(4.48, 0.0, 3.08)],
}
var interior: Interior
var layout := "default"
var tap_on := false
var flow := 0.0
var cup_held := false
var cup_bearer := -1
var water: MeshInstance3D
var handle: MeshInstance3D
var cup: MeshInstance3D
var seats: Array[Node3D] = []
var chair_idx: Array[int] = []

func setup(host: Interior) -> void:
	interior = host
	_sink()
	_cup()
	_chairs("default")

func reset(k = null) -> void:
	tap_on = false
	flow = 0.0
	cup_held = false
	cup_bearer = -1
	if cup:
		cup.visible = true
		cup.position = CUP_HOME
		cup.rotation = Vector3.ZERO
	if water:
		water.visible = false
		water.scale = Vector3(1, 0.08, 1)
	if handle:
		handle.rotation.z = 0.0
	if k:
		set_layout(k, "default")

func set_layout(k, id: String) -> void:
	if not CHAIRS.has(id):
		return
	layout = id
	var spots: Array = CHAIRS[id]
	for i in seats.size():
		seats[i].position = spots[i]
		var box := _chair_box(spots[i])
		interior.solids[chair_idx[i]] = box
		if k and k.nav:
			k.nav.footprints[chair_idx[i]] = box

func near_sink(pos: Vector3) -> bool:
	return pos.distance_to(SINK_STAND) <= REACH

func near_cup(pos: Vector3) -> bool:
	return pos.distance_to(CUP_STAND) <= CUP_REACH

func nearest(pos: Vector3) -> String:
	var sink_d := pos.distance_to(SINK_STAND)
	var cup_d := pos.distance_to(CUP_STAND)
	if cup_held and cup_bearer >= 0:
		return "cup" if cup_d <= CUP_REACH else ("sink" if sink_d <= REACH else "")
	if sink_d <= REACH and sink_d <= cup_d:
		return "sink"
	if cup_d <= CUP_REACH:
		return "cup"
	return ""

func prompt(k) -> String:
	var id := nearest(k.actors[k.lead].position)
	if id == "sink":
		return "R   关上水龙头" if tap_on else "R   打开水龙头"
	if id == "cup":
		if cup_held and cup_bearer != k.lead:
			return "Tab   换到拿杯子的人再放下"
		return "C   把杯子放回台面" if cup_held else "C   拿起杯子"
	if cup_held and cup_bearer == k.lead:
		return "走到杯架，按 C 放回杯子"
	return ""

func use(k) -> bool:
	var id := nearest(k.actors[k.lead].position)
	if id == "sink":
		return toggle_tap(k)
	if id == "cup" or (cup_held and cup_bearer == k.lead and near_cup(k.actors[k.lead].position)):
		return toggle_cup(k)
	return false

func toggle_tap(k) -> bool:
	if k.busy > 0 or not near_sink(k.actors[k.lead].position):
		return false
	tap_on = not tap_on
	k.say("水龙头打开了" if tap_on else "水龙头关上了")
	k.get_parent().play_cue("tap")
	return true

func toggle_cup(k) -> bool:
	if k.busy > 0:
		return false
	var pos: Vector3 = k.actors[k.lead].position
	if cup_held:
		if cup_bearer != k.lead:
			k.say("杯子在" + k.NAMES[cup_bearer] + "手里，Tab 换人后再放下")
			return true
		if not near_cup(pos):
			k.say("走到杯架再放下")
			return true
		k.actors[cup_bearer].bear.rotate_joint("ArmR", Vector3.ZERO)
		cup_held = false
		cup_bearer = -1
		cup.position = CUP_HOME
		cup.rotation = Vector3.ZERO
		k.say("杯子放回台面了")
		k.get_parent().play_cue("tap")
		return true
	if not near_cup(pos):
		return false
	cup_held = true
	cup_bearer = k.lead
	k.say("拿起杯子了，走到杯架按 C 放回")
	k.get_parent().play_cue("tap")
	return true

func follow(k, delta: float, paused := false) -> void:
	if not paused:
		animate(delta)
	_place_cup(k)

func animate(delta: float) -> void:
	flow = move_toward(flow, 1.0 if tap_on else 0.0, delta * 3.4)
	if water:
		water.visible = flow > 0.03
		water.scale = Vector3(1.0, 0.12 + flow * 0.88, 1.0)
		water.position.y = 1.38 + (0.12 + flow * 0.88) * 0.36
	if handle:
		handle.rotation.z = -0.72 * flow

func _place_cup(k) -> void:
	if cup == null:
		return
	if not cup_held or cup_bearer < 0:
		cup.position = CUP_HOME
		cup.rotation = Vector3.ZERO
		return
	var actor = k.actors[cup_bearer]
	actor.bear.rotate_joint("ArmR", Vector3(-49, 23, -8))
	actor.bear.rig.force_update_all_bone_transforms()
	cup.global_position = actor.bear.anchor("GripR").origin + actor.basis * Vector3(-0.05, 0.05, 0.07)

func _sink() -> void:
	interior.box(self, Vector3(4.56, 1.38, -3.08), Vector3(1.62, 0.16, 0.92), "5f7f86", 0.04)
	interior.box(self, Vector3(4.56, 1.33, -3.08), Vector3(1.28, 0.11, 0.66), "2f4c55", 0.03)
	interior.box(self, Vector3(3.58, 1.48, -3.12), Vector3(0.62, 0.22, 0.72), Interior.CREAM, 0.05)
	for i in 3:
		interior.box(self, Vector3(3.42 + 0.12 * i, 1.64, -3.12), Vector3(0.08, 0.28, 0.46), "f6efe2", 0.02)
	handle = interior.box(self, Vector3(4.72, 2.18, -3.52), Vector3(0.18, 0.05, 0.08), Interior.BRASS, 0.02)
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.032
	mesh.bottom_radius = 0.048
	mesh.height = 0.72
	mesh.radial_segments = 12
	water = MeshInstance3D.new()
	water.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.52, 0.84, 0.95, 0.38)
	mat.roughness = 0.08
	mat.metallic = 0.12
	water.material_override = mat
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(water)
	water.position = Vector3(4.56, 1.72, -3.16)
	water.visible = false

func _cup() -> void:
	cup = interior.pot(self, CUP_HOME, 0.09, 0.16, "f4efe4", 0.86)
	interior.pot(cup, Vector3(0, 0.09, 0), 0.10, 0.03, Interior.CREAM)
	interior.box(cup, Vector3(0.11, 0.02, 0), Vector3(0.03, 0.08, 0.02), Interior.PEACH, 0.01)

func _chairs(id: String) -> void:
	var spots: Array = CHAIRS[id]
	for i in 2:
		var seat := interior.group(self, spots[i])
		seat.rotation.y = PI
		seats.append(seat)
		interior.box(seat, Vector3(0, 0.46, 0), Vector3(0.56, 0.08, 0.56), Interior.HONEY, 0.04)
		for x in [-0.20, 0.20]:
			for z in [-0.20, 0.20]:
				interior.pot(seat, Vector3(x, 0.22, z), 0.045, 0.44, Interior.HONEY, 0.82)
		interior.box(seat, Vector3(0, 0.88, -0.22), Vector3(0.54, 0.68, 0.07), Interior.HONEY, 0.04)
		interior.box(seat, Vector3(0, 0.48, 0), Vector3(0.42, 0.03, 0.42), Interior.CREAM)
		chair_idx.append(interior.solids.size())
		interior.block(spots[i] + Vector3(0, 0.55, 0), Vector3(0.58, 1.1, 0.58))

func _chair_box(at: Vector3) -> AABB:
	var size := Vector3(0.58, 1.1, 0.58)
	return AABB(at + Vector3(0, 0.55, 0) - size * 0.5, size)
