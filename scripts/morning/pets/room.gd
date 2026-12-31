extends "res://scripts/morning/transit/kit.gd"
## A reading corner shared with the new arrival. The rug is the actors' ground plane.
const Kit = preload("res://scripts/morning/transit/kit.gd")
const CREAM := "fff1d2"
const OAK := "bb7147"
const HONEY := "ecab60"
const MINT := "75c9b6"
const PEACH := "f58e74"
const SIDES := [-1.,1.]
var weather := 0

func build(at_dusk:bool) -> void:
	evening = at_dusk
	var lights := Lighting.new()
	add_child(lights)
	lights.build(self)
	lights.env.ambient_light_color = Color("dbd2f3" if evening else "fff2e8")
	lights.env.ambient_light_energy = .245 if evening else .29
	lights.env.tonemap_white = 1.6
	lights.env.tonemap_exposure = .76
	lights.env.background_color = Color("384373" if evening else "a1e2f6")
	lights.key.directional_shadow_max_distance = 17.
	lights.key.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	lights.key.shadow_opacity = .43
	lights.key.light_energy = .26 if evening else .28
	lights.key.light_color = Color("ffca92" if evening else "fff5e3")
	lights.key.look_at_from_position(Vector3(-3.,6.,4.),Vector3.ZERO)
	lights.rim.light_color = Color("b5bfff" if evening else "fff2cc")
	lights.rim.light_energy = .14
	_floorboards()
	_window()
	_garden()
	_cubby()
	_sofa()
	_toys()
	_batch()

func _floorboards() -> void:
	_box(0,-.12,.5,12.,.1,6.,OAK)
	for row in 13:
		for i in range(-3,4):
			var wood:String = ["f1bd87","eeb47e","f6c791","ebb17b"][(row*3+i+3)%4]
			_box(i*2.08+(row%3)*.69,-.054,row*.45-2.21,2.071,.048,.444,wood)
	for i in 4:
		var r := 2.30-i*.064
		var rug := rod(Vector3(0,-.03,.3),Vector3(0,-.018+i*.006,.3),r,
			["48978e",CREAM,MINT,"a3decc"][i])
		rug.mesh.radial_segments = 80
		rug.scale.z = (1.45-i*.064)/r
	for i in 60:
		var a := i*TAU/60.
		_part(1,Vector3(2.025*sin(a),0.,.3+1.18*cos(a)),Vector3(.052,.005,.052),CREAM)

func _window() -> void:
	_box(0,.31,-2.5,11.,.7,.2,"f2c994")
	_box(0,.085,-2.35,11.,.18,.15,OAK)
	_box(0,.625,-2.35,11.,.084,.16,HONEY)
	for i in range(-16,17):
		_box(i*.31,.375,-2.39,.299,.414,.049,"ffddae")
	pad(0,.69,-2.31,4.28,.13,.45,.059,CREAM)
	_box(0,3.55,-2.5,4.,1.1,.2,"ffe7c4")
	for s:float in SIDES:
		_box(4.28*s,2.27,-2.5,4.64,3.25,.2,"ffe7c4")
		_box(.99*s,1.89,-2.4,.069,2.3,.15,CREAM)
		_box(1.914*s,1.89,-2.42,.14,2.3,.2,CREAM)
		# Pulled-back curtain folds flare gently below a daisy tieback.
		for j in range(-2,3):
			var cloth := MINT if j%2 else "99ddc1"
			var z := -2.17+.035*cos(j*PI)
			pad(s*(1.885+.107*j),2.19,z,.18,1.68,.18,.088,cloth).rotation.z = s*(.22-.079*j)
			pad(s*(2.+.105*j),.988,z,.18,.84,.18,.088,cloth).rotation.z = s*(-.15+.13*j)
		pad(2.06*s,1.39,-2.126,.47,.128,.29,.063,HONEY)
		for j in 6:
			var a := j*TAU/6.
			_part(1,Vector3(2.06*s+.082*sin(a),1.39+.082*cos(a),-1.961),Vector3(.093,.15,.06),CREAM,a)
		_part(1,Vector3(2.06*s,1.39,-1.914),Vector3.ONE*.117,"ffb440")
		_fairy_lights(s)
	pad(-3.13,1.664,-2.345,.79,.722,.114,.055,OAK)
	_box(-3.13,1.664,-2.28,.7,.63,.048,CREAM)
	_box(-3.13,1.664,-2.251,.573,.514,.025,"ffb19a")
	paw(-3.13,1.59,-2.235,.664,CREAM)

func _bulb(p:Vector3,r:float) -> void:
	var bulb := SphereMesh.new()
	bulb.radius = r
	bulb.height = 2.*r
	bulb.radial_segments = 20
	bulb.rings = 10
	var glow:StandardMaterial3D = surface(bulb,p,"fff6ce").material_override
	glow.emission_enabled = true
	glow.emission = Color("ffbb62" if evening else "ffdf8d")
	glow.emission_energy_multiplier = 1.5

func _fairy_lights(s:float) -> void:
	var last := Vector3(2.19*s,2.43,-2.23)
	for j in range(1,9):
		var p := Vector3((2.19+j*.27)*s,2.13+.019*(j-4)*(j-4),-2.23)
		_part(0,p.lerp(last,.5),Vector3(p.distance_to(last)+.005,.017,.017),OAK,
			atan((last.y-p.y)/(p.x-last.x)))
		_bulb(p+Vector3.DOWN*.04,.058)
		last = p
	if evening:
		var light := OmniLight3D.new()
		light.position = Vector3(2.88*s,1.97,-1.94)
		light.light_color = Color("ffae65")
		light.light_energy = .62
		light.omni_range = 2.87
		add_child(light)

func _garden() -> void:
	_bulb(Vector3(.59,1.57,-5.92),.31 if evening else .36)
	if evening:
		for i in 21:
			var p := Vector3(-2.55+i*.25,1.52+.49*sin(i*3.8),-6.1)
			_part(1,p,Vector3.ONE*(.031+.02*cos(i)),CREAM)
	else:
		for s:float in SIDES:
			for i in range(-1,2):
				_part(1,Vector3(1.76*s+i*.31,1.805-.135*absi(i),-5.6),Vector3(.78,.47,.34),"fffdf2")
	for i in range(-4,5):
		var col := "465a79" if evening else "9cd79d"
		_part(1,Vector3(i*.69,-.12,-4.91),Vector3(1.86,1.85+.26*cos(i*2.),.98),col)
	for s:float in SIDES:
		var x := 1.81*s
		_box(x,.43,-3.69,.143,1.3,.16,OAK)
		for i in range(-1,2):
			var foliage := "325f68" if evening else ("8dc771" if i else "b3dd76")
			_part(1,Vector3(x+i*.37,1.195-.262*absi(i)+s*.097,-3.68),Vector3(.88,.886,.84),foliage)

func _cubby() -> void:
	var den := Kit.new()
	add_child(den)
	den.position = Vector3(-2.81,-.03,-1.08)
	den.rotation.y = .266
	den.pad(0,.089,0,1.52,.178,1.18,.088,OAK)
	den._part(1,Vector3(0,.39,-.46),Vector3(1.37,1.36,.08),"874d37")
	den._box(0,.241,-.46,1.37,.31,.071,"874d37")
	# The roof and its piping follow the same arch, open all the way to the cushion.
	for s:float in SIDES:
		den._box(.649*s,.25,0,.169,.363,1.069,HONEY)
		den._box(.649*s,.25,.544,.173,.363,.077,CREAM)
		den._part(1,Vector3(.487*s,.949,.324),Vector3(.417,.443,.283),HONEY)
		den._part(1,Vector3(.487*s,.949,.427),Vector3(.259,.275,.106),PEACH)
	for i in 24:
		var a := (i+.5)*PI/24.-PI*.5
		var p := Vector3(.649*sin(a),.414+.649*cos(a),0.)
		den._part(0,p,Vector3(.098,.169,1.069),HONEY,a)
		den._part(0,p+Vector3.BACK*.544,Vector3(.098,.173,.077),CREAM,a)
	den._part(1,Vector3(0,.214,.218),Vector3(1.179,.284,1.077),PEACH)
	den._part(1,Vector3(0,.284,.185),Vector3(.944,.189,.821),"ffb698")
	den._batch()

func _sofa() -> void:
	for s:float in SIDES:
		for z in [-1.56,-.656]:
			_box(3.+.76*s,.095,z,.133,.25,.135,OAK)
	pad(3.,.265,-1.12,1.975,.264,1.24,.13,"da6959")
	pad(3.,.77,-1.56,1.962,1.094,.393,.193,PEACH).rotation.x = -.115
	pad(3.,.456,-.967,1.69,.25,1.007,.121,"ffb391")
	for s:float in SIDES:
		pad(3.+.848*s,.55,-1.051,.327,.665,1.19,.16,PEACH)
	pad(3.18,.859,-1.209,.64,.65,.285,.141,MINT).rotation.z = -.25
	pad(2.68,.846,-1.03,.642,.648,.327,.159,CREAM).rotation.z = .196
	paw(2.68,.78,-.86,.619,PEACH)
	# A tall rubber plant at the far end of the sofa.
	rod(Vector3(3.79,-.03,-1.96),Vector3(3.79,.72,-1.96),.299,MINT)
	rod(Vector3(3.79,.676,-1.96),Vector3(3.79,.78,-1.96),.337,CREAM)
	for i in range(-3,4):
		var a := .29*i
		_part(1,Vector3(3.79+.557*sin(a),.773+.592*cos(a),-1.95+.094*sin(i*4.)),
			Vector3(.312,1.357,.208),"60b88a" if i%2 else "429575",a)

func _toys() -> void:
	var ball := Vector3(-2.48,.186,.255)
	_part(1,ball,Vector3.ONE*.429,PEACH)
	var stripe := TorusMesh.new()
	stripe.inner_radius = .147
	stripe.outer_radius = .228
	stripe.rings = 28
	stripe.ring_segments = 12
	surface(stripe,ball,CREAM).rotation.z = .41
	var a := Vector3(2.43,.06,.42)
	var b := Vector3(2.784,.06,.216)
	rod(a,b,.071,MINT)
	for p:Vector3 in [a,b]:
		for s:float in SIDES:
			_part(1,p+s*Vector3(.036,0,.063),Vector3.ONE*.18,CREAM)
