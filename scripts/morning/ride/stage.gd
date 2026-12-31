extends Node3D
## Instanced only for this stretch of road. No private clock, input or save.
const Actor = preload("res://scripts/bear3d_lab/actor.gd")
const Helmet = preload("res://scripts/bear3d_lab/couple_helmet.gd")
const Bike = preload("res://scripts/bear3d_lab/mint_scooter.gd")
const Seats = preload("res://scripts/bear3d_lab/scooter_riders.gd")
const Riverside = preload("res://scripts/morning/ride/riverside.gd")
const Route = preload("res://scripts/morning/ride/route.gd")
var road := Riverside.new()
var bike := Bike.new()
var camera := Camera3D.new()
var bears: Array[Actor] = []
var hats: Array[BoneAttachment3D] = []
var outdoor_hats := []
var contacts: Array[MeshInstance3D] = []
var riders: Seats
var clock := 0.
var angle := 0.
var side := false
var pan := 0.
var focus := 0.
const ALL_READY := 5

static func available() -> bool:
	return Riverside.Street!=null and Riverside.Street.can_instantiate()

func prepare(step:int) -> void:
	# The compatibility renderer compiles shader variants on their first draw.
	# Keep the curtain up through the last group, including the helmet meshes.
	for part in road.get_children():
		if part is MultiMeshInstance3D: part.visible = step>=2
		elif part is Node3D and not part is Light3D and not part is MeshInstance3D:
			part.visible = step>=1
	bike.visible = step>=3
	for i in 2:
		bears[i].visible = step>=4
		hats[i].visible = step==4
		contacts[i].visible = step>=4

static func contact(size:Vector2) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = size
	var shade := GradientTexture2D.new()
	shade.gradient = Gradient.new()
	shade.gradient.colors = PackedColorArray([Color("28152270"),Color("28152200")])
	shade.fill = GradientTexture2D.FILL_RADIAL
	shade.fill_from = Vector2(.5,.5)
	shade.fill_to = Vector2(1.,.5)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_texture = shade
	plane.material = mat
	node.mesh = plane
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node

func build(r: Route) -> void:
	add_child(road)
	road.build(r.dusk)
	add_child(bike)
	bike.build()
	bike.add_child(contact(Vector2(1.83,4.45)))
	for id in ["yier","bubu"]:
		var actor := Actor.new(id)
		add_child(actor)
		actor.set_nap_size(1024)
		actor.apply_light_response(0.,.18,.77,.86)
		bears.append(actor)
		var shadow := contact(Vector2(2.28,1.76))
		contacts.append(shadow)
		add_child(shadow)
		var hook := BoneAttachment3D.new()
		hook.bone_name = "HatAnchor"
		actor.bear.rig.add_child(hook)
		var shell := Helmet.new()
		hook.add_child(shell)
		shell.configure(id)
		hats.append(hook)
	add_child(camera)
	camera.fov = 45
	camera.far = 155
	camera.make_current()
	refresh(r,0.)

func _stand(r: Route) -> void:
	for i in 2:
		var actor := bears[i]
		actor.position = r.stops[i]
		contacts[i].position = actor.position+Vector3.UP*.055
		actor.rotation = Vector3(0,(r.drive.center.x-actor.position.x)*.23,0)
		actor.bear.rotate_joint("Head",Vector3(0,7.*sin(clock*2.+i*PI),1.3*cos(clock*2.+i)))
		actor.bear.rotate_joint("Spine",Vector3(-2.+1.8*sin(clock*3+i),0,0))

func refresh(r: Route, dt: float) -> void:
	clock += dt
	road.water.set_shader_parameter("drift",clock)
	bike.animate(r.drive,.05)
	for hat in hats: hat.visible = r.mounted
	for cap in outdoor_hats: cap.visible = not r.mounted
	for shadow in contacts: shadow.visible = not r.mounted
	if r.mounted:
		if not riders:
			riders = Seats.new(bike,bears[0],bears[1])
			# Face the river on both legs while keeping the driver's hands on the bars.
			if r.home:
				for i in 2:
					var rig := bears[i].bear.rig
					var head := rig.find_bone("Head")
					var mirror := Quaternion(Vector3.FORWARD,deg_to_rad(24. if i==0 else 68.))
					rig.set_bone_pose_rotation(head,rig.get_bone_pose_rotation(head)*mirror)
		riders.sync()
	else:
		if riders:
			riders.release()
			riders = null
		_stand(r)
	# Stay on the river side of the bike. A long turn towards the façades
	# shows the same door on both sides of the transition.
	var v := clampf(absf(r.drive.speed)*.28,0.,1.)
	var bridge := 1.-smoothstep(4.,25.,absf(r.drive.center.x))
	var behind := -r.direction * (.92-bridge*1.58)
	var target := behind if not side else r.direction*.52
	if not r.mounted: target = -.12*r.direction
	elif not r.travelled and not side: target = .42*r.direction
	elif r.guided: target *= smoothstep(1.,14.,r.remaining()) * smoothstep(0.,14.,2.*r.DOOR-r.remaining())
	angle = lerp_angle(angle,target,1.-exp(-dt*2.55)) if dt>0 else target
	var look := v*(1.-bridge*.71) if r.mounted and not side else 0.
	pan = lerpf(pan,look,1.-exp(-dt*3.))
	focus = lerpf(focus,1. if r.mounted else 0.,1.-exp(-dt*3.))
	var distance := 12.8 - focus*3.6 + pan*1.55
	var anchor := r.drive.center + Vector3(r.direction*pan*2.,1.91-focus*.39,0)
	var offset := Vector3(sin(angle)*distance,4.35+pan*.93-focus*(1.5+bridge*.85),cos(angle)*distance)
	camera.look_at_from_position(anchor+offset,anchor)
