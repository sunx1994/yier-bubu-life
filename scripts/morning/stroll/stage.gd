extends Node3D
const Pier = preload("res://scripts/morning/stroll/pier.gd")
const Pair = preload("res://scripts/morning/stroll/pair.gd")
const Actor = preload("res://scripts/bear3d_lab/actor.gd")
const Duet = preload("res://scripts/morning/stroll/duet.gd")
const RideStage = preload("res://scripts/morning/ride/stage.gd")
const ALL_READY := 5
var deck := Pier.new()
var camera := Camera3D.new()
var actors: Array[Actor] = []
var shadows: Array[MeshInstance3D] = []
var duet := Duet.new()
var pan := 0.
var radius := 7.6
var height := 1.17
var capturing := false
var last_photo := ""

static func available() -> bool:
	return RideStage.available()

func build(p:Pair) -> void:
	add_child(deck)
	deck.build(true)
	deck.get_node("Key").shadow_opacity = .34
	deck.get_node("Key").light_energy = .315
	deck.get_node("Fill").light_energy = .158
	deck.get_node("Fill").look_at_from_position(Vector3(-4.,3.,4.),Vector3.ZERO)
	deck.sky_paint.set_shader_parameter("sun_direction",Vector3(.575,.14,-1.))
	for id in ["yier","bubu"]:
		var actor := Actor.new(id)
		add_child(actor)
		actor.set_nap_size(1024)
		actor.apply_light_response(.052,.21,.81,.84)
		actors.append(actor)
		var shadow := RideStage.contact(Vector2(2.18,1.49))
		shadows.append(shadow)
		add_child(shadow)
	add_child(camera)
	camera.fov = 42.
	camera.far = 160.
	camera.make_current()
	refresh(p,0.)

func prepare(step:int) -> void:
	for child in deck.get_children():
		if child is MultiMeshInstance3D: child.visible = step>=2
		elif child is Node3D and not child is Light3D and not child is MeshInstance3D:
			child.visible = step>=1
	for i in 2:
		actors[i].visible = step>=3+i
		shadows[i].visible = step>=3+i

func refresh(p:Pair,dt:float) -> void:
	deck.water.set_shader_parameter("drift",p.clock)
	deck.sky_paint.set_shader_parameter("drift",p.clock)
	duet.sync(p,actors,shadows,dt)
	var rest := smoothstep(0.,1.,p.sit)
	var goal := -.183-.071*sin(p.z*.43)
	if p.wide: goal = lerpf(-.62,-.22,smoothstep(0.,.5,p.approach))
	if p.photo:
		# Keep the lens inside the clear strip between the lamp posts.
		var span := 6.87+p.zoom-rest*.48
		goal = clampf(-.154+p.angle,asin(clampf((-17.6-p.center.x)/span,-1.,0.)),asin(clampf((-7.-p.center.x)/span,0.,1.)))
	var blend := 1.-exp(-dt*4.6) if dt>0. else 1.
	pan = lerpf(pan,goal,blend)
	var dist := 8.94 if p.wide else 7.75
	radius = lerpf(radius,(6.87+p.zoom if p.photo else dist)-rest*.48,blend)
	height = lerpf(height,1.02+(1.69 if p.wide and not p.photo else 0.)-.2*rest,blend)
	var focus := p.center+Vector3.UP*(1.43+rest*.48)
	camera.look_at_from_position(focus+Vector3(sin(pan)*radius,height,cos(pan)*radius),focus)

func capture(p:Pair,directory:String,day:int,minutes:int) -> void:
	# One clean render, sharing this world and the exact framing. No game HUD,
	# launcher controls or cursor. Throw the second viewport away immediately.
	if capturing or not p.photo: return
	if directory.is_empty():
		p.tell("合影未保存，请检查相册目录")
		return
	capturing = true
	var view := SubViewport.new()
	view.size = Vector2i(1280,720)
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(view)
	var lens := Camera3D.new()
	view.add_child(lens)
	lens.fov = camera.fov
	lens.far = camera.far
	lens.global_transform = camera.global_transform
	lens.make_current()
	await RenderingServer.frame_post_draw
	var picture := view.get_texture().get_image()
	view.queue_free()
	capturing = false
	if picture and DirAccess.make_dir_recursive_absolute(directory)==OK:
		var stamp := Time.get_datetime_string_from_system().replace(":","-")
		var path := directory.path_join("river-%s-%d-d%d-m%d.png"%[stamp,Time.get_ticks_usec(),day,minutes])
		if picture.save_png(path)==OK:
			last_photo = path
			p.flash = .24
			p.tell("已存入双熊相册 · 点此查看文件")
			return
	p.tell("合影未保存，请检查可用空间")
