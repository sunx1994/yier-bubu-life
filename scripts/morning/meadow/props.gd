extends "res://scripts/morning/park/parts.gd"
## Moving parts live under separate pivots. The rug, basket and tableware
## use the same two static batches as the flower beds.
const Batch = preload("res://scripts/morning/ride/riverside.gd")
var kite := Node3D.new()
var spool := Node3D.new()
var thread := MultiMesh.new()
var cord := PackedVector3Array()
var ribbon := MultiMesh.new()
var bows := []
var disc := Node3D.new()
var picnic := Node3D.new()
var berries := []
var cups := []

func rig_kite() -> void:
	add_child(kite)
	add_child(spool)
	# Four folded panels around a raised central rib.
	var corners := [Vector3(0,1.,0),Vector3(1.03,.17,0),Vector3(0,-1.14,0),Vector3(-1.03,.17,0)]
	for i in 4:
		var a:Vector3 = corners[i]
		var b:Vector3 = corners[(i+1)%4]
		var panel := SurfaceTool.new()
		panel.begin(Mesh.PRIMITIVE_TRIANGLES)
		for v in [a,Vector3(0,.1,.24),b]: panel.add_vertex(v)
		panel.generate_normals()
		piece(kite,panel.commit(),Vector3.ZERO,Vector3.ONE,["ffb62d","f56443","26b6ae","ff8350"][i])
		piece(kite,BoxMesh.new(),(a+b)*.5,Vector3(.034,a.distance_to(b),.032),"fff1c8").rotation.z = atan2(a.x-b.x,b.y-a.y)
	round_part(kite,Vector3(0,.13,.248),Vector3(.79,.645,.14),"fff3d6")
	for side in [-1.,1.]:
		round_part(kite,Vector3(side*.285,.367,.223),Vector3(.247,.246,.111),"64372b")
		round_part(kite,Vector3(side*.165,.144,.318),Vector3.ONE*.077,"482b2c")
		round_part(kite,Vector3(side*.242,.058,.308),Vector3(.104,.062,.035),"ff957c")
	round_part(kite,Vector3(0,.075,.32),Vector3(.09,.064,.045),"653832")
	cylinder(spool,0,.178,.24,"fff6db")
	for y in [-.128,.128]: cylinder(spool,y,.286,.05,"e95832")
	spool.rotation.z = .43
	strand(thread,19,"855335")
	cord.resize(thread.instance_count+1)
	strand(ribbon,16,"f65646")
	for i in 3:
		var bow := Node3D.new()
		add_child(bow)
		for side in [-1.,1.]:
			round_part(bow,Vector3.RIGHT*.096*side,Vector3(.21,.138,.059),"ffcc56" if i!=1 else "43cdc2").rotation.z = side*.43
		bows.append(bow)

func fly(start:Vector3,slack:float,t:float) -> void:
	var tip := kite.to_global(Vector3(0,-.18,.18))
	cord[0] = start
	for i in thread.instance_count:
		var u := float(i+1)/thread.instance_count
		cord[i+1] = start.lerp(tip,u)-Vector3.UP*4.*u*(1.-u)*slack
		segment(thread,i,cord[i],cord[i+1],.021,.021)
	var last := kite.to_global(Vector3(0,-1.14,0))
	for i in ribbon.instance_count:
		var k := t*5.-i*.53
		var delta := Vector3(.65+.72*sin(k),-.79+.25*cos(k),.25*sin(k*.9)).normalized()*.123
		var p := last+delta
		p.y = maxf(.058,p.y)
		segment(ribbon,i,last,p,.065,.043)
		if i%5==3:
			bows[i/5].position = p
			bows[i/5].rotation.z = atan2(delta.x,-delta.y)
		last = p

func rig_disc() -> void:
	add_child(disc)
	round_part(disc,Vector3.ZERO,Vector3(.898,.159,.898),"ed4e2c")
	cylinder(disc,.065,.629,.037,"fff6ce")
	cylinder(disc,.088,.48,.022,"16aea8")
	for i in 4:
		round_part(disc,Vector3(.167,.1,0).rotated(Vector3.UP,i*PI*.5),Vector3(.09,.025,.09),"fff9d5")

func rig_picnic() -> void:
	add_child(picnic)
	var p := Batch.new()
	picnic.add_child(p)
	# Woven checks with a cream binding and short fringe.
	p._box(0,.038,.36,6.9,.049,4.17,"fff0ce")
	for i in 20:
		for j in 12:
			p._box((i-9.5)*.338,.064,.36+(j-5.5)*.338,.339,.012,.339,["fff6dd","ffbca7","ed735b"][i%2+j%2])
		for z in [-1.734,2.454]:
			p._box((i-9.5)*.338,.051,z,.155,.02,.213,"fff4ce")
	# Wicker hamper with leather straps and a curved handle.
	for i in 7:
		p._box(-2.764,.144+.093*i,.33,1.09,.088,.86,"d38944" if i%2 else "efaf61")
	for x in [-3.07,-2.46]:
		p._box(x,.459,.766,.092,.719,.058,"965231")
		p._part(1,Vector3(x,.624,.811),Vector3.ONE*.08,"ffda67")
	for i in 18:
		var a := PI*(i+.5)/18.
		p._part(0,Vector3(-2.764+.424*cos(a),.736+.424*sin(a),.33),Vector3(.087,.102,.096),"ad602e",-a)
	for i in 3:
		p._part(1,Vector3(-2.99+.23*i,.748,.36),Vector3(.287,.46,.306),"f45931" if i==1 else "ffad25")
	for i in 2:
		var side := i*2-1
		var plate := Node3D.new()
		picnic.add_child(plate)
		plate.position = Vector3(side*.79,.086,1.44)
		cylinder(plate,.028,1.04,.074,"fff7df")
		cylinder(plate,.065,.877,.016,"ffe2be")
		for j in 5:
			p._box(side*.79,.202+.065*j,1.44,.63,.064,.45,["edaf69","fff1c5","82b248","ff8471","f0ab51"][j])
		var cup := Node3D.new()
		cups.append(cup)
		picnic.add_child(cup)
		cylinder(cup,0,.338,.4,"188f91" if i==0 else "f8ab37")
		cylinder(cup,.2,.36,.035,"fff3da")
		cylinder(cup,.221,.301,.014,"b85e31")
		for j in 7:
			var angle := -1.65+j*.55
			round_part(cup,Vector3(side*(.155+.112*cos(angle)),.02+.117*sin(angle),0),Vector3.ONE*.063,"fff3da")
		var berry := Node3D.new()
		picnic.add_child(berry)
		berries.append(berry)
		round_part(berry,Vector3.ZERO,Vector3(.316,.37,.318),"ed382d")
		for j in 5:
			var a := j*TAU/5.
			round_part(berry,Vector3(.064,.17,0).rotated(Vector3.UP,a),Vector3(.186,.058,.116),"4a9f47").rotation.y = a
			round_part(berry,Vector3(.152,.008,0).rotated(Vector3.UP,a),Vector3(.036,.055,.033),"ffe395")
	p._batch()
