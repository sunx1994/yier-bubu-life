extends "res://scripts/morning/transit/kit.gd"
## The body faces +Z. Wheels have separate steering knuckles and spinning hubs.
const Trip = preload("res://scripts/morning/motor/trip.gd")
const MILK := "fff2cd"
const INK := "26394a"
const TRIM := "b4cdcf"
const TIRE := "293244"
const SEAT := "b1653c"
const LIGHT := "fff6bf"
var wheel := Node3D.new()
var pivots:Array[Node3D] = []
var rims:Array[Node3D] = []
var lamps:Array[MeshInstance3D] = []
var model := -1
var tint := -1
var body := ""

func make(id:int,shade:int) -> void:
	model = id
	tint = shade
	body = Trip.PAINT[shade]
	var trail := id==2
	var sport := id==1
	var w := 3.14 if not trail else 3.31
	var edge := w*.5
	var lip := .18 if trail else .31
	pad(0,.51,0,2.94,.46,4.98,.19,INK)
	pad(0,.89,0,w,.91,5.12,lip,body)
	pad(0,1.24,1.718,w-.16,.49,1.72,lip,body).rotation.x = .057 if sport else .005
	pad(0,1.29,-1.915,w-.14,.43,1.24,lip,body)
	pad(0,1.336,-.287,w-.26,.082,2.38,.04,INK)
	for s in [-1,1]:
		var x:float = s*edge
		pad(x*.93,1.34,-.21,.243,.262,2.54,.12,body)
		pad(x*.94,1.472,-.21,.156,.064,2.42,.03,MILK)
		pad(x,.641,0,.081,.12,2.04,.036,TRIM if trail else MILK)
		pad(x,1.153,-.795,.063,.078,.348,.031,MILK)
		pad(x,1.,0,.065,.077,2.17,.024,MILK if not sport else INK)
		for end in [-1,1]:
			var z:float = end*1.62
			pad(x*.892,1.01,z,.603,.552,1.54,.256,INK if trail else body)
			_tyre(s,z)
		rod(Vector3(x*.92,1.44,.82),Vector3(x*1.105,1.62,.79),.046,INK)
		pad(x*1.119,1.677,.783,.405,.258,.213,.104,body)
		pad(x*1.119,1.678,.67,.33,.19,.046,.022,"c4ecee")
		pad(.747*s,1.35,-.865,1.182,.89,.355,.145,SEAT)
		pad(.747*s,1.72,-.891,.879,.48,.335,.144,"e8975c")
		rod(Vector3(s*1.357,1.38,.93),Vector3(s*1.314,1.836,.756),.042,TRIM)
	# Low wind deflector leaves both bears' faces and hands in view.
	var wind := pad(0,1.612,.862,2.65,.461,.034,.014,"ace6ef")
	wind.rotation.x = -.367
	var glass:StandardMaterial3D = wind.material_override
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color(.52,.87,.96,.235)
	wind.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rod(Vector3(-1.32,1.84,.757),Vector3(1.32,1.84,.757),.026,TRIM)
	add_child(wheel)
	wheel.position = Vector3(.73,1.523,.516)
	var ring := TorusMesh.new()
	ring.inner_radius = .226
	ring.outer_radius = .298
	var hoop := surface(ring,Vector3.ZERO,INK)
	hoop.rotation.x = PI*.5
	hoop.reparent(wheel,false)
	for i in 3:
		var angle := i*TAU/3.
		rod(Vector3.ZERO,Vector3(.25*cos(angle),.25*sin(angle),0),.025,INK).reparent(wheel,false)
	pad(0,0,0,.144,.142,.12,.057,body).reparent(wheel,false)
	_front(trail,sport)
	_rear(trail,sport)
	_batch()

func _tyre(side:int,z:float) -> void:
	var hub := Node3D.new()
	add_child(hub)
	hub.position = Vector3(side*1.507,.556,z)
	pivots.append(hub)
	var spin := Node3D.new()
	hub.add_child(spin)
	rims.append(spin)
	var v := Vector3.RIGHT*side
	rod(v*-.189,v*.176,.535,TIRE).reparent(spin,false)
	rod(v*.17,v*.194,.435,MILK if model==0 else "4a5763").reparent(spin,false)
	rod(v*.19,v*.212,.347,TRIM).reparent(spin,false)
	rod(v*.21,v*.223,.29,"4b6271").reparent(spin,false)
	for i in 5:
		var a := TAU*i/5.
		var p := Vector3(0,cos(a),sin(a))
		rod(v*.224,p*.26+v*.224,.046,MILK).reparent(spin,false)
	rod(v*.221,v*.254,.134,body).reparent(spin,false)

func _front(trail:bool,sport:bool) -> void:
	pad(0,.599,2.514,3.16,.237,.277,.112,INK if trail else TRIM)
	pad(0,.939,2.554,1.45,.433,.114,.056,INK)
	for i in 6:
		if trail: pad((i-2.5)*.21,.94,2.621,.081,.30,.025,.012,TRIM)
		else: pad(0,.803+i*.055,2.615,1.29,.019,.022,.009,TRIM)
	for s in [-1,1]:
		var x:float = 1.085*s
		if sport:
			pad(x,1.113,2.492,.616,.292,.22,.101,INK).rotation.z = s*.21
			pad(x,1.113,2.563,.526,.218,.16,.078,LIGHT).rotation.z = s*.21
			pad(s*.369,1.498,1.832,.261,.022,1.237,.01,MILK).rotation.x = .057
		else:
			rod(Vector3(x,1.126,2.377),Vector3(x,1.126,2.589),.285,INK)
			rod(Vector3(x,1.126,2.589),Vector3(x,1.126,2.627),.242,MILK)
			rod(Vector3(x,1.126,2.627),Vector3(x,1.126,2.648),.183,LIGHT)
		pad(x,.778,2.551,.343,.098,.13,.047,"ffb333")
	paw(0,1.285,2.59,.449,MILK)
	pad(0,.591,2.673,.87,.207,.052,.025,INK)
	for i in 4: _box(-.22+i*.145,.59,2.703,.063,.085,.022,MILK)

func _rear(trail:bool,sport:bool) -> void:
	pad(0,.58,-2.557,3.19,.218,.244,.1,INK if trail else TRIM)
	pad(0,.98,-2.566,1.23,.39,.06,.03,MILK)
	for s in [-1,1]:
		var x:float = s*1.163
		pad(x,1.082,-2.475,.598,.346,.193,.094,INK)
		lamps.append(pad(x,1.092,-2.571,.486,.214,.087,.042,"c7323e"))
		pad(x*.87,.763,-2.566,.21,.072,.066,.032,MILK)
		rod(Vector3(x*.74,.393,-2.336),Vector3(x*.74,.393,-2.699),.098,TRIM)
		rod(Vector3(x*.74,.393,-2.691),Vector3(x*.74,.393,-2.71),.065,INK)
	var lamp:StandardMaterial3D = lamps[0].material_override
	lamp.emission_enabled = true
	lamp.emission = Color("ff473b")
	if sport:
		for s in [-1,1]: pad(s*.94,1.54,-2.27,.09,.31,.209,.037,INK)
		pad(0,1.68,-2.27,3.17,.122,.41,.058,body)
	if trail:
		pad(0,1.73,-1.905,1.77,.51,.91,.128,"e59442")
		for s in [-1,1]: pad(s*.53,1.73,-1.905,.118,.549,.95,.051,SEAT)
		pad(0,1.778,-2.386,.407,.105,.084,.04,MILK)

func animate(trip,visual:bool) -> void:
	for i in 4:
		pivots[i].rotation.y = -trip.steer*.42 if i%2==1 else 0.
		rims[i].rotation.x = trip.roll
	wheel.rotation = Vector3(-.36,0,trip.steer*.74)
	lamps[0].material_override.emission_energy_multiplier = 2.7 if trip.brakes or visual else .18
