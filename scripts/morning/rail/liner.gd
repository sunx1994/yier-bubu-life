extends "res://scripts/morning/transit/kit.gd"
## Sea Breeze. Loft a tapered driving cab from rounded rectangular sections.
const Kit = preload("res://scripts/morning/transit/kit.gd")
const INK := "12334e"
const BLUE := "087db0"
const SKY := "4aced5"
const GOLD := "ffac40"
const WHITE := "fff7de"
var leaves := []
var signboard:Label3D

func _nose() -> void:
	# x, centre height, half height, half width. The windshield follows the rake.
	var sections := [[-11.,1.03,.05,.24],[-10.88,1.04,.49,1.1],[-10.49,1.12,.88,1.77],
		[-9.86,1.23,1.26,2.18],[-8.9,1.44,1.55,2.44],[-8.,1.84,1.96,2.56],
		[-7.12,2.24,2.36,2.67],[-6.36,2.48,2.6,2.71],[-5.6,2.54,2.67,2.72],[-4.7,2.54,2.67,2.72]]
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var prev := PackedVector3Array()
	for i in sections.size():
		var row:Array = sections[i]
		var ring := PackedVector3Array()
		for j in 48:
			var a := TAU*j/48.
			var y := signf(sin(a))*pow(absf(sin(a)),.54)
			var z := signf(cos(a))*pow(absf(cos(a)),.54)
			ring.append(Vector3(row[0],row[1]+row[2]*y,-3.+row[3]*z))
		if i:
			for j in 48:
				var next := (j+1)%48
				var color := WHITE
				if j>=25 and j<47: color = BLUE
				if j in [24,47]: color = SKY
				if i>=5 and i<=7 and j>=2 and j<=21: color = INK
				if i>=5 and i<=6 and j>=4 and j<=19: color = "306183" if j<12 else "214661"
				if i>=8 and j in [2,3,20,21]: color = INK
				for p in [prev[j],prev[next],ring[j],ring[j],prev[next],ring[next]]:
					mesh.set_color(Color(color))
					mesh.add_vertex(p)
		prev = ring
	mesh.generate_normals()
	var skin := MeshInstance3D.new()
	skin.mesh = mesh.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	skin.material_override = mat
	add_child(skin)
	for s in [-1.,1.]:
		var lamp := Vector3(-10.23,1.65,-3.+1.93*s)
		var aim := Vector3(-.72,.19,.67*s).normalized()
		rod(lamp-.17*aim,lamp+.09*aim,.339,INK)
		rod(lamp+.09*aim,lamp+.13*aim,.248,"fff3a3")
		rod(Vector3(-9.6,2.57,-3.),Vector3(-9.03,2.96,-3.+s*.93),.063,GOLD)
		rod(Vector3(-9.03,2.96,-3.+s*.93),Vector3(-9.31,2.79,-3.+s*1.52),.061,GOLD)

func make(font:Font) -> void:
	lettering = font
	_nose()
	# Open vestibule, destination blinds, two independently sliding leaves.
	pad(7.35,-.03,-3.,24.4,.54,5.43,.23,INK)
	pad(7.35,4.88,-3.,24.4,.66,5.44,.27,WHITE)
	_box(7.35,2.35,-5.61,24.4,4.6,.2,"7196ac")
	_box(0,2.42,-5.434,4.,2.17,.17,"346181")
	for side in [-1.,1.]:
		var length := 3.23 if side<0. else 17.97
		var x:float = side*(1.68+.5*length)
		pad(x,2.41,-.54,length,4.6,.54,.17,WHITE)
		_box(x,.72,-.26,length,1.06,.11,BLUE)
		_box(x,1.31,-.257,length,.145,.12,SKY)
		_box(x,1.49,-.26,length,.05,.11,GOLD)
		_box(x,3.22,-.254,length,1.98,.12,INK)
		_box(x,4.62,-.296,length,.115,.12,BLUE)
		_box(1.62*side,2.36,-.28,.14,4.39,.3,INK)
		var door := Kit.new()
		add_child(door)
		leaves.append(door)
		door.pad(0,2.42,0,1.61,4.36,.181,.09,BLUE)
		door.shine(0,3.17,.089,1.21,1.87)
		door._box(0,1.94,.114,1.612,.12,.041,GOLD)
		door.paw(0,1.17,.109,.84,WHITE)
		door._box(-side*.747,2.47,.107,.081,4.2,.04,INK)
		door._batch()
		pad(side*3.61,2.49,-4.25,1.12,4.57,2.62,.21,"4f8899")
	for i in 6:
		shine(3.11+2.98*i,3.23,-.192,2.62,1.74)
	shine(-3.27,3.23,-.19,2.55,1.74)
	pad(0,4.834,-.261,3.99,.66,.235,.11,INK)
	signboard = label("G207   晴海",0,4.836,-.108,.444,"ffe597")
	pad(-2.54,1.82,-.16,1.29,.64,.203,.09,BLUE)
	label("02",-2.54,1.833,-.03,.451,WHITE)
	label("海 风 号     S E A   B R E E Z E",7.1,1.87,-.144,.41,INK)
	_box(0,.25,-.11,3.36,.081,.57,GOLD)
	for x in [-3.,15.,23.,38.]:
		pad(x,-.39,-3.,4.33,.81,4.28,.24,INK)
		for s in [-1.,1.]:
			rod(Vector3(x+s*1.4,-.61,-1.34),Vector3(x+s*1.4,-.61,-.77),.609,"193345")
			rod(Vector3(x+s*1.4,-.61,-.77),Vector3(x+s*1.4,-.61,-.714),.33,"64869c")
	for i in 7: _box(19.6+.146*i,2.41,-3.,.13,4.6,4.67,"2c495a" if i%2 else "54758a")
	pad(31.58,2.49,-3.,22.,5.33,5.4,.43,WHITE)
	_box(31.6,3.23,-.308,21.94,2.,.144,INK)
	_box(31.6,.84,-.31,21.94,1.2,.146,BLUE)
	for i in 7: shine(22.5+i*3.,3.23,-.244,2.6,1.78)
	for i in 2:
		var z := -2.33-i*1.24
		rod(Vector3(6,5.18,z),Vector3(8,6.18,z),.081,INK)
		rod(Vector3(8,6.18,z),Vector3(6.36,6.96,z),.081,INK)
	_box(6.36,6.96,-3,.44,.11,3.35,INK)
	_batch()

func move_car(dx:float,opening:float,arrived:bool) -> void:
	position.x = dx
	signboard.text = "晴海站" if arrived else "G207   晴海"
	for i in 2: leaves[i].position = Vector3((2*i-1)*(.819+1.695*opening),0.,.005)
