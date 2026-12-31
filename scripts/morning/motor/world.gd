extends "res://scripts/morning/transit/kit.gd"
const Trip = preload("res://scripts/morning/motor/trip.gd")
const MILK := "fff4d6"
const CORAL := "ef7150"
const PINE := "287468"
const GOLD := "ffbd3a"
const HALL := Vector3(360,0,0)
var weather := 0
var hall := preload("res://scripts/morning/transit/kit.gd").new()
var rotor := Node3D.new()

func build(at_dusk:bool) -> void:
	evening = at_dusk
	var lights := Lighting.new()
	add_child(lights)
	lights.build(self)
	lights.env.background_color = Color("ffd5ac" if evening else "94ddff")
	lights.env.ambient_light_color = Color("ddd2ff" if evening else "fff6ec")
	lights.env.ambient_light_energy = .27
	lights.env.tonemap_white = 1.63
	lights.env.tonemap_exposure = .81
	lights.env.fog_enabled = true
	lights.env.fog_density = .0039
	lights.env.fog_sky_affect = 0.
	lights.env.fog_light_color = Color("ffd7af" if evening else "c3edff")
	lights.key.directional_shadow_max_distance = 32.
	lights.key.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	lights.key.shadow_opacity = .46
	lights.key.light_energy = .32
	lights.key.light_color = Color("ffb582" if evening else "fff1db")
	lights.key.look_at_from_position(Vector3(-4.,6.,3.2),Vector3.ZERO)
	lights.rim.light_energy = .15
	var plane := PlaneMesh.new()
	plane.size = Vector2(200,192)
	water.shader = WaterShader
	water.set_shader_parameter("dusk",.89 if evening else 0.)
	var river := MeshInstance3D.new()
	river.mesh = plane
	river.material_override = water
	river.position = Vector3(0,-.76,186)
	add_child(river)
	_showroom()
	_highway()
	_village()
	_getaway()
	_crossing()
	_windmill()
	_batch()

func _showroom() -> void:
	add_child(hall)
	hall.position = HALL
	hall.lettering = lettering
	hall.pad(0,-.44,0,42,.4,34,.09,"dfab7b")
	for i in range(-13,14):
		hall._box(i*1.34,-.22,0,1.328,.08,21,"f5c893" if i%2==0 else "efc192")
	hall.rod(Vector3(0,-.2,0),Vector3(0,-.08,0),4.54,"397e76")
	hall.rod(Vector3(0,-.08,0),Vector3.ZERO,4.46,"ffedc9")
	hall.rod(Vector3(0,.001,0),Vector3(0,.006,0),4.12,"ffda91")
	hall.rod(Vector3(0,.006,0),Vector3(0,.011,0),4.04,"fff4dd")
	for i in range(-5,6):
		var x := i*2.74
		hall.shine(x,2.57,-5.7,2.66,6.1)
		hall._box(x+1.37,2.43,-5.47,.21,6.,.34,MILK)
		hall._box(x,.72,-5.36,2.75,1.94,.43,"5fada1")
		hall._box(x,1.69,-5.27,2.75,.13,.67,MILK)
		hall._box(x,.13,-5.27,2.75,.17,.67,PINE)
	hall.pad(0,4.43,-5.37,30,.62,.7,.12,PINE)
	for i in range(-15,16):
		var col := CORAL if i%2 else MILK
		hall.pad(i*.884,4.25,-4.87,.9,.18,1.42,.08,col).rotation.x = .33
		hall.pad(i*.884,3.97,-4.2,.895,.4,.18,.09,col)
	hall.pad(0,3.67,-3.99,5.34,1.29,.26,.12,MILK)
	hall.pad(0,3.67,-3.85,5.19,1.12,.12,.06,PINE)
	hall.label("松 果 车 行",0,3.69,-3.766,.62,MILK)
	for s in [-1,1]:
		hall.paw(s*2.,3.57,-3.75,.74,GOLD)
		var x:float = s*4.58
		hall.rod(Vector3(x,-.17,-2.61),Vector3(x,.61,-2.61),.53,"dc8058")
		hall.rod(Vector3(x,.52,-2.61),Vector3(x,.68,-2.61),.57,MILK)
		for j in 7:
			hall._part(1,Vector3(x+.47*cos(j*3.),.96+.14*j,-2.61+.4*sin(j*2.1)),Vector3(.57,1.27,.43),["67be6b","479876","94cb51"][j%3],.71*cos(j*3.))
		for j in 3:
			var p := Vector3(5.1*s+.38*(j-1),2.55+.27*j,-1.37+.24*sin(j*6.8))
			hall.rod(Vector3(s*5.,-.16,-1.37),p,.012,MILK)
			hall._part(1,p,Vector3(.7,.85,.7),[GOLD,"73d7ca",CORAL][j])
	hall._batch()

# Joined strips share the same cross sections as the driver's road coordinates.
func _strip(start:float,finish:float,y:float,col:String,dash:=false) -> void:
	var surf := SurfaceTool.new()
	surf.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(-12,227):
		if dash and posmod(i,6)>=3: continue
		for corner in [0,1,2,1,3,2]:
			var p := Trip.point(i+int(corner>=2),start if corner%2==0 else finish)
			surf.set_normal(Vector3.UP)
			surf.add_vertex(p+Vector3.UP*y)
	var road := surface(surf.commit(),Vector3.ZERO,col)
	road.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED

func _highway() -> void:
	_strip(-6.2,6.2,0.,"69758a")
	_strip(-.085,.085,.012,MILK,true)
	for s in [-1,1]:
		_strip(5.62*s,5.79*s,.014,MILK)
		_strip(6.2*s,6.75*s,-.01,"ffe6bc")
		for i in range(-11,226,3):
			if i>100 and i<140: continue
			var p := Trip.point(i,6.54*s)
			batches[0].append([Transform3D(Basis(Vector3.UP,Trip.bearing(i)).scaled_local(Vector3(.36,.29,1.94)),p),Color("fff4d6" if i%2 else "f39b73")])
		var z := 216. if s<0 else 0.
		var x:float = Trip.BAY*s
		for j in [-1,1]:
			_box(x+j*2.29,.026,z,.156,.036,7.43,GOLD)
			_box(x,.026,z+j*3.66,4.65,.036,.15,GOLD)
		_box(x,.025,z-s*3.25,2.3,.04,.28,MILK)
		var px:float = -8.38 if s<0 else 7.62
		var pz:float = z+6.32 if s<0 else z-4.98
		_box(px,1.12,pz,.13,2.26,.13,"547884")
		pad(px,2.22,pz,1.36,1.38,.18,.09,MILK)
		pad(px,2.22,pz,1.21,1.22,.2,.09,"287fa9")
		for facing in [-1,1]:
			label("P",px,2.22,pz+facing*.12,.92,MILK,PI if facing<0 else 0.)
		for j in range(-3,4):
			_box(j*1.78,.67,z-s*9.,1.79,.67,.29,MILK if j%2 else CORAL)
			_box(j*1.78,.21,z-s*9.,.21,.57,.22,"466067")

func _village() -> void:
	_box(0,-.63,37,180,1.1,130,"a6d769")
	_box(0,-.63,158,180,1.1,40,"99cd68")
	_box(32.6,-.63,205,78.8,1.1,54,"acd96c")
	_box(-7.04,-.39,217.,3.44,.56,21.,"9acf70")
	for side in [-1,1]:
		for j in range(-2,5):
			var z := 7.7*j
			var x:float = Trip.bend(z)+side*13.4
			var h := 5.1+1.32*posmod(j,3)
			var roof:String = [CORAL,"65bdb6","f8bc56"][posmod(j+side,3)]
			_box(x,h*.5,z,6,h,7.42,"ffe1b5" if j%2 else "fff1da")
			_box(x,h,z,6.5,.57,7.65,roof)
			for end in [-1,1]:
				for k in range(-1,2):
					_box(x+1.77*k,2.03,z+end*3.74,1.25,1.74,.09,"619aab")
					_box(x+1.77*k,2.92,z+end*3.89,1.55,.28,.59,roof)
					_box(x+1.77*k,1.18,z+end*3.87,1.56,.19,.52,MILK)
					_box(x+1.77*k,2.03,z+end*3.81,.083,1.74,.06,MILK)
			for k in range(-3,4):
				_box(x-side*3.48,2.96,z+k,1.29,.36,1.,roof if k%2 else MILK)
				_box(x-side*3.02,1.37,z+k,.1,2.44,.92,"4f857f")
				_box(x-side*3.02,4.13,z+k,.11,1.25,.75,"ffdb87" if evening else "78b1c7")
			_box(x-side*4.84,0,z,3.62,.21,7.66,"f6ca9c")
			_sapling(x-side*5.55,z-3.45,.79,false)
		for j in range(-2,17):
			var x:float = side*(51.+6.*sin(j*.76))
			var z := j*17.
			_part(1,Vector3(x,-3,z),Vector3(39,20+8.*sin(j*5.),41),"68b99a" if j%2 else "89c7a3")
			for k in 3:
				_part(1,Vector3(x*.72-2.8*k,15.+4.*sin(j*3.)+sin(k*2.),z),Vector3(7.,4.,5.),"fff9ee")
	for z in [-30,260]:
		for j in range(-3,4):
			_part(1,Vector3(j*17.,-2.,z),Vector3(31,21+6.*cos(j*4.),22),"76b9a1")
			_part(1,Vector3(j*15.,14.+2.*cos(j),z),Vector3(15.,3.5,4.),MILK)

func _sapling(x:float,z:float,s:float,fir:bool) -> void:
	_box(x,s,z,.43*s,2.4*s,.43*s,"976542")
	for j in 3:
		var w := s*(3.48-.76*j)
		_part(1,Vector3(x,(2.16+j*1.08)*s,z),Vector3(w,s*(2.61 if fir else 2.23),w),(["297e71","409764","67b567"] if fir else ["58a647","82c64f","a9da64"])[j])

func _getaway() -> void:
	for s in [-1,1]:
		for i in range(35,101,2):
			var x:float = Trip.bend(i)+s*8.6
			_box(x,.42,i,.15,.98,.15,MILK)
			_part(1,Vector3(x,.96,i),Vector3(.25,.26,.25),GOLD)
			for j in 8:
				var p := Vector3(x+(1.+1.32*j+sin(i*j))*s,.75+.35*sin(j+i*13.),i+.71*sin(i+j))
				_box(p.x,p.y*.45,p.z,.087,p.y,.087,PINE)
				_part(1,p,Vector3(.86,.89,.49),"ffcb25" if j%2 else "ffa919")
				_part(1,p,Vector3(.49,.47,.57),"a06433")
			if i%6==1: _sapling(x+s*15.,i,1.18,false)
		for i in range(141,199,3):
			if (s<0 and i>=178) or i>=193: break
			var x:float = Trip.bend(i)+s*(9.4+1.*sin(i*7.))
			_sapling(x,i,.67+.54*absf(cos(i*7.)),true)
			_sapling(x+6*s,i,1.34,true)
			_part(1,Vector3(x,.21,i),Vector3(3.31,1.28,4.),"8eca5b")
		for i in range(195,230):
			for j in 4:
				var p := Vector3(s*(6.38+j*.66),.19+.13*sin(i*j),i+.31*cos(i*j))
				if s<0:
					if j>0 and (j!=3 or i<207 or i>227): continue
					if j==0 and absi(i-217)<3: continue
				_part(1,p,Vector3(1.1,.67,1.2),"69b867")
				_part(1,p+Vector3(.17,.28,.14),Vector3(.35,.34,.37),[MILK,GOLD,"f88594"][posmod(i+j,3)])

func _crossing() -> void:
	_box(0,-.44,120,13.5,.72,37,"5f7e88")
	for s in [-1,1]:
		var x:float = s*6.55
		for i in range(102,140,2):
			_box(x,.44,i,.14,.96,.14,MILK)
		_box(x,.89,120,.26,.19,37,MILK)
		for z in [109,132]:
			pad(x,4.51,z,.77,10.15,.96,.18,CORAL)
			pad(x,9.46,z,1.,.47,1.27,.14,MILK)
			if s==1: pad(0,8.35,z,13.34,.42,.71,.18,CORAL)
		for i in range(101,140):
			var a := Vector3(x,8.97-6.6*absf(sin((i-109)*PI/23.)),i)
			var b := Vector3(x,8.97-6.6*absf(sin((i-108)*PI/23.)),i+1)
			rod(a,b,.089,CORAL)
			if i%2: _box(x,a.y*.5,i,.056,a.y,.056,"ffb57e")
	for at in [Vector3(-15,0,114),Vector3(14,0,125),Vector3(-18,0,199),Vector3(-12,0,207),Vector3(-19,0,224)]:
		pad(at.x,-.44,at.z,3.9,.73,1.53,.36,CORAL)
		_box(at.x,-.084,at.z,3.86,.14,1.51,MILK)
		_box(at.x,1.67,at.z,.11,3.71,.11,"996849")
		for i in 14:
			var w := (14-i)*.105
			_box(at.x+w*.5+.11,.23+i*.222,at.z,w,.226,.097,MILK if i<9 else GOLD)

func _windmill() -> void:
	var x := 10.1
	var z := 197.
	rod(Vector3(x,0,z),Vector3(x,7,z),2.34,MILK)
	for j in 9:
		rod(Vector3(x,6.59+j*.318,z),Vector3(x,6.94+j*.318,z),2.75-.296*j,CORAL)
	rod(Vector3(x,1,z),Vector3(x,1.28,z),2.39,"ffc252")
	pad(x,1.38,z+2.28,1.51,3.,.39,.19,PINE)
	add_child(rotor)
	rotor.position = Vector3(x,5.8,z+2.89)
	for i in 4:
		var blade := Node3D.new()
		rotor.add_child(blade)
		blade.rotation.z = i*PI*.5
		pad(0,2.03,0,.18,4.15,.18,.07,"a15b35").reparent(blade,false)
		pad(.39,2.68,0,.85,2.94,.14,.066,MILK).reparent(blade,false)
		for j in 4:
			pad(.39,1.41+j*.79,.087,.9,.117,.08,.037,"f6b157").reparent(blade,false)
	rod(Vector3(0,0,-.38),Vector3(0,0,.27),.48,GOLD).reparent(rotor,false)
	for i in range(6):
		_sapling(15.+2.*sin(i),192.+i*6,1.1,false)
