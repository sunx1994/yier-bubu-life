extends "res://scripts/morning/transit/kit.gd"
## Fixed scenery only. The beach and the floating dock join the planks at z = -4.2.
const CREAM := "fff3d6"
const DAWN := "ffc34a"
const CORAL := "f04f43"
const MINT := "32bba7"
const BLUE := "167585"
const INK := "20495d"
const WOOD := "a56340"
const PLANKS := ["efb674","f6c68b","f3bb80","edb379","f5bf7d"]

func make(face:Font) -> void:
	lettering = face
	_boardwalk()
	_cove()
	_ice_shop(-14.)
	_dock()
	_lighthouse(14.)
	_batch()

func _beam(a:Vector3,b:Vector3,w:float,col:String) -> void:
	var axis := Basis(Quaternion(Vector3.UP,(b-a).normalized()))
	var size := Vector3(w,a.distance_to(b)+w*.32,w)
	batches[0].append([Transform3D(axis.scaled_local(size),a.lerp(b,.5)),Color(col)])

func _taper(x:float,y:float,z:float,r:float,top:float,h:float,col:String) -> void:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = 32
	mesh.bottom_radius = r
	mesh.top_radius = top
	mesh.height = h
	surface(mesh,Vector3(x,y+h*.5,z),col)

func _boardwalk() -> void:
	_box(0,-.28,0,46,.35,8.4,WOOD)
	# Three boards per row, with the joints staggered across the walkway.
	for i in 72:
		var x := (i-35.5)*46./72.
		var z := -4.2
		for j in 3:
			var end_z := 4.2 if j==2 else -1.4+2.8*j+((i*7)%5-2)*.31
			_box(x,-.077,(z+end_z)*.5,46./72.-.012,.154,end_z-z-.013,PLANKS[(i*i+j*3+i*j)%5])
			z = end_z
		for side in [-1.,1.]:
			_box(x,.003,side*3.92,.048,.008,.048,"b2784d")
	for side in [-1.,1.]:
		_box(0,-.16,side*4.2,46,.31,.09,"c27b4b")
		_box(0,.023,side*4.11,46,.047,.17,"ffdda6")
		for i in 12:
			var x := (i-5.5)*4.
			_box(x,-.41,side*4.19,.36,1.13,.36,WOOD)
			_box(x,.145,side*4.19,.39,.105,.39,CREAM)
		_railing(side*3.,side*10.1)
		_railing(side*18.,side*22.9)
		_flowers(side*6.56,-3.78)
		_flowers(side*17.65,-3.76)

func _railing(a:float,b:float) -> void:
	var last := Vector3(a,.78,-4.04)
	for i in 4:
		var x := lerpf(a,b,i/3.)
		_box(x,.33,-4.04,.234,1.27,.234,WOOD)
		_box(x,.888,-4.04,.255,.13,.255,CREAM)
		_box(x,1.,-4.04,.27,.094,.27,BLUE)
		if i==0: continue
		var start := last
		for j in range(1,7):
			var p := start.lerp(Vector3(x,.78,-4.04),j/6.)
			p.y -= .27*sin(PI*j/6.)
			_beam(last,p,.071,"ffe2a7")
			last = p

func _flowers(x:float,z:float) -> void:
	pad(x,.248,z,1.66,.496,.72,.08,"cd6343")
	_box(x,.45,z,1.71,.11,.77,"ff9660")
	for i in 8:
		var p := Vector3(x-.7+.2*i,.614+.071*sin(i*7.6),z+.139*cos(i*4.))
		_part(1,p,Vector3(.36,.53,.34),"40a474" if i%2 else "7abc4d",sin(i*5.)*.82)
		_part(1,p+Vector3(0,.179,.09),Vector3.ONE*.223,[CREAM,"fb6384",DAWN][i%3])
		_part(1,p+Vector3(0,.2,.19),Vector3.ONE*.081,DAWN)

func _cove() -> void:
	for side in [-1.,1.]:
		var x:float = side*15.
		_part(1,Vector3(x,-.86,-7.2),Vector3(15.8,1.63,10.6),"ffdc95")
		for i in 22:
			var a := TAU*i/22.
			var p := Vector3(x+7.1*cos(a),-.49,-7.2+4.91*sin(a))
			if p.z> -4.55: continue
			_part(1,p,Vector3(2.39,.85+.42*sin(i*5.),1.8),["8498a0","b1b1aa","ffd994"][i%3],.23*cos(i))
			if i%3==0: _part(1,p+Vector3.UP*.38,Vector3(1.8,.93,1.43),"66ad69")
		for i in 8:
			_part(1,Vector3(side*(9.+4.6*i),-.87,-34.+sin(i*5.)*4.),
				Vector3(12.,5.7+4.26*sin(i*7.34),9.5),"80c6ba" if i%2 else "a6d6c0")
	_palm(-19.,-6.6,1.11,.69)
	_palm(-10.1,-7.75,.76,-.47)
	_palm(10.06,-7.5,.88,.63)
	_palm(18.05,-6.12,1.08,-.45)
	_sailboat(-7.45,-16.7,DAWN)
	_sailboat(6.8,-23.,CORAL)

func _palm(x:float,z:float,s:float,lean:float) -> void:
	var crown := Vector3(x,-.23,z)
	for i in 8:
		var tip := crown+Vector3(lean*(7.-i)*.041,.535*s,0)
		_beam(crown,tip,(.418-.018*i)*s,"c17c47" if i%2 else "d18e51")
		crown = tip
	for i in 10:
		var axis := Basis(Vector3.UP,i*2.4)
		var tint:String = ["2b9867","82c950","3bb978","72b948"][i%4]
		var lift := .45 if i%2 else .02
		for j in 2:
			var p := Vector3(.66+j*.98,lift+.21-j*.41,0)*s
			var shape := axis*Basis(Vector3.BACK,lift+.28 if j==0 else -.78+lift*.42)
			var size := Vector3(1.72,.29,.82-.19*j)*s
			batches[1].append([Transform3D(shape.scaled_local(size),crown+axis*p),Color(tint)])
	for i in 3:
		_part(1,crown+Vector3(.253*(i-1),-.289+.129*cos(i*3.),.27)*s,Vector3.ONE*.459*s,"aa6035")

func _sailboat(x:float,z:float,col:String) -> void:
	_part(1,Vector3(x,-.53,z),Vector3(3.72,.94,1.51),BLUE)
	_part(1,Vector3(x,-.23,z),Vector3(3.84,.48,1.56),CREAM)
	_box(x,1.42,z,.081,3.19,.081,WOOD)
	for side in [-1.,1.]:
		var sail := PrismMesh.new()
		sail.size = Vector3(1.36,2.12+side*.36,.129)
		sail.left_to_right = 0. if side>0 else 1.
		surface(sail,Vector3(x+side*.785,1.31+side*.18,z),CREAM if side>0 else col)
	_box(x+.297,2.99,z,.59,.247,.062,col)

func _ice_shop(x:float) -> void:
	# Recessed serving window, pastel boards and a folding striped canopy.
	pad(x,1.48,-6.19,5.75,3.26,3.41,.18,"6ed8c3")
	pad(x,1.82,-4.45,5.17,2.08,.28,.134,CREAM)
	shine(x,1.82,-4.29,4.88,1.81)
	for i in 17:
		_box(x+(i-8)*.329,.541,-4.295,.312,1.11,.53,MINT if i%2 else "54cbb5")
	pad(x,1.115,-4.21,5.95,.219,1.16,.097,CREAM)
	pad(x,3.13,-6.18,6.14,.31,3.77,.145,WOOD)
	for side in [-1.,1.]:
		_box(x+side*2.694,1.54,-4.18,.202,3.02,.207,CREAM)
		_box(x+side*1.56,1.83,-4.182,.093,1.49,.088,"ebae72")
		paw(x+side*1.87,.531,-4.018,1.02,CREAM)
	for i in 11:
		var sx := x+(i-5)*.56
		var tint := "ff8134" if i%2==0 else CREAM
		var roof := Basis(Vector3.RIGHT,.317).scaled_local(Vector3(.56,.118,1.62))
		batches[0].append([Transform3D(roof,Vector3(sx,2.896,-3.969)),Color(tint)])
		_box(sx,2.552,-3.21,.56,.22,.132,tint)
		_part(1,Vector3(sx,2.446,-3.21),Vector3(.56,.395,.143),tint)
	for i in 5:
		var sx := x-.93+i*.47
		_box(sx,1.324,-3.917,.439,.19,.446,CREAM)
		_part(1,Vector3(sx,1.435,-3.92),Vector3(.414,.343,.411),
			["ff8a97","ffcb5b","86d89f","d58c6d","ceb4ef"][i])
	for i in 4:
		_taper(x+2.,1.22+i*.1,-3.98,.126,.19,.259,"ffac3e" if i%2 else CREAM)
	pad(x,3.699,-4.995,4.24,1.098,.429,.21,"dc6637")
	pad(x,3.704,-4.77,4.096,.957,.16,.078,CREAM)
	label("云 朵 冰 铺",x+.29,3.709,-4.666,.547,"a2462c")
	_taper(x-1.54,3.232,-4.464,.053,.369,.927,"eea138")
	_taper(x-1.54,4.004,-4.464,.376,.394,.134,"ffc064")
	for i in 3:
		_part(1,Vector3(x-1.54+(i-1)*.274,4.239+.358*(i%2),-4.464),Vector3.ONE*.703,
			["7de5c9","ff8c9e","ffdf93"][i])
	_part(1,Vector3(x-1.44,4.978,-4.464),Vector3.ONE*.231,CORAL)

func _lifebuoy(x:float,y:float,z:float,r:float) -> void:
	for i in 32:
		var a := TAU*i/32.
		var p := Vector3(x+sin(a)*r,y+cos(a)*r,z)
		_part(0,p,Vector3(.227,.479,.419)*r,CORAL if (i+2)%8<4 else CREAM,a)

func _dock() -> void:
	var flag := PrismMesh.new()
	flag.size = Vector3(.52,.567,.058)
	_box(0,-.246,-7.56,3.65,.259,6.72,WOOD)
	for i in 14:
		_box(0,-.08,-4.44-i*.48,3.78,.16,.46,PLANKS[i%5])
	for side in [-1.,1.]:
		for i in 3:
			_box(side*1.845,-.094,-6.28-2.23*i,.238,1.35,.238,BLUE)
			_box(side*1.845,.597,-6.28-2.23*i,.287,.127,.287,CREAM)
		var x:float = side*2.14
		_box(x,1.6,-4.17,.267,3.99,.293,BLUE)
		_box(x,.51,-4.17,.371,1.03,.401,INK)
		_box(x,1.046,-4.17,.395,.123,.426,DAWN)
		_box(x,3.666,-4.17,.46,.175,.493,CREAM)
		_part(1,Vector3(x,3.939,-4.17),Vector3.ONE*.475,DAWN)
		_lifebuoy(x,1.547,-3.94,.484)
		var last := Vector3(x,3.598,-4.17)
		for i in 7:
			var p := Vector3(x+side*.768*(i+1),3.6-.24*(i+1)-.418*sin((i+1)*PI/7.),-4.17)
			_beam(last,p,.038,CREAM)
			var node := surface(flag,last.lerp(p,.5)+Vector3.DOWN*.262,[DAWN,CORAL,CREAM,MINT][i%4])
			node.rotation.z = PI+atan((p.y-last.y)/(.768*side))
			last = p
		_box(last.x,.83,-4.17,.103,2.356,.108,BLUE)
		_part(1,last,Vector3.ONE*.212,DAWN)
	pad(0,3.191,-4.17,4.965,1.011,.506,.239,INK)
	pad(0,3.204,-3.909,4.761,.812,.14,.064,BLUE)
	label("玻 璃 船 码 头",0,3.215,-3.812,.507,CREAM)
	for side in [-1.,1.]: paw(side*1.917,3.158,-3.824,.72,DAWN)

func _lighthouse(x:float) -> void:
	var z := -6.51
	_taper(x,-.352,z,2.185,2.156,.561,INK)
	_taper(x,.209,z,2.189,2.022,.194,"fac785")
	for i in 5:
		_taper(x,.403+i*.752,z,1.74-.109*i,1.74-.109*(i+1),.752,CREAM if i%2==0 else CORAL)
	# A round blue door, brass knob and heart-shaped porthole.
	for i in 2:
		var w := 1.37-.251*i
		var tint := WOOD if i==0 else BLUE
		_box(x,.968,z+1.65+.061*i,w,1.168,.266,tint)
		_part(1,Vector3(x,1.546,z+1.65+.061*i),Vector3(w,w,.318),tint)
	_part(1,Vector3(x+.337,1.014,z+1.874),Vector3.ONE*.14,DAWN)
	paw(x,1.473,z+1.882,.979,CREAM)
	for side in [-1.,1.]:
		for i in 2:
			var s := 1.-i*.265
			_part(1,Vector3(x+side*.223*s,2.989,z+1.427+i*.091),Vector3(.727*s,1.15*s,.194),DAWN if i==0 else INK,side*.706)
		for j in 6:
			var pos := Vector3(x+side*(1.774+j*.45),.147+.09*sin(j*8.),-5.76-.174*j)
			_part(1,pos,Vector3(.95,1.13,.96),"69b858" if j%2 else "349769")
			_part(1,pos+Vector3(0,.364,.32),Vector3.ONE*.245,CORAL if j%2 else CREAM)
	_taper(x,4.163,z,1.226,1.67,.233,BLUE)
	_taper(x,4.396,z,1.694,1.694,.123,INK)
	_taper(x,4.519,z,.894,.893,1.037,"ffdc74")
	for i in 16:
		var a := i*TAU/16.
		var d := Vector3(sin(a),0,cos(a))
		var p := Vector3(x,4.99,z)+d*1.562
		_beam(p,p+Vector3.DOWN*.456,.056,CREAM)
		_beam(p,Vector3(x,4.99,z)+Vector3(sin(a+TAU/16.),0,cos(a+TAU/16.))*1.562,.081,INK)
		if i%2==1: _box(x+d.x*.883,5.04,z+d.z*.883,.105,1.046,.108,INK)
	_taper(x,5.556,z,1.169,1.169,.143,INK)
	_taper(x,5.699,z,1.241,.173,.565,CORAL)
	_box(x,6.319,z,.094,.217,.095,INK)
	for side in [-1.,1.]:
		_part(1,Vector3(x+side*.111,6.515,z),Vector3(.307,.486,.261),CORAL,side*.684)
	_box(x+2.94,.586,-4.123,.181,1.429,.195,WOOD)
	pad(x+2.94,1.261,-4.123,2.63,.713,.229,.109,BLUE)
	label("爱心岛灯塔",x+2.94,1.268,-3.987,.377,CREAM)
