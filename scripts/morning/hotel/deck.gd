extends "res://scripts/morning/transit/kit.gd"
## Room balcony. Keep the horizon behind the pair clear for the sunset.
const IRON := "294655"
const BRASS := "edaa54"
const TEAK := "aa573c"
const CREAM := "fff1c6"
const GLOW := "fff1bb"

func make(face:Font) -> void:
	lettering = face
	_box(0,-.191,2.,15,.24,7.7,"6e3a32")
	for i in 15:
		for j in range(-2,3):
			var x := 3.956*j+.985*(1 if i%2 else -1)
			_box(x,-.046,-1.526+.491*i,3.938,.092,.472,["d47f51","df8957","cd754b","e29960"][(i*3+j+2)%4])
	_rail()
	_lights()
	for side in [-1.,1.]: _flowers(4.698*side)
	_table(-3.58,.1)
	_lantern(3.61,.35,1.)
	_lantern(4.168,.63,.652)
	_batch()

func _rail() -> void:
	_box(0,.132,-1.61,14,.072,.095,IRON)
	_box(0,.89,-1.61,14,.061,.096,IRON)
	pad(0,1.02,-1.61,14,.15,.216,.07,TEAK)
	_box(0,.948,-1.532,14,.037,.05,BRASS)
	for i in range(-17,18):
		var post := i%5==0
		var w := .098 if post else .037
		_box(i*.4,.489,-1.61,w,.979,w,IRON)
		if post:
			_box(i*.4,.124,-1.61,.171,.248,.171,IRON)
			_box(i*.4,.807,-1.61,.131,.082,.131,BRASS)
	for x in [-6.,6.]:
		_box(x,2.578,-1.61,.142,5.156,.142,IRON)
		_box(x,5.124,-1.61,.197,.123,.197,BRASS)
		pad(x,1.02,1.59,.216,.15,6.4,.07,TEAK)
		for i in 16: _box(x,.49,-1.21+.4*i,.046,.98,.046,IRON)

func _lights() -> void:
	var bulb := SphereMesh.new()
	bulb.radius = .112
	bulb.height = .253
	bulb.radial_segments = 16
	bulb.rings = 9
	var prev := Vector3(-6,5.13,-1.61)
	for i in range(-15,17):
		var x := i*.375
		var p := Vector3(x,4.284+.0235*x*x,-1.61)
		var d := p-prev
		_part(0,prev.lerp(p,.5),Vector3(d.length()+.007,.028,.033),IRON,-atan2(d.y,d.x))
		prev = p
		if i%2==0: continue
		var h := .104 if (i+16)%4==1 else .176
		_box(x,p.y-h*.5,p.z,.046,h,.046,IRON)
		_box(x,p.y-h,p.z,.102,.087,.102,BRASS)
		surface(bulb,p-Vector3.UP*(h+.131),GLOW)
	var mat:StandardMaterial3D = paint[GLOW]
	mat.emission_enabled = true
	mat.emission = Color("ffa94b")
	mat.emission_energy_multiplier = 1.52

func _flowers(x:float) -> void:
	pad(x,.351,-1.11,2.323,.695,.714,.116,"146461")
	pad(x,.624,-1.11,2.427,.119,.827,.059,"40958b")
	_box(x,.51,-.751,2.309,.049,.03,BRASS)
	for i in 16:
		var p := Vector3(x-1.06+i*.143,.779+sin(x+i*3.4)*.136,-1.11+.205*sin(i*1.57))
		_part(1,p,Vector3(.289,.638,.232),"4a9658" if i%2 else "246954",sin(i*5.7))
		_part(1,p+Vector3(0,-.073,.213),Vector3(.16,.447,.139),"77aa55",.93*cos(i))
		if i%3==1: continue
		p += Vector3(0,.187,.228)
		var col:String = ["ff6f61","ffd86c","ffad92",CREAM][i%4]
		for j in 5:
			var a := j*TAU/5.+i
			_part(1,p+Vector3(sin(a),cos(a),0)*.092,Vector3(.155,.192,.126),col,a)
		_part(1,p+Vector3.BACK*.062,Vector3.ONE*.114,"f59d2f")

func _table(x:float,z:float) -> void:
	rod(Vector3(x,0,z),Vector3(x,.116,z),.531,IRON)
	rod(Vector3(x,.109,z),Vector3(x,.991,z),.095,IRON)
	rod(Vector3(x,.117,z),Vector3(x,.192,z),.152,BRASS)
	rod(Vector3(x,.928,z),Vector3(x,1.025,z),.866,TEAK)
	rod(Vector3(x,1.014,z),Vector3(x,1.076,z),.871,"ffcb89")
	for side in [-1.,1.]:
		var px:float = x+side*.334
		var pz:float = z+side*.094
		var juice := "fe6959" if side<0 else "ffa830"
		rod(Vector3(px,1.076,pz),Vector3(px,1.11,pz),.253,"328e86")
		rod(Vector3(px,1.108,pz),Vector3(px,1.171,pz),.183,CREAM)
		rod(Vector3(px,1.164,pz),Vector3(px,1.583,pz),.178,juice)
		rod(Vector3(px,1.577,pz),Vector3(px,1.625,pz),.193,CREAM)
		rod(Vector3(px,1.625,pz),Vector3(px,1.634,pz),.164,juice)
		_box(px-.086,1.412,pz+.156,.032,.23,.023,"ffe8be")
		var bend := Vector3(px+.112*side,1.91,pz)
		rod(Vector3(px,1.61,pz),bend,.023,"288a87")
		rod(bend,bend+Vector3(.134*side,.052,0),.023,"288a87")
		# Citrus wheel perched on the rim and a sprig of mint.
		var rim := Vector3(px-.141*side,1.671,pz+.103)
		rod(rim,rim+Vector3.BACK*.066,.13,"ffb733" if side<0 else "71af4d")
		rod(rim+Vector3.BACK*.065,rim+Vector3.BACK*.071,.099,"fff3a6")
		_part(1,rim+Vector3(.156*side,.048,-.112),Vector3(.099,.221,.07),"56aa57",side*.55)

func _lantern(x:float,z:float,s:float) -> void:
	pad(x,.095*s,z,.589*s,.19*s,.589*s,.055*s,IRON)
	pad(x,.808*s,z,.589*s,.13*s,.589*s,.054*s,IRON)
	for i in [-1.,1.]:
		for j in [-1.,1.]: _box(x+.222*i*s,.45*s,z+.222*j*s,.042*s,.691*s,.042*s,BRASS)
	rod(Vector3(x,.18*s,z),Vector3(x,.472*s,z),.16*s,CREAM)
	_part(1,Vector3(x,.913*s,z),Vector3(.476,.177,.476)*s,BRASS)
	_part(1,Vector3(x,1.019*s,z),Vector3.ONE*.132*s,IRON)
	pad(x,.583*s,z,.096*s,.22*s,.096*s,.047*s,GLOW)
	var candle := OmniLight3D.new()
	candle.position = Vector3(x,.59*s,z)
	candle.light_color = Color("ff9d43")
	candle.light_energy = .65*s
	candle.omni_range = 1.82*s
	add_child(candle)
