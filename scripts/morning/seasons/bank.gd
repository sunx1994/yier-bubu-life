extends "res://scripts/morning/park/bank.gd"
## Festival grove. Static geometry shares the two original riverside batches.
const LEAVES := [["ffb6c6","ff9dab","ef808f"],["88c765","52a86a","328679"],["ffc044","ff8838","c94426"],["e7f5ff","54958f","31756f"]]
const GRASS := ["a8d477","659668","e9b05d","e4f3ff"]
var season := 0
var festival := false
var sparks := MultiMesh.new()
var bursts := MultiMesh.new()

func build(late:bool) -> void:
	super.build(late or season==1)
	if season==1:
		var key:DirectionalLight3D = get_node("Key")
		key.light_color = Color("ffe0ae")
		key.light_energy = .3
		var lantern := OmniLight3D.new()
		lantern.position = Vector3(0,1.5,1.5)
		lantern.light_color = Color("ffc355")
		lantern.light_energy = .36
		lantern.omni_range = 5.
		add_child(lantern)

func _landscape(river:MeshInstance3D) -> void:
	river.position.y = -.36
	_box(0,-.55,7,110,1.09,24,GRASS[season])
	_box(0,-.4,-5.01,100,.72,.18,"bc8966")
	_horizon()
	_fence()
	for side in [-1.,1.]:
		for i in 5:
			var x:float = side*(4.38+2.24*i)
			var z := -2.85+sin(i*5.6)
			var s := 1.+i*.12
			_box(x,1.57*s,z,.38,3.26*s,.4,"96553a")
			for j in 9:
				var a := j*2.4
				var p := Vector3(x+cos(a)*1.01*s,(4.65-j*.206)*s,z+sin(a)*.94)
				_part(1,p,Vector3(2.31,2.12,2.1)*s,LEAVES[season][j/3])
				if season==3:
					_part(1,p+Vector3.UP*.58*s,Vector3(2.34,1.23,2.15)*s,"f7fcff")
				if season==2:
					_part(1,p+Vector3(0,-.78,1.02),Vector3.ONE*.32,"e22d18")
			for tilt in [-.64,.64]:
				_part(0,Vector3(x+tilt,2.29,z+.14),Vector3(.21,1.93,.24),"96553a",tilt)
		for i in 20:
			var x:float = side*(3.48+fmod(i*2.3,4.2))
			var z := -3.71+i*.32
			var pos := Vector3(x,.04,z)
			_part(1,pos,Vector3(1.43,.65+.39*sin(i),1.11),LEAVES[season][1])
			if season==3: _part(1,pos+Vector3.UP*.18,Vector3(1.48,.69+.35*sin(i),1.12),"f8fcff")
		for i in 65:
			var x:float = side*(3.24+fmod(i*2.4,3.1))
			var z := -2.64+fmod(i*3.41,5.8)
			var y := .29+.51*absf(sin(i*3.2))
			if season==3:
				_part(1,Vector3(x,.11,z),Vector3(.72,.38,.49),"f5fcff")
			else:
				_box(x,y*.5,z,.035,y,.035,"528956")
				var color:String = ["fff5c9","ffa540","f67488"][i%3]
				_part(1,Vector3(x,y,z),Vector3(.22,.24,.2),color)
				_part(1,Vector3(x,y,z+.09),Vector3.ONE*.085,"ffca43")
		for i in 96:
			var p := Vector3(side*fmod(3.15*i,6.1),.003,-4.+fmod(i*2.03,7.))
			_part(1,p,Vector3(.155,.013,.081),["ffdce0","a2bd69","ffda62","ffffff"][season],sin(i))
		if festival:
			_box(side*4.75,2.02,-3.6,.1,4.24,.1,"6a4535")
			# Lanterns on a sagging cable with a short tassel on each.
			for n in 10:
				var x:float = side*(n+.5)*.5
				var y := 3.47+.032*x*x
				_part(0,Vector3(x,y,-3.55),Vector3(.54,.033,.032),"77543e",-.064*x)
				if n%2: continue
				_box(x,y-.16,-3.55,.026,.35,.026,"ffca66")
				_part(1,Vector3(x,y-.35,-3.55),Vector3(.33,.4,.33),"ff7051" if n%4 else "ffdc89")
				_box(x,y-.55,-3.55,.14,.05,.14,"9b5533")
				_box(x,y-.65,-3.55,.034,.17,.034,"ffd250")
	_lights(sparks,[80,88,65,270][season])
	_lights(bursts,96)

func _lights(mm:MultiMesh,count:int) -> void:
	var sphere := SphereMesh.new()
	sphere.radial_segments = 8
	sphere.rings = 4
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = sphere
	mm.instance_count = count
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	node.material_override = mat
	add_child(node)

func wind(t:float,celebrate:float) -> void:
	water.set_shader_parameter("drift",t)
	sky_paint.set_shader_parameter("drift",t)
	for i in sparks.instance_count:
		var x := fposmod(i*5.41+t*.43,14.)-7.+sin(t*1.4+i)*.44
		var y := 6.-fposmod(i*2.79+t*(.48+.11*(i%5)),6.)
		var z := -5.+fmod(i*3.33,7.)
		var size := Vector3(.122,.046,.086)
		var col := Color("ffb7ce")
		if season==1:
			y = 1.7+sin(i*2.3+t)*1.16
			size = Vector3.ONE*(.054+.036*sin(t*3.+i))
			col = Color("fff683")
		elif season==2:
			size *= 1.37
			col = Color("ef602d" if i%2 else "ffdb6e")
		elif season==3:
			size = Vector3.ONE*(.035+.011*(i%4))
			col = Color.WHITE
		if z>0. and absf(x)<2.9 and y>1.: z -= 3.2
		sparks.set_instance_color(i,col)
		sparks.set_instance_transform(i,Transform3D(Basis.from_euler(Vector3(t+i,0,i+t*2.)).scaled_local(size),Vector3(x,y,z)))
	bursts.visible_instance_count = 96 if celebrate>=0. else 0
	if celebrate<0.: return
	for i in 96:
		var b := i/32
		var u := fmod(celebrate+b*.53,1.92)/1.92
		var a := i*2.4
		var vel := Vector3(cos(a),sin(a),.4*sin(i))*float(3+i%4)
		var pos := Vector3((b-1)*5.3,4.15,-12.)+vel*u+Vector3.DOWN*(3.1*u*u)
		bursts.set_instance_color(i,Color(["ff7e81","fff5b2","65fff4"][b]))
		bursts.set_instance_transform(i,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*(1.-u)*.22),pos))
