extends "res://scripts/morning/transit/kit.gd"
const Kit = preload("res://scripts/morning/transit/kit.gd")
const Terminal = preload("res://scripts/morning/flight/terminal.gd")
const Aircraft = preload("res://scripts/morning/flight/aircraft.gd")
const Cabin = preload("res://scripts/morning/flight/cabin.gd")
const Field = preload("res://scripts/morning/flight/field.gd")
const Coach = preload("res://scripts/morning/rail/coach.gd")
const Ride = preload("res://scripts/morning/ride/stage.gd")
var weather := 0
var hall := Terminal.new()
var plane := Aircraft.new()
var runway := Field.new()
var stairs := Field.new()
var cabin := Cabin.new()
var palm := Kit.new()
var cloud := Kit.new()
var wing := Kit.new()
var drift := Kit.new()
var cay := Kit.new()
var bag := Coach.suitcase()
var shade := Ride.contact(Vector2(18.,6.))
var stubs:Array[Node3D] = []
var belts:Array[Node3D] = []
var sea:MeshInstance3D

func _landscape(river:MeshInstance3D) -> void:
	sea = river
	sea.mesh.size = Vector2(1050.,805.)
	for part in [hall,plane,runway,stairs,cabin,bag,shade,palm,cloud,wing,drift,cay]: add_child(part)
	hall.make(lettering)
	plane.make(lettering)
	runway.make(lettering)
	stairs.stairs(lettering)
	cabin.make(lettering)
	_island()
	_horizon()
	_accessories()

func _accessories() -> void:
	for i in 2:
		var pass_card := Kit.new()
		add_child(pass_card)
		stubs.append(pass_card)
		pass_card.pad(0,0,0,.75,.37,.024,.012,"fffae8")
		pass_card._box(-.285,0,.014,.169,.37,.008,"1b928e")
		pass_card._box(.008,.076,.014,.34,.05,.008,"32668a")
		pass_card._box(-.038,-.066,.014,.24,.04,.008,"d97a42")
		for j in 6: pass_card._box(.23+.022*j,0,.016,.01,.261,.009,"26445b")
		pass_card._batch()
		var belt := Kit.new()
		belts.append(belt)
		cabin.add_child(belt)
		for j in [-1.,1.]:
			belt.rod(Vector3(j*.65,-.06,-.42),Vector3(j*.29,0,0),.08,"294461")
		belt.pad(0,0,0,.72,.163,.077,.03,"254364")
		belt.pad(0,0,.052,.28,.224,.095,.041,"c2d2d9")
		belt.pad(0,0,.103,.172,.086,.032,.012,"e36c4a")

func _horizon() -> void:
	# Cloud banks move relative to the wing. Sparse islands sit below them.
	for i in 48:
		var x := -126.+fmod(i*43.82+17.*sin(i*4.13),258.)
		var y := 22.+fmod(i*17.71+13.*cos(i*2.24),43.)
		var z := -44.-fmod(i*34.37,58.)
		for j in 5:
			cloud._part(1,Vector3(x+j*4.,y+sin(j*.81)*3.,z+cos(i*j)),Vector3(12.,3.+3.*sin(.78*j),10.),"fffbec" if j%2 else "edf3fc")
	cloud._batch()
	# Tapered port wing outside the forward port-side window.
	# Each span is a continuous tapered chord, including the swept tip.
	for strip in [[0.,.26],[.265,.54],[.545,.78],[.785,1.]]:
		var a:float = strip[0]
		var b:float = strip[1]
		_sheet(a,b,.04,1.,"24b8b7" if a>.78 else "e3edf2")
		_sheet(a,b,0.,.04,"799aa9")
		if a>0.: _sheet(a-.005,a,0.,1.,"96aab7")
	_sheet(1.,1.12,0.,1.,"108389")
	_sheet(1.12,1.15,0.,1.,"ffba48")
	for i in 24:
		var bank := Kit.new()
		drift.add_child(bank)
		var x := -22.-float(i%5)*13.
		var z := 0.
		var h := -7.-(i%7)*1.31
		for j in 6:
			bank._part(1,Vector3(x+cos(i*j)*3.,h+sin(.71*j)*2.,z+j*2.),Vector3(9.,3.+j%4,9.),"fffef2" if j%2 else "e9f5ff")
		if i%3==0:
			bank._part(1,Vector3(x,-25,z),Vector3(22.,4.,15.),"fddba4")
			bank._part(1,Vector3(x,-24,z),Vector3(17.,8.,13.),"70bc85")
		bank._batch()
	_heart()

# A shallow lagoon, sand bar and central grove seen from the port window.
func _heart() -> void:
	var east := Vector3(-.5,0.,-.866)
	var north := Vector3(-.866,0.,.5)
	for layer in 4:
		var r:float = [.82,.731,.664,.52][layer]
		var tip := Vector3.UP*layer*.26
		var patch := SurfaceTool.new()
		patch.begin(Mesh.PRIMITIVE_TRIANGLES)
		for j in 80:
			for n in [j,j+1]:
				var a:float = n*TAU/80.
				var x := 16.*pow(sin(a),3.)
				var z := 13.*cos(a)-5.*cos(2.*a)-2.*cos(3.*a)-cos(4.*a)
				patch.add_vertex(tip+(east*x+north*z)*r)
			patch.add_vertex(tip)
		patch.generate_normals()
		var coast := cay.surface(patch.commit(),Vector3.ZERO,["52ded5","edfff8","ffd78a","80c959"][layer])
		coast.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED
	for i in 24:
		var h := 1.46+1.05*cos(i*2.77)
		var pos := east*((4.1 if i%2 else -4.1)+2.15*sin(i*4.))+north*(1.+2.83*cos(i*1.77))
		cay._part(1,pos+Vector3.UP*.88,Vector3(2.21,h,2.22),"40a76b" if i%3 else "b3d749")
	for i in 6:
		cay._part(0,Vector3(.28,1.+i*.48,.08),Vector3(.97,.49,.97),"e35238" if i%2 else "fffcde")
	cay._box(.28,3.78,.08,1.5,.26,1.5,"174860")
	cay._box(.28,4.18,.08,.76,.62,.76,"ffc743")
	cay._part(1,Vector3(.28,4.59,.08),Vector3(1.42,.77,1.42),"ee5c3d")
	cay._batch()

func _wing_point(u:float,v:float) -> Vector3:
	var fold := maxf(u-1.,0.)
	var span := u-.64*fold
	return Vector3(-3.24-12.*span,1.13+span*.91+fold*11.,-.73-3.5*u+(v-.5)*(4.9-3.83*u))

func _sheet(a:float,b:float,start:float,end:float,tint:String) -> void:
	var panel := SurfaceTool.new()
	panel.begin(Mesh.PRIMITIVE_TRIANGLES)
	var vertices := [_wing_point(a,start),_wing_point(b,start),_wing_point(b,end),_wing_point(a,end)]
	for index in [0,2,1,0,3,2]: panel.add_vertex(vertices[index])
	panel.generate_normals()
	var shape := wing.surface(panel.commit(),Vector3.ZERO,tint)
	shape.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED

func _island() -> void:
	palm.lettering = lettering
	palm._box(0,-.22,2,44,.41,12,"ffda99")
	for i in 19:
		palm._box(0,-.03,-3.55+i*.52,23,.056,.506,"f3b56e" if i%3 else "ffc680")
	for i in range(-8,9):
		var x := i*1.95
		palm._box(x,.64,-3.46,.17,1.36,.148,"965530")
		palm._box(x,1.27,-3.46,1.95,.15,.18,"fff3c6")
		palm._part(1,Vector3(x,1.4,-3.46),Vector3.ONE*.236,"ffba43")
		palm._part(1,Vector3(x*3.7,-3.,-25.+sin(i)*8.),Vector3(14,8+3.*cos(i*2.),12),"66b4a8")
	for s in [-1.,1.]:
		var x:float = s*5.2
		palm.rod(Vector3(x,0.,-.86),Vector3(x+s*.55,5.16,-.86),.19,"994920")
		for j in 9:
			var dir := Vector3(cos(j*TAU/9.),0.,sin(j*TAU/9.))
			var leaf := palm.surface(SphereMesh.new(),Vector3(x+s*.55,5.2,-.86)+dir*1.16,"48aa62" if j%2 else "94ca56")
			leaf.basis = Basis(Vector3.UP,-j*TAU/9.)*Basis(Vector3.BACK,.29*cos(j*5.))*Basis.from_scale(Vector3(3.51,.49,1.18))
		for j in 3: palm._part(1,Vector3(x+s*.55+.34*cos(2*j),4.86,-.59+.36*sin(2*j)),Vector3.ONE*.49,"c37636")
		for j in 11:
			palm._part(1,Vector3(s*(3.52+.26*j),.38,.09+.34*cos(j)),Vector3(.67,.52+.46*absf(sin(j)),.64),"549d56")
			palm._part(1,Vector3(s*(3.52+.26*j),.74,.16+.34*cos(j)),Vector3.ONE*.25,"ff8466" if j%2 else "ffe76b")
	palm.pad(0,4.53,-2.27,6.77,1.13,.27,.13,"11617b")
	for s in [-1,1]: palm._box(3.12*s,2.4,-2.37,.16,4.77,.17,"94552e")
	palm.label("云 朵 岛    ·    ARRIVALS",0,4.56,-2.106,.465,"fff4c2")
	palm._batch()

func scene(t,time:float) -> void:
	var p:String = t.phase
	sky_paint.set_shader_parameter("drift",time)
	water.set_shader_parameter("drift",time)
	hall.visible = p in ["hall","buy","check","tag","pass","scan"]
	stairs.visible = p in ["gate","board","exit"]
	cabin.visible = p in ["seat","belt","cruise"]
	palm.visible = p=="island"
	var outside := not (cabin.visible or palm.visible)
	plane.visible = outside
	cloud.visible = outside
	var parked := cabin.visible and p!="cruise"
	runway.visible = outside or parked
	shade.visible = outside and not hall.visible
	bag.visible = hall.visible or palm.visible
	for ticket in stubs: ticket.visible = p in ["check","pass","gate"]
	sea.position.y = -26. if cabin.visible else -.74 if palm.visible else -2.5
	sea.position.x = 0.
	wing.visible = cabin.visible
	drift.visible = p=="cruise"
	cay.visible = drift.visible
	if drift.visible:
		cay.position = Vector3(-36.,-25.92,22.+1.65*sin(.25*t.age))
		for i in drift.get_child_count():
			drift.get_child(i).position.z = fposmod(i*9.5-t.age*2.95,228.)-227.
	plane.door(stairs.visible)
	shade.position = Vector3(0,.042,0)
	shade.scale = Vector3.ONE
	runway.rotation.y = PI*.5 if parked else 0.
	runway.position = Vector3(0.,-1.25,0.) if parked else Vector3(0.,0.,-24. if hall.visible or stairs.visible else 0.)
	plane.rotation = Vector3.ZERO
	plane.scale = Vector3.ONE
	if hall.visible:
		plane.position = Vector3(4.,0.,-21.)
		plane.rotation.y = -.12
	elif stairs.visible:
		plane.position = Vector3.ZERO
		plane.scale = Vector3.ONE*2.1
		shade.scale = Vector3.ONE*2.1
	if hall.visible or stairs.visible: plane.fly(time,1.)
