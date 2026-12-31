extends "res://scripts/morning/transit/kit.gd"
## Lantern gallery. The deck is at local Y=0, fourteen metres above the bay.
const Kit = preload("res://scripts/morning/transit/kit.gd")
const RED := "eb493a"
const MILK := "fff4d8"
const INK := "1b475c"
const GOLD := "ffb34a"
const LAMP := Vector3(0,4.28,-3.16)
const DECK_Z := -.73
const SEA := -14.
var lens := StandardMaterial3D.new()
var prisms := StandardMaterial3D.new()
var halo := StandardMaterial3D.new()
var glints:Array[StandardMaterial3D] = []
var rays := StandardMaterial3D.new()
var sweep := MeshInstance3D.new()
var light := OmniLight3D.new()
var fleet:Array[Node3D] = []
var signals:Array[StandardMaterial3D] = []
var gulls:Array[Node3D] = []

func make(face:Font) -> void:
	lettering = face
	_gallery()
	_lantern()
	_bay()
	illuminate(0.,0.)
	_batch()

func _tier(z:float,y:float,h:float,bottom:float,top:float,tint:String) -> void:
	var drum := CylinderMesh.new()
	drum.radial_segments = 64
	drum.height = h
	drum.bottom_radius = bottom
	drum.top_radius = top
	surface(drum,Vector3(0,y+h*.5,z),tint)

func _ring(p:Vector3,r:float,width:float,tint:String,vertical:=false) -> MeshInstance3D:
	var loop := TorusMesh.new()
	loop.inner_radius = r-width
	loop.outer_radius = r+width
	loop.rings = 64 if r>3. else 36
	loop.ring_segments = 8
	var node := surface(loop,p,tint)
	if vertical: node.rotation.x = PI*.5
	return node

func _gallery() -> void:
	for i in 5:
		_tier(DECK_Z,-14.+i*2.6,2.6,4.35-i*.2,4.15-i*.2,MILK if i%2 else RED)
	_tier(DECK_Z,-1.02,.53,3.45,5.42,MILK)
	_tier(DECK_Z,-.49,.386,5.49,5.49,RED)
	_tier(DECK_Z,-.104,.08,5.49,5.49,"c48553")
	# Oak boards end under the rounded cream coping.
	for i in range(-13,14):
		var z := i*.389
		var w := sqrt(5.32*5.32-z*z)
		_box(0,-.039,DECK_Z+z,2.*w,.078,.377,["f8c883","f1ba77","ffcf8e"][(i+13)%3])
		for side in [-1.,1.]:
			_box(side*(w-.52),.003,DECK_Z+z,.045,.006,.045,"a36444")
	_ring(Vector3(0,-.036,DECK_Z),5.29,.205,MILK)
	_ring(Vector3(0,-.42,DECK_Z),5.48,.062,INK)
	# A low rail keeps the pair's faces clear.
	for level in [.27,.66]:
		_ring(Vector3(0,level,DECK_Z),5.17,.059 if level<.5 else .083,INK if level<.5 else MILK)
	var globe := SphereMesh.new()
	globe.radial_segments = 16
	globe.rings = 9
	for i in 24:
		var a := TAU*(i+.5)/24.
		var p := Vector3(sin(a)*5.17,0,DECK_Z+cos(a)*5.17)
		_part(0,p+Vector3.UP*.35,Vector3(.125,.7,.125),MILK)
		_part(1,p+Vector3.UP*.71,Vector3(.219,.144,.219),GOLD)
		if i%3==1 and cos(a)<.83:
			_part(0,p+Vector3.UP*.856,Vector3(.154,.37,.154),INK)
			_part(1,p+Vector3.UP*1.032,Vector3(.37,.145,.37),GOLD)
			surface(globe,p+Vector3.UP*1.197,"ffcf71").scale = Vector3.ONE*.326
	var bulbs:StandardMaterial3D = paint["ffcf71"]
	bulbs.emission_enabled = true
	bulbs.emission = Color("ffbe58")
	bulbs.emission_energy_multiplier = .89
	# Two enamel life rings, with four cotton bindings each.
	for side in [-1.,1.]:
		var p := Vector3(side*4.55,.663,2.174)
		_ring(p,.472,.13,RED,true)
		for i in 4:
			var a := PI*.5*i+.7854
			_part(0,p+Vector3(sin(a),cos(a),0)*.465,Vector3(.219,.266,.261),MILK,a)

func _lantern() -> void:
	var z := LAMP.z
	_tier(z,0,.3,1.84,1.69,INK)
	_tier(z,.3,1.11,1.63,1.53,MILK)
	_tier(z,1.41,1.23,1.53,1.42,RED)
	_tier(z,2.64,.39,1.42,1.52,MILK)
	_tier(z,3.03,.185,1.85,1.85,INK)
	_tier(z,3.215,.099,1.79,1.67,GOLD)
	for side in [-1.,1.]:
		var p := Vector3(side*1.124,1.93,z+1.004)
		_ring(p,.25,.061,GOLD,true).rotation.y = side*.846
		_part(1,p,Vector3(.461,.451,.462),INK)
	for i in 8:
		var a := TAU*(i+.5)/8.
		var p := Vector3(sin(a)*1.56,3.31,z+cos(a)*1.56)
		rod(p,p+Vector3.UP*1.955,.064,INK)
		for h in [.083,1.852]:
			_part(1,p+Vector3.UP*h,Vector3(.208,.214,.208),GOLD)
	_tier(z,5.246,.141,1.71,1.86,INK)
	_tier(z,5.387,.119,2.,2.,RED)
	_tier(z,5.506,.756,2.,.389,RED)
	_tier(z,6.262,.135,.39,.299,GOLD)
	rod(Vector3(0,6.396,z),Vector3(0,6.69,z),.061,INK)
	for side in [-1.,1.]:
		_part(1,Vector3(side*.109,6.794,z),Vector3(.288,.512,.245),RED,side*.674)
	# The central bull's-eye and stepped prisms catch different highlights.
	lens.emission_enabled = true
	lens.emission = Color("ffbd54")
	lens.roughness = .21
	lens.metallic = .12
	prisms.emission_enabled = true
	prisms.emission = Color("ffa43c")
	prisms.roughness = .16
	var optic := surface(SphereMesh.new(),LAMP,GOLD)
	optic.scale = Vector3(2.104,1.914,1.76)
	optic.material_override = lens
	for i in 5:
		var r := .275+.151*i
		var p := LAMP+Vector3.BACK*(.875*sqrt(1.-r*r))
		var band := _ring(p,r,.078,"ffe6a1",true)
		band.material_override = prisms
	_glow(self,LAMP+Vector3.BACK*1.15,4.93,halo)
	add_child(light)
	light.position = LAMP+Vector3.BACK*1.1
	light.light_color = Color("ffb86a")
	light.omni_range = 8.2
	_beams()

func _glow(parent:Node3D,p:Vector3,width:float,mat:StandardMaterial3D) -> void:
	# Local, soft bloom keeps the light readable with the compatibility renderer.
	var shade := GradientTexture2D.new()
	shade.width = 64
	shade.height = 64
	shade.gradient = Gradient.new()
	shade.gradient.colors = PackedColorArray([Color("fff4bc"),Color("ffad4400")])
	shade.fill = GradientTexture2D.FILL_RADIAL
	shade.fill_from = Vector2(.5,.5)
	shade.fill_to = Vector2(1.,.5)
	mat.albedo_texture = shade
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE*width
	var node := MeshInstance3D.new()
	node.mesh = quad
	node.material_override = mat
	node.position = p
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)

func _beams() -> void:
	# Soft additive ribbons taper to zero across the edges and at the horizon.
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lengths := [1.,2.,7.,20.,43.]
	var strengths := [0.,1.,.67,.28,0.]
	for side in [-1.,1.]:
		for i in range(lengths.size()-1):
			for j in range(-4,4):
				for corner in [0,1,2,2,1,3]:
					var step:int = i+corner%2
					var dy:float = (j+floorf(corner*.5))*.25
					var dist:float = lengths[step]
					var alpha:float = strengths[step]*pow(1.-dy*dy,2.)
					mesh.set_color(Color(1.,.785,.385,alpha))
					mesh.add_vertex(Vector3(side*dist,dy*(.57+.154*dist)-dist*.085,0))
	sweep.mesh = mesh.commit()
	rays.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rays.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rays.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	rays.cull_mode = BaseMaterial3D.CULL_DISABLED
	rays.vertex_color_use_as_albedo = true
	sweep.material_override = rays
	sweep.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sweep.position = LAMP
	add_child(sweep)

func _bay() -> void:
	# Leave open water around the two blue sails.
	for i in range(-5,6):
		if absi(i) in [2,3]: continue
		var p := Vector3(i*14.,SEA,-76.+sin(i*1.56)*6.)
		_part(1,p,Vector3(24.,3.,13.),"fcd39c")
		for j in 4:
			var rise := 6.+7.*sin(.81*(j+1.))+.95*cos(3.*i)
			_part(1,p+Vector3(j*4.-6.,0.,sin(i+j)*2.),Vector3(9.,rise,10.),"528c91" if j%2 else "6da29a")
	for i in 2:
		var yacht := Kit.new()
		fleet.append(yacht)
		add_child(yacht)
		yacht.position = Vector3(-21.8,SEA,-39.) if i==0 else Vector3(27.9,SEA,-53.)
		yacht.scale = Vector3.ONE*(1.08 if i==0 else .97)
		yacht._part(1,Vector3(0,0,0),Vector3(7.8,.164,3.65),"ffe1af")
		yacht._part(1,Vector3(0,.42,0),Vector3(7.42,2.13,2.79),"1a698e")
		yacht.pad(0,1.11,0,6.89,.353,2.348,.171,MILK)
		for j in range(-2,3):
			yacht._part(1,Vector3(j*.926,.738,1.296-.058*j*j),Vector3.ONE*.318,GOLD)
		yacht._box(0,3.98,0,.196,6.31,.196,INK)
		for side in [-1.,1.]:
			var h := 4.59 if side>0. else 5.23
			var sail := PrismMesh.new()
			sail.left_to_right = .05 if side>0. else .95
			sail.size = Vector3(2.968,h,.194)
			yacht.surface(sail,Vector3(side*1.7,1.47+h*.5,0),MILK if side<0. else "58c9ed")
		var flag := PrismMesh.new()
		flag.size = Vector3(.699,1.588,.158)
		yacht.surface(flag,Vector3(.843,6.953,0),RED).rotation.z = -PI*.5
		var signal_mat := StandardMaterial3D.new()
		signal_mat.albedo_color = Color(GOLD)
		signal_mat.emission_enabled = true
		signal_mat.emission = Color("fff1aa")
		var signal_lamp := yacht.surface(SphereMesh.new(),Vector3(0,7.448,0),GOLD)
		signal_lamp.material_override = signal_mat
		signal_lamp.scale = Vector3.ONE*.723
		signals.append(signal_mat)
		var flare := StandardMaterial3D.new()
		_glow(yacht,signal_lamp.position+Vector3.BACK*.383,3.04,flare)
		glints.append(flare)
		yacht._batch()
	for i in 4:
		var bird := Kit.new()
		gulls.append(bird)
		add_child(bird)
		bird._part(1,Vector3.ZERO,Vector3(.334,.266,.575),MILK)
		bird._part(1,Vector3(0,.028,.306),Vector3(.166,.121,.244),GOLD)
		for side in [-1.,1.]:
			bird._part(1,Vector3(side*.422,.162,0),Vector3(.988,.172,.489),MILK,-side*.399)
			bird._part(1,Vector3(side*1.014,.294,0),Vector3(.73,.113,.31),MILK,side*.164)
			bird._part(1,Vector3(side*1.365,.166,0),Vector3(.316,.093,.202),INK,side*.586)
		bird._batch()

func illuminate(age:float,amount:float) -> void:
	var brightness := clampf(amount,0.,1.)
	lens.albedo_color = Color("62979e").lerp(Color("ffdc79"),brightness)
	lens.emission_energy_multiplier = brightness*(1.52+.09*sin(age*3.))
	prisms.albedo_color = Color("9fd0cf").lerp(Color("ffc65c"),brightness)
	prisms.emission_energy_multiplier = brightness*.79
	halo.albedo_color = Color(1.,1.,1.,brightness*.38)
	light.light_energy = brightness*2.22
	sweep.visible = brightness>.001
	sweep.rotation.y = age*.604
	# Dim the near end as the light turns towards the camera.
	rays.albedo_color = Color(1.,1.,1.,brightness*(.097+.33*absf(cos(sweep.rotation.y))))
	for i in fleet.size():
		var phase := age*1.547+3.8*i
		fleet[i].rotation.z = .042*sin(phase)
		fleet[i].position.y = SEA+.105*cos(phase)
		var beat := fposmod(age-.627*i,3.6)
		var pulse := maxf(0.,1.-absf(beat-.43)*3.7)+maxf(0.,1.-absf(beat-1.053)*3.7)
		signals[i].emission_energy_multiplier = smoothstep(.37,.91,brightness)*(.177+4.87*pulse)
		glints[i].albedo_color = Color(1.,1.,1.,smoothstep(.37,.91,brightness)*pulse)
	for i in gulls.size():
		var phase := age*.241+i*1.83
		var side := 1. if i%2 else -1.
		gulls[i].position = Vector3(side*(13.2+i*1.2)+5.3*sin(phase),3.88+1.4*cos(phase*1.7),-18.-i*1.9+3.8*cos(phase))
		gulls[i].rotation.z = .25*sin(phase*3.)
