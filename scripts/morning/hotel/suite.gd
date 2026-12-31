extends "res://scripts/morning/transit/kit.gd"

const Kit = preload("res://scripts/morning/transit/kit.gd")
const Coach = preload("res://scripts/morning/rail/coach.gd")
const MILK := "fff5df"
const OAK := "b26b46"
const HONEY := "ffca77"
var linen := "52c6bc"
var trim := "207b86"
var blush := "b4e7d5"
var spread := Kit.new()
var fold := Kit.new()

func make(face:Font,room:int) -> void:
	lettering = face
	if room==1:
		linen = "fa8178"
		trim = "b84c62"
		blush = "ffcab0"
	_window()
	_bed(room)
	for side in [-1.,1.]: _nightstand(side*3.61)
	var bag := Coach.suitcase()
	bag.position = Vector3(4.59,0,-.29)
	bag.rotation.y = -.4
	add_child(bag)
	_batch()

func _window() -> void:
	_box(0,-.13,1.2,14.8,.21,14.2,OAK)
	for i in range(-9,9):
		_box(i*.8+.4,-.05,1.2,.792,.1,14.2,["edba88","e7ac79","f2bf8f"][absi(i)%3])
	# Concentric binding just above the floorboards.
	for i in 4:
		var rug := rod(Vector3(0,-.01,1.17),Vector3(0,.005+i*.004,1.17),4.48-i*.14,[trim,MILK,linen,blush][i])
		rug.scale.z = .61
	_box(0,.63,-4.42,9.4,1.26,.21,MILK)
	_box(0,1.29,-4.4,9.4,.13,.38,OAK)
	_box(0,6.83,-4.42,14.6,2.,.28,MILK)
	_box(0,1.25,-5.75,9.6,.11,.12,MILK)
	for i in range(-9,10): _box(i*.52,.6,-5.75,.045,1.23,.045,MILK)
	for side in [-1.,1.]:
		var x:float = side*5.96
		_box(x,3.8,-4.42,2.83,7.6,.29,"ffe2c0")
		_box(side*7.24,3.8,1.72,.24,7.6,12.5,"f9d9b4")
		_box(x,.64,-4.24,2.8,1.28,.11,blush)
		_box(x,1.29,-4.2,2.8,.11,.16,OAK)
		_box(side*3.22,3.56,-4.42,.081,4.56,.17,MILK)
		for i in 7:
			var dx:float = (i-3)*side
			var col:String = linen if i%2 else blush
			var z := -3.99+.043*cos(i*3.)
			pad(side*4.47+dx*.155,4.,z,.28,4.21,.24,.116,col).rotation.z = side*.095-dx*.031
			pad(side*4.53+dx*.15,1.04,z,.27,1.93,.24,.114,col).rotation.z = dx*.059
		pad(side*4.61,1.99,-3.95,.99,.19,.37,.09,HONEY)
		# Two small coastal prints, one at sunrise and one at moonrise.
		pad(x,3.13,-4.2,1.58,2.08,.15,.072,OAK)
		_box(x,3.13,-4.116,1.45,1.95,.04,MILK)
		_box(x,3.13,-4.086,1.17,1.66,.025,"ffc283" if side<0 else "42678b")
		_part(1,Vector3(x+.14*side,3.4,-4.062),Vector3(.59,.59,.04),MILK)
		for j in 3:
			_box(x,3.047-j*.218,-4.055,1.18,.22,.038,[blush,linen,trim][j])
			_box(x+side*.19*cos(j*2.),3.055-j*.218,-4.03,.35,.025,.015,MILK)
	rod(Vector3(-5.36,0,-1.67),Vector3(-5.36,.71,-1.67),.44,MILK)
	rod(Vector3(-5.36,.62,-1.67),Vector3(-5.36,.78,-1.67),.48,HONEY)
	for i in range(-3,4):
		var a := .33*i
		_part(1,Vector3(-5.36+.7*sin(a),.73+.79*cos(a),-1.67+.13*cos(3*i)),Vector3(.39,1.77,.29),"68b985" if i%2 else "428d75",a)

func _nightstand(x:float) -> void:
	pad(x,.47,-2.86,1.15,.89,1.04,.105,OAK)
	pad(x,.59,-2.35,.98,.39,.079,.035,"f1ad74")
	_part(1,Vector3(x,.6,-2.28),Vector3.ONE*.127,HONEY)
	pad(x,.96,-2.86,1.3,.15,1.16,.07,"ffd195")
	rod(Vector3(x,1.03,-2.86),Vector3(x,1.17,-2.86),.32,trim)
	rod(Vector3(x,1.15,-2.86),Vector3(x,2.22,-2.86),.065,HONEY)
	_part(1,Vector3(x,1.39,-2.86),Vector3(.54,.58,.54),linen)
	var shade := CylinderMesh.new()
	shade.top_radius = .34
	shade.bottom_radius = .55
	shade.height = .61
	surface(shade,Vector3(x,2.07,-2.86),"ffe7a0")
	var glow:StandardMaterial3D = paint["ffe7a0"]
	glow.emission_enabled = true
	glow.emission = Color("ffae65")*.67
	rod(Vector3(x,1.739,-2.86),Vector3(x,1.79,-2.86),.56,HONEY)
	var light := OmniLight3D.new()
	light.position = Vector3(x,1.93,-2.86)
	light.light_color = Color("ffb96d")
	light.light_energy = .73
	light.omni_range = 3.63
	add_child(light)

func _bed(room:int) -> void:
	pad(0,.24,-1.25,5.68,.45,4.8,.18,OAK)
	pad(0,.64,-1.25,5.58,.4,4.7,.195,MILK)
	pad(0,.99,-3.66,5.86,1.96,.32,.157,OAK)
	for i in range(-4,5):
		var h := 1.38-.024*i*i
		pad(i*.61,.77+h*.5,-3.47,.625,h,.41,.2,blush)
		_part(1,Vector3(i*.61,1.39,-3.257),Vector3.ONE*.089,trim)
	for side in [-1.,1.]:
		pad(side*1.255,.99,-2.03,2.46,.473,2.13,.234,"fffdf4").rotation.x = .104
	# Quilt local Y runs up the bed, so the foot stays put as the top unfolds.
	add_child(spread)
	spread.rotation.x = -PI*.5
	spread.position = Vector3(0,1.51,1.19)
	spread.pad(0,1.175,-.54,5.74,2.35,1.08,.38,linen)
	for row in 2:
		for i in range(6-row):
			var p := Vector3((i-2.5+.5*row)*.851,.583+row*.827,0)
			for j in 5:
				var a := j*TAU/5. if room else (j-2)*.44
				var rib := Vector3(sin(a),cos(a),0)*.108
				if not room: rib.y -= .081
				spread._part(1,p+rib,Vector3(.126,.29,.025),MILK if room or j%2==0 else blush,a)
			spread._part(1,p+Vector3(0,0 if room else -.115,.009),Vector3(.12,.093,.031),HONEY)
			if i<5-row: spread._part(1,p+Vector3(.421,0,0),Vector3(.07,.07,.026),MILK)
	spread._batch()
	add_child(fold)
	fold.pad(0,1.228,.26,5.8,.735,.52,.248,MILK)
	fold.pad(0,1.54,.315,5.66,.135,.183,.067,trim)
	fold.pad(0,1.562,.18,5.59,.07,.048,.024,HONEY)
	tuck(0.)

func tuck(amount:float,occupied:=false) -> void:
	# Raise the duvet over the sleepers and keep its foot tucked into the frame.
	var loft := .48 if occupied else 0.
	spread.position.y = 1.51+loft
	fold.position.y = loft
	fold.position.z = lerpf(-.53 if occupied else .07,-1.39,clampf(amount,0.,1.))
	spread.scale.y = (spread.position.z-fold.position.z)/2.35
