extends "res://scripts/morning/roastery/room.gd"
## Dining nook. Borrow the same lighting, turned china and bevels as the coffee shop.
var party
var candles:Node3D
var seat_x := []
const LINEN := "fff8e6"
const CHERRY := "dc414d"

func _shell() -> void:
	for j in 22:
		for i in range(-3,4):
			_box(i*2.65+1.32*(j%2),-.038,-4.6+j*.55,2.63,.076,.54,["e8ad75","eeb881","f6c68e"][(i+j+3)%3])
	_box(0,2.35,-4.65,19,5.5,.2,"ffe7c1")
	_box(0,.63,-4.51,19,1.26,.16,"90c0aa")
	_box(0,1.26,-4.43,19,.1,.12,LINEN)
	for i in range(-15,16): _box(i*.6,.63,-4.42,.052,1.26,.09,"79ac95")
	# Pane, crossbars and tied curtains.
	pad(-4.,2.43,-4.37,3.73,2.86,.26,.12,WOOD)
	_box(-4.,2.43,-4.21,3.44,2.61,.1,"465b89" if evening else "a4daee")
	for i in 7: _part(1,Vector3(-5.46+.47*i,1.53+sin(i)*.22,-4.08),Vector3(.7,.83,.11),"e4f7ff" if weather==3 else MINT)
	_box(-4.,2.43,-3.97,.123,2.72,.16,LINEN)
	_box(-4.,2.48,-3.97,3.49,.12,.16,LINEN)
	pad(-4.,1.1,-3.95,3.97,.18,.58,.065,HONEY)
	for side in SIDE:
		for j in 4:
			var x:float = -4.+side*(1.36+j*.16)
			_part(1,Vector3(x,2.45,-3.89),Vector3(.34,3.13,.33),"ffbf86" if j%2 else "ffab78")
		_box(-4.+side*1.61,2.05,-3.68,.79,.13,.07,CHERRY)
	pad(4.,1.79,-4.38,2.52,3.77,.27,.15,WOOD)
	pad(4.,1.76,-4.18,2.26,3.53,.14,.067,"5ba997")
	pad(4.,2.47,-4.05,1.46,.98,.16,.073,LINEN)
	paw(4.,2.39,-3.95,1.1,"d58249")
	_part(1,Vector3(3.22,1.57,-3.94),Vector3.ONE*.23,GOLD)
	# Framed pair of bears above the sideboard.
	pad(0,2.35,-4.35,3.1,1.73,.16,.076,HONEY)
	pad(0,2.35,-4.24,2.9,1.55,.15,.07,"fff8e4")
	for x in [-.51,.51]:
		var col := "f5e3d5" if x<0 else "cc8650"
		for sign in SIDE:
			_part(1,Vector3(x+sign*.33,2.57,-4.096),Vector3(.28,.28,.08),INK if x<0 else col)
		_part(1,Vector3(x,2.29,-4.03),Vector3(1.02,.84,.115),col)
		for sign in SIDE: _part(1,Vector3(x+sign*.19,2.28,-3.96),Vector3(.063,.078,.047),INK)
		_part(1,Vector3(x,2.21,-3.96),Vector3(.087,.061,.046),INK)
	for i in range(-12,13):
		var x := i*.5
		var y := 3.41+.029*x*x
		_part(0,Vector3(x,y,-3.71),Vector3(.535,.032,.04),WOOD,-.058*x)
		for j in 6:
			_box(x,y-.062*j-.04,-3.69,.39-.062*j,.075,.04,[CHERRY,GOLD,MINT,"ff9979","89a6e4"][(12+i)%5])
		if i%2==0: _part(1,Vector3(x+.18,y+.02,-3.65),Vector3.ONE*.105,"fff591")
	for side in SIDE:
		for i in 4:
			var x:float = side*(4.9+sin(i*2.3)*.45)
			var y := 2.15+i*.34
			var z := -1.92+.37*cos(i*1.82)
			_box(x,y*.5,z,.014,y,.016,LINEN)
			_part(1,Vector3(x,y,z),Vector3(.64,.83,.64),[MINT,CHERRY,GOLD,"f89298"][i])
			_part(1,Vector3(x-.123,y+.16,z+.26),Vector3(.094,.15,.048),LINEN)
	_part(1,Vector3(0,.01,.06),Vector3(10.2,.038,5.7),"d56e62")
	_part(1,Vector3(0,.023,.06),Vector3(9.83,.038,5.37),"ffda97")
	_part(1,Vector3(0,.035,.06),Vector3(9.5,.038,5.14),"89b5a6")

func _backbar() -> void:
	for i in party.group.size():
		var x:float = (i-(party.group.size()-1)*.5)*1.71
		seat_x.append(x)
		pad(x,.78,-1.07,1.29,1.27,.17,.08,WOOD)
		pad(x,.35,-.58,1.27,.23,1.06,.1,"d56145")
	for x in [-3.28,3.28]:
		pad(x,.36,.49,1.25,.22,1.27,.1,"ea8856")
		for z in [.14,.88]: _box(x,.16,z,.29,.32,.22,WOOD)
	for x in [-2.,2.]:
		for z in [.49,1.81]: _box(x,.43,z,.24,.86,.22,WOOD)
	pad(0,.85,1.16,5.47,.27,2.19,.129,"bd7646")
	pad(0,.983,1.16,5.52,.125,2.23,.06,"ffc88b")
	_box(0,1.05,1.16,1.72,.022,2.23,"de6060")
	for x in [-.72,.72]: _box(x,1.066,1.16,.042,.016,2.23,LINEN)
	for x in seat_x: _cup(x,1.05,.325,.86,MINT,true)
	for side in SIDE:
		_cup(2.31*side,1.05,.82,1.07,"fffae4",true)
		_tin(1.62*side,1.075,1.45,1.09,.059,LINEN)
		_tin(1.62*side,1.111,1.45,.936,.032,"f1d59d")
		_dish(side*1.62)
	if party.celebrating(): _cake()
	else:
		_tin(0,1.09,1.19,1.22,.06,MILK)
		for i in 6:
			var a := i*TAU/6.
			_part(1,Vector3(.35*cos(a),1.245,1.19+.35*sin(a)),Vector3(.37,.28,.34),"ebac4e")
			_part(1,Vector3(.35*cos(a),1.38,1.19+.35*sin(a)),Vector3(.13,.07,.18),CHERRY)
		for x in [-.13,.13]: _cup(x*1.42,1.122,1.16,1.,TEAL,true)

func _dish(x:float) -> void:
	if party.menu==2:
		_tin(x,1.245,1.45,.92,.23,CHERRY)
		_tin(x,1.363,1.45,.94,.042,MILK)
		_tin(x,1.386,1.45,.87,.024,"d1672d")
		for s in SIDE: _box(x+s*.49,1.328,1.45,.21,.076,.16,INK)
	if party.menu==1:
		for i in 5: _tin(x,1.138+.041*i,1.45,.81-i*.066,.047,"edaa33" if i%2 else GOLD)
		_tin(x,1.338,1.45,.522,.08,CHERRY)
	for i in 10:
		var a := i*2.4
		var r := .105*sqrt(i)
		var y:float = [1.22,1.384,1.434][party.menu]
		_part(1,Vector3(x+r*cos(a),y,1.45+r*sin(a)),Vector3(.207,.171,.203),["f34d42","87b93b","fff0be","fc8749"][i%4])

func _cake() -> void:
	_tin(0,1.096,1.21,1.47,.063,MILK)
	_tin(0,1.29,1.21,1.21,.35,"f0af6a")
	_tin(0,1.29,1.21,1.222,.093,"fa767a")
	_tin(0,1.47,1.21,1.25,.118,LINEN)
	for i in 12:
		var a := i*TAU/12
		var p := Vector3(.52*cos(a),1.535,1.21+.52*sin(a))
		_part(1,p,Vector3(.22,.19,.22),LINEN)
		if i%2: _part(1,p+Vector3.UP*.09,Vector3(.169,.207,.17),CHERRY)
	candles = Node3D.new()
	add_child(candles)
	for i in 3:
		var x := (i-1)*.21
		_tin(x,1.667,1.21,.079,.29,[MINT,CHERRY,GOLD][i])
		var flame := surface(SphereMesh.new(),Vector3(x,1.913,1.21),"ffb52a")
		flame.reparent(candles)
		flame.scale = Vector3(.088,.171,.09)
		flame.material_override.emission_enabled = true
		flame.material_override.emission = Color("ffac32")
	var glow := OmniLight3D.new()
	candles.add_child(glow)
	glow.position = Vector3(0,2.,1.21)
	glow.light_color = Color("ffaf45")
	glow.omni_range = 2.
	glow.light_energy = .44

func _machine(_x:float) -> void:
	pass

func _counter() -> void:
	pass

func _bouquet() -> void:
	pass
