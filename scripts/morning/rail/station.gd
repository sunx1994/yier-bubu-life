extends "res://scripts/morning/transit/kit.gd"
const NAVY := "183f53"
const MINT := "1a9593"
const GOLD := "ffb346"
const RED := "d85a39"
const MILK := "fff2cf"
var shutters := []
var signs := []
var stubs := []

func _planter(x:float,z:float) -> void:
	pad(x,.39,z,2.62,.78,1.1,.13,"b9603c")
	_box(x,.723,z,2.65,.107,1.12,"ffb567")
	for j in 17:
		var p := Vector3(x-1.02+fmod(j*1.279,2.06),.844+.21*sin(j*13.),z+.26*cos(j*1.54))
		_part(1,p,Vector3(.61,.64,.57),"63a34d")
		_part(1,p+Vector3.UP*.31,Vector3.ONE*.27,["ff7745","fff4b7","ffad56"][j%3])

func _clock(center:Vector3,r:float,time:int) -> void:
	for data in [[.01,1.18,NAVY],[.11,1.09,GOLD],[.17,1.,MILK]]:
		rod(center,center+Vector3.BACK*r*data[0],data[1]*r,data[2])
	for i in 12:
		var a := i*TAU/12.
		_part(0,center+Vector3(sin(a)*.83,cos(a)*.83,.192)*r,Vector3(.059,.17,.043)*r,NAVY,a)
	for i in 2:
		var a:float = (time%720)*TAU/720. if i==0 else (time%60)*TAU/60.
		var start := center+Vector3.BACK*.235*r
		rod(start,start+Vector3(sin(a),cos(a),0.)*(.44 if i==0 else .66)*r,.046*r,NAVY)
	rod(center,center+Vector3.BACK*.31*r,.092*r,RED)

func hall(font:Font,time:int) -> void:
	lettering = font
	for j in range(-6,10):
		for i in range(-11,12):
			_box(i*1.46,-.1,j*1.33,1.453,.194,1.323,"f6dcc0" if (i+j)%2 else "ffebd1")
	for x in [-1.76,1.76]:
		_box(x,.008,2.1,.37,.015,12,"e7b360")
		for j in 30: _box(x,.03,j*.39-3.3,.31,.037,.111,"ffca67")
	# Clock pavilion with brick wings, standing seams, timber arches and ticket stalls.
	for side in [-1.,1.]:
		var stub = preload("res://scripts/morning/transit/kit.gd").new()
		add_child(stub)
		stubs.append(stub)
		stub.pad(0,0,0,.658,.372,.036,.017,MILK)
		stub._box(-.209,0,.027,.143,.379,.03,MINT)
		stub._box(.056,.083,.027,.318,.044,.029,NAVY)
		stub.paw(.164,-.081,.029,.221,RED)
		stub._batch()
		var x:float = 8.4*side
		_box(x,2.89,-5.56,10.76,5.86,3.1,"efac70")
		_box(x,5.82,-5.49,11.06,.31,4.35,"9c4b36")
		for i in 7:
			_box(x,6.+i*.19,-3.293-i*.32,11.08,.23,.42,RED if i%2 else "f07948")
		for i in 4:
			var cx:float = side*(4.12+i*2.59)
			_box(cx,2.86,-3.936,.37,5.78,.32,MILK)
			shine(cx+side*1.236,4.39,-3.944,1.92,1.64)
			_box(cx+side*1.236,4.37,-3.762,.125,1.62,.07,MILK)
			_box(cx+side*1.236,4.54,-3.752,1.88,.12,.1,MILK)
		var k:float = side*5.91
		pad(k,1.48,-3.56,4.123,3.1,1.22,.19,MINT)
		shine(k,2.13,-2.92,3.78,1.67)
		_box(k,2.13,-2.76,.087,1.69,.1,MILK)
		pad(k,1.275,-2.61,4.12,.179,1.01,.079,"ac633f")
		for j in 10:
			pad(k-2.07+.46*j,3.32,-3.16,.458,.4,2.16,.128,RED if j%2 else MILK)
		label("售 票 处" if side<0 else "旅 行 商 店",k,.74,-2.926,.4,MILK)
		_planter(side*7.82,-.47)
		for j in 3: _tree(side*(10+j*2),.7+j*1.28,.97+j*.1)
		_box(side*3.39,3.45,-4.41,.91,6.9,2.16,"eb965d")
		_box(side*3.39,3.45,-3.24,.63,6.9,.37,MILK)
		# Paired retracting flaps leave two lanes.
		var gate:float = side*3.425
		pad(gate,.69,-.023,.87,1.41,2.13,.186,NAVY)
		pad(gate,1.42,-.023,.82,.174,2.,.077,MINT)
		pad(gate,1.55,.5,.593,.09,.512,.041,GOLD)
		label("进站",gate,.91,1.074,.252,MILK)
		shutters.append(pad(gate-side*1.781,.98,-.063,2.83,.87,.22,.092,"f49b46"))
	_box(0,4.17,-5.16,6.34,8.33,1.43,"d37846")
	_box(0,2.579,-4.34,5.953,5.22,.29,"295260")
	for i in 7:
		_box(0,8.23+i*.28,-4.91,7.74-i*1.09,.304,3.64,RED if i%2 else "f46d42")
	# Sandstone arch and station name.
	for j in 23:
		var angle := (j+.5)*PI/23.
		_part(0,Vector3(cos(angle)*3.17,3.89+sin(angle)*3.17,-3.849),Vector3(.655,.445,.49),MILK,-angle)
	_clock(Vector3(0,6.97,-3.217),1.051,time)
	pad(0,4.64,-3.15,6.04,1.41,.34,.152,NAVY)
	label("松   果   站",0,4.856,-2.934,.69,MILK)
	label("P I N E C O N E     S T A T I O N",0,4.261,-2.93,.213,GOLD)
	pad(0,.84,.01,.57,1.684,2.16,.184,NAVY)
	pad(0,1.715,.19,.541,.14,1.64,.06,MINT)
	paw(0,1.,1.105,.774,GOLD)
	_batch()

func platform(font:Font) -> void:
	lettering = font
	_box(0,-.62,5.86,115,1.15,11.8,"ae9485")
	for i in range(-21,23):
		for j in 8:
			_box(i*1.96,-.069,j*1.41+.7,1.95,.137,1.401,"ecdcca" if (j+i)%2 else "dfc9b4")
		_box(i*1.96,-1.43,-3.,1.31,.16,6.1,"674e49")
	_box(0,.01,.257,94,.02,.48,"ffb736")
	_box(0,.014,.634,94,.025,.124,MILK)
	for i in range(-80,81): _box(i*.33,.043,.234,.13,.033,.342,"ffe278")
	for z in [-1.3,-4.7]: _box(0,-1.274,z,100,.18,.23,"62717b")
	_box(0,-1.62,-3,112,.3,6.6,"807a76")
	_box(0,-.86,-10,116,1.24,7.5,"ac9688")
	for x in range(-28,32,7):
		_box(x,3.35,-7.83,.29,7.29,.29,NAVY)
		_box(x,7.19,-4.6,.24,.19,7.6,NAVY)
		for j in 2:
			_box(x,6.85,-4.+2.*j,.12,.73,.13,NAVY)
			_box(0,6.64,-4.+2.*j,94,.026,.03,"587181")
		if x%14==0:
			pad(x,3.36,-7.562,5.9,1.76,.28,.12,MILK)
			signs.append(label("松 果 站",x,3.59,-7.373,.66,NAVY))
			_box(x,2.948,-7.36,5.98,.32,.11,MINT)
	for x in [-16.,7.55,17.8]:
		_box(x,3.6,2.52,.379,7.2,.411,MINT)
		_box(x,.41,2.52,.68,.82,.729,NAVY)
		_box(x,6.97,2.52,1.12,.31,.8,NAVY)
		pad(x,3.66,2.79,1.41,2.61,.22,.104,NAVY)
		label("1",x,4.22,2.933,.72,GOLD)
		signs.append(label("松果站",x,3.431,2.934,.342,MILK))
		label("PLATFORM",x,2.81,2.934,.184,AQUA)
		_planter(x+1.36,2.31)
	_box(0,7.31,3.74,76,.36,5.67,"2a716f")
	for i in range(-13,14): _box(i*2.07,7.028,3.74,.17,.3,5.624,"fff2ce")
	_batch()

const AQUA := "8fe3ce"

func gate(f:float) -> void:
	for j in 2:
		var leaf = shutters[j]
		leaf.scale.x = 1.-.987*f
		leaf.position.x = (j*2-1)*(3.048-1.407*leaf.scale.x)
