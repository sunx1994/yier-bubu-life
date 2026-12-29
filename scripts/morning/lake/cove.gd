extends "res://scripts/morning/park/bank.gd"
## The park seen from the water. The dock, flower beds and islands are static.
var boat := Node3D.new()

func _landscape(river:MeshInstance3D) -> void:
	river.position.y = 0.
	water.shader = preload("res://scripts/morning/lake/water.gdshader")
	_horizon()
	for i in range(-9,10):
		_part(1,Vector3(i*6.2,-1.38,-31.),Vector3(10,4.7,7.5),"7eb887")
	for x in [-3.5,0.,3.5,7.]:
		_part(1,Vector3(x,.1,-12.8),Vector3(.46,.55,.46),"ff7637")
		_box(x,.214,-12.8,.44,.086,.44,"fff8db")
	_weather(Vector3(0,0,-9))
	add_child(boat)
	for s in [-1.,1.]:
		for j in 6:
			var x:float = s*(9.2+j*3.5)
			var z := -21.+sin(j*1.9)*3.
			_part(1,Vector3(x,-1.04,z),Vector3(10,3.2,9),"7bb681")
			_bloom(x,z,.82+j*.07,j%3==0)
			_bloom(x+s*1.8,z+1.7,.49,j%3==1)
		for j in 14:
			var x:float = s*(9.4+sin(j*2.7)*1.5)
			var z:float = 4.-j*1.42
			if s<0 and z>-3.: continue
			_lotus(x,z,.7+.26*cos(j*4.2))
	for x in [-5.8,6.6]: _lotus(x,3.6,.94)
	_pier()
	_lighthouse(6.,-17.8)

func _lotus(x:float,z:float,s:float) -> void:
	for i in 5:
		var a := 2.4*i
		_part(1,Vector3(x+cos(a)*s,.015,z+sin(a)*s),Vector3(1.15,.065,1.)*s,"439870" if i%2 else "7fc765")
	_part(1,Vector3(x,.035,z),Vector3(1.52,.105,1.43)*s,"388b72")
	for i in 8:
		var a := i*PI*.25
		_part(1,Vector3(x+cos(a)*.21*s,.175*s,z+sin(a)*.21*s),Vector3(.28,.37,.24)*s,"ff99af" if i%2 else "ffccca",cos(a)*.82)
	_part(1,Vector3(x,.32*s,z),Vector3.ONE*.23*s,"ffbe42")

func _pier() -> void:
	for i in 20:
		_box(-6.8,.38,-2.+i*.44,2.32,.18,.42,"d49761" if i%3 else "ecb881")
	for x in [-7.78,-5.82]:
		for z in [-1.9,.73,3.36,6.]:
			_box(x,.31,z,.28,1.65,.28,"93543a")
			_box(x,1.12,z,.31,.17,.31,"fff1ca")
			_part(1,Vector3(x,1.35,z),Vector3.ONE*.38,"ffbb51")
	for i in 4: _lotus(-6.-i*.82,-3.4,.58)

func _lighthouse(x:float,z:float) -> void:
	_part(1,Vector3(x,-.8,z),Vector3(5.6,2.9,4.9),"88af85")
	for i in 12:
		var a := i*2.4
		_part(1,Vector3(x+cos(a)*2.3,.06,z+sin(a)*1.9),Vector3(1.05,.95,.98),"819aa0" if i%2 else "aec0bc")
	for i in 16:
		var w := 1.7-i*.038
		_box(x,.59+i*.236,z,w,.25,w,"ed664b" if i/4%2 else "fff8db")
	_box(x,4.37,z,1.94,.19,1.94,"234c58")
	_box(x,4.91,z,1.07,.95,1.07,"ffe397")
	for i in 6:
		var w := 1.75-i*.28
		_box(x,5.45+i*.145,z,w,.163,w,"dc5941")
	_box(x,1.05,z+.86,.59,1.04,.06,"196276")
	_box(x,2.89,z+.72,.39,.46,.06,"214e61")
	_box(x,6.53,z,.08,.94,.08,"794436")
	_box(x+.46,6.79,z,.91,.44,.06,"ffba30")
