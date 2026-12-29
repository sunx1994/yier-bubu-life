extends Node3D
## The cutaway kitchen uses the bears' world units. Each solid also registers
## its floor footprint here, so changing a cabinet moves its collision with it.
const CREAM := "fff1ce"
const HONEY := "b46a41"
const MINT := "88b9a0"
const DARK := "345455"
const PEACH := "ef7755"
const BRASS := "ffbe60"
const WIDTH := 13.2
const DEPTH := 8.4
var sun := DirectionalLight3D.new()
var fill := DirectionalLight3D.new()
var pendant := OmniLight3D.new()
var stars := Node3D.new()
var solids: Array[AABB] = []
var hinges: Array[Node3D] = []
var doors := 0.0
var egg: MeshInstance3D
var supper: Node3D
var bulb: OmniLight3D
var walls: Array[Node3D] = []
var extras
var _palette := {}
var _shapes := {}

func group(parent: Node3D, pos: Vector3) -> Node3D:
	var node := Node3D.new()
	parent.add_child(node)
	node.position = pos
	return node

func part(parent: Node3D, pos: Vector3, shape: Mesh, color: String) -> MeshInstance3D:
	if not _palette.has(color):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(color)
		mat.roughness = 0.78
		_palette[color] = mat
	var node := MeshInstance3D.new()
	node.mesh = shape
	node.material_override = _palette[color]
	parent.add_child(node)
	node.position = pos
	return node

# Round each edge by projecting a subdivided box onto a smaller core.
func _bevel(size: Vector3, r: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var half := size*0.5
	var core := half - Vector3.ONE*r
	var count := 0
	for axis in 3:
		var u := (axis+1)%3
		var v := (axis+2)%3
		for side in [-1.0,1.0]:
			for j in 6:
				for i in 6:
					var p := Vector3.ZERO
					p[axis] = half[axis]*side
					p[u] = -half[u]+i*r*0.5 if i<3 else core[u]+(i-3)*r*0.5
					p[v] = -half[v]+j*r*0.5 if j<3 else core[v]+(j-3)*r*0.5
					p[u] *= side
					var q := p.clamp(-core,core)
					var normal := (p-q).normalized()
					st.set_normal(normal)
					st.add_vertex(q+normal*r)
					if i>0 and j>0:
						for offset in [-7,-1,0,-7,0,-6]: st.add_index(count+offset)
					count += 1
	return st.commit()

func box(parent: Node3D, pos: Vector3, size: Vector3, color: String, r := 0.0) -> MeshInstance3D:
	var key := Vector4(size.x,size.y,size.z,r)
	if not _shapes.has(key):
		if r>0:
			_shapes[key] = _bevel(size,minf(r,size[size.min_axis_index()]*0.48))
		else:
			var shape := BoxMesh.new()
			shape.size = size
			_shapes[key] = shape
	return part(parent,pos,_shapes[key],color)

func oval(parent: Node3D, pos: Vector3, size: Vector3, color: String) -> MeshInstance3D:
	if not _shapes.has("orb"):
		var shape := SphereMesh.new()
		shape.radial_segments = 20
		shape.rings = 10
		_shapes.orb = shape
	var mesh := part(parent,pos,_shapes.orb,color)
	mesh.scale = size
	return mesh

func pot(parent: Node3D, pos: Vector3, radius: float, height: float, color: String, taper := 1.0) -> MeshInstance3D:
	var key := Vector3(radius,height,taper)
	if not _shapes.has(key):
		var shape := CylinderMesh.new()
		shape.radial_segments = 24
		shape.top_radius = radius
		shape.bottom_radius = radius*taper
		shape.height = height
		_shapes[key] = shape
	return part(parent,pos,_shapes[key],color)

func block(center: Vector3, size: Vector3) -> void:
	solids.append(AABB(center-size*0.5,size))

func build() -> void:
	add_child(sun)
	sun.rotation_degrees = Vector3(-54, -32, 0)
	sun.light_color = Color("fff2da")
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 32
	sun.shadow_blur = 1.5
	add_child(fill)
	fill.rotation_degrees = Vector3(-27,140,0)
	add_child(pendant)
	pendant.position = Vector3(0,4.3,0.65)
	pendant.light_color = Color("ffce92")
	pendant.omni_range = 8.0
	_shell()
	_counter()
	_fridge()
	_table()
	_stock()
	egg = oval(self,Vector3.ZERO,Vector3(0.35,0.46,0.35),"ffda9d")
	extras = preload("res://scripts/bear3d_lab/kitchen/props.gd").new()
	add_child(extras)
	extras.setup(self)

func set_evening(evening: bool) -> void:
	sun.light_energy = 0.13 if evening else 0.33
	fill.light_color = Color("a4bfff") if evening else Color.WHITE
	fill.light_energy = 0.22 if evening else 0.14
	pendant.light_energy = 0.62 if evening else 0.0
	_palette["88d3eb"].albedo_color = Color("405681" if evening else "88d3eb")
	_palette["ffe57f"].albedo_color = Color("fff2c3" if evening else "ffe57f")
	stars.visible = evening

func _shell() -> void:
	box(self,Vector3(0,-0.23,0),Vector3(WIDTH+0.46,0.4,DEPTH+0.46),HONEY,0.12)
	for j in 12:
		box(self,Vector3(0,-0.05,-3.85+0.7*j),Vector3(WIDTH,0.1,0.698),["eeba81","efb67d","f6c58f","f4be87"][j%4],0.014)
	# Woven runner and inset border.
	box(self,Vector3(-1.45,0.01,0.18),Vector3(8.1,0.024,2.55),"c96848")
	box(self,Vector3(-1.45,0.025,0.18),Vector3(7.98,0.01,2.43),"e5a080")
	for z in [-0.84,1.2]:
		box(self,Vector3(-1.45,0.035,z),Vector3(7.95,0.005,0.085),CREAM)
	for i in 13:
		box(self,Vector3(-5.05+0.6*i,0.035,0.18),Vector3(0.25,0.008,0.25),"ffc495").rotation.y = PI/4
	var back := group(self,Vector3(0,0,-4.24))
	walls.append(back)
	box(back,Vector3(0,2.65,0),Vector3(13.6,5.3,0.22),"ffe6b5",0.09)
	for side in [-1,1]:
		var wall := group(self,Vector3(side*6.69,0,0))
		walls.append(wall)
		box(wall,Vector3(0,2.55,0),Vector3(0.2,5.1,8.5),"ffdfb4",0.07)
		box(wall,Vector3(0,0.67,0),Vector3(0.24,1.34,8.5),"89c6b4")
		box(wall,Vector3(0,1.35,0),Vector3(0.3,0.12,8.5),CREAM)
	for j in 3:
		for i in 12:
			box(back,Vector3(-3.08+0.84*i,1.38+j*0.45,0.12),Vector3(0.824,0.437,0.08),["faefe0","fffaf2","ffefd6"][(i+j)%3],0.03)
	# Recessed landscape, sash and sill.
	box(back,Vector3(0.15,3.67,0.16),Vector3(5.24,2.73,0.16),HONEY,0.07)
	box(back,Vector3(0.15,3.67,0.27),Vector3(4.97,2.46,0.1),"88d3eb")
	oval(back,Vector3(1.48,4.22,0.36),Vector3(0.67,0.67,0.06),"ffe57f")
	back.add_child(stars)
	for point in [Vector3(-2,4.32,0.35),Vector3(-1.4,3.76,0.35),Vector3(-0.85,4.6,0.35),Vector3(0.7,4.25,0.35),Vector3(2.13,4.61,0.35)]:
		oval(stars,point,Vector3(0.09,0.09,0.08),CREAM)
	for i in 6:
		oval(back,Vector3(-1.88+0.8*i,2.87,0.39+i*0.011),Vector3(1.34,1.15+0.39*sin(i*2),0.10),["84bc87","559e7a","b1d78e"][i%3])
	for x in [-2.34,0.15,2.64]:
		box(back,Vector3(x,3.67,0.47),Vector3(0.12,2.55,0.12),CREAM)
	box(back,Vector3(0.15,3.95,0.47),Vector3(5.05,0.10,0.12),CREAM)
	box(back,Vector3(0.15,2.42,0.42),Vector3(5.44,0.17,0.83),HONEY,0.07)
	_plant(back,Vector3(-1.88,2.5,0.53))
	for y in [2.67,3.87]:
		box(back,Vector3(4.72,y,0.46),Vector3(3.05,0.11,0.8),HONEY,0.04)
		for j in 4:
			var h := 0.47+0.12*(j%2)
			pot(back,Vector3(3.69+0.67*j,y+0.07+h/2,0.51),0.23,h,[CREAM,PEACH,MINT,"ffce74"][j])
			pot(back,Vector3(3.69+0.67*j,y+0.10+h,0.51),0.25,0.1,HONEY)

func _plant(parent: Node3D, base: Vector3) -> void:
	pot(parent,base+Vector3.UP*0.2,0.29,0.4,PEACH,0.74)
	for j in 5:
		oval(parent,base+Vector3(0.116*(j-2),0.62,0),Vector3(0.19,0.67,0.24),["438266","80b862"][j%2]).rotation.z = (2-j)*0.48

func _counter() -> void:
	block(Vector3(1.54,0.65,-3.23),Vector3(9.99,1.3,1.94))
	box(self,Vector3(1.54,0.63,-3.23),Vector3(9.97,1.22,1.78),"408373",0.045)
	for i in 7:
		var x := -2.72+1.42*i
		box(self,Vector3(x,0.66,-2.30),Vector3(1.38,1.12,0.12),MINT,0.05)
		box(self,Vector3(x,1.01,-2.2),Vector3(0.51,0.076,0.105),BRASS,0.04)
	box(self,Vector3(1.54,1.30,-3.23),Vector3(9.99,0.19,1.94),CREAM,0.085)
	box(self,Vector3(-1.42,1.46,-3.02),Vector3(1.84,0.13,1.14),HONEY,0.06)
	box(self,Vector3(-1.42,1.53,-3.02),Vector3(1.75,0.04,1.06),"e7a462",0.018)
	box(self,Vector3(1.50,1.44,-3.13),Vector3(2.48,0.09,1.43),DARK,0.04)
	for x in [0.93,2.08]:
		pot(self,Vector3(x,1.51,-3.1),0.47,0.09,"233b45")
	pot(self,Vector3(0.93,1.64,-3.1),0.48,0.19,"627777",0.81)
	pot(self,Vector3(0.93,1.74,-3.1),0.43,0.014,DARK)
	box(self,Vector3(0.47,1.69,-2.73),Vector3(0.82,0.13,0.14),HONEY,0.06).rotation.y = 0.62
	pot(self,Vector3(2.08,1.80,-3.1),0.52,0.49,PEACH)
	oval(self,Vector3(2.08,2.08,-3.1),Vector3(1.09,0.19,1.09),CREAM)
	pot(self,Vector3(2.08,2.21,-3.1),0.11,0.13,HONEY)
	box(self,Vector3(4.56,1.41,-3.1),Vector3(1.95,0.07,1.1),"83a7ad",0.03)
	pot(self,Vector3(4.56,1.78,-3.76),0.071,0.8,DARK)
	pot(self,Vector3(4.56,2.14,-3.49),0.072,0.67,DARK).rotation.x = PI/2
	_plant(self,Vector3(6.03,1.39,-3.54))

func _fridge() -> void:
	var fridge := group(self,Vector3(-4.86,0,-3.24))
	# Reserve the sweep of both half-width doors even when closed.
	block(Vector3(-4.86,1.98,-2.55),Vector3(2.72,3.96,3.25))
	box(fridge,Vector3(0,2,-0.65),Vector3(2.64,3.98,0.38),MINT,0.17)
	for side in [-1,1]:
		box(fridge,Vector3(1.225*side,2,0),Vector3(0.21,3.84,1.68),MINT,0.09)
		var pivot := group(fridge,Vector3(1.22*side,0,0.88))
		hinges.append(pivot)
		box(pivot,Vector3(-0.603*side,2.34,0.04),Vector3(1.185,3.19,0.23),MINT,0.11)
		box(pivot,Vector3(-1.018*side,2.17,0.20),Vector3(0.115,0.96,0.15),BRASS,0.055)
		box(pivot,Vector3(-0.52*side,2.97,0.173),Vector3(0.64,0.78,0.032),CREAM).rotation.z = side*0.13
		oval(pivot,Vector3(-0.52*side,3.27,0.218),Vector3(0.17,0.17,0.1),PEACH)
		for x in [-0.12,0.12]:
			oval(pivot,Vector3(-0.52*side+x,3.03,0.2),Vector3(0.144,0.145,0.06),HONEY)
		oval(pivot,Vector3(-0.52*side,2.9,0.21),Vector3(0.36,0.28,0.081),HONEY)
	for y in [0.82,1.64,2.50,3.91]:
		box(fridge,Vector3(0,y,0),Vector3(2.40,0.105,1.62),CREAM,0.04)
	box(fridge,Vector3(0,0.39,0.19),Vector3(2.54,0.65,1.61),MINT,0.13)
	for j in 4:
		var x := -0.84+0.56*j
		pot(fridge,Vector3(x,2.92,0.28),0.21,0.72,CREAM)
		pot(fridge,Vector3(x,3.32,0.28),0.13,0.12,PEACH)
		oval(fridge,Vector3(x,1.11,0.23),Vector3(0.51,0.47,0.51),["ed5847","8abe55"][j%2])
	box(fridge,Vector3(-0.62,1.92,0.22),Vector3(0.34,0.58,0.26),"f4f8fd",0.04)
	box(fridge,Vector3(-0.62,1.78,0.35),Vector3(0.32,0.14,0.04),"3d6ea8")
	box(fridge,Vector3(0.58,1.78,0.24),Vector3(0.42,0.18,0.28),"c45c4a",0.03)
	oval(fridge,Vector3(0.58,1.92,0.24),Vector3(0.16,0.08,0.16),"3f7a46")
	bulb = OmniLight3D.new()
	fridge.add_child(bulb)
	bulb.position = Vector3(0,2.38,0.61)
	bulb.omni_range = 2.1

func _table() -> void:
	var table := group(self,Vector3(4.18,0,1.78))
	block(table.position+Vector3.UP*0.60,Vector3(2.95,1.2,2.14))
	box(table,Vector3(0,1.15,0),Vector3(2.95,0.21,2.14),"ce8352",0.10)
	for x in [-1.16,1.16]:
		for z in [-0.77,0.77]:
			pot(table,Vector3(x,0.54,z),0.12,1.08,HONEY,0.73)
	box(table,Vector3(0,1.27,0),Vector3(1.16,0.026,2.13),CREAM)
	_plant(table,Vector3(0.94,1.26,-0.51))
	supper = group(table,Vector3(-0.45,1.28,0))
	pot(supper,Vector3(0,0.18,0),0.56,0.34,CREAM,0.55)
	pot(supper,Vector3(0,0.355,0),0.49,0.02,BRASS)
	oval(supper,Vector3(0,0.375,0),Vector3(0.72,0.08,0.59),"fffef2")
	oval(supper,Vector3(0,0.435,0),Vector3(0.32,0.16,0.32),"ff922b")
	for x in [0.22,0.32]:
		pot(supper,Vector3(x,0.66,0),0.025,1.08,HONEY).rotation.z = -0.27
	pot(table,Vector3(0.72,1.32,0.55),0.16,0.03,CREAM)
	pot(table,Vector3(0.72,1.335,0.55),0.13,0.02,"f6efe2")

func _stock() -> void:
	box(self,Vector3(-1.02,1.58,-2.62),Vector3(0.72,0.04,0.11),DARK,0.015)
	box(self,Vector3(-0.62,1.58,-2.62),Vector3(0.18,0.055,0.09),HONEY,0.02)
	oval(self,Vector3(-1.88,1.62,-2.72),Vector3(0.22,0.18,0.22),"d94a3a")
	oval(self,Vector3(-1.88,1.73,-2.72),Vector3(0.07,0.06,0.07),"3f7a46")
	box(self,Vector3(-3.18,1.52,-2.72),Vector3(0.28,0.42,0.22),"f4f8fd",0.04)
	box(self,Vector3(-3.18,1.42,-2.62),Vector3(0.26,0.12,0.04),"3d6ea8")
	oval(self,Vector3(0.22,1.58,-2.58),Vector3(0.18,0.08,0.32),"8abe55")
	box(self,Vector3(3.12,1.48,-2.58),Vector3(0.36,0.08,0.28),CREAM,0.03)
	box(self,Vector3(0.58,1.72,-2.62),Vector3(0.08,0.42,0.04),HONEY,0.02).rotation.z = 0.35
	box(self,Vector3(0.72,1.88,-2.55),Vector3(0.28,0.03,0.08),DARK,0.01)

func animate(delta: float, opened: bool, eye: Vector3) -> void:
	doors = move_toward(doors,1.0 if opened else 0.0,delta*2.5)
	hinges[0].rotation.y = -1.67*smoothstep(0.0,1.0,doors)
	hinges[1].rotation.y = -hinges[0].rotation.y
	bulb.light_energy = doors*0.47
	walls[0].visible = eye.z>-4.05
	walls[1].visible = eye.x>-6.48
	walls[2].visible = eye.x<6.48
