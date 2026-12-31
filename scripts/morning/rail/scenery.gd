extends "res://scripts/morning/transit/kit.gd"
const Kit = preload("res://scripts/morning/transit/kit.gd")
const TEAL := "197c86"
const INK := "21516a"
const WHITE := "fff5d9"
const RED := "ee6139"
var rotor: Node3D
var birds := []
var boats := []

func _house(x:float,z:float,w:float,h:float,tint:String,roof:String) -> void:
	_box(x,h*.5-.52,z,w,h+1.,w,tint)
	for j in 6: _box(x,h+.14+j*.23,z,w*1.12-j*w*.15,.25,w*1.12,roof)
	for side in [-1.,1.]:
		_box(x+side*w*.255,h-.99,z+w*.51,.88,1.24,.14,INK)
		_box(x+side*w*.255,h-.99,z+w*.54,.07,1.24,.08,WHITE)
		_box(x+side*w*.255,h-1.67,z+w*.54,1.08,.14,.17,WHITE)
		_box(x+side*w*.255,1.15,z+w*.525,1.1,1.8,.12,TEAL)
	_box(x+w*.24,h+1.16,z-.52,.51,1.43,.62,"ba6241")

func land() -> void:
	_box(18,-.86,-21.,180,1.67,36.1,"9ece63")
	for i in range(-11,21):
		var x:float = i*6.
		_part(1,Vector3(x,-1.3,-38+sin(i*2.)*4.),Vector3(20.,14.+6.*cos(i*2.),14.),"78b6ac" if i%2 else "88c593")
		if i<4:
			var h := 7.7+4.7*sin(i*5.75)+2.*cos(i*4.)
			_box(x,h*.5,-21.,5.77,h,5.42,["efc78f","87b6c4","ffdb96","ffab82"][(i+12)%4])
			_box(x,h,-21.,5.9,.34,5.77,WHITE)
			for k in 3:
				for j in int(h/1.86): _box(x-1.64+k*1.64,h-1.38-j*1.86,-18.22,.98,1.18,.19,"52859e")
			_tree(x,-12.,.76+.28*sin(i*3.1))
		elif i<18:
			_box(x,.036,-11.,5.95,.065,10.82,"e6d84a" if i%3 else "93b547")
			_tree(x,-24.,1.05)
			if i%4==1: _house(x,-18,4.48,2.84,WHITE,"cc5b32")
		for j in 6:
			_part(1,Vector3(x+j,.21+.32*sin(x+j),-5.76),Vector3(1.37,1.24,1.31),"549746")
			_part(1,Vector3(x+j,.97+.32*sin(x+j),-5.64),Vector3.ONE*.43,"ffb43f" if j%2 else "fffacc")
		_box(x,.64,-4.49,.126,1.6,.133,WHITE)
	_box(18,1.16,-4.49,174,.125,.145,WHITE)
	var hub := Vector3(51.,4.72,-14.1)
	_box(51,2.19,-15.6,2.75,4.38,2.74,WHITE)
	for j in 8: _box(51,4.23+.217*j,-15.6,3.16-.39*j,.24,3.16-.39*j,RED)
	rotor = Kit.new()
	add_child(rotor)
	rotor.position = hub+Vector3.BACK*.34
	for i in 4:
		var a := PI*.5*i
		rotor._part(0,Vector3(sin(a),cos(a),0.)*1.71,Vector3(.49,3.27,.124),WHITE,a)
		rotor._part(0,Vector3(sin(a),cos(a),.035)*3.,Vector3(.506,.56,.135),RED,a)
	rotor.rod(Vector3.ZERO,Vector3.BACK*.22,.32,"bf6d36")
	rotor._batch()
	for i in 9:
		var x := 77.+i*3.75
		_box(x,2.61,-4.02,3.77,13.,.42,"20344b")
		_box(x,2.61,-3.739,.176,13.,.14,"416177")
		_box(x,3.71,-3.747,2.66,.17,.13,"fff1a9")
		_box(x,1.4,-3.749,3.78,.141,.135,"dc9949")
	_batch()

func sea() -> void:
	for i in range(-8,17):
		var x:float = i*7.
		_part(1,Vector3(x,-1.62,-55.+3.*cos(i*.9)),Vector3(19.,9.+6.*cos(i*.66),14.),"75acb2" if i%2 else "81bcb4")
		if i<1 or i>8:
			_house(x,-39.,5.1,4.+2.*cos(i*3.),["ffbc86","fff1ca","91c2bc"][(i+9)%3],RED if i%2 else TEAL)
			_tree(x+2.,-34.,.88)
			_box(x,-.918,-39.,7.2,1.41,14.3,"b5a984")
	# Painted masonry lighthouse at the mouth of the bay.
	var tower := Kit.new()
	add_child(tower)
	tower.scale = Vector3(.68,.584,.68)
	tower.position = Vector3(9.22,0,-6.35)
	var x := 0.
	tower._part(1,Vector3(x,-1.1,-15),Vector3(9.,2.39,7.),"8d9f93")
	for i in 5:
		var h := i*1.59
		tower.rod(Vector3(x,h,-15),Vector3(x,h+1.61,-15),1.66-i*.128,WHITE if i%2==0 else RED)
		if i%2==0: tower._box(x,h+.88,-13.39-i*.125,.41,.69,.1,INK)
	for row in [[7.92,8.29,1.72,INK],[8.29,9.67,1.01,"ffda71"],[9.67,9.89,1.51,RED],[9.89,10.23,1.14,RED],[10.23,10.61,.72,RED]]:
		tower.rod(Vector3(x,row[0],-15),Vector3(x,row[1],-15),row[2],row[3])
	for i in 8:
		var p := Vector3(x+cos(i*PI*.25),8.29,-15.+sin(i*PI*.25))
		tower._box(p.x,p.y+.68,p.z,.098,1.39,.089,INK)
	tower.rod(Vector3(x,10.46,-15),Vector3(x,11.84,-15),.064,INK)
	tower._box(x+.51,11.53,-15.,1.05,.53,.078,RED)
	tower._batch()
	for i in 8:
		var boat = Kit.new()
		boats.append(boat)
		add_child(boat)
		boat.position = Vector3(-10.+i*7.6,-.91,-11.-(i%3)*6.39)
		boat._part(1,Vector3.ZERO,Vector3(4.,1.02,1.52),[TEAL,RED,"ffb334"][i%3])
		boat._box(0,.33,0,3.47,.17,1.18,WHITE)
		boat._box(0,2.26,0,.077,4.38,.077,INK)
		for j in 16:
			var w := 1.94-j*.116
			boat._box(-w*.5-.085,.79+j*.219,0,w,.226,.072,WHITE)
			boat._box(w*.326+.087,.79+j*.191,0,w*.64,.2,.067,["fd9949","5dccce",RED][i%3])
		boat._batch()
	for i in 8:
		var bird := Kit.new()
		birds.append(bird)
		add_child(bird)
		for s in [-1.,1.]:
			bird._part(0,Vector3(s*.29,.127,0.),Vector3(.69,.115,.2),WHITE,-s*.423)
			bird._part(0,Vector3(s*.738,.204,0.),Vector3(.33,.1,.164),INK,s*.316)
		bird._part(1,Vector3.ZERO,Vector3(.29,.23,.43),WHITE)
		bird._batch()
	_batch()

func drift(time:float) -> void:
	for i in birds.size():
		birds[i].position = Vector3(-19.+fposmod(51.+i*16.6+time*1.57,86.),4.54+2.18*cos(i*7.564+time*.643),-12.-i)
		birds[i].rotation.z = sin(time*2.6+i)*.24
	for i in boats.size():
		boats[i].rotation.z = .064*sin(time*1.4+i)
		boats[i].position.y = -.901+.074*cos(time*1.63+i)

func quay(font:Font) -> void:
	lettering = font
	for i in range(-12,20):
		_box(i*.649,-.18,1.38,.643,.36,8.82,"f2bd83" if i%2 else "efae76")
		_box(i*.649,.008,-2.16,.046,.025,.048,"ac6b41")
		_box(i*.649,.008,3.624,.046,.025,.048,"ac6b41")
	for i in range(-4,8):
		_box(i*1.86,.57,-2.846,.156,1.17,.16,WHITE)
		_part(1,Vector3(i*1.86,1.22,-2.846),Vector3.ONE*.244,"fab349")
	for y in [.33,1.06]: _box(2.41,y,-2.846,21.,.124,.14,WHITE)
	for j in 6: _house(-9.61-j*3.97,-8.-j*2.7,6.,5.38+sin(j*2.3),WHITE if j%2 else "ffc976",RED)
	_box(-18,-.56,-17,23.,1.06,27.78,"a69886")
	for j in 10:
		_tree(-6.31-j*2.37,-5.74-j*2.6,1.33)
		_tree(-9.12-j*2.37,-4.78-j*1.6,1.23)
	for x in [-4.88,-2.33]:
		_box(x,1.987,-2.27,.151,3.975,.155,INK)
	pad(-3.605,3.286,-2.27,3.58,2.22,.21,.101,WHITE)
	pad(-3.605,3.286,-2.144,3.38,2.02,.095,.045,TEAL)
	label("晴 海 市",-3.605,3.63,-2.066,.657,WHITE)
	label("S U N N Y    B A Y",-3.605,3.08,-2.066,.241,"fff7be")
	label("← 车站      海港 →",-3.605,2.666,-2.066,.26,WHITE)
	for x in [-4.57,3.97,10.]:
		pad(x,.348,-1.55,2.59,.696,1.04,.127,"bb653e")
		for i in 16:
			var p := Vector3(x-1.05+fmod(i*1.218,2.11),.847+.174*sin(i*4.2),-1.55+.24*cos(i*1.54))
			_part(1,p,Vector3(.55,.56,.536),"439852")
			_part(1,p+Vector3.UP*.245,Vector3.ONE*.28,["ff7352","ffbf3d","fff6d9"][i%3])
	_batch()
