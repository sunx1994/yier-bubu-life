extends Node3D
## Display the mall's active visitors. Their real feet, routes and schedules belong to MallFlow.
const Flow = preload("res://scripts/mall_flow.gd")
const MODELS = "res://assets/bear3d_lab/atrium/visitors.glb"
var meshes := {}
var softbox := ShaderMaterial.new()
var line: Array[Node3D] = []
var host: Node3D

func build() -> void:
	softbox.shader = preload("res://scripts/bear3d_lab/atrium/people.gdshader")
	var bundle: Node3D = load(MODELS).instantiate()
	for node in bundle.find_children("*","MeshInstance3D",true,false):
		meshes[String(node.name)] = node.mesh
	bundle.free()
	host = _part(self,"Host")
	host.position = Vector3(2.5,0.,5.16)
	host.scale = Vector3.ONE*0.81

func _part(parent: Node3D,key: String) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = meshes[key]
	part.material_override = softbox
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(part)
	return part

func _visitor(index: int) -> Node3D:
	if index==line.size():
		var person := Node3D.new()
		add_child(person)
		line.append(person)
		_part(person,"Guest0")
		for side in ["Left","Right"]:
			_part(person,"Guest0"+side).position.y = 0.687
	return line[index]

func sync(c) -> void:
	var crowd = c.mall.guests
	host.rotation.y = 0.18*sin(crowd.clock*1.3)
	var count := 0
	for guest in crowd.patrons:
		if Flow.opacity(guest)<0.2: continue
		var person := _visitor(count)
		count += 1
		person.show()
		var base := "Guest"+str((guest.id+crowd.look_offset)%5)
		var swing := 0.42*sin(guest.phase*TAU/8.) if guest.moving else 0.
		person.get_child(0).mesh = meshes[base]
		person.get_child(1).mesh = meshes[base+"Left"]
		person.get_child(2).mesh = meshes[base+"Right"]
		person.get_child(1).rotation.x = swing
		person.get_child(2).rotation.x = -swing
		person.scale = Vector3.ONE*0.82
		person.position = Vector3(guest.feet.x,absf(swing)*0.095,guest.feet.y)
		person.rotation.y = atan2(guest.direction.x,guest.direction.y)
		# Same two halves as Flow.pose(), with elevation kept as depth for free cameras.
		if guest.stage in ["mall_ride","mall_land"]:
			var k := clampf(guest.elapsed/Flow.HALF_RIDE,0.,1.)
			var up: bool = guest.stage=="mall_ride"
			if not up: k = 1.-k
			var rise := maxf(0.,(k-0.16)/0.84)
			person.position += Vector3((0.75+3.5*rise)*minf(1.,k/0.16),1.74*rise,0.)
			person.rotation.y = PI*0.5 if up else -PI*0.5
	for i in range(count,line.size()): line[i].hide()
