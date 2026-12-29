extends Node3D
## The original Blender façades, a short bridge, and the opposite riverbank.
## All repeated street furniture shares two batches, even the distant windows.
const Street = preload("res://assets/morning/ride/street.glb")
const SkyShader = preload("res://scripts/bear3d_lab/phase5_sky.gdshader")
const WaterShader = preload("res://scripts/bear3d_lab/phase5_water.gdshader")
const Lighting = preload("res://scripts/bear3d_lab/lighting.gd")
const Route = preload("res://scripts/morning/ride/route.gd")
const EDGE := Route.EDGE
const BRIDGE := Route.BRIDGE
const END := Route.END
var batches := [[],[]]
var evening: bool
var water := ShaderMaterial.new()
var sky_paint := ShaderMaterial.new()

func build(home: bool) -> void:
	evening = home
	var lights := Lighting.new()
	add_child(lights)
	lights.build(self)
	lights.apply("day")
	lights.key.directional_shadow_max_distance = 38.
	lights.key.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	lights.key.shadow_opacity = .58
	lights.key.light_energy = .31
	lights.env.ambient_light_color = Color("f6ebea")
	lights.env.ambient_light_energy = .27
	lights.env.tonemap_exposure = .84
	lights.env.tonemap_white = 1.65
	lights.env.fog_enabled = true
	lights.env.fog_density = .0022
	lights.env.fog_sky_affect = 0.
	lights.env.fog_light_color = Color("ffd7af" if evening else "d2eafa")
	if evening:
		lights.key.light_color = Color("ffb375")
		lights.key.look_at_from_position(Vector3(4.5,3.,3.),Vector3.ZERO)
		lights.key.light_energy = .39
		lights.env.ambient_light_color = Color("d4c6e6")
		lights.env.ambient_light_energy = .257
		lights.rim.light_color = Color("ff9861")
		lights.rim.light_energy = .18
	sky_paint.shader = SkyShader
	sky_paint.set_shader_parameter("sun_direction",Vector3(.42,.17,-1.))
	# A visit can end before its first frame. Creating an unused radiance map
	# in that case leaks two GL textures in the 4.8 compatibility renderer.
	RenderingServer.frame_pre_draw.connect(_sky.bind(lights.env),CONNECT_ONE_SHOT)
	lights.env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	var plane := PlaneMesh.new()
	plane.size = Vector2(170,180)
	water.shader = WaterShader
	for paint in [water,sky_paint]:
		paint.set_shader_parameter("dusk",.94 if evening else 0.)
	var river := MeshInstance3D.new()
	river.mesh = plane
	river.material_override = water
	river.position.y = -1.9
	add_child(river)
	_landscape(river)
	_batch()

func _sky(env:Environment) -> void:
	var sky := Sky.new()
	sky.radiance_size = Sky.RADIANCE_SIZE_32
	sky.sky_material = sky_paint
	env.sky = sky
	env.background_mode = Environment.BG_SKY

func _landscape(_river:MeshInstance3D) -> void:
	var street := Street.instantiate()
	street.position.y = .22
	add_child(street)
	_road()
	_bridge()
	_bank()
	_decor()

func _part(kind:int, pos:Vector3, size:Vector3, color:String, tilt:=0.) -> void:
	batches[kind].append([Transform3D(Basis(Vector3.FORWARD,tilt).scaled_local(size),pos),Color(color)])

func _box(x:float,y:float,z:float,w:float,h:float,d:float,color:String) -> void:
	_part(0,Vector3(x,y,z),Vector3(w,h,d),color)

func _road() -> void:
	_box(0,-.42,0,END*2,.84,EDGE*2,"65728b")
	for side in [-1,1]:
		_box(0,.008,side*(EDGE-.42),END*2,.012,.116,"fff3cf")
		_box(side*(END+.4),.22,0,.8,.65,EDGE*2,"e9dac6")
		for z in range(-7,8,2):
			_box(side*(END+.05),.65,z,.28,1.26,.28,"155664")
			_box(side*(END+.05),1.05,z,.3,.21,.3,"ffda8b")
		var mid:float = side*(BRIDGE+END+6)*.5
		var length := END+6.-BRIDGE
		_box(mid,-1.19,0,length,2.36,49,"c8ae94")
		for s in [-1,1]:
			_box(mid,.085,s*(EDGE+3.),length,.24,6.,"e8cdb6")
			for x in range(15,59,2):
				_box(x*side,.13,s*(EDGE+.14),1.96,.26,.32,"fdf0ce")
				_box(x*side,.206,s*11.,.04,.009,5.75,"c2a893")
			_box(mid,.025,s*17.,length,.28,6.3,"a9cb85")
		var bay:float = side*Route.DOOR
		_box(bay,.014,Route.BAY,6.6,.02,4.9,"58b59e")
		for s in [-1,1]:
			_box(bay,.033,Route.BAY+s*2.32,6.45,.025,.12,"fff7d4")
			_box(bay+s*3.16,.033,Route.BAY,.12,.025,4.62,"fff7d4")
		for i in range(-5,6):
			_box(side*34,.014,i*1.36,2.4,.02,.68,"fdf3da")
		for x in [17,32,51]:
			_lamp(side*x,-8.65)
			_tree(side*(x+1.8),-10.4,1. if x!=32 else .72)
		for x in [21,28,38,50]:
			_tree(side*x,14.5,1.)
		_tree(side*58,4,1.28)
		_tree(side*59,-6,1.12)
		for x in [21,30,39,49]:
			_box(side*x,.68,10.7,5.,.88,1.65,"609470")
			for i in 9:
				_part(1,Vector3(side*x+i*.51-2.,1.17,10.7+sin(i*4.)*.48),Vector3.ONE*.42,["ffd495","ff987e","fff6e6"][i%3])
	for x in range(-50,51,5):
		if abs(x)!=35: _box(x,.008,0,2.46,.012,.15,"ffe8ac")

func _bridge() -> void:
	# Low river side railing leaves both riders visible at the tracking angle.
	for side in [-1,1]:
		var z:float = (EDGE+.21)*side
		_box(0,-.42,z,28.,1.46,.42,"446776")
		_box(0,1.24,z,28.,.16,.29,"f9b25e")
		_box(0,.45,z,28.,.1,.15,"ffe9cb")
		for i in range(-14,15):
			_box(i,.85,z,.13,.85,.15,"376577")
			if i%7==0:
				_box(i,.94,z,.42,1.64,.44,"285061")
				_box(i,1.74,z,.49,.15,.48,"ffd884")
				_part(1,Vector3(i,2.08,z),Vector3.ONE*.53,"fff1b4")
	# Paired pylons and curved mint suspension cable on the skyline side.
	for x in [-13.,13.]:
		_box(x,4.5,-8.32,.84,11.3,.83,"497c86")
		_box(x,9.95,-8.32,1.,.35,1.,"f9b25e")
		_box(x,10.27,-8.32,.73,.3,.74,"fff1d8")
	for i in range(-13,13):
		var a := 3.12+.039*i*i
		var b := 3.12+.039*(i+1)*(i+1)
		_part(0,Vector3(i+.5,(a+b)/2.,-8.32),Vector3(sqrt(1.+(a-b)*(a-b))+.06,.235,.24),"fce4b9",atan(a-b))
		if i%2==0: _box(i,(a+1.2)/2.,-8.32,.08,a-1.2,.08,"fff0d5")

func _lamp(x:float,z:float) -> void:
	_box(x,2.72,z,.18,5.44,.18,"224454")
	_box(x,.64,z,.44,1.,.44,"385966")
	_box(x,5.34,z,.91,.21,.86,"345362")
	_box(x,5.91,z,.61,1.02,.59,"ffe096" if evening else "fff1c2")
	_box(x,6.46,z,.95,.15,.93,"276372")
	_part(1,Vector3(x,6.56,z),Vector3(.73,.42,.73),"356573")

func _tree(x:float,z:float,s:float) -> void:
	_box(x,1.95*s,z,.55*s,3.9*s,.55*s,"925e46")
	for i in 3:
		var r := (3.45-.67*i)*s
		_part(1,Vector3(x,(3.35+i*1.19)*s,z),Vector3(r,r*.94,r),["42876b","67ac72","91c972"][i])

func _sign(x: float, z: float, board: String) -> void:
	_box(x, 1.18, z, .16, 2.36, .16, "224454")
	_box(x, 2.28, z, 1.72, .78, .12, board)
	_box(x, 2.28, z + .07, 1.48, .18, .04, "fff6de")
	_box(x, 2.52, z, 1.86, .12, .18, "ffda8b" if evening else "f9b25e")

func _decor() -> void:
	# Visual only. Keep posts and planters off the lane, the bay and the bridge deck.
	for side in [-1, 1]:
		_sign(side * 17.4, 9.15, "58b59e" if side < 0 else "f0b15a")
		_sign(side * 38.4, 8.35, "58b59e")
		_tree(side * 46.4, 13.8, .86)
		_box(side * 47.2, .62, 10.55, 2.4, .72, 1.15, "609470")
		for i in 5:
			_part(1, Vector3(side * 47.2 + i * .38 - .76, 1.08, 10.55), Vector3.ONE * .34,
				["ffd495", "ff987e", "fff6e6"][i % 3])
		_box(side * 40.8, .03, Route.BAY, 1.15, .02, .42, "fff7d4")
		_box(side * 40.8, .03, Route.BAY, .42, .02, 1.15, "fff7d4")
	if evening:
		for x in [-36.0, -22.0, 22.0, 36.0]:
			_box(x, 5.91, -8.65, .28, .18, .28, "ffb375")

func _bank() -> void:
	_box(0,-1.14,-53,188,2.6,24,"83b6a1")
	_box(0,-.41,-41,188,1.4,.9,"edcca1")
	for i in range(-14,15):
		var x := i*6.6
		var h := 6.1+absf(sin(i*19.))*12.2
		_box(x,h*.5,-51.,6.35,h,8.,["e1aba1","83a5bc","edd1af","9cc1bf"][absi(i)%4])
		_box(x,h,-51,6.54,.56,8.2,"ffe5bd")
		_box(x,h+.86,-51,3.2,1.5,3.2,"768e9e")
		for y in range(3,int(h),3):
			for j in [-2,0,2]:
				_box(x+j,y,-46.9,1.15,1.56,.32,"ffc774" if evening and (j+y+i)%3 else "567a93")
		_tree(x+sin(i*7.),-43.8,.63+absf(cos(i*5.))*.48)
	# Tiny sailboats under the bridge.
	for x in [-8,6]:
		_box(x,-1.55,-26,4.2,.82,1.85,"b95c43")
		_box(x,-1.14,-26,4.31,.18,1.96,"fff0c8")
		_box(x,.47,-26,.1,3.26,.1,"89624d")
		for i in 12:
			var w := (12-i)*.14
			_box(x+w*.5+.16,-.62+i*.24,-26,w,.245,.08,"ffcc77" if x<0 else "ffede4")

func _batch() -> void:
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = .84
	var ball := SphereMesh.new()
	ball.radial_segments = 16
	ball.rings = 9
	for shape in [BoxMesh.new(),ball]:
		var group: Array = batches.pop_front()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = shape
		mm.instance_count = group.size()
		for i in group.size():
			mm.set_instance_transform(i,group[i][0])
			mm.set_instance_color(i,group[i][1])
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		node.material_override = mat
		add_child(node)
