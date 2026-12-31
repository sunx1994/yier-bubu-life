extends "res://scripts/morning/transit/kit.gd"
## The kiosk opens onto the bay. Props and the travelling card use local coordinates.
const Kit = preload("res://scripts/morning/transit/kit.gd")
const CREAM := "fff2cd"
const INK := "174760"
const TEAL := "168887"
const MINT := "65dbca"
const RED := "ef493e"
const GOLD := "ffbd43"
const WOOD := "9a5635"
const OAK := "ecaa63"
const SLOT := Vector3(3.86,2.13,.78)
var cards:Array[Node3D] = []

func make(face:Font) -> void:
	lettering = face
	_deck()
	_counter()
	_awning()
	_planter(-5.08,.04,1.04)
	_planter(-4.08,.58,.66)
	_planter(5.14,-.27,.84)
	_mailbox()
	_batch()

func _deck() -> void:
	_box(0,-.21,.97,22,.31,10.4,WOOD)
	for i in range(-15,15):
		var x := (i+.5)*.73
		_box(x,-.05,.98,.719,.1,10.36,["ffd9a0","ffdfa8","f9ce94"][(i+15)%3])
		for z in [-3.91,2.19]: _box(x,.002,z,.052,.005,.052,"b37750")
	for i in range(-5,6):
		_box(i*2.,.6,-3.88,.135,1.2,.135,CREAM)
		_part(1,Vector3(i*2.,1.24,-3.88),Vector3.ONE*.212,GOLD)
	for y in [.38,1.09]: _box(0,y,-3.88,22,.106,.154,CREAM)

func _counter() -> void:
	# Keep the central window clear behind the two customers.
	_box(0,.6,-1.77,9.22,1.2,1.61,"783f2b")
	for i in range(-14,15):
		_box(i*.309,.6,-.927,.296,.97,.08,"2da59d" if i%2 else TEAL)
	for y in [.104,1.116]: pad(0,y,-.91,9.3,.153,.146,.062,OAK)
	pad(0,1.231,-1.7,9.58,.195,1.99,.081,WOOD)
	pad(0,1.359,-1.7,9.64,.1,2.04,.048,"ffcb83")
	for side in [-1.,1.]:
		var x:float = 3.48*side
		_box(x,2.67,-2.44,2.38,2.57,.161,"87472d")
		for i in range(-4,5):
			_box(x+i*.25,2.63,-2.33,.24,2.44,.095,"c47e48" if i%2 else "cc8b50")
		for dx in [-1.11,1.11]:
			_box(x+dx,2.63,-1.88,.136,2.56,1.18,OAK)
			_box(x+dx,2.63,-1.29,.14,2.56,.084,WOOD)
		for y in [2.43,3.67]:
			pad(x,y,-1.82,2.4,.142,1.25,.053,WOOD)
			_box(x,y,-1.186,2.27,.063,.034,"ffc17a")
		for i in 2:
			var item := gift(i)
			item.position = Vector3(x+(i-.5)*.97*side,1.846,-1.43)
			item.rotation.y = -.22*side
			add_child(item)
			var chime := gift(2)
			chime.position = Vector3(x+(i-.5)*.942,3.139,-1.58)
			chime.rotation.y = .33*(i-.5)
			add_child(chime)
		var beam:float = side*4.67
		_box(beam,2.,-1.05,.237,4.,.264,WOOD)
		for y in [.42,3.64]:
			_box(beam,y,-1.05,.314,.72,.331,TEAL)
			_box(beam,y+.35,-1.05,.352,.104,.366,GOLD)
		_part(0,Vector3(beam-side*.403,3.5,-1.03),Vector3(.135,1.22,.195),OAK,side*PI*.25)

func _awning() -> void:
	_box(0,3.952,-.49,9.82,.189,.25,WOOD)
	for i in range(-8,9):
		var tint := TEAL if i%2==0 else CREAM
		var x := i*.605
		pad(x,4.46,-1.82,.607,.141,3.16,.056,tint).rotation.x = .304
		_box(x,3.907,-.318,.605,.225,.146,tint)
		_part(1,Vector3(x,3.803,-.318),Vector3(.605,.435,.152),tint)
	for side in [-1.,1.]:
		var last := Vector3(2.07*side,3.92,-.195)
		for i in 6:
			var sag := .446*sin((i+1)*PI/6.)
			var end := Vector3(side*(2.07+.491*(i+1)),3.92-sag,-.195)
			rod(last,end,.022,"f9d998")
			var flag := PrismMesh.new()
			flag.size = Vector3(.365,.404,.042)
			var pennant := surface(flag,last.lerp(end,.5)+Vector3(0,-.181,.025),[RED,GOLD,MINT][i%3])
			pennant.rotation.z = PI+atan((end.y-last.y)/(end.x-last.x))
			last = end
	# Raised sun and waves on the enamel sign.
	pad(0,4.33,-.158,4.53,1.094,.291,.145,GOLD)
	pad(0,4.33,-.073,4.41,.967,.227,.112,INK)
	label("晴海小铺",.453,4.33,.061,.693,CREAM)
	_part(1,Vector3(-1.427,4.42,.059),Vector3(.52,.52,.114),GOLD)
	for i in 5:
		var a := (i-2)*.218
		_part(1,Vector3(-1.427+a,4.231+.045*cos(i*2.),.107),Vector3(.323,.153,.085),MINT)
	for x in [-2.026,2.026]: _part(1,Vector3(x,4.33,.054),Vector3.ONE*.085,GOLD)

func _planter(x:float,z:float,s:float) -> void:
	_taper(self,Vector3(x,0,z),.372*s,.495*s,.702*s,"d16c45")
	_taper(self,Vector3(x,.547*s,z),.521*s,.521*s,.138*s,CREAM)
	for i in range(-5,6):
		var a := i*.243
		var p := Vector3(x,.636*s,z+.23*s*sin(i*4.12))
		var dir := Vector3(sin(a),cos(a),0)*s
		var h := 1.324-.093*absi(i)+.164*cos(i*4.)
		_part(1,p+dir*h*.425,Vector3(.305,h,.188)*s,["27865d","58af5d","89c759"][(i+6)%3],a)
		if i%2==0: continue
		var flower := p+dir*h*.814+Vector3.BACK*.227*s
		for j in 5:
			var angle := TAU*j/5.
			_part(1,flower+Vector3(sin(angle),cos(angle),0)*.102*s,Vector3(.132,.206,.085)*s,CREAM if i%3 else "ff887e",angle)
		_part(1,flower+Vector3.BACK*.05*s,Vector3.ONE*.146*s,GOLD)

func _mailbox() -> void:
	var x := SLOT.x
	var z := SLOT.z
	pad(x,.083,z,1.21,.166,.94,.082,INK)
	pad(x,.201,z,.971,.135,.716,.063,"bc332e")
	rod(Vector3(x,.244,z),Vector3(x,.858,z),.267,RED)
	for y in [.31,.72]: rod(Vector3(x,y,z),Vector3(x,y+.063,z),.289,GOLD)
	pad(x,1.399,z,1.239,1.245,.849,.181,RED)
	pad(x,1.381,z+.382,1.023,1.014,.119,.059,"bf312e")
	pad(x,1.381,z+.411,.956,.943,.096,.046,RED)
	pad(x,2.003,z,1.358,.182,.976,.087,"c63231")
	pad(x,2.073,z,1.36,.092,.948,.044,RED)
	pad(x,2.119,z,1.133,.022,.225,.01,GOLD)
	_box(x,SLOT.y,z,1.022,.006,.137,"472e32")
	# Brass flap, envelope relief and a tiny keyhole.
	pad(x,1.52,z+.468,.601,.37,.045,.022,CREAM)
	for side in [-1.,1.]:
		_part(0,Vector3(x+side*.139,1.592,z+.497),Vector3(.031,.337,.018),"b03932",side*.986)
	label("晴 海",x,1.17,z+.469,.174,CREAM)
	_part(1,Vector3(x+.377,1.17,z+.464),Vector3(.119,.119,.05),GOLD)
	_box(x+.377,1.17,z+.491,.018,.048,.006,INK)
	for i in 3: _postcard(i)

func _postcard(kind:int) -> void:
	var card := Kit.new()
	cards.append(card)
	add_child(card)
	card.visible = false
	card.pad(0,0,0,.94,.59,.044,.02,"fffae4")
	card._box(-.227,0,.024,.394,.494,.009,["ffb196","79d7ef","f7a092"][kind])
	card._part(1,Vector3(-.309,.089,.029),Vector3(.139,.139,.013),GOLD)
	card._box(-.227,-.144,.032,.394,.206,.009,TEAL if kind!=2 else "855a97")
	if kind==0:
		card._box(-.133,.011,.039,.084,.226,.012,CREAM)
		card._box(-.133,.058,.045,.089,.059,.011,RED)
		card._box(-.133,.137,.042,.137,.048,.018,RED)
	elif kind==1:
		card._box(-.185,.024,.043,.017,.212,.012,INK)
		card._part(1,Vector3(-.139,.021,.041),Vector3(.089,.164,.014),"12699a",.31)
		card._box(-.183,-.078,.046,.218,.049,.012,CREAM)
	else:
		card._box(-.227,-.191,.042,.394,.112,.008,"ffcf8f")
		card._box(-.306,-.077,.042,.115,.017,.01,CREAM)
	card._box(.317,.15,.025,.172,.156,.012,RED)
	card.paw(.317,.14,.034,.156,CREAM)
	for i in 3: card._box(.223,.007-i*.079,.027,.34,.022,.012,"9a7250")
	card._batch()

func post(progress:float,kind:int) -> void:
	for letter in cards: letter.visible = false
	var card := cards[kind]
	card.visible = progress>0. and progress<1.
	if not card.visible: return
	var fly := smoothstep(0.,.7,progress)
	var drop := smoothstep(.7,1.,progress)
	var lift := sin(fly*PI)
	card.position = Vector3(1.85,1.48,1.32).lerp(SLOT+Vector3.UP*.399,fly)
	card.position.y += .956*lift-.752*drop
	card.rotation = Vector3(-.216*lift,.28*lift,.265*(1.-fly)-.49*lift)

static func _taper(m:Kit,p:Vector3,base:float,top:float,h:float,tint:String) -> void:
	var mesh := CylinderMesh.new()
	mesh.radial_segments = 16
	mesh.bottom_radius = base
	mesh.top_radius = top
	mesh.height = h
	m.surface(mesh,p+Vector3.UP*h*.5,tint)

static func gift(kind:int) -> Node3D:
	var item := Kit.new()
	match kind:
		0: _lighthouse(item)
		1: _sailboat(item)
		_: _chime(item)
	item._batch()
	return item

static func _lighthouse(m:Kit) -> void:
	m._part(1,Vector3(0,-.348,0),Vector3(.801,.176,.511),TEAL)
	for i in range(-2,3):
		m._part(1,Vector3(i*.122,-.329,.188),Vector3(.156,.079,.088),MINT if i%2 else CREAM)
	for i in 3:
		_taper(m,Vector3(0,-.301+.145*i,0),.182-.022*i,.16-.022*i,.145,CREAM if i%2==0 else RED)
	m._box(0,-.222,.17,.084,.139,.018,INK)
	m._part(1,Vector3(0,.063,.128),Vector3(.073,.073,.02),INK)
	_taper(m,Vector3(0,.134,0),.177,.177,.052,INK)
	_taper(m,Vector3(0,.186,0),.111,.111,.113,"ffda58")
	for i in 6:
		var a := TAU*i/6.
		m._box(.11*cos(a),.242,.11*sin(a),.019,.124,.019,INK)
	_taper(m,Vector3(0,.299,0),.176,.04,.109,RED)
	m._part(1,Vector3(0,.413,0),Vector3.ONE*.074,GOLD)

static func _sailboat(m:Kit) -> void:
	m._part(1,Vector3(0,-.379,0),Vector3(.724,.116,.352),MINT)
	m._part(1,Vector3(0,-.253,0),Vector3(.858,.273,.346),"196db8")
	m.pad(0,-.189,0,.854,.063,.312,.031,CREAM)
	for i in range(-1,2):
		m._part(1,Vector3(.194*i,-.265,.159),Vector3(.072,.072,.044),GOLD)
	m._box(-.02,.13,0,.036,.618,.038,WOOD)
	for side in [-1.,1.]:
		var h := .48 if side<0. else .386
		var sail := PrismMesh.new()
		sail.size = Vector3(.321,h,.06)
		sail.left_to_right = .942 if side<0. else .058
		m.surface(sail,Vector3(-.02+.195*side,-.126+h*.5,0),CREAM if side<0. else "36b6ef")
	var flag := PrismMesh.new()
	flag.size = Vector3(.118,.217,.036)
	m.surface(flag,Vector3(.092,.39,0),RED).rotation.z = -PI*.5

static func _chime(m:Kit) -> void:
	var loop := TorusMesh.new()
	loop.outer_radius = .096
	loop.inner_radius = .064
	loop.rings = 16
	loop.ring_segments = 8
	m.surface(loop,Vector3(0,.354,0),GOLD).rotation.x = PI*.5
	for i in range(-4,5):
		var a := i*.297
		var h := .391-.012*absi(i)
		var center := Vector3(0,-.061,0)+Vector3(sin(a),cos(a),0)*h*.5
		m._part(1,center,Vector3(.127,h,.123),"ff9292" if i%2 else "ffbd9d",a)
		m._part(1,center+Vector3.BACK*.057,Vector3(.018,h*.624,.018),CREAM,a)
	m._part(1,Vector3(0,-.043,.058),Vector3(.234,.089,.086),GOLD)
	for i in range(-1,2):
		var x := .184*i
		var y := -.364+.097*absi(i)
		m._box(x,.5*(y+.09),-.02,.019,.09-y,.019,WOOD)
		m._part(1,Vector3(x,y+.129,0),Vector3.ONE*.074,GOLD)
		m._part(1,Vector3(x,y,0),Vector3(.113,.185,.102),MINT if i else TEAL)
		m._part(1,Vector3(x-.014,y+.029,.043),Vector3(.026,.05,.024),CREAM)
