extends Node3D
## Only the first-floor set. The mall controller still owns every gameplay coordinate.
const Plan = preload("res://scripts/hq.gd")
const People = preload("res://scripts/bear3d_lab/atrium/people.gd")
var people := People.new()
const MODEL = "res://assets/bear3d_lab/atrium/mall1.glb"
const TARGET_Y := 360.
var azimuth := Plan.YAW
var elevation := asin(Plan.TILT)
var pivot := Plan.CENTER
var magnification := 1.
var unit: float
var shadow: PlaneMesh
var blobs: Array[MeshInstance3D] = []
var drops: Array[MeshInstance3D] = []
var original_msaa := -1

func build(meters: float) -> void:
	unit = meters
	var model: Node3D = load(MODEL).instantiate()
	add_child(model)
	model.scale = Vector3.ONE * unit
	# Static Cycles shading already includes the source lights and AgX transform.
	# The transparent panes and font outlines are real geometry, separate from the atlas.
	for part: MeshInstance3D in model.find_children("*","MeshInstance3D",true,false):
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in part.mesh.get_surface_count():
			var src: StandardMaterial3D = part.mesh.surface_get_material(i)
			var mat := StandardMaterial3D.new()
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			if part.name in ["RailGlass","ShowGlass"]:
				mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				mat.albedo_color = Color("addef654") if part.name=="RailGlass" else Color("c3edef18")
			elif part.name=="Lettering":
				mat.albedo_color = Color("fff4d5")
			else:
				mat.albedo_texture = src.albedo_texture
				mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
			part.set_surface_override_material(i,mat)
	add_child(people)
	people.scale = Vector3.ONE*unit
	people.build()
	_effects()
	visibility_changed.connect(_sampling)
	tree_exiting.connect(_restore)
	_sampling()

func _sampling() -> void:
	if not is_visible_in_tree():
		_restore()
	elif original_msaa < 0:
		original_msaa = get_viewport().msaa_3d
		get_viewport().msaa_3d = Viewport.MSAA_4X

func _restore() -> void:
	if original_msaa >= 0:
		get_viewport().msaa_3d = original_msaa
		original_msaa = -1

func _effects() -> void:
	var mask := GradientTexture2D.new()
	mask.fill = GradientTexture2D.FILL_RADIAL
	mask.fill_from = Vector2(0.5,0.5)
	mask.fill_to = Vector2(1,0.5)
	mask.gradient = Gradient.new()
	mask.gradient.offsets = PackedFloat32Array([0.,0.45,1.])
	mask.gradient.colors = PackedColorArray([Color("39232995"),Color("54393650"),Color("65483700")])
	var shade := StandardMaterial3D.new()
	shade.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shade.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shade.albedo_texture = mask
	shadow = PlaneMesh.new()
	shadow.material = shade
	shadow.size = Vector2(2.86,2.32)
	var bead := SphereMesh.new()
	bead.radius = 0.078
	bead.height = 0.18
	bead.radial_segments = 8
	bead.rings = 4
	var water := StandardMaterial3D.new()
	water.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	water.albedo_color = Color("efffff")
	bead.material = water
	for i in 8:
		var drop := MeshInstance3D.new()
		drop.mesh = bead
		drop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(drop)
		drops.append(drop)

func animate(r,elapsed: float) -> void:
	var actors := [r.player,r.partner,people.host]
	actors.append_array(r.guests)
	actors.append_array(people.line)
	while blobs.size() < actors.size():
		var blob := MeshInstance3D.new()
		blob.mesh = shadow
		blob.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(blob)
		blobs.append(blob)
	for i in actors.size():
		blobs[i].visible = actors[i].visible
		blobs[i].position = to_local(actors[i].global_position)+Vector3(0.23,0.14,-0.12)
	for i in drops.size():
		var t := fposmod(elapsed*1.32+i*0.241,1.)
		var p := Vector2(10,6)+Vector2.from_angle(TAU*i/8.)*(0.51+0.47*t)
		drops[i].position = Vector3(p.x,0.925+0.09*sin(t*PI)-0.59*t*t,p.y)*unit

func original_angle() -> bool:
	return is_equal_approx(azimuth,Plan.YAW) and is_equal_approx(sin(elevation),Plan.TILT) and pivot.is_equal_approx(Plan.CENTER) and is_equal_approx(magnification,1.)

func reset_view(r) -> void:
	azimuth = Plan.YAW
	elevation = asin(Plan.TILT)
	pivot = Plan.CENTER
	magnification = 1.
	r.overview = true
	r.dragging = false
	r.yaw = 0.
	r.pitch = 0.74
	r.zoom = 1.
	r.camera_pose()

func pose(cam: Camera3D) -> void:
	# Same 1280x720 logical projection as Plan.screen(), including the 18 px offset.
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = unit*720./(Plan.PX*magnification)
	var up := (Plan.ORIGIN.y-TARGET_Y)/(Plan.PX*magnification*cos(elevation))
	var center := Vector3(pivot.x,up,pivot.y)*unit
	var boom := Vector3(0,sin(elevation),cos(elevation)).rotated(Vector3.UP,azimuth)
	cam.position = center+boom*70.
	cam.look_at(center)

func move_pivot(shift: Vector2) -> void:
	if shift.is_finite():
		pivot = (pivot+shift).clamp(Vector2.ZERO,Vector2(20,10))

func mouse(r,e: InputEventMouse) -> void:
	if e is InputEventMouseButton:
		if e.button_index==MOUSE_BUTTON_RIGHT:
			r.dragging = e.pressed
		elif e.pressed and e.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			var before: Vector2 = r.floor_at(e.position)
			magnification = clampf(magnification*(1.15 if e.button_index==MOUSE_BUTTON_WHEEL_UP else 1./1.15),0.78,4.5)
			pose(r.cam)
			move_pivot(before-r.floor_at(e.position))
	elif e is InputEventMouseMotion:
		if (r.dragging and e.shift_pressed) or (e.button_mask & MOUSE_BUTTON_MASK_MIDDLE):
			move_pivot(r.floor_at(e.position-e.relative)-r.floor_at(e.position))
		elif r.dragging:
			azimuth = wrapf(azimuth-e.relative.x*0.007,-PI,PI)
			elevation = clampf(elevation+e.relative.y*0.005,0.22,1.43)
	pose(r.cam)
