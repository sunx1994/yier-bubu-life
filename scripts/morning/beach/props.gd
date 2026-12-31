extends RefCounted

const Kit = preload("res://scripts/morning/transit/kit.gd")
const CREAM := "fff4cf"
const SAND := "edb675"
const TRIM := "ffda94"
const CORAL := "fa5947"
const SEA := "21b5b4"

static func shell(kind:int) -> Node3D:
	var root := Node3D.new()
	var m := Kit.new()
	root.add_child(m)
	m.rotation.x = -.67
	match kind%3:
		0:
			for i in 5:
				var a := TAU*i/5.
				var dir := Vector3(sin(a),cos(a),0)
				m._part(1,dir*.152,Vector3(.188,.386,.142),"ff7244",a)
				m._part(1,dir*.284,Vector3(.109,.185,.096),"ff7244",a)
				for j in 3:
					m._part(1,dir*(.129+j*.074)+Vector3.BACK*(.072-j*.009),Vector3.ONE*(.047-j*.008),CREAM)
			m._part(1,Vector3.ZERO,Vector3(.27,.27,.18),"ff9254")
			m._part(1,Vector3(0,0,.089),Vector3(.083,.083,.03),"ffdb72")
		1:
			for i in range(-4,5):
				var a := .223*i
				var l := .53-.022*absi(i)
				var dir := Vector3(sin(a),cos(a),0)
				var mid := Vector3(0,-.225,0)+dir*(l*.5)
				m._part(1,mid,Vector3(.153,l,.198),"fa83a0" if i%2 else "ffafaa",a)
				m._part(1,mid+Vector3(0,0,.085),Vector3(.03,l*.66,.043),CREAM,a)
			m._part(1,Vector3(0,-.225,0),Vector3(.307,.15,.153),"e76a90")
		2:
			for i in 5:
				var d := .467-.093*i
				var p := Vector3(.113-.115*i,.082*i-.066,0)
				m._part(1,p,Vector3(d,d*.97,d),"8dddda" if i%2 else "53c1c7",-.6)
				m._part(1,p+Vector3(.046,-.035,0),Vector3(d*.95,d*.59,d*1.023),CREAM,.94)
			m._part(1,Vector3(.151,-.095,.153),Vector3(.335,.428,.218),CREAM,.63)
			m._part(1,Vector3(.163,-.103,.189),Vector3(.236,.316,.187),"e58480",.63)
			m._part(1,Vector3(.145,-.077,.22),Vector3(.165,.194,.134),"ad5362",.63)
	# Rest the tilted shell on its lowest curved edge.
	for part in m.batches[1]:
		var t:Transform3D = m.transform*part[0]
		m.position.y += maxf(0.,.5*t.basis.transposed().y.length()-t.origin.y)
	m._batch()
	return root

static func _pot(m:Kit,x:float,y:float,z:float,r:float,top:float,h:float,col:String) -> void:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = r
	mesh.top_radius = top
	mesh.height = h
	m.surface(mesh,Vector3(x,y+h*.5,z),col)

static func _triangle(m:Kit,pos:Vector3,size:Vector3,col:String,angle:=0.) -> void:
	var mesh := PrismMesh.new()
	mesh.size = size
	m.surface(mesh,pos,col).rotation.z = angle

static func _bucket(m:Kit,x:float,z:float,s:float) -> void:
	_pot(m,x,0,z,.314*s,.39*s,.67*s,SEA)
	_pot(m,x,.594*s,z,.414*s,.414*s,.084*s,CREAM)
	_pot(m,x,.678*s,z,.36*s,.36*s,.006*s,"13778b")
	m.paw(x,.299*s,z+.35*s,.77*s,CREAM)
	m.rod(Vector3(x,.36*s,z),Vector3(x-.348*s,1.12*s,z),.049*s,"ed9d49")
	m.pad(x-.38*s,1.17*s,z,.344*s,.148*s,.132*s,.063*s,CORAL).rotation.z = .43
	var last := Vector3(x+.398*s,.606*s,z)
	for i in range(1,17):
		var a := PI*i/16.
		var p := Vector3(x+.398*s*cos(a),(.606-.246*sin(a))*s,z+.402*s*sin(a))
		var basis := Basis(Quaternion(Vector3.UP,(p-last).normalized()))
		var size := Vector3(.053*s,last.distance_to(p)+.012*s,.053*s)
		m.batches[0].append([Transform3D(basis.scaled_local(size),p.lerp(last,.5)),Color("ffbd37")])
		last = p

static func _tower(m:Kit,x:float,z:float,h:float,r:float,flag:String) -> void:
	_pot(m,x,.065,z,r*1.14,r*.88,h-.065,SAND)
	_pot(m,x,h-.1,z,r*.95,r*1.08,.117,TRIM)
	for i in 8:
		var a := TAU*i/8.
		m._box(x+r*.84*sin(a),h+.063,z+r*.84*cos(a),r*.41,.15,r*.41,TRIM)
	m.pad(x,h-.276,z+r*.91,.137,.228,.051,.025,"995732")
	m._part(1,Vector3(x,h-.174,z+r*.91),Vector3(.137,.14,.052),"995732")
	if flag.is_empty(): return
	m.rod(Vector3(x,h,z),Vector3(x,h+.558,z),.022,"9f592f")
	m._part(1,Vector3(x,h+.555,z),Vector3.ONE*.086,"ffbf35")
	_triangle(m,Vector3(x+.177,h+.402,z),Vector3(.23,.361,.048),flag,-PI*.5)

static func castle(stage:int) -> Node3D:
	var m := Kit.new()
	if stage>0:
		m._part(1,Vector3.ZERO,Vector3(2.69,.43,1.96),SAND)
		for i in 18:
			var a := TAU*i/18.
			m._part(1,Vector3(1.198*cos(a),.025,.847*sin(a)),Vector3(.32,.192,.32),TRIM if i%3 else SAND)
	if stage==1:
		m._part(1,Vector3(-.16,.025,0),Vector3(1.87,1.28,1.42),SAND)
		m._part(1,Vector3(-.7,.12,.177),Vector3(.84,.632,.89),TRIM)
	if stage>=2:
		m.pad(0,.379,.084,1.69,.758,.85,.092,SAND)
		m.pad(0,.727,.491,1.67,.089,.145,.034,TRIM)
		for i in range(-2,3): m._box(.247*i,.810,.498,.144,.123,.124,TRIM)
		_tower(m,0,-.257,1.47,.422,CORAL if stage==3 else "")
		for side in [-1.,1.]:
			_tower(m,side*.786,.146,1.,.334,SEA if stage==3 else "")
		if stage==3:
			m._box(0,.211,.517,.41,.28,.068,"874e37")
			m._part(1,Vector3(0,.34,.516),Vector3(.41,.41,.074),"874e37")
			for i in 9:
				var a := (i-4)*PI/8.
				m._part(0,Vector3(.257*sin(a),.342+.257*cos(a),.545),Vector3(.09,.112,.121),TRIM,a)
			for side in [-1.,1.]:
				m._box(side*.257,.239,.545,.112,.223,.121,TRIM)
				var jewel := shell(1 if side>0. else 2)
				jewel.scale = Vector3.ONE*.41
				jewel.position = Vector3(side*.646,.106,.666)
				m.add_child(jewel)
			var star := shell(0)
			star.scale = Vector3.ONE*.48
			star.position = Vector3(-1.114,.056,.56)
			m.add_child(star)
	_bucket(m,0 if stage==0 else 1.13,.664 if stage>=2 else 0.,1.16 if stage==0 else .606)
	m._batch()
	return m

static func picnic() -> Node3D:
	var m := Kit.new()
	m.pad(0,.019,0,5.7,.038,4.,.019,CREAM)
	for i in 16:
		for j in 11:
			m._box((i-7.5)*.34,.04,(j-5)*.34,.34,.008,.34,["ffe5cb","ff9b89","ed514d"][i%2+j%2])
	for side in [-1.,1.]:
		for j in 24: m._box(side*2.88,.02,(j-11.5)*.16,.126,.021,.079,CREAM)
		var x:float = side*1.005
		_pot(m,x,.045,1.44,.117,.154,.31,SEA if side<0. else "ffb334")
		_pot(m,x,.351,1.44,.165,.165,.034,CREAM)
		_pot(m,x,.384,1.44,.129,.129,.004,"ed8943")
		m.rod(Vector3(x,.38,1.44),Vector3(x+side*.078,.56,1.44),.018,CORAL)
		m._part(1,Vector3(x,.218,1.573),Vector3(.106,.106,.026),CREAM)
	m.pad(2.056,.216,1.348,.907,.348,.647,.082,"c47737")
	for i in 3: m.pad(2.056,.128+.108*i,1.348,.938,.061,.676,.03,"ecac59")
	for side in [-1.,1.]: m.pad(2.056+side*.287,.237,1.348,.076,.37,.685,.036,"a45d31")
	m.pad(2.056,.409,1.348,.972,.076,.702,.037,"ffc679")
	m.pad(2.056,.36,1.703,.15,.146,.056,.027,"9a4f2b")
	m._part(1,Vector3(2.056,.36,1.732),Vector3.ONE*.074,"ffd95e")
	for i in 11:
		var a := i*PI/10.
		m._part(1,Vector3(2.056+.248*cos(a),.442+.107*sin(a),1.348),Vector3(.116,.057,.072),"98532d",atan2(.107*cos(a),.248*sin(a)))
	m._part(1,Vector3(-1.92,.095,1.41),Vector3(.923,.133,.794),CREAM)
	for i in 3:
		var x := -2.124+.204*i
		var z := 1.568-.302*(i%2)
		m._part(1,Vector3(x,.274,z),Vector3(.357,.31,.354),CORAL if i==0 else "ffa21b")
		m._part(1,Vector3(x+.046,.433,z),Vector3(.193,.078,.095),"65af56",-.48)
	m._part(1,Vector3(0,.084,1.436),Vector3(1.421,.113,.866),CREAM)
	for side in [-1.,1.]:
		var melon := slice()
		melon.name = "LeftSlice" if side<0 else "RightSlice"
		melon.position = Vector3(side*.305,.31,1.43)
		melon.scale = Vector3.ONE*.855
		melon.rotation.y = side*.28
		m.add_child(melon)
	m._batch()
	return m

static func slice() -> Node3D:
	var m := Kit.new()
	_triangle(m,Vector3.ZERO,Vector3(.65,.416,.145),"197654")
	_triangle(m,Vector3(0,.026,0),Vector3(.57,.364,.149),"c4ee87")
	_triangle(m,Vector3(0,.044,0),Vector3(.508,.328,.154),"ff494c")
	for side in [-1.,1.]:
		for i in range(-2,3):
			m._part(1,Vector3(i*.081,.064-.066*absi(i),side*.077),Vector3(.024,.048,.014),"582b37",-.201*i)
	m._batch()
	return m
