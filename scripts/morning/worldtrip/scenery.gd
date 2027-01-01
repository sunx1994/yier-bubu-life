extends "res://scripts/morning/villa/model.gd"
## Small landscapes built once per visit. Moving parts stay out of the static batch.
const Kit = preload("res://scripts/morning/transit/kit.gd")
const ICE := "f3faff"
const PINE := "216967"
const BLUE := "24578c"
const SALMON := "e35b42"
const NAVY := "183e5b"
const SEA := "37b2bd"
var car := Kit.new()
var blades := Kit.new()
var boat := Kit.new()
var fins := []
var foam := []
var loose := []
var post := Kit.new()
var pennant := Kit.new()
var flakes := []
var steam := []
var towels := []
var jet

func make(face:Font,i:int) -> void:
	lettering = face
	for k in [car,blades,boat,post,pennant]:
		add_child(k)
		k.lettering = face
	for j in 10:
		var x := j*4.7-21.
		for q in 3: oval(x+q*1.33,6.+sin(j*2.)*2.2+.39*(q%2),-21.,3.6,1.42+.6*(q%2),2.1,ICE)
	if i<2:
		mountains()
		if not i: summit()
		else: springs()
	else:
		ocean()
		if i==2: cruise()
		else: port()
	for k in [car,blades,boat,post,pennant]: k._batch()
	_batch()

func cone(at:Vector3,r:float,h:float,col:String,top:=0.,sides:=10) -> MeshInstance3D:
	var shape := CylinderMesh.new()
	shape.radial_segments = sides
	shape.top_radius = top
	shape.bottom_radius = r
	shape.height = h
	return surface(shape,at,col)

func mountains() -> void:
	for j in 10:
		var x := j*5.-23.
		var h := 8.3+3.4*sin(j*1.6)
		cone(Vector3(x,-2,-21),6.8,h*2,"7ba4c4",0.,7)
		cone(Vector3(x,-2+h*.79,-21),1.63,h*.49,ICE,0.,7)
	for j in 15:
		var x := j*3.-21.
		oval(x,-5,-12,9,11+cos(j*3.)*3,8,"c8e4ee")
		for i in 2:
			var o := Vector3(x+i*1.21,-1.9,-7-i*1.4)
			var size := 1.1+.45*sin(i+j*6.9)
			for n in 3:
				var r := (1.21-.23*n)*size
				var p := o+Vector3(0,(n*.79+1.)*size,0)
				cone(p,r,2.3*size,PINE)
				cone(p+Vector3.UP*.31*size,r*.94,2.*size,ICE)
	for i in 130:
		var dot := surface(SphereMesh.new(),Vector3.ZERO,ICE)
		dot.scale = Vector3.ONE*(.029+.017*(i%3))
		flakes.append(dot)

func summit() -> void:
	oval(0,-1.63,0,18,3.33,9,ICE)
	for j in 10:
		var x := (j-4.5)*1.19
		pad(x,.46,-1.96,.156,1.24,.156,.05,WOOD)
		oval(x,1.087,-1.96,.32,.19,.36,ICE)
	pad(0,.882,-1.96,10.8,.15,.146,.054,WOOD)
	for i in 3:
		pad(-3.27,.4+i*.35,-.58,1.37,.353,.234,.06,OAK)
	pad(-3.27,.74,-.4,1.27,.78,.18,.06,PINE)
	label("白杉峰",-3.27,.876,-.28,.25,WHITE)
	label("2 8 6 0 m",-3.27,.586,-.28,.18,GOLD)
	rod(Vector3(-34,-4.4,-5),Vector3(27,16.95,-5),.042,NAVY)
	car.pad(0,.05,0,4.59,.4,2.36,.19,RED)
	car.pad(0,3.37,0,4.59,.28,2.39,.13,RED)
	car.pad(0,3.54,0,4.34,.14,2.17,.061,ICE)
	car.pad(0,.5,1.07,4.39,.641,.173,.068,RED)
	car.pad(0,.765,1.16,4.39,.078,.066,.023,GOLD)
	car.paw(0,.388,1.17,.81,WHITE)
	for sign in [-1,1]:
		for z in [-1,1]: car.pad(sign*2.108,1.67,z,.118,3.16,.126,.05,RED)
		car.pad(sign*2.108,.57,0,.124,.72,2.06,.06,RED)
	car.rod(Vector3(0,3.58,0),Vector3(0,4.5,0),.068,NAVY)
	car.pad(0,4.5,0,1.22,.196,.237,.064,NAVY).rotation.z = .337
	pennant.rod(Vector3.ZERO,Vector3.UP*2.6,.054,OAK)
	pennant.pad(0,2.63,0,.18,.18,.18,.082,GOLD)
	for i in 2:
		var flag := Kit.new()
		pennant.add_child(flag)
		flag.pad(.538,2.165,0,1.12,.725,.052,.023,BLUE if i else RED)
		flag.paw(.53,2.04,.04,1.04,WHITE)
		flag._batch()
	pennant.position = Vector3(2.35,.03,-.24)

func springs() -> void:
	_box(0,-.19,0,22,.33,14,ICE)
	pad(0,1.93,-4.34,12.44,4.65,2.83,.11,WOOD)
	for j in 12:
		var x := (j-5.5)*.97
		pad(x,2.16,-2.88,.83,2.56,.075,.032,"ffd397" if j%3 else "ffb65b")
		for i in 4: _box(x,1.36+i*.51,-2.814,.87,.054,.076,OAK)
		_box(x,2.16,-2.814,.04,2.6,.062,WOOD)
	for i in 2:
		pad(0,3.96+.227*i,-3.37,13.91,.27,3.53,.092,NAVY if not i else ICE)
	for j in 7:
		if j==3: continue
		var x := (j-3)*1.85
		rod(Vector3(x,3.95,-1.78),Vector3(x,3.42,-1.78),.029,WOOD)
		oval(x,3.19,-1.78,.42,.56,.42,SALMON)
		for k in 4: _box(x,2.994+k*.123,-1.578,.29,.022,.023,"ffad5c")
	for j in 5:
		var x := (j-2)*.61
		pad(x,2.83,-2.14,.584,1.36,.087,.037,PINE)
	label("柚  の  湯",0,2.96,-2.076,.397,WHITE)
	oval(0,.14,0,8.94,.87,5.42,"56928a")
	oval(0,.52,0,8.35,.158,4.94,"77dacc")
	for j in 29:
		var a := j*TAU/29.
		var x := 4.18*sin(a)
		var z := 2.39*cos(a)
		oval(x,.332,z,1.27,.711+.19*sin(j*3.),.92,"8c9398" if j%2 else "636f79")
		if j%3: oval(x,.59+.084*sin(j*3.),z,.89,.26,.722,ICE)
	for i in 2:
		var x := (i*2-1)*3.56
		pad(x,1.17,-1.35,.22,2.46,.23,.04,WOOD)
		pad(x,2.22,-1.35,.58,.71,.52,.077,"ffcc60")
		pad(x,2.62,-1.35,.76,.14,.71,.053,NAVY)
		pad(x,2.71,-1.35,.79,.11,.76,.048,ICE)
		var towel := Kit.new()
		add_child(towel)
		towel.pad(0,0,0,.69,.135,.55,.066,WHITE)
		towel.pad(.15,.077,0,.061,.019,.54,.009,RED if i else BLUE)
		towels.append(towel)
	for j in 9:
		var fruit := Kit.new()
		add_child(fruit)
		fruit._part(1,Vector3.ZERO,Vector3(.265,.226,.261),GOLD)
		fruit._part(1,Vector3(.059,.113,0),Vector3(.157,.065,.071),GREEN,-.3)
		fruit._batch()
		loose.append(fruit)
		var flower := Kit.new()
		add_child(flower)
		for i in 5:
			flower._part(1,Vector3(.095*sin(i*1.257),0,.095*cos(i*1.257)),Vector3(.146,.084,.147),"ff99af")
		flower._part(1,Vector3(0,.036,0),Vector3(.11,.09,.11),GOLD)
		flower._batch()
		loose.append(flower)
	var vapor := StandardMaterial3D.new()
	vapor.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	vapor.albedo_color = Color(1,1,1,.116)
	vapor.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for j in 29:
		var mist := surface(SphereMesh.new(),Vector3.ZERO,WHITE)
		mist.material_override = vapor
		mist.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		steam.append(mist)

func ocean() -> void:
	_box(0,-.18,0,137,.31,114,SEA)
	for i in 260:
		var x := sin(i*1.57)*24.
		var z := cos(i*2.535)*18.
		oval(x,.004,z,.27+.54*absf(sin(i)),.021,.066,"92e3db" if i%4 else WHITE)
	for j in 12:
		var x := j*6.-32.
		oval(x,-.55,-25.,11.,4.6+3.*sin(j),6.1,"67b8ae")
		oval(x,-.61,-22.,9.,2.9,5.4,"92d283")

func cruise() -> void:
	# The open front promenade is the same mesh in the wide and deck views.
	boat.pad(0,.53,0,14.,1.52,5.64,.71,NAVY)
	boat.pad(0,1.,0,14.48,.65,5.84,.31,WHITE)
	boat.pad(0,.759,0,14.31,.118,5.877,.051,SALMON)
	boat.pad(0,1.34,0,14.35,.096,5.75,.04,OAK)
	for j in 21:
		boat.pad(0,1.399,(j-10)*.264,14.24,.046,.247,.02,"dea673" if j%2 else "eab67d")
	for i in 3:
		var w := 11.8-1.48*i
		var h := 2.+i*1.05
		boat.pad(-.21*i,h,-.92,w,1.21,3.02,.27,WHITE)
		boat.pad(-.21*i,h+.47,-.92,w+.21,.142,3.22,.06,SEA)
		for j in 14-i*2:
			boat.pad(-.21*i+(j-6.5+i)*.778,h,.593,.579,.48,.076,.036,NAVY)
		for sign in [-1,1]: boat.pad(-.21*i+sign*w*.5,h,-.92,.071,.48,2.57,.032,NAVY)
	for i in 2:
		var x := -2.6+i*1.7
		boat.pad(x,5.15,-1.27,1.08,1.63,1.11,.24,SALMON).rotation.z = .165
		boat.pad(x-.115,5.84,-1.27,1.2,.34,1.2,.137,NAVY).rotation.z = .165
		boat.paw(x,4.95,-.679,.93,WHITE)
		boat.rod(Vector3(3+i*1.16,4.02,-1),Vector3(3+i*1.16,5.28,-1),.058,NAVY)
		boat._part(1,Vector3(3+i*1.16,5.3,-1),Vector3(.56,.56,.56),WHITE)
	boat.label("星 潮 号",0,3.11,.704,.43,WHITE)
	for i in 28:
		var x := i*.49-6.615
		boat._box(x,1.78,2.76,.049,.753,.052,WHITE)
		if i%3==0: boat._part(1,Vector3(x,.348,2.75),Vector3(.27,.27,.18),GOLD)
	boat.pad(0,2.16,2.76,13.59,.098,.091,.034,OAK)
	for i in 2:
		var tube := TorusMesh.new()
		tube.inner_radius = .224
		tube.outer_radius = .365
		boat.surface(tube,Vector3((i*2-1)*3.17,1.84,2.84),SALMON).rotation.x = PI*.5
		for j in [-1,1]: boat.pad((i*2-1)*3.17+j*.294,1.84,2.848,.17,.134,.144,.042,WHITE)
	for i in 32: foam.append(surface(SphereMesh.new(),Vector3.ZERO,"d8faff"))
	for j in 2:
		var fin := Kit.new()
		add_child(fin)
		fin._part(1,Vector3.ZERO,Vector3(1.62,.68,.61),"428db1")
		fin._part(1,Vector3(.14,-.13,.093),Vector3(1.262,.458,.51),"bfe9ee")
		fin._part(1,Vector3(.753,.012,0),Vector3(.68,.191,.261),"528db1")
		fin._part(1,Vector3(.498,.097,.222),Vector3.ONE*.108,NAVY)
		fin._part(1,Vector3(-.166,.327,0),Vector3(.24,.423,.129),BLUE,-.45)
		for sign in [-1,1]:
			fin._part(1,Vector3(-.845,.001,sign*.18),Vector3(.36,.154,.525),BLUE)
			fin._part(1,Vector3(.011,-.097,sign*.317),Vector3(.219,.134,.38),BLUE)
		fin._batch()
		fins.append(fin)

func port() -> void:
	for j in 12:
		var x := (j-5.5)*1.32
		var h := 2.8+1.04*sin(j*2.)
		_box(x,h*.5,-8,1.32,h,2.,[WHITE,"ffd396","fac5b6"][j%3])
		cone(Vector3(x,h+.18,-8),1.14,1.,SALMON if j%2 else BLUE,0.,4).rotation.y = PI*.25
		for i in 2: _box(x+(i-.5)*.6,h-.68,-6.99,.327,.62,.087,TEAL_COLOR)
	_box(0,.13,-8,18,.33,2.58,WOOD)
	for i in 2:
		var x := -3.8+i*7.44
		cone(Vector3(x,1.91,-3.45),1.35,4.04,WHITE,.859,24)
		cone(Vector3(x,4.58,-3.45),1.29,1.41,BLUE if i else SALMON,0.,24)
		for j in 3: pad(x,1.16+j*1.05,-2.258-j*.112,.438,.697,.19,.091,BLUE)
	blades.position = Vector3(-3.8,3.59,-2.13)
	for i in 6:
		var dir := Vector3(cos(i*PI/3),sin(i*PI/3),0)
		blades.rod(Vector3.ZERO,dir*1.864,.041,WOOD)
		blades.pad(dir.x*1.21,dir.y*1.21,0,1.272,.297,.068,.023,WHITE).rotation.z = i*PI/3
	blades.pad(0,0,.06,.356,.356,.146,.071,GOLD)
	var dial := rod(Vector3(3.64,3.36,-2.62),Vector3(3.64,3.36,-2.294),.631,BLUE)
	rod(dial.position,dial.position+Vector3(0,0,.211),.535,WHITE)
	for i in 2: rod(Vector3(3.64,3.36,-2.217),Vector3(3.64+(i-.5)*.67,3.61,-2.217),.038,NAVY)
	_box(0,.038,.34,11.89,.232,4.81,OAK)
	for i in 10:
		var x := (i-4.5)*1.22
		pad(x,.166,2.42,.19,.73,.202,.058,WOOD)
		pad(x,.498,2.42,.226,.087,.234,.018,WHITE)
	_box(0,.352,2.42,11.,.067,.058,NAVY)
	for i in 14:
		for j in 5: _box((i-6.5)*.85,.09,j*.775-1.636,.838,.25,.757,"fff0d3" if (i+j)%2 else "f0d9bd")
	for i in 16:
		var x := (i-7.5)*.75
		_box(x,.68,-1.68,.089,.933,.09,WHITE)
		oval(x,1.15,-1.68,.187,.187,.187,BLUE)
	_box(0,.99,-1.68,11.59,.117,.117,BLUE)
	for sign in [-1,1]:
		for j in 5:
			var x:float = sign*(3.5+.39*j)
			oval(x,.486,-.449,1.37,.836,1.29,GREEN)
			bloom(x,.88+.23*sin(j*2.),.121,.85,SALMON if j%2 else WHITE)
	pad(2.48,1.076,.512,.837,1.776,.755,.237,RED)
	pad(2.48,1.78,.512,.96,.38,.831,.162,RED)
	pad(2.48,1.536,.9,.602,.121,.093,.042,NAVY)
	label("POST",2.48,1.179,.911,.184,WHITE)
	paw(2.48,.713,.909,.56,WHITE)
	post.pad(0,0,0,.717,.475,.046,.02,WHITE)
	for sign in [-1,1]: post.pad(sign*.151,.063,.026,.45,.027,.026,.009,SALMON).rotation.z = sign*.686
	post.paw(0,-.061,.053,.31,RED)
	jet = preload("res://scripts/morning/flight/aircraft.gd").new()
	add_child(jet)
	jet.make(lettering)
	jet.scale = Vector3.ONE*.41

const TEAL_COLOR := "35748f"
