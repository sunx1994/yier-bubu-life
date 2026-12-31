extends "res://scripts/morning/park/parts.gd"

const GLAZE := [Color("ffd487"), Color("97d7cf"), Color("ffacb5")]
const ESPRESSO := Color("602b1c")
const BERRY := Color("c62e4e")
const MILK := Color("fff7df")
const FINISHED := [Color("c68142"), Color("502618"), Color("f6778d")]

var _surface := Node3D.new()
var _pattern := Node3D.new()
var _heart := Node3D.new()
var _flower := Node3D.new()
var _ice := Node3D.new()
var _fruit := Node3D.new()
var _cookie := Node3D.new()
var _jug := Node3D.new()
var _jet:MeshInstance3D
var _splash:MeshInstance3D
var _grip:MeshInstance3D

func _ring(host:Node3D, at:Vector3, radius:float, tube:float, tint:String) -> MeshInstance3D:
	var loop := TorusMesh.new()
	loop.rings = 48
	loop.ring_segments = 10
	loop.inner_radius = radius - tube
	loop.outer_radius = radius + tube
	return piece(host, loop, at, Vector3.ONE, tint)

func build() -> void:
	_ceramics()
	add_child(_surface)
	# Only the top moves. The opaque inner wall hides the volume under it.
	cylinder(_surface, -.01, .71, .02, "602b1c")
	_ring(_surface, Vector3.ZERO, .325, .01, "db995e")
	for i in 14:
		var a := i * 2.4
		var r := .286 + .019 * cos(i * 3.1)
		var d := .019 + .011 * sin(i * 1.7)
		round_part(_surface, Vector3(sin(a)*r, 0, cos(a)*r), Vector3(d,.014,d), "ffe5bd")
	_art()
	_garnish()
	_pitcher()
	display(0, 0., 0., 0, 0.)

func _ceramics() -> void:
	# Revolve one section from the foot over the lip and back down the inside.
	var profile := [Vector2(.235,.012), Vector2(.285,.04), Vector2(.339,.097),
		Vector2(.37,.164), Vector2(.384,.258), Vector2(.385,.546),
		Vector2(.383,.559), Vector2(.353,.559), Vector2(.35,.152)]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in range(profile.size()-1):
		for i in 56:
			for step:Vector2i in [Vector2i(0,0),Vector2i(0,1),Vector2i(1,0),
					Vector2i(1,0),Vector2i(0,1),Vector2i(1,1)]:
				var p:Vector2 = profile[j + step.y]
				var a := (i + step.x) * TAU / 56.
				st.add_vertex(Vector3(sin(a)*p.x, p.y, cos(a)*p.x))
	st.generate_normals()
	piece(self, st.commit(), Vector3.ZERO, Vector3.ONE, "ffd487")
	cylinder(self, .014, .493, .028, "fff4db")
	cylinder(self, .146, .706, .014, "fff4db")
	_ring(self, Vector3.UP*.558, .368, .022, "fff4db")
	_ring(self, Vector3.UP*.506, .384, .007, "fff4db")
	_ring(self, Vector3.UP*.086, .321, .012, "fff4db")
	var handle := _ring(self, Vector3(.51,.3,0), .116, .041, "ffd487")
	handle.rotation.x = PI*.5
	handle.scale.z = 1.23
	for y in [.19, .41]:
		round_part(self, Vector3(.406,y,0), Vector3(.111,.091,.093), "ffd487")
	mats["ffd487"].roughness = .31
	for s:float in [-1., 1.]:
		var ear := Vector3(s*.265,.505,.262)
		round_part(self, ear, Vector3(.142,.166,.11), "ffd487")
		round_part(self, ear + Vector3(0,0,.043), Vector3(.097,.105,.05), "f58e79")
		var eye := Vector3(s*.131,.326,.364)
		round_part(self, eye, Vector3(.046,.065,.032), "46282a")
		round_part(self, eye + Vector3(-.004,.012,.014), Vector3.ONE*.013, "fffaf1")
		round_part(self, Vector3(s*.198,.265,.329), Vector3(.092,.047,.032), "f48478").rotation.y = s*.55
	round_part(self, Vector3(0,.258,.379), Vector3(.185,.134,.057), "fff4db")
	round_part(self, Vector3(0,.285,.409), Vector3(.058,.038,.023), "46282a")
	for s:float in [-1., 1.]:
		round_part(self, Vector3(s*.016,.249,.407), Vector3(.046,.012,.01), "46282a").rotation.z = -s*.51

func _art() -> void:
	_surface.add_child(_pattern)
	_pattern.add_child(_heart)
	_pattern.add_child(_flower)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 64:
		st.set_normal(Vector3.UP)
		st.add_vertex(Vector3.ZERO)
		for k in [i, i+1]:
			var a:float = k * TAU / 64.
			var z := -13*cos(a) + 5*cos(2*a) + 2*cos(3*a) + cos(4*a) - 2.
			st.add_vertex(Vector3(16*pow(sin(a),3), 0, z) / 16.)
	var heart_mesh := st.commit()
	for i in 3:
		piece(_heart, heart_mesh, Vector3(0,.004*i,-.012*i), Vector3.ONE*(.222-.06*i),
				"c1783b" if i == 1 else "fff8de")
	for i in 6:
		var a := i * PI / 3.
		var ray := Vector3(sin(a), 0, cos(a))
		round_part(_flower, ray*.123, Vector3(.129,.021,.231), "fff8de").rotation.y = a+.16
		round_part(_flower, ray*.116 + Vector3.UP*.009, Vector3(.022,.008,.094), "c1783b").rotation.y = a+.16
	round_part(_flower, Vector3.UP*.013, Vector3(.14,.031,.14), "ffb43c")
	round_part(_flower, Vector3(-.02,.027,-.021), Vector3(.042,.008,.023), "fff8de")

func _garnish() -> void:
	_surface.add_child(_fruit)
	_fruit.position = Vector3(.224,.046,-.18)
	_fruit.rotation.z = -.55
	round_part(_fruit, Vector3.ZERO, Vector3(.168,.228,.164), "ed3544")
	for i in 3:
		var a := i * TAU / 3.
		round_part(_fruit, Vector3(.036*sin(a),.098,.036*cos(a)), Vector3(.067,.036,.147), "77ad50").rotation.y = a
	for i in 5:
		var x := .041 * sin(i*2.5)
		var y := -.049 + i*.022
		var z := .082 * sqrt(1. - x*x/.007 - y*y/.013)
		round_part(_fruit, Vector3(x,y,z), Vector3(.012,.022,.01), "ffe6a4")
	_surface.add_child(_cookie)
	cylinder(_cookie,.038,.34,.054,"bb6c34")
	cylinder(_cookie,.063,.327,.025,"ffbf69")
	_ring(_cookie, Vector3.UP*.074, .144,.005,"db863e")
	_surface.add_child(_ice)
	# Pale, opaque beveled ice keeps the highlights legible on mobile.
	var box := BoxMesh.new()
	box.subdivide_depth = 4
	box.subdivide_height = 4
	box.subdivide_width = 4
	var data := box.surface_get_arrays(0)
	var v:PackedVector3Array = data[Mesh.ARRAY_VERTEX]
	var n:PackedVector3Array = data[Mesh.ARRAY_NORMAL]
	for i in v.size():
		n[i] = (v[i] - v[i].clamp(Vector3.ONE*-.101,Vector3.ONE*.101)).normalized()
		v[i] = v[i].sign()*.044 + n[i]*.024
	data[Mesh.ARRAY_VERTEX] = v
	data[Mesh.ARRAY_NORMAL] = n
	data[Mesh.ARRAY_TANGENT] = null
	var cube := ArrayMesh.new()
	cube.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	for i in 6:
		var a := i * PI / 3. + .32
		var block := piece(_ice, cube, Vector3(sin(a)*.244,0,cos(a)*.244), Vector3.ONE, "a8d7df" if i%2 else "d0eef0")
		block.rotation = Vector3(.34*sin(i*2.),a+.3,.22*cos(i*2.))
		round_part(block, Vector3(-.032,.067,0), Vector3(.017,.008,.081), "fffaf1")

func _pitcher() -> void:
	# The pivot is at the tip of the spout, so the stream stays attached.
	add_child(_jug)
	var body := Node3D.new()
	_jug.add_child(body)
	body.position = Vector3(.237,-.328,0)
	var pot := CylinderMesh.new()
	pot.bottom_radius = .168
	pot.top_radius = .133
	pot.height = .283
	piece(body, pot, Vector3.UP*.151, Vector3.ONE, "ffefe0")
	_ring(body, Vector3.UP*.292, .134, .013, "52ada8")
	_ring(body, Vector3.UP*.044, .163, .012, "52ada8")
	_ring(body, Vector3(.179,.171,0), .084, .022, "52ada8").rotation.x = PI*.5
	round_part(body, Vector3(-.16,.267,0), Vector3(.216,.076,.113), "ffefe0").rotation.z = -.62
	cylinder(body,.293,.249,.004,"8a4224")
	round_part(body, Vector3(0,.174,.146), Vector3(.085,.119,.039), "52ada8").rotation.z = -.54
	_jet = cylinder(self,0.,.052,1.,"8a4224")
	_splash = _ring(self, Vector3.ZERO, .067, .012, "ffead4")
	_grip = cylinder(self,0.,.077,1.,"52ada8")

func _pour(progress:float, age:float, tint:Color, left:bool) -> void:
	_jug.visible = progress > 0. and progress < 1.
	_jet.visible = _jug.visible
	_splash.visible = _jug.visible
	_grip.visible = false
	if not _jug.visible:
		return
	var tilt := smoothstep(0.,.14,progress) * (1. - smoothstep(.86,1.,progress))
	var target := Vector3(.051*sin(age*6.), _surface.position.y, -.13 + .031*cos(age*6.))
	var tip := Vector3(target.x, .723 + .063*(1.-tilt), target.z)
	_jug.position = tip
	_jug.rotation = Vector3(0,2.44 if left else .74,.25+tilt*.61)
	_jug.scale = Vector3.ONE * maxf(.001, smoothstep(0.,.08,progress)*(1.-smoothstep(.92,1.,progress)))
	mats["8a4224"].albedo_color = tint
	_jet.position = tip.lerp(target,.5)
	var width := maxf(.001, tilt * (1. + .095*sin(age*19.)))
	_jet.scale = Vector3(width, tip.y - target.y, width)
	_splash.position = target
	_splash.scale = Vector3.ONE * width * (1. + .23*sin(age*14.))

func pouring() -> bool:
	return _jug.visible

func handle() -> Vector3:
	return _jug.to_global(Vector3(.416,-.157,0))

func hold(paw:Vector3) -> void:
	var root := to_local(handle())
	var v := to_local(paw)-root
	if v.length()<.045: return
	_grip.visible = true
	_grip.position = root+.5*v
	_grip.quaternion = Quaternion(Vector3.UP,v.normalized())
	_grip.scale.y = v.length()

func display(recipe:int, coffee:float, finish:float, style:int, age:float) -> void:
	var iced := recipe == 1
	var base := BERRY if recipe == 2 else ESPRESSO
	mats["ffd487"].albedo_color = GLAZE[recipe]
	mats["602b1c"].albedo_color = base.lerp(FINISHED[recipe], finish)
	mats["db995e"].albedo_color = Color("ffadab") if recipe == 2 else Color("db995e")
	mats["c1783b"].albedo_color = Color("e75a7a") if recipe == 2 else Color("ad5c2a")
	_surface.visible = coffee > 0. or finish > 0.
	_surface.position.y = .157 + coffee * (.32 if iced else .2) + finish * (.06 if iced else .18)
	var reveal := smoothstep(.57,1.,finish)
	_pattern.visible = reveal > 0.
	_heart.visible = style == 0
	_flower.visible = style == 1
	_pattern.position.y = .079 if iced else .006
	_pattern.scale = Vector3.ONE * maxf(.001, reveal * (.53 if iced else 1.))
	_cookie.visible = iced and reveal > 0.
	_cookie.scale = Vector3(maxf(.001,reveal),1.,maxf(.001,reveal))
	_fruit.visible = recipe == 2 and reveal > 0.
	_fruit.scale = Vector3.ONE * maxf(.001,reveal)
	_ice.visible = iced and finish > 0.
	if _ice.visible:
		for i in _ice.get_child_count():
			var block:Node3D = _ice.get_child(i)
			var t := clampf((finish - i*.115)*4., 0., 1.)
			block.visible = t > 0.
			block.position.y = .01 + .54 * (1. - t*t) + .007*sin(age*2.8+i)
	_pour(coffee if finish <= 0. else (0. if iced else finish), age, base if finish <= 0. else MILK, finish<=0.)
