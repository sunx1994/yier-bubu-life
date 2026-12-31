extends "res://scripts/morning/transit/kit.gd"
## 两颗豆子. The work surface stays clear between the espresso machine and vase.
const WOOD := "a25b38"
const HONEY := "db9459"
const MILK := "fff1ce"
const GOLD := "f4b951"
const TEAL := "28726c"
const MINT := "65bcaa"
const INK := "513127"
const SIDE := [-1.,1.]
var weather := 0
var rounds:Array = [[],[],[]]

func build(at_dusk:bool) -> void:
	evening = at_dusk
	var lights := Lighting.new()
	add_child(lights)
	lights.build(self)
	lights.env.ambient_light_color = Color("fcebea")
	lights.env.ambient_light_energy = .285
	lights.env.tonemap_white = 1.6
	lights.env.tonemap_exposure = .85
	lights.env.background_color = Color("ffcda0" if evening else "bee6ef")
	lights.key.directional_shadow_max_distance = 20.
	lights.key.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	lights.key.shadow_opacity = .48
	lights.key.light_energy = .32
	lights.key.look_at_from_position(Vector3(-3.,6.,4.),Vector3.ZERO)
	if evening:
		lights.key.light_color = Color("ffca8e")
		lights.env.ambient_light_color = Color("e1d2e7")
		lights.rim.light_color = Color("ffb47c")
		lights.rim.light_energy = .15
	elif weather>=2:
		lights.key.shadow_opacity = .28
		lights.fill.light_color = Color("c3e9ff")
	_shell()
	_backbar()
	_counter()
	_machine(-2.94)
	_bouquet()
	_batch()
	_finish_rounds()

func signboard(font:Font) -> void:
	lettering = font
	var title := label("两颗豆子",.316,3.443,-2.67,.491,"fff0bd")
	title.outline_size = 4
	title.outline_modulate = Color("204e48")

# The same three instanced profiles form the china, handles, knobs and spun shades.
func _round_piece(kind:int,p:Vector3,dims:Vector3,color:String,rotation_basis:=Basis.IDENTITY) -> void:
	rounds[kind].append([Transform3D(rotation_basis.scaled_local(dims),p),Color(color)])

func _tin(x:float,y:float,z:float,d:float,h:float,col:String) -> void:
	_round_piece(0,Vector3(x,y,z),Vector3(d,h,d),col)

func _dial(x:float,y:float,z:float,d:float,h:float,col:String) -> void:
	_round_piece(0,Vector3(x,y,z),Vector3(d,h,d),col,Basis(Vector3.RIGHT,PI*.5))

func _finish_rounds() -> void:
	var drum := CylinderMesh.new()
	drum.height = 1.
	drum.radial_segments = 24
	var handle := TorusMesh.new()
	handle.inner_radius = .282
	handle.outer_radius = .5
	handle.rings = 20
	handle.ring_segments = 8
	var shade := CylinderMesh.new()
	shade.top_radius = .19
	shade.bottom_radius = .5
	shade.height = 1.
	shade.radial_segments = 32
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = .42
	for mesh in [drum,handle,shade]:
		var parts:Array = rounds.pop_front()
		var group := MultiMeshInstance3D.new()
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = mesh
		mm.instance_count = parts.size()
		for i in parts.size():
			mm.set_instance_transform(i,parts[i][0])
			mm.set_instance_color(i,parts[i][1])
		group.multimesh = mm
		group.material_override = mat
		add_child(group)

func _shell() -> void:
	_box(0,-.11,2.,18,.14,12,WOOD)
	for j in 19:
		for i in range(-3,4):
			_box(i*2.46+1.23*(j%2),-.028,-2.85+j*.54,2.447,.056,.533,["e8ad75","e3a365","f2bf88","efb97d"][(i+3+j*3)%4])
	_box(0,2.45,-3.1,5.75,5.,.21,"ffe8bd")
	_box(0,.37,-3.09,16.,.76,.22,TEAL)
	_box(0,4.37,-3.1,16.,.6,.23,HONEY)
	for s:float in SIDE:
		var x := 5.2*s
		_box(x,.77,-2.93,4.85,.16,.38,HONEY)
		_box(x,3.59,-3.,4.85,.1,.16,WOOD)
		_box(x,3.5,-2.95,4.85,.04,.11,HONEY)
		for i in 4:
			_box(s*(2.87+i*1.5),2.35,-3.,.14,3.58,.22,WOOD)
			_box(s*(2.87+i*1.5),2.35,-2.875,.067,3.58,.036,HONEY)
		_street(s)
		_pendant(s*2.51)

func _street(s:float) -> void:
	var x := 6.5*s
	_box(x,-.06,-7.,8,.12,8.,"d6bfa5")
	_box(x,2.64,-10.2,8.,5.3,.4,"ffd295" if s<0 else "ffb699")
	var glass := "ffdf8a" if evening else "74afbc"
	for j in 5:
		var dx := x+(j-2)*1.48
		for y in [1.28,4.12]:
			_box(dx,y,-9.95,1.33,1.93,.13,MILK)
			_box(dx,y,-9.86,1.19,1.76,.106,glass)
			_box(dx,y,-9.79,.067,1.8,.085,MILK)
			_box(dx,y+.35,-9.79,1.25,.065,.085,MILK)
	for j in 18:
		var stripe := MILK if j%2 else ("e27155" if s<0 else MINT)
		var dx := x+(j-8.5)*.443
		_box(dx,2.7,-9.37,.443,.23,1.16,stripe)
		_part(1,Vector3(dx,2.59,-8.79),Vector3(.443,.44,.21),stripe)
	for j in 2:
		var tx := s*(4.54+3.17*j)
		_tin(tx,1.25,-6.51,.21,2.5,WOOD)
		for i in 8:
			var p := Vector3(tx+.72*cos(i*2.4),3.41-i*.176,-6.4+.48*sin(i*2.4))
			_part(1,p,Vector3(1.42,1.46,1.29),["bdda72","8ec46b","65ab79"][i/3])
			if weather==3: _part(1,p+Vector3.UP*.42,Vector3(1.22,.69,1.23),"fffaf2")
		for i in 7:
			_part(1,Vector3(tx-1.45+i*.5,.56,-5.8),Vector3(1.,1.24+.23*sin(i),1.),"92c769")

func _pendant(x:float) -> void:
	var z := -.81
	_tin(x,4.37,z,.035,1.62,INK)
	_tin(x,3.67,z,.14,.18,GOLD)
	_tin(x,3.58,z,.292,.098,TEAL)
	_round_piece(2,Vector3(x,3.421,z),Vector3(.827,.304,.827),TEAL)
	_tin(x,3.257,z,.845,.046,GOLD)
	_tin(x,3.23,z,.74,.019,MILK)
	var bulb := SphereMesh.new()
	bulb.radius = .149
	bulb.height = .298
	var globe := surface(bulb,Vector3(x,3.222,z),"ffe4a7")
	var glow:StandardMaterial3D = globe.material_override
	glow.emission_enabled = true
	glow.emission = Color("ffdf87")
	glow.emission_energy_multiplier = 1.65
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(x,3.07,z)
	lamp.light_color = Color("ffd095")
	lamp.light_energy = .39 if evening else .21
	lamp.omni_range = 2.61
	add_child(lamp)

func _beans(x:float,y:float,z:float,k:float) -> void:
	for s:float in SIDE:
		var p := Vector3(x+s*.127*k,y+s*.036*k,z)
		_part(1,p,Vector3(.224,.349,.076)*k,"efab58" if s>0 else MILK,s*.54)
		_part(1,p+Vector3.BACK*.037*k,Vector3(.028,.25,.012)*k,WOOD,s*.54)

func _backbar() -> void:
	pad(0,3.46,-2.914,3.435,.946,.25,.115,WOOD)
	pad(0,3.46,-2.815,3.319,.85,.184,.089,GOLD)
	pad(0,3.46,-2.754,3.264,.788,.133,.063,TEAL)
	_beans(-1.052,3.451,-2.67,1.14)
	for s:float in SIDE:
		for j in 3:
			_part(1,Vector3(s*(1.959+.182*j),3.47+.194*(j-1),-2.98),Vector3(.137,.322,.09),"7ca97b",s*.85)
		_box(2.52*s,2.144,-2.821,.112,.45,.226,WOOD)
	# Ceramic backsplash and long pastry cupboard.
	_box(0,1.47,-2.974,5.55,1.13,.058,"d39d6c")
	for i in range(-6,7):
		for j in 4:
			_box(.426*i,1.038+j*.277,-2.933,.417,.266,.047,"ffe4bb" if (i+j)%3 else "f6cd99")
	_box(0,.45,-2.514,5.5,.89,.853,TEAL)
	pad(0,.88,-2.514,5.62,.124,.99,.049,HONEY)
	for i in range(-3,4):
		_box(i*.771,.45,-2.066,.704,.69,.06,"439589")
		_dial(i*.771,.67,-2.005,.071,.076,GOLD)
	pad(0,2.362,-2.671,5.43,.118,.617,.048,HONEY)
	_box(0,2.284,-2.727,5.196,.06,.424,WOOD)
	rod(Vector3(-2.51,2.152,-2.518),Vector3(2.51,2.152,-2.518),.03,GOLD)
	for i in range(-3,4):
		var x := i*.67
		_box(x+.208,2.008,-2.518,.027,.286,.031,GOLD)
		_box(x+.208,1.876,-2.466,.027,.031,.146,GOLD)
		_box(x+.208,1.907,-2.403,.027,.08,.029,GOLD)
		_cup(x,1.717,-2.471,1.16,[MILK,"e47b58",MINT,GOLD][absi(i)])
	for s:float in SIDE:
		for i in 3:
			var x := s*(1.27+i*.498)
			var h := .364+.06*i
			_tin(x,2.42+h*.5,-2.65,.388,h,[TEAL,"c56844",INK][i])
			_tin(x,2.42+h,-2.65,.415,.065,HONEY)
			_tin(x,2.48+h,-2.65,.112,.063,GOLD)
			_dial(x,2.42+h*.5,-2.458,.198,.022,MILK)
			_part(1,Vector3(x,2.42+h*.5,-2.437),Vector3(.073,.118,.023),WOOD,.49)
		_pastry(s*.634)
	for i in range(-1,2):
		_cup(i*.532,2.422,-2.657,1.05, MILK if i else "ec8f65")

func _pastry(x:float) -> void:
	_tin(x,.991,-2.503,.51,.095,TEAL)
	_tin(x,1.089,-2.503,.132,.163,GOLD)
	_tin(x,1.186,-2.503,1.113,.066,MILK)
	_tin(x,1.321,-2.503,.862,.22,"cc7441")
	_tin(x,1.302,-2.503,.865,.042,"ffcb9f")
	_tin(x,1.444,-2.503,.892,.107,"ffefd1")
	for i in 7:
		var p := Vector3(x+.328*cos(i*.898),1.508,-2.503+.328*sin(i*.898))
		_part(1,p,Vector3(.216,.15,.216),MILK)
		_part(1,p+Vector3.UP*.078,Vector3(.126,.16,.126),"df5446")

func _counter() -> void:
	# Recessed toe kick, beadboard, brass edging and a bullnose worktop.
	_box(0,.079,1.107,7.367,.158,1.251,INK)
	pad(0,.425,1.11,7.653,.67,1.312,.071,"215957")
	for i in range(-19,20):
		_box(.192*i,.41,1.776,.175,.519,.072,TEAL if i%3 else "2e7970")
	_box(0,.136,1.791,7.53,.038,.058,GOLD)
	_box(0,.692,1.786,7.54,.067,.068,"4e9f8b")
	pad(0,.74,1.11,7.799,.092,1.415,.043,WOOD)
	pad(0,.837,1.11,7.9,.166,1.5,.082,"edb477")
	_box(0,.791,1.855,7.725,.027,.009,HONEY)
	_dial(0,.422,1.83,.601,.061,GOLD)
	_dial(0,.422,1.866,.53,.038,INK)
	_beans(0,.418,1.9,.751)
	for s:float in SIDE:
		_box(s*.758,.427,1.826,.637,.028,.019,GOLD)
		_dial(s*1.142,.427,1.826,.065,.025,GOLD)

func _cup(x:float,y:float,z:float,k:float,col:String,filled:=false) -> void:
	_tin(x,y+.021*k,z,.224*k,.042*k,col)
	_tin(x,y+.133*k,z,.29*k,.206*k,col)
	_tin(x,y+.235*k,z,.299*k,.033*k,MILK)
	_tin(x,y+.253*k,z,.249*k,.006*k,"a96947" if filled else "d6b78f")
	_round_piece(1,Vector3(x+.151*k,y+.137*k,z),Vector3.ONE*.164*k,col,Basis(Vector3.RIGHT,PI*.5))

func _machine(x:float) -> void:
	const STEEL := "b4d1c6"
	const DARK := "253e3b"
	const ENAMEL := "4aa997"
	for s:float in SIDE:
		_tin(x+.477*s,.953,1.384,.17,.066,DARK)
	pad(x,1.052,1.107,1.348,.156,1.067,.074,ENAMEL)
	pad(x,1.477,.831,1.284,.874,.462,.124,TEAL)
	pad(x,1.444,1.048,1.101,.651,.084,.041,DARK)
	# Drip grid, brass pilasters and pump housing.
	pad(x,1.117,1.351,1.12,.055,.476,.027,STEEL)
	for i in range(-7,8):
		_box(x+i*.07,1.145,1.369,.031,.007,.316,DARK)
	for s:float in SIDE:
		_tin(x+s*.57,1.404,1.113,.087,.604,GOLD)
		_tin(x+s*.57,1.166,1.113,.133,.078,MILK)
	pad(x,1.868,1.038,1.407,.46,.933,.154,ENAMEL)
	pad(x,1.853,1.479,1.253,.329,.121,.059,MILK)
	pad(x,2.091,1.015,1.231,.059,.739,.028,GOLD)
	pad(x,2.123,1.015,1.121,.026,.639,.012,DARK)
	_dial(x,1.859,1.544,.276,.074,GOLD)
	_dial(x,1.859,1.586,.219,.016,INK)
	_dial(x,1.859,1.599,.184,.015,MILK)
	for i in range(-3,4):
		var a := i*.649
		_part(0,Vector3(x+.073*sin(a),1.859+.073*cos(a),1.609),Vector3(.009,.021,.008),INK,a)
	_part(0,Vector3(x+.017,1.876,1.619),Vector3(.016,.08,.013),"c9482d",.75)
	_dial(x,1.859,1.622,.034,.024,INK)
	for s:float in SIDE:
		_dial(x+.467*s,1.856,1.572,.16,.1,TEAL)
		_dial(x+.467*s,1.856,1.624,.122,.036,GOLD)
		_box(x+.467*s,1.887,1.644,.014,.044,.008,INK)
		_dial(x+.277*s,1.856,1.552,.081,.048,INK)
		_dial(x+.277*s,1.856,1.579,.056,.042,"f46f47" if s<0 else "a0e265")
		_cup(x+s*.245,2.136,1.033,.9,MILK)
	# Group head, portafilter and hinged milk wand.
	_tin(x-.117,1.627,1.312,.374,.093,STEEL)
	_tin(x-.117,1.559,1.312,.279,.085,GOLD)
	_tin(x-.117,1.481,1.312,.093,.086,STEEL)
	rod(Vector3(x-.117,1.567,1.364),Vector3(x+.116,1.567,1.497),.033,STEEL)
	rod(Vector3(x+.081,1.567,1.48),Vector3(x+.414,1.567,1.663),.051,INK)
	_part(1,Vector3(x+.414,1.567,1.663),Vector3.ONE*.105,INK)
	rod(Vector3(x-.528,1.68,1.299),Vector3(x-.624,1.414,1.447),.025,STEEL)
	_tin(x-.624,1.363,1.447,.051,.123,STEEL)
	_tin(x-.624,1.302,1.447,.064,.048,DARK)
	_tin(x-.117,1.164,1.32,.458,.043,MILK)
	_cup(x-.117,1.185,1.319,.842,"f08055",true)

func _bouquet() -> void:
	const VASE := "e37658"
	_tin(3.31,.944,1.082,.36,.047,WOOD)
	_part(1,Vector3(3.31,1.135,1.082),Vector3(.433,.436,.433),VASE)
	_tin(3.31,1.328,1.082,.229,.186,VASE)
	_tin(3.31,1.414,1.082,.271,.044,MILK)
	_tin(3.31,1.438,1.082,.188,.009,INK)
	for i in 5:
		var flower := Vector3(3.31+.226*sin(i*2.4),1.95-.089*i,.971+.053*i)
		rod(Vector3(3.31,1.369,1.082),flower,.013,"618148")
		var side := 1. if i%2 else -1.
		_part(1,flower+Vector3(.061*side,-.182,0.),Vector3(.113,.259,.063),"78a350",side*.96)
		for j in 6:
			var a := j*PI/3.
			var p := flower+Vector3(.077*sin(a),.077*cos(a),0.)
			_part(1,p,Vector3(.085,.118,.069),MILK if i%2==0 else "ffb632",a)
		_part(1,flower+Vector3.BACK*.036,Vector3(.108,.108,.082),GOLD if i%2==0 else WOOD)
