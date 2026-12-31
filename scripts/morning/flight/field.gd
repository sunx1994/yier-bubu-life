extends "res://scripts/morning/transit/kit.gd"
## The runway is stationary. Both cameras and the jet travel through this set.
const INK := "155268"
const MILK := "fff6e2"
const HONEY := "ffc256"
const MINT := "1daba5"

func make(face:Font) -> void:
	lettering = face
	_box(0,-1.4,0,325,2.68,101,"a4c572")
	_box(0,-.057,0,307,.11,17.6,"626d80")
	_box(0,-.047,-22,307,.1,9,"84949b")
	for i in range(-14,15):
		var x := 10.*i
		_box(x,.016,0,4.42,.025,.25,MILK)
		for side in [-1.,1.]:
			_box(x,.012,side*7.92,10.,.02,.162,MILK)
			_box(x,.083,side*8.53,.138,.176,.138,INK)
			_part(1,Vector3(x,.224,side*8.53),Vector3(.248,.155,.248),HONEY)
		_box(x,.018,-22,10.,.02,.12,HONEY)
		if i%4==0:
			_box(x,.36,-12.4,2.17,.72,.18,INK)
			_box(x-.47,.36,-12.29,1.14,.59,.048,HONEY)
			label("A"+str(abs(i)+1),x-.47,.36,-12.22,.36,INK)
		if abs(i)<13 and abs(i)>5 and i%2==0:
			_box(x,.008,-33,2.18,.021,10.,MILK)
	for s in [-1.,1.]:
		for j in range(-6,7):
			if j: _box(141*s,.031,j*1.11,9,.02,.57,MILK)
		for i in 6:
			_box(s*123,.027,(i-2.5)*1.98,5.,.02,.83,MILK)
	for i in 3:
		_box(-87+i*95,-.045,-32,13,.1,49,"8f999d")
		_box(-87+i*95,.021,-29,.13,.02,41,HONEY)
	for i in 35:
		var x := i*9.3-159.
		_part(1,Vector3(x,-3,-65.-4.*cos(i)),Vector3(25,12+sin(i*3.7)*8,24),"56ad9f" if i%2 else "669ca8")
		if i%3: _tree(x,-44.,.83+.2*sin(i*1.71))
	for j in [-103.,-32.,46.,106.]:
		_building(j,-42)
	_tower(11,-35)
	_tower(-128,-38)
	_batch()

func _tower(x:float,z:float) -> void:
	_box(x,5.53,z,2.64,11.,2.65,"fff1d5")
	_box(x,5.5,z+1.339,.58,11.,.2,"378b9f")
	for i in 6: _box(x,10.4+.21*i,z,2.85+i*.54,.238,2.85+i*.54,INK)
	pad(x,12.4,z,5.59,1.86,5.59,.3,"40788e")
	for j in 5: _box(x-2.5+j*1.25,12.4,z+2.8,.089,1.8,.12,INK)
	pad(x,13.52,z,6,.427,6,.19,MILK)
	_box(x,14.5,z,.185,3.9,.18,INK)
	_part(1,Vector3(x,16.53,z),Vector3.ONE*.421,"ff5f36")
	for i in 5: _box(x+1.47,14.+i*.45,z,.12,.46,.13,"ef5937" if i%2 else MILK)

func _building(x:float,z:float) -> void:
	_box(x,3,z,41,6,9,"468ca2")
	for i in 20:
		var dx := x+i*2.-19.
		_box(dx,3,z+4.5,.155,6.1,.22,MILK)
		if i%3==0: _box(dx+.88,3.32,z+4.5,1.55,5.08,.069,"70b7c6")
	for y in [1.,3.,5.]: _box(x,y,z+4.53,41,.117,.122,INK)
	_box(x,6.06,z,42.,.53,11.58,MILK)
	_box(x,5.78,z+5.67,42.,.22,.38,MINT)
	for s in [-1.,1.]:
		_box(x+12*s,2.3,z+7,2.6,1.96,7.,MILK)
		_box(x+12*s,1.05,z+10,.64,2.,.64,INK)
		_box(x+12*s,2.41,z+10.56,2.7,1.79,.53,INK)
		_box(x+6*s,6.56,z,.66,1.,.61,INK)

func stairs(face:Font) -> void:
	lettering = face
	_box(0,-.1,6,78,.191,54,"a1acb4")
	for i in range(-5,6):
		_box(7*i,.002,5,.04,.006,50,"79858c")
		_box(0,.002,6*i,76,.006,.045,"79858c")
	for s in [-1.,1.]:
		_box(-12.6+s*2.26,.013,13,.145,.018,18.,HONEY)
		for i in 4:
			var p := Vector3(-12.6+s*(2.5+i*.46),.055,6.+i*2.8)
			_part(0,p,Vector3(.46,.1,.46),"a93627")
			for j in 6: _part(0,p+Vector3.UP*(.105+j*.11),Vector3(.32-j*.036,.114,.32-j*.036),MILK if j==3 else "f45533")
	# Precast landing y=3.255. Rails never cross the opening.
	var x := -12.6
	_box(x,3.134,4.33,3.39,.242,2.17,MILK)
	for i in 15:
		var z := 5.68+i*.56
		var h := (15-i)*.217
		_box(x,h-.11,z,3.39,.22,.56,"e8e1d5")
		_box(x,h-.015,z+.243,3.36,.032,.069,HONEY)
	for s in [-1.,1.]:
		var dx:float = x+1.68*s
		rod(Vector3(dx,4.15,3.45),Vector3(dx,4.15,5.46),.075,MINT)
		rod(Vector3(dx,4.15,5.46),Vector3(dx,.95,13.77),.08,MINT)
		rod(Vector3(dx,2.98,5.46),Vector3(dx,.22,12.68),.18,INK)
		for i in 9: _box(dx,3.44-i*.386,5.5+i,.101,1.37,.098,MILK)
		for z in [4.49,8.39]:
			_box(dx,1.56 if z<6 else .73,z,.18,3.11 if z<6 else 1.43,.18,INK)
			_part(1,Vector3(dx,.303,z),Vector3(.4,.64,.64),"384158")
	pad(-18.,1.483,11.,2.593,3.04,.34,.13,INK)
	label("A3",-18.,2.168,11.19,1.05,HONEY)
	label("登 机 口",-18.,1.26,11.19,.39,MILK)
	label("GATE",-18.,.72,11.19,.32,"8ae4df")
	for i in 4:
		_box(18,1.23,-3+i*2.,.2,2.56,.2,MILK)
	_box(18,2.2,0,.26,.29,6.,HONEY)
	_batch()
