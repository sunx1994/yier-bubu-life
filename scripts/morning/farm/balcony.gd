extends "res://scripts/morning/transit/kit.gd"
## The deck is level with the bears' feet. Flowers and fruit share the scenery batches.
const IVORY := "fff7dd"
const LEAVES := ["409573","76be70","a6d663"]
var weather := 0

func build(at_dusk:bool) -> void:
	evening = at_dusk
	var lights := Lighting.new()
	add_child(lights)
	lights.build(self)
	lights.env.background_color = Color("666999" if evening else ("b9dcec" if weather>=2 else "94def9"))
	lights.env.ambient_light_color = Color("ddd2ff" if evening else "fff6ec")
	lights.env.ambient_light_energy = .24 if evening else .29
	lights.env.tonemap_white = 1.6
	lights.env.tonemap_exposure = .78
	lights.key.directional_shadow_max_distance = 15.
	lights.key.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	lights.key.shadow_opacity = .25 if weather>=2 else .41
	lights.key.light_energy = .26 if evening else .28
	lights.key.light_color = Color("ffbf92" if evening else "fff1d7")
	lights.key.look_at_from_position(Vector3(-3.,6.,4.),Vector3.ZERO)
	lights.rim.light_color = Color("bfcaff" if evening else "fff1c4")
	lights.rim.light_energy = .14
	_rooftops()
	_deck()
	_lanterns()
	_citrus()
	_trellis()
	_batch()

func _rooftops() -> void:
	for i in range(-4,5):
		var x := i*2.14
		var y := -.47+.41*cos(i*3.4)
		var roof:String = ["ef9980","7cb3bc","efb27d"][posmod(i,3)]
		_part(1,Vector3(x*1.41,-2.1,-14.),Vector3(5.,4.45+.87*sin(i*3.),3.),"686c92" if evening else "a4d7bf")
		var wall := "e0b5b0" if evening else "ffebc1"
		_box(x,y-1.8,-8.,2.,3.6,1.85,wall)
		for j in 5:
			_box(x,y+.045+.09*j,-8.,1.8-.37*j,.09,1.85,wall)
		_box(x+.59,y+.32,-8.,.23,.65,.24,roof)
		for s:float in [-1.,1.]:
			_part(0,Vector3(x+s*.53,y+.24,-8.),Vector3(1.26,.14,2.19),roof,s*.45)
			_box(x+s*.46,y-.56,-7.06,.43,.61,.06,"ffdf89" if evening else "89afbf")
		_part(1,Vector3(x*.68,-2.39,-5.),Vector3(2.55,2.76+.39*sin(i),1.67),"467570" if evening else "8ccc88")
	if evening:
		for i in 21:
			_part(1,Vector3((i-10)*.76,1.94+.79*sin(4.*i),-11.),Vector3.ONE*(.046+.019*cos(i)),IVORY)
	else:
		for x:float in [-7.,-2.7,3.8,8.]:
			for j in range(-1,2):
				_part(1,Vector3(x+j*.72,1.84+.46*cos(x)-.21*absi(j),-11.),Vector3(1.56,.69,.86),"fffdf6")

func _deck() -> void:
	_box(0,-.12,.8,11.,.12,5.5,"ab6744")
	for j in 12:
		for i in range(-3,4):
			var wood:String = ["efb37b","f9c892","edb87e","f5bc87"][posmod(i+j*3,4)]
			_box(2.14*i+.71*(j%3),-.033,-1.65+j*.45,2.13,.066,.44,wood)
	for i in range(-14,15):
		_box(.36*i,.65,-1.76,.083,1.19,.086,IVORY)
	_box(0,.13,-1.76,10.4,.15,.15,IVORY)
	pad(0,1.19,-1.76,10.4,.135,.25,.054,IVORY)
	for s:float in [-1.,1.]:
		_box(4.23*s,1.62,-1.76,.14,3.24,.14,IVORY)
		# Low pots at the near corners frame the planting bench.
		var x := 3.04*s
		rod(Vector3(x,0,.72),Vector3(x,.56,.72),.39,"62bcb3")
		rod(Vector3(x,.49,.72),Vector3(x,.59,.72),.42,IVORY)
		for i in range(-3,4):
			var a := i*.36
			var leaf := Vector3(x+.36*sin(a),.57+.33*cos(a),.72+.11*sin(i*4.))
			_part(1,leaf,Vector3(.24,.89,.17),LEAVES[posmod(i,3)],a)

func _lanterns() -> void:
	var globe := SphereMesh.new()
	globe.radius = .069
	globe.height = .146
	globe.radial_segments = 12
	globe.rings = 6
	var last := Vector3(-4.23,3.21,-1.68)
	for i in range(-11,13):
		var x := i*4.23/12.
		var p := Vector3(x,2.82+.39*pow((absf(x)-2.115)/2.115,2.),-1.68)
		_part(0,last.lerp(p,.5),Vector3(last.distance_to(p)+.01,.021,.021),"685440",atan2(last.y-p.y,x-last.x))
		last = p
		if i%2==0: continue
		_box(x,p.y-.04,p.z,.063,.09,.063,"ab7046")
		var glow:StandardMaterial3D = surface(globe,p+Vector3.DOWN*.129,"fff2bc").material_override
		glow.emission_enabled = true
		glow.emission = Color("ffb644")
		glow.emission_energy_multiplier = 2.1 if evening else .36

func _citrus() -> void:
	var base := Vector3(-3.14,0,-.56)
	var pot := rod(base,base+Vector3.UP*.7,.5,"dc7651")
	pot.mesh.bottom_radius = .39
	rod(base+Vector3.UP*.56,base+Vector3.UP*.64,.51,IVORY)
	rod(base+Vector3.UP*.64,base+Vector3.UP*.75,.54,"f39664")
	rod(base+Vector3.UP*.74,base+Vector3.UP*.76,.46,"784831")
	rod(base+Vector3.UP*.76,base+Vector3.UP*1.96,.088,"915431")
	for i in range(-1,2):
		var fork := base+Vector3(i*.43,1.67-.22*absi(i),0)
		if i: rod(base+Vector3.UP*1.04,fork,.051,"915431")
		_part(1,fork+Vector3.UP*.34,Vector3(.93,1.16,.94),LEAVES[1 if i==0 else 0])
	for i in 9:
		var a := i*TAU/9.
		var p := base+Vector3(.66*sin(a),1.95+.51*cos(a),.26)
		_part(1,p,Vector3(.59,.62,.57),LEAVES[1 if i%3 else 0],a)
		var fruit := p+Vector3(.09*cos(i*3.),-.11,.26)
		_part(1,fruit,Vector3.ONE*.238,"ffab29")
		_part(1,fruit+Vector3(.057,.117,0),Vector3(.17,.067,.089),LEAVES[2],-.56)

func _trellis() -> void:
	pad(3.39,.31,-.96,1.76,.62,.91,.087,"68b9ac")
	pad(3.39,.6,-.96,1.86,.13,.98,.061,IVORY)
	_box(3.39,.67,-.96,1.68,.03,.79,"764e37")
	for j in 5:
		_box(3.39,.9+.41*j,-1.23,1.81,.071,.068,"d99c61")
	for i in range(-1,2):
		var x := 3.39+.62*i
		_box(x,1.71,-1.19,.079,2.16,.083,"edb97d")
		for j in (10-2*absi(i)):
			var p := Vector3(x+.097*sin(j*1.8+i),.77+j*.21,-1.09)
			var s := 1. if j%2 else -1.
			_part(1,p,Vector3(.18,.43,.14),LEAVES[0],.42*s)
			_part(1,p+Vector3(s*.14,.04,.05),Vector3(.21,.44,.15),LEAVES[1+j%2],s*1.01)
			if (i+j)%3: continue
			p.z += .134
			var col := "ff8d82" if j%2 else IVORY
			for k in 5:
				var a := k*TAU/5.
				_part(1,p+Vector3(sin(a),cos(a),0)*.104,Vector3(.14,.19,.094),col,a)
			_part(1,p+Vector3.BACK*.053,Vector3.ONE*.132,"ffb630")
