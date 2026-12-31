extends "res://scripts/morning/transit/kit.gd"
## Side-loading low floor bus or a connected two-car commuter train.
const Kit = preload("res://scripts/morning/transit/kit.gd")
const DARK := "17394a"
const IVORY := "fff2d4"
var wings:Array[Node3D] = []
var tyres:Array[Node3D] = []
var rail:bool

func assemble(is_rail:bool,destination:String,font:Font) -> void:
	rail = is_rail
	lettering = font
	var body := "e6f2ed" if rail else "ffb739"
	var band := "099891" if rail else "db6335"
	var roof := "aecbdb" if rail else IVORY
	var front := -5.68
	var back := 11.65
	# The wall is split at the sliding door. The vestibule extends to z = -5.
	pad(2.985,.045,-2.76,17.33,.39,4.96,.18,DARK)
	pad(2.985,4.79,-2.76,17.33,.71,4.96,.32,roof)
	pad(2.985,4.39,-2.76,17.33,.35,4.89,.12,body)
	pad(2.985,2.28,-5.12,17.25,4.18,.25,.12,"87aaad")
	_box(.0,2.5,-4.88,3.44,2.15,.17,"34576b")
	for x in [-1.15,1.15]:
		_box(x,1.01,-4.42,1.15,.38,1.,band)
		_box(x,1.47,-4.78,1.15,1.,.19,band)
		_box(x,2.76,-4.31,.074,3.13,.07,"ffcc51")
	for edge in [front,back]:
		var s := signf(edge)
		var span := absf(edge)-1.67
		var x := s*(1.67+span*.5)
		# Keep the aisle clear on both sides of the open door.
		pad(x,2.22,-.57,span,4.34,.52,.24,body)
		pad(edge-s*.27,2.22,-2.82,.54,4.34,4.59,.23,body)
		pad(x,3.02,-.402,span-.054,2.5,.27,.13,DARK)
		_box(x,1.59,-.281,span-.09,.21,.072,band)
		_box(x,1.4,-.281,span-.09,.067,.07,IVORY)
		_box(x,.404,-.29,span-.09,.19,.081,band)
		if s<0.:
			shine(x,3.,-.254,span-.32,2.22)
			label("M  01" if rail else "02",x,1.21,-.195,.35,DARK)
		else:
			for j in 4: shine(2.96+j*2.43,3.,-.253,2.32,2.21)
			paw(4.08,.97,-.285,1.18,IVORY if not rail else band)
			label("云  线   M  E  T  R  O" if rail else "松 果 巴 士",6.06,1.05,-.215,.347,band if rail else DARK)
			if rail:
				for j in [-1.,1.]:
					pad(9.64+j*.72,2.21,-.106,1.42,3.97,.095,.04,"bbd6dd")
					shine(9.64+j*.72,2.91,-.015,1.1,1.96)
	for s in [-1.,1.]:
		_box(s*1.665,2.21,-.344,.11,4.07,.2,DARK)
		var leaf := Kit.new()
		add_child(leaf)
		wings.append(leaf)
		leaf.pad(0,2.205,-.057,1.642,3.962,.15,.067,"cedfe1" if rail else DARK)
		leaf.pad(0,2.1,.013,1.397,3.56 if not rail else 2.06,.08,.03,"335061")
		leaf._box(0,1.6,.072,1.55,.196,.032,band if rail else body)
		leaf._box(-s*.749,2.18,.041,.066,3.91,.085,DARK)
		leaf.paw(0,1.016,.074,.69,"fff2d3")
		leaf._batch()
	_box(0,.23,-.2,3.3,.052,.55,"ffb537")
	pad(.05,4.597,-.258,3.58,.59,.18,.085,DARK)
	label(destination,.05,4.6,-.143,.405,"ffe699")
	if rail:
		for i in 2:
			var x := -4.8+i*14.
			_box(x,-.17,-2.68,3.62,.75,3.73,"374c5b")
		for i in 2:
			var x := 12.28 if i else -6.32
			for j in 6: _box(x-.5+j*.2,2.18,-2.59,.145,4.45,4.1,"304252" if j%2 else "475565")
			x += 7.3 if i else -7.3
			pad(x,2.51,-2.76,13.42,5.1,4.94,.27,body)
			_box(x,1.59,-.245,13.15,.23,.1,band)
			for j in 5: shine(x-5.16+j*2.57,3.,-.21,2.47,2.38)
	else:
		pad(-5.52,2.27,-2.77,.7,4.46,4.92,.335,body)
		pad(-5.871,3.02,-2.75,.198,2.4,4.54,.097,DARK)
		pad(-5.98,2.9,-2.75,.121,1.826,4.22,.059,"365367")
		pad(-5.892,4.21,-2.77,.17,.69,4.47,.081,DARK)
		label("02   "+destination,-5.994,4.205,-2.77,.453,"ffe387",-PI*.5)
		pad(-5.904,.29,-2.77,.41,.48,4.8,.18,IVORY)
		pad(-6.,.99,-2.77,.21,.48,1.57,.1,DARK)
		for s in [-1.,1.]:
			var z:float = -2.76+1.625*s
			rod(Vector3(-5.86,1.,z),Vector3(-6.,1.,z),.416,IVORY)
			rod(Vector3(-6.,1.,z),Vector3(-6.04,1.,z),.325,"ffeb93")
			rod(Vector3(-6.,2.08,z),Vector3(-6.1,2.48,z-.64),.039,DARK)
			rod(Vector3(-5.76,3.93,z),Vector3(-5.84,3.84,z+s*1.37),.056,DARK)
			pad(-5.85,3.5,z+s*1.37,.26,.77,.36,.12,DARK)
		for x in [-3.8,8.02]:
			for z in [-.47,-4.98]:
				var wheel := Kit.new()
				add_child(wheel)
				tyres.append(wheel)
				wheel.position = Vector3(x,.15,z)
				wheel.rod(Vector3(0,0,-.24),Vector3(0,0,.25),.94,"253240")
				wheel.rod(Vector3(0,0,.25),Vector3(0,0,.305),.563,IVORY)
				wheel.rod(Vector3(0,0,.305),Vector3(0,0,.365),.257,band)
				for j in 6: wheel._part(1,Vector3(cos(j*PI/3)*.39,sin(j*PI/3)*.39,.322),Vector3.ONE*.113,DARK)
				wheel._batch()
		pad(3.,5.23,-2.64,6.24,.38,3.11,.17,IVORY)
		for i in 8: _box(1.+i*.56,5.28,-1.07,.41,.1,.025,"928575")
	_batch()
	slide(0.,0.)

func slide(x:float,opening:float) -> void:
	position.x = x
	for i in 2: wings[i].position.x = (2.*i-1.)*(.833+opening*1.707)
	for w in tyres: w.rotation.z = -x/.94
