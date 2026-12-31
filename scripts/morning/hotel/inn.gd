extends "res://scripts/morning/transit/kit.gd"
## Open-air check-in under a striped canvas canopy.
const Coach = preload("res://scripts/morning/rail/coach.gd")
const TEAL := "176168"
const IVORY := "fff0cc"
const GOLD := "ffbe56"
const WOOD := "914c33"

func make(face:Font) -> void:
	lettering = face
	_front()
	_canopy()
	_reception()
	_palm(-5.53,-.56,1.14)
	_palm(5.88,-.38,.91)
	var bag := Coach.suitcase()
	bag.position = Vector3(-3.5,0,.56)
	bag.rotation.y = .21
	add_child(bag)
	_batch()

func _front() -> void:
	_box(0,-.21,1.,24,.34,11,"be8662")
	for i in range(-8,8):
		for j in range(-3,6):
			_box(i*1.52+.76,-.04,j*1.18,1.503,.08,1.164,["ffdfae","fcd7a7","ffe4bc"][(i+j+12)%3])
	for z in [1.8,2.18]: _box(0,.003,z,22,.006,.047,"518e86")
	for i in range(-26,27):
		_part(1,Vector3(i*.4,.004,1.99),Vector3(.15,.007,.15),"c97455")
	# Recess the door and the key wall behind the two street-facing wings.
	_box(0,3.8,-3.72,24,7.6,.46,"efb981")
	_box(0,6.09,-2.94,24,4.3,1.6,"ffe1b1")
	for side in [-1.,1.]:
		_box(8.05*side,2.,-2.94,6.5,4.,1.6,"ffdaa1")
		_box(8.05*side,.39,-2.09,6.5,.78,.18,"eb9268")
		_window(6.65*side,2.14,2.54)
		for i in 2: _window((2.23+4.42*i)*side,6.04,2.36)
	for x in [-4.66,1.24,4.78]:
		_box(x,1.99,-2.77,.36,3.98,1.59,IVORY)
		_box(x,.38,-2.75,.48,.76,1.72,TEAL)
		_box(x,.76,-2.75,.52,.1,1.77,GOLD)
		_box(x,3.62,-2.75,.59,.29,1.81,IVORY)
	for x in [-2.86,-.56]:
		pad(x,1.89,-3.38,2.28,3.78,.24,.11,TEAL)
		_box(x,2.33,-3.24,1.98,2.48,.08,"548785")
		_box(x,.59,-3.24,1.98,.8,.08,"237276")
		_box(x,2.89,-3.18,2.06,.09,.1,TEAL)
		_box(x,2.35,-3.18,.09,2.53,.1,TEAL)
		var grip:float = x+(.89 if x< -2. else -.89)
		rod(Vector3(grip,1.12,-3.07),Vector3(grip,1.91,-3.07),.046,GOLD)
		for y in [1.19,1.84]: _box(grip,y,-3.15,.08,.08,.19,GOLD)

func _window(x:float,y:float,h:float) -> void:
	pad(x,y,-2.09,2.67,h+.3,.25,.12,IVORY)
	_box(x,y,-1.94,2.34,h,.12,TEAL)
	_box(x,y,-1.865,2.16,h-.18,.05,"ffbd64")
	for side in [-1.,1.]:
		_box(x+side*.55,y-.26,-1.83,1.,h-.73,.03,"ffe29e")
		_box(x+side*1.51,y,-2.01,.51,h+.04,.18,TEAL)
		for j in 9: _box(x+side*1.51,y-.94+j*.235,-1.9,.415,.14,.07,"399991")
	_box(x,y,-1.8,.085,h,.12,IVORY)
	_box(x,y+h*.5-.58,-1.8,2.31,.1,.12,IVORY)
	pad(x,y-h*.5-.13,-1.94,2.89,.17,.61,.075,IVORY)

func _canopy() -> void:
	for i in range(-12,13):
		var col := "ef674c" if i%2==0 else IVORY
		pad(i*.626,4.34,-1.28,.629,.124,2.11,.05,col).rotation.x = .39
		_box(i*.626,3.85,-.32,.626,.235,.133,col)
		_part(1,Vector3(i*.626,3.739,-.32),Vector3(.626,.397,.141),col)
	pad(0,4.43,-.17,5.31,1.18,.28,.139,GOLD)
	pad(0,4.43,-.089,5.19,1.062,.23,.11,TEAL)
	label("听海旅店",.55,4.43,.042,.731,IVORY)
	# Fluted scallop relief on the enamel fascia.
	for i in range(-4,5):
		var a := i*.231
		var length := .82-.029*absi(i)
		var mid := Vector3(-1.69,4.054,.073)+Vector3(sin(a),cos(a),0)*length*.5
		_part(1,mid,Vector3(.234,length,.188),GOLD if i%2 else "ffdc88",a)
		_part(1,mid+Vector3.BACK*.083,Vector3(.04,length*.75,.038),IVORY,a)
	_part(1,Vector3(-1.69,4.081,.118),Vector3(.49,.18,.176),GOLD)
	for x in [-2.36,2.36]: _part(1,Vector3(x,4.43,.036),Vector3.ONE*.092,GOLD)

func _reception() -> void:
	pad(3.04,2.48,-3.37,2.78,1.98,.25,.12,WOOD)
	_box(3.04,2.48,-3.21,2.52,1.71,.09,"603d38")
	for j in 2:
		for i in 4:
			var x := 2.116+i*.617
			var y := 2.28+j*.786
			_box(x,y+.125,-3.142,.322,.141,.055,IVORY)
			label(str(301+j*200+i),x,y+.125,-3.103,.113,WOOD)
			_part(1,Vector3(x,y-.012,-3.096),Vector3.ONE*.104,GOLD)
			if j==0 and i==2: continue
			_box(x,y-.21,-3.089,.052,.346,.048,GOLD)
			_box(x+.057,y-.345,-3.089,.119,.065,.049,GOLD)
			_part(1,Vector3(x,y-.112,-3.075),Vector3(.194,.23,.068),"eb7860" if j else "6ac9ba")
	pad(3.42,.603,-1.42,3.73,1.206,1.07,.106,TEAL)
	for i in 20: _box(1.74+i*.176,.62,-.879,.115,.91,.058,"2c8783")
	pad(3.42,.122,-1.42,3.79,.125,1.12,.06,GOLD)
	pad(3.42,1.214,-1.42,3.98,.232,1.319,.104,WOOD)
	pad(3.42,1.345,-1.42,4.02,.117,1.346,.054,"ffc67a")
	pad(3.66,.661,-.829,1.49,.608,.136,.066,TEAL)
	label("前 台",3.66,.661,-.749,.353,IVORY)
	# Brass push bell, guest book and a pen.
	rod(Vector3(3.65,1.4,-1.127),Vector3(3.65,1.493,-1.127),.324,"593f3a")
	_part(1,Vector3(3.65,1.493,-1.127),Vector3(.556,.432,.556),GOLD)
	_box(3.65,1.73,-1.127,.047,.16,.047,WOOD)
	_part(1,Vector3(3.65,1.816,-1.127),Vector3(.163,.066,.163),GOLD)
	pad(2.63,1.45,-1.322,1.092,.098,.719,.048,TEAL)
	for x in [2.38,2.88]: _box(x,1.512,-1.322,.476,.041,.658,IVORY)
	rod(Vector3(2.76,1.565,-1.16),Vector3(3.04,1.565,-1.51),.028,WOOD)

func _palm(x:float,z:float,s:float) -> void:
	rod(Vector3(x,0,z),Vector3(x,.814*s,z),.472*s,"c65a42")
	rod(Vector3(x,.69*s,z),Vector3(x,.831*s,z),.518*s,IVORY)
	for i in range(-4,5):
		var a := i*.315
		var size := (2.12-.191*absi(i)+.18*cos(i*7.45))*s
		var base := Vector3(x,.78*s,z+.28*s*sin(3.85*i))
		var mid := base+Vector3(sin(a),cos(a),0)*size*.466
		_part(1,mid,Vector3(.444*s,size,.223*s),["228269","68ab57","359a73"][(i+6)%3],a)
		_part(1,mid+Vector3.BACK*.105*s,Vector3(.031*s,size*.85,.031*s),"a0c957",a)
