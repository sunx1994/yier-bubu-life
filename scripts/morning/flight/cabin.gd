extends "res://scripts/morning/transit/kit.gd"
## Row eight, facing +Z. The aisle and the sight line to the port wing stay clear.
const INK := "153e53"
const TEAL := "116879"
const AQUA := "42b8cb"
const SKY := "98e0e6"
const CREAM := "fff4db"
const PEARL := "fffbed"
const CORAL := "fa7952"
const SUN := "ffc359"
const WINDOW := .65
const PITCH := 3.84
const WALL := -3.05

func make(face:Font) -> void:
	lettering = face
	_fuselage()
	_overhead()
	# Keep the directional key on the passengers, even under the overhead bins.
	for piece in get_children():
		if piece is MeshInstance3D:
			piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bulkhead()
	_floor()
	for z in [0.,-PITCH]:
		for x in [-1.168,1.168,4.87]:
			_seat(x,z)
		for x in [-2.336,0.,2.336,3.702]:
			_arm(x,z)
	_throw(2.336)
	_group_trim()
	_batch()

func _quad(skin:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3,tint:String) -> void:
	var color := Color(tint)
	for point in [a,b,c,c,b,d]:
		skin.set_color(color)
		skin.add_vertex(point)

func _porthole(skin:SurfaceTool,z:float) -> void:
	# Loft from the rectangular wall panel through the rolled lip and the
	# recessed gasket. No transparent plane lies between the lens and wing.
	var last := PackedVector3Array()
	for section in [
		[PITCH*.5,1.72,0.,0.,CREAM],
		[1.69,1.635,3.1,.018,CREAM],
		[1.644,1.59,3.1,.056,"dedecd"],
		[1.583,1.529,3.1,.095,PEARL],
		[1.53,1.48,3.1,.09,PEARL],
		[1.47,1.416,3.1,.038,"d6e6e3"],
		[1.431,1.38,3.1,-.085,"a8c6ca"],
		[1.399,1.35,3.1,-.103,INK],
		[1.4,1.35,3.1,-.184,"4a777f"]
	]:
		var loop := PackedVector3Array()
		var power:float = section[2]
		for i in 64:
			var a := TAU*i/64.
			var u := cos(a)
			var v := sin(a)
			var scale_uv := maxf(absf(u),absf(v))
			if power>0.:
				scale_uv = pow(pow(absf(u),power)+pow(absf(v),power),1./power)
			loop.append(Vector3(WALL+section[3],2.85+section[1]*v/scale_uv,z+section[0]*u/scale_uv))
		if not last.is_empty():
			for i in loop.size():
				var j := (i+1)%loop.size()
				_quad(skin,last[i],last[j],loop[i],loop[j],section[4])
		last = loop
	# The shade is fully stowed, with its finger grip just inside the bezel.
	pad(-3.012,4.236,z,.18,.154,.64,.072,PEARL)
	pad(-2.923,4.222,z,.045,.044,.345,.02,"91afb3")

func _fuselage() -> void:
	var skin := SurfaceTool.new()
	skin.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in [WINDOW,WINDOW+PITCH]: _porthole(skin,z)
	for ends in [[-6.,WINDOW-PITCH*.5],[WINDOW+PITCH*1.5,8.]]:
		_quad(skin,Vector3(WALL,1.13,ends[1]),Vector3(WALL,4.57,ends[1]),
			Vector3(WALL,1.13,ends[0]),Vector3(WALL,4.57,ends[0]),CREAM)
	# The sidewall rolls under the sill and over the cove light.
	for profile in [
		[[-2.53,0.],[-2.7,.22],[-2.85,.49],[-2.96,.74],[-3.026,.96],[WALL,1.13]],
		[[WALL,4.57],[-3.03,4.76],[-2.959,4.94],[-2.85,5.09],[-2.69,5.22],[-2.44,5.32]]
	]:
		for i in range(1,profile.size()):
			var a := Vector3(profile[i-1][0],profile[i-1][1],8.)
			var b := Vector3(profile[i][0],profile[i][1],8.)
			_quad(skin,a,b,a+Vector3.FORWARD*14.,b+Vector3.FORWARD*14.,CREAM)
	skin.generate_normals()
	skin.index()
	var shell := MeshInstance3D.new()
	shell.mesh = skin.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = .73
	shell.material_override = mat
	add_child(shell)
	pad(-3.035,1.138,1.,.11,.091,14.,.041,"bbd3cf")
	pad(-3.,1.184,1.,.093,.054,14.,.026,PEARL)
	pad(-2.684,.113,1.,.386,.235,14.,.105,TEAL)
	pad(-3.046,2.85,WINDOW+PITCH*.5,.018,3.44,.024,.008,"e5d8c1")

func _overhead() -> void:
	pad(3.,5.864,1.,11.6,.264,14.,.118,CREAM)
	# Rounded bin doors on either side of the aisle, with recessed catches.
	for side in [-1.,1.]:
		var edge:float = 3.134+side*.962
		pad(edge+side*2.32,5.427,1.,4.69,.974,14.,.382,"b7cdcc")
		for j in range(-1,3):
			var z := PITCH*j
			pad(edge+side*2.384,5.41,z,4.85,1.126,PITCH-.033,.327,PEARL)
			pad(edge-side*.036,5.281,z,.117,.3,.927,.058,"aec5c7")
			pad(edge-side*.086,5.249,z,.088,.142,.704,.041,CREAM)
		pad(edge-side*.294,5.729,1.,.31,.095,14.,.047,"ffefb6")
	pad(-2.728,4.892,1.,.456,.15,14.,.072,"fff3bd")
	for i in 2:
		var x := (2.*i-1.)*1.168
		pad(x,4.812,0,2.301,.29,1.403,.144,"ccdbd9")
		pad(x,4.66,-.014,2.192,.568,.602,.168,CREAM)
		pad(x-.443,4.645,.285,.997,.423,.114,.055,INK)
		label("08A" if i==0 else "08B",x-.443,4.65,.354,.351,PEARL)
		# Each lamp is angled down towards its own passenger.
		var lens := Vector3(x+.421,4.617,.28)
		var aim := Vector3(0,-.46,.888)
		rod(lens-aim*.1,lens+aim*.04,.204,TEAL)
		rod(lens+aim*.04,lens+aim*.079,.16,SUN)
		rod(lens+aim*.079,lens+aim*.097,.119,"fff7cb")
		for k in 4: _box(x+.804,4.545+k*.057,.291,.155,.023,.025,"7b9ba3")
	for tint in ["fff7cb","fff3bd","ffefb6"]:
		paint[tint].shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

func _bulkhead() -> void:
	_box(3.,2.91,-6.1,12.4,5.87,.314,CREAM)
	pad(3.133,2.05,-5.876,1.922,4.274,.245,.118,INK)
	for i in 10:
		pad(2.343+.176*i,1.995,-5.694,.223,3.99,.232,.11,"358696" if i%2 else "216374")
	pad(3.133,4.229,-5.578,2.457,.64,.248,.119,INK)
	paw(2.334,4.203,-5.441,.632,SUN)
	label("松果航空",3.415,4.225,-5.431,.384,CREAM)
	for side in [-1.,1.]:
		pad(3.134+.959*side,1.956,-5.523,.138,3.92,.18,.067,"ddc4a5")
		pad(3.134+3.49*side,3.622,-5.872,4.712,.149,.162,.069,AQUA)
		_box(3.134+3.49*side,3.444,-5.799,4.712,.054,.048,SUN)

func _floor() -> void:
	_box(3.,-.127,1.,12.12,.25,14.2,"436674")
	_box(3.136,.001,1.,1.675,.015,14.,"2c5566")
	for s in [-1.,1.]:
		var x:float = 3.136+s*.639
		_box(x,.011,1.,.048,.013,14.,AQUA)
		_box(x+s*.081,.011,1.,.027,.013,14.,SKY)
		for i in 22: _box(x,.019,-5.765+i*.631,.082,.013,.168,"ffdf91")
	for i in 49: _box(-.127,.001,-5.84+.274*i,4.886,.011,.026,"507684")

func _seat(x:float,z:float) -> void:
	# Match the passengers' seated contact plane, leaving the feet uncovered.
	pad(x,.262,z,1.84,.497,1.23,.188,INK)
	pad(x,.452,z,2.201,.226,1.813,.108,TEAL)
	pad(x,.622,z+.029,2.174,.316,1.759,.157,AQUA)
	pad(x,.56,z+.885,1.891,.052,.051,.025,SKY)
	pad(x,1.731,z-.959,2.292,2.637,.623,.306,INK)
	pad(x,1.742,z-.817,2.21,2.542,.566,.277,TEAL)
	for s in [-1.,1.]:
		pad(x+s*.952,1.602,z-.638,.291,1.888,.343,.145,"288799")
		pad(x+s*.946,2.585,z-.702,.374,.815,.436,.179,AQUA)
	pad(x,2.611,z-.789,1.73,.938,.55,.264,"328fa1")
	# Folded linen headrest cover, woven border and a small embroidered paw.
	pad(x,2.844,z-.72,1.522,.613,.448,.154,PEARL)
	_box(x,2.652,z-.491,1.286,.042,.023,AQUA)
	_box(x,2.71,z-.491,1.286,.019,.023,SUN)
	paw(x,2.891,z-.484,.459,TEAL)

func _arm(x:float,z:float) -> void:
	pad(x,.766,z,.211,.684,1.614,.099,INK)
	pad(x,1.092,z+.03,.292,.154,1.803,.076,CREAM)
	pad(x,1.176,z+.03,.305,.132,1.777,.064,TEAL)
	_part(1,Vector3(x,.929,z+.815),Vector3(.119,.119,.033),SUN)

func _throw(x:float) -> void:
	# A folded coral throw over the aisle armrest, with a short fringed edge.
	pad(x,1.277,.53,.481,.143,1.046,.065,CORAL)
	pad(x,.991,.978,.481,.704,.146,.07,CORAL)
	for y in [.747,.874]: _box(x,y,1.051,.41,.038,.017,PEARL)
	_box(x,.811,1.051,.41,.06,.017,SUN)
	for i in 8: _box(x-.178+i*.051,.62,.981,.031,.143,.059,"ffbb7d")

func _group_trim() -> void:
	# Kit.pad caches each bevelled shape. Instance the shared meshes as well
	# as batching the smaller box and sphere details with the street kit.
	var groups := {}
	for piece in get_children():
		if piece is MeshInstance3D:
			var key := [piece.mesh,piece.material_override,piece.cast_shadow]
			if not groups.has(key): groups[key] = []
			groups[key].append(piece)
	for key in groups:
		var parts:Array = groups[key]
		if parts.size()<2: continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = parts[0].mesh
		mm.instance_count = parts.size()
		var group := MultiMeshInstance3D.new()
		group.multimesh = mm
		group.material_override = parts[0].material_override
		group.cast_shadow = parts[0].cast_shadow
		add_child(group)
		for i in parts.size():
			mm.set_instance_transform(i,parts[i].transform)
			parts[i].free()
