extends "res://scripts/morning/transit/kit.gd"
const WOOD := "9e512d"
const TRIM := "eeb579"
const NAVY := "164561"
const MILK := "fff0ca"
const JADE := "1f9294"
const Kit = preload("res://scripts/morning/transit/kit.gd")
var rice := []

func make(font:Font) -> void:
	lettering = font
	# End observation saloon. Panoramic glazing wraps around seat A.
	_box(0,-.142,2.12,24.,.27,9.2,"b46d4c")
	for i in 60: _box(i*.395-11.5,-.005,2.12,.016,.019,9.21,WOOD)
	pad(0,.58,-2.154,24.,1.21,.47,.13,TRIM)
	pad(0,1.22,-2.144,24.,.148,.633,.066,WOOD)
	pad(0,5.418,-2.15,24.,.73,.46,.12,MILK)
	pad(0,5.07,-2.19,24.,.132,.49,.053,NAVY)
	for x in [-5.27,3.34,6.71]:
		pad(x,3.11,-2.282,.46,4.04,.45,.215,NAVY)
		pad(x,3.11,-2.13,.19,4.04,.41,.092,TRIM)
		for j in 8:
			var f := sin(j*PI/7.)
			pad(x-.474+j*.135,3.157,-1.88+.09*cos(j*3.),.184,3.77,.21,.083,"e3834b" if j%2 else "ffa963").rotation.z = (.18*j-.649)*.116
		pad(x,2.8,-1.769,1.123,.245,.58,.111,WOOD)
	for h in [1.298,4.94]: _box(0,h,-2.13,24.,.065,.306,"ffb04e")
	for i in 2:
		var x := (i*2.-1.)*1.162
		pad(x,.36,.017,2.3,.688,1.66,.29,NAVY)
		pad(x,.624,.033,2.313,.324,1.789,.159,"53bdb6")
		pad(x,1.484,-.896,2.33,2.32,.633,.28,NAVY)
		pad(x,1.478,-.724,2.248,2.192,.529,.25,JADE)
		pad(x,2.452,-.826,1.901,.575,.719,.213,MILK)
		pad(2.478*(i*2-1),.72,.052,.21,.77,1.68,.1,NAVY)
		pad(2.478*(i*2-1),1.169,.03,.312,.191,1.87,.092,TRIM)
	# Oak luggage shelf, brass rails and an enamel coach number.
	for y in [.27,1.82,4.756]:
		pad(4.48,y,-.78,2.388,.193,2.046,.087,WOOD)
		rod(Vector3(3.33,y+.138,.213),Vector3(5.63,y+.138,.213),.058,"e2963f")
	for x in [3.34,5.66]: _box(x,2.526,-.731,.169,5.06,1.95,TRIM)
	pad(4.46,3.52,-1.586,1.78,1.8,.177,.079,NAVY)
	label("02",4.46,3.746,-1.467,.686,MILK)
	label("海 风 号",4.46,3.07,-1.467,.279,"ffc072")
	for x in [-5.23,3.31]:
		rod(Vector3(x,5.53,-1.41),Vector3(x,4.672,-1.41),.061,WOOD)
		pad(x,4.68,-1.41,.68,.32,.68,.113,"fff6bc")
	# Small shared table and bentwood tray.
	rod(Vector3(0,0,1.823),Vector3(0,.97,1.823),.12,NAVY)
	pad(0,.94,1.823,2.34,.148,1.09,.07,TRIM)
	pad(0,1.029,1.827,1.71,.11,.826,.05,WOOD)
	pad(0,1.08,1.827,1.624,.052,.768,.023,MILK)
	for s in [-1.,1.]:
		var ball := Kit.new()
		add_child(ball)
		rice.append(ball)
		ball._part(1,Vector3.ZERO,Vector3(.451,.431,.312),"fffbe4")
		ball.pad(0,-.081,.039,.197,.241,.28,.04,"233f3b")
		ball._part(1,Vector3(0,.181,.064),Vector3(.128,.091,.124),"eb6542")
		ball._batch()
		rod(Vector3(.686*s,1.09,1.65),Vector3(.686*s,1.479,1.65),.127,"ffaf35")
		rod(Vector3(.686*s,1.47,1.65),Vector3(.686*s,1.509,1.65),.143,MILK)
	_batch()

static func suitcase() -> Node3D:
	var bag := Kit.new()
	bag.pad(0,.588,0.,.951,1.017,.541,.119,"dc6533")
	bag.pad(0,.58,.245,.876,.887,.138,.059,"ffa240")
	for s in [-1.,1.]:
		bag.rod(Vector3(s*.159,.96,0),Vector3(s*.159,1.497,0),.033,NAVY)
		bag.pad(.309*s,.59,.324,.074,.816,.053,.019,MILK)
		bag._part(1,Vector3(s*.33,.109,0.),Vector3.ONE*.219,NAVY)
	bag.pad(0,1.495,0,.475,.094,.145,.046,NAVY)
	bag.paw(0,.51,.319,.739,JADE)
	bag._batch()
	return bag
