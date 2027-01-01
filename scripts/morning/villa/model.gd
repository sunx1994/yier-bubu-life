extends "res://scripts/morning/transit/kit.gd"
## Modular timber house. Each level is a cutaway at its own world height.
const WOOD := "98583d"
const OAK := "cb8451"
const WHITE := "fff3d6"
const GOLD := "ffb635"
const RED := "d84639"
const GREEN := "388269"
var style := 0
var roof := "c65036"
var trim := "f59559"
var wall := "ffe3b7"
var snow := false
var leaves := "92bf5a"
var flowers := []

func build_model(level:int,variant:int,dusk:bool,winter:bool) -> void:
	style = variant
	evening = dusk
	snow = winter
	if style:
		roof = "286177"
		trim = "58a6a0"
		wall = "ffeace"
		leaves = "5ea78a"
	if level==0: yard()
	else: interior(level)
	_batch()

func oval(x:float,y:float,z:float,w:float,h:float,d:float,col:String,tilt:=0.) -> void:
	_part(1,Vector3(x,y,z),Vector3(w,h,d),col,tilt)

func bloom(x:float,y:float,z:float,s:float,col:String) -> void:
	_box(x,y-.27*s,z,.043*s,.51*s,.043*s,GREEN)
	oval(x-.105*s,y-.27*s,z,.27*s,.11*s,.1*s,GREEN,.45)
	for i in 5:
		var a := TAU*i/5.
		oval(x+.105*s*cos(a),y+.105*s*sin(a),z,.18*s,.18*s,.14*s,col)
	oval(x,y,z+.06*s,.15*s,.15*s,.12*s,GOLD)

func window(x:float,y:float,z:float,w:float,h:float,box:bool) -> void:
	pad(x,y,z,w+.27,h+.26,.21,.09,WOOD)
	pad(x,y,z+.076,w+.13,h+.12,.19,.068,WHITE)
	_box(x,y,z+.18,w-.062,h-.063,.055,"ffd078" if evening else "72b4c8")
	for side in [-1,1]:
		_part(0,Vector3(x+side*w*.27,y,z+.215),Vector3(.09,.75*h,.016),"fff3ad" if evening else "a7d9e1",.32)
	_box(x,y,z+.23,w,.085,.08,WHITE)
	_box(x,y,z+.23,.085,h,.08,WHITE)
	pad(x,y-h*.5-.11,z+.15,w+.44,.16,.46,.05,OAK)
	if not box: return
	pad(x,y-h*.5-.15,z+.36,w+.2,.37,.39,.065,trim)
	for i in 8:
		var u := x+w*(i/7.-.5)
		oval(u,y-h*.5+.024,z+.32,.43,.34,.38,GREEN)
		bloom(u,y-h*.5+.23+.08*sin(i*3.),z+.5,.79,[RED,WHITE,GOLD][i%3])

func gable(x:float,y:float,z:float,w:float,h:float,depth:float) -> void:
	for j in 19:
		_box(x,y+h*(j+.5)/19.,z-.5*depth,w*(1.-j/19.),h/19.+.005,depth,wall)
	var angle := atan2(2.*h,w)
	var span := Vector2(w*.5,h).length()+.18
	for side in [-1,1]:
		var at := Vector3(x+side*w*.25,y+h*.5,z-.5*depth)
		_part(0,at,Vector3(span,.27,depth+.64),roof,side*angle)
		for j in 11:
			var d := j*.104
			_part(0,Vector3(x+side*w*.5*d,y+h*(1.-d)+.11,z-.5*depth),Vector3(span*.141,.18,depth+.7),("fffbf2" if snow else (trim if j%2==1 else roof)),side*angle)
		_part(0,Vector3(at.x,at.y-.05,z+.39),Vector3(span+.1,.22,.13),WHITE,side*angle)
	rod(Vector3(x,y+h+.14,z-depth-.3),Vector3(x,y+h+.14,z+.41),.156,roof)

func house() -> void:
	var width := 5.65 if style else 5.1
	for j in 24:
		_box(0,.137+j*.258,-2.59,width*2.,.255,5.1,wall if j%2 else ("f6dfbd" if style else "ffdaab"))
	for s in [-1,1]:
		_box(s*(width-.085),3.05,0,.18,6.12,.23,WHITE)
		for j in 2:
			window(s*3.18,1.72+j*3.02,.024,2.03 if style else 1.85,1.53,true)
	_box(0,.21,0,width*2.,.42,.24,OAK)
	_box(0,3.24,.02,width*2.+.18,.22,.27,WOOD)
	# Long ridge with a projecting central dormer.
	for s in [-1,1]:
		for j in 12:
			var y := 7.91-j*.154
			_box(0,y,-2.6+s*j*.277,width*2.+.93,.218,.4,"edf9ff" if snow else (roof if j%2 else ("396b78" if style else "d06045")))
		_box(0,6.14,-2.6+s*3.17,width*2.+1.,.205,.216,WHITE)
	rod(Vector3(-width-.5,8.,-2.6),Vector3(width+.5,8.,-2.6),.147,roof)
	pad(-3.88,7.57,-2.18,.87,1.96,.92,.06,"bd6645")
	for j in 4: _box(-3.88,7.49+j*.26,-2.18,.9,.044,.955,"f6ad76")
	pad(-3.88,8.59,-2.18,1.1,.22,1.08,.06,WHITE)
	_box(0,4.69,-.11,3.43,3.02,1.44,wall)
	gable(0,6.1,.62,3.55,1.91,2.27)
	window(0,4.93,.63,1.69,1.6,false)
	oval(0,6.62,.66,.73,.73,.105,roof)
	paw(0,6.53,.74,.94,WHITE)
	pad(0,1.55,.143,2.23,3.05,.39,.18,WOOD)
	pad(0,1.51,.29,1.98,2.95,.26,.12,"478780" if not style else "c0553c")
	window(0,2.,.385,1.24,.83,false)
	pad(0,.77,.45,1.56,.77,.093,.042,trim)
	oval(.68,1.22,.546,.21,.21,.23,GOLD)
	for i in 2: pad(0,.065+i*.11,.7,3.48-i*.35,.13,1.68-i*.47,.052,WHITE)
	for s in [-1,1]:
		_box(s*1.44,1.59,1.14,.17,3.18,.17,WHITE)
		_box(s*1.44,.52,1.14,.32,1.01,.32,OAK)
		oval(s*1.19,2.48,.65,.28,.4,.27,"ffe484")
		_box(s*1.19,2.7,.63,.34,.101,.31,WOOD)
	for i in 13:
		pad((i-6)*.285,3.09,.9,.29,.16,1.87,.066,trim if i%2 else WHITE).rotation.x = .15
	if style:
		for s in [-1,1]:
			gable(s*3.42,6.08,.17,3.03,1.44,1.85)
			oval(s*3.42,6.62,.25,.57,.57,.13,roof)
		for j in 12: _box((j-5.5)*.29,3.79,1.24,.075,.91,.08,WHITE)
		_box(0,4.22,1.24,3.49,.12,.18,OAK)

func yard() -> void:
	var grass := "e4f5ff" if snow else "a8cd68"
	_box(0,-.2,0,68.,.36,58.,grass)
	for j in 14:
		var x := (j-6.5)*3.
		oval(x,1.,-11.-sin(j),11.,10.+4.*sin(j*1.5),8.,"9bccac" if j%2 else "86bcb2")
		if j%3==1:
			for k in 3: oval(x+k*.9,8.46+sin(j)+.35*(k%2),-9.,2.74,1.13,1.07,"fffcf5")
	for s in [-1,1]:
		for i in 6: _tree(s*(7.+i*1.68),-4.+sin(i*4.)*3.,1.+.32*sin(i*3.4))
		for j in 12:
			var x:float = s*(1.46+j*.6)
			pad(x,.47,6.94,.38,.95,.15,.07,WHITE)
			oval(x,.92,6.94,.38,.34,.15,WHITE)
			oval(s*7.82,.46,6.19-j*.83,2.21,1.19,1.71,leaves)
			bloom(s*(3.08+j*.36),.62+.2*sin(j),5.37+.41*sin(2.*j),1.04,[RED,GOLD,WHITE][j%3])
		for h in [.27,.72]: _box(s*5.,h,6.84,7.12,.13,.1,OAK)
		for i in 5:
			oval(s*(3.4+i*.64),.38,1.01,1.34,.92,.98,GREEN)
			bloom(s*(3.4+i*.64),.97,1.28,1.2,WHITE if i%2 else GOLD)
	# Fruit tree, stepping stones and a mailbox.
	rod(Vector3(-5.76,0,2.75),Vector3(-5.76,3.24,2.75),.27,WOOD)
	for j in 7:
		oval(-5.76+cos(j)*.89,3.32+sin(j)*.85,2.75+.47*cos(j*4.),2.69,2.53,2.18,["719f52",leaves,"b3d965"][j%3] if not snow else WHITE)
	for j in 12: oval(-5.76+sin(j*2.1)*1.4,3.34+cos(j*1.36)*1.2,4.07,.34,.35,.35,"ff8868" if not style else GOLD)
	for j in 11:
		pad(.13*sin(j*4.),.005,1.4+j*.59,1.9+.2*cos(j),.069,.5,.033,["ffe3b8","f7d799"][j%2])
	pad(4.35,.82,4.04,.19,1.65,.18,.07,WOOD)
	pad(4.35,1.68,4.04,1.15,.8,.8,.21,RED)
	pad(4.35,1.75,4.46,.75,.115,.05,.022,WOOD)
	paw(4.35,1.5,4.46,.52,WHITE)
	for i in 68:
		var x := sin(i*1.59)*6.91
		if absf(x)>1.45: oval(x,.01,1.25+fmod(i*2.12,5.4),.27,.05,.165,"e5ed89" if not snow else WHITE)
	# Persistent three-day border planted in front of the porch.
	pad(-2.93,.226,4.14,2.27,.45,.91,.1,OAK)
	pad(-2.93,.445,4.14,2.08,.094,.79,.046,"855030")
	for j in 3:
		var plant := Node3D.new()
		add_child(plant)
		plant.position = Vector3(-3.65+j*.72,.48,4.14)
		flowers.append(plant)
		var stem := surface(BoxMesh.new(),Vector3(0,.29,0),GREEN)
		stem.scale = Vector3(.064,.58,.05)
		stem.reparent(plant,false)
		for k in 6:
			var petal := surface(SphereMesh.new(),Vector3(.19*cos(k*PI/3.),.61+.19*sin(k*PI/3.),0),[RED,GOLD,"f198ae"][j])
			petal.scale = Vector3(.31,.31,.17)
			petal.reparent(plant,false)
		var heart := surface(SphereMesh.new(),Vector3(0,.61,.087),WHITE)
		heart.scale = Vector3.ONE*.225
		heart.reparent(plant,false)
	house()

func interior(level:int) -> void:
	var loft := level==2
	var coat := "92b6ac" if loft else "ffce91"
	for j in 15:
		for i in 6:
			_box(-6.25+i*2.5+.65*(j%2),-.14,-3.41+j*.49,2.48,.28,.483,["f5be84","e6aa70","f6c894"][(i+2*j)%3])
	_box(0,2.85,-3.59,14.,5.78,.2,wall)
	_box(0,.82,-3.44,14.,1.64,.16,coat)
	_box(0,1.62,-3.3,14.,.13,.14,OAK)
	for x in [-6.84,6.84]:
		_box(x,2.68,0,.17,5.4,7.33,coat)
		_box(x*.926,2.6,-3.3,.25,5.33,.27,WOOD)
	for j in 26: _box(-6.2+j*.49,.83,-3.31,.045,1.52,.04,WHITE)
	window(0,2.97,-3.31,3.78,2.79,false)
	for s in [-1,1]:
		for k in 4:
			oval(s*(1.8+.16*k),2.92,-2.78,.31,3.94,.29,trim if k%2 else roof)
		_box(s*2.04,2.36,-2.7,.87,.18,.21,GOLD)
	rod(Vector3(-2.69,4.72,-2.9),Vector3(2.69,4.72,-2.9),.089,WOOD)
	for i in 3:
		oval(0,.021+i*.017,.1,8.8-.43*i,.056,4.87-.31*i,[roof,WHITE,"ffda86" if loft else "90c6aa"][i])
	for s in [-1,1]:
		for i in 3: oval(2.65*s+.15*sin(i),.075,.91-.45*i,.31,.043,.26,WHITE)
	if loft:
		# Shelves, reading nook, brass lamp, open stair landing.
		for x in [-4.45,4.45]:
			pad(x,1.84,-2.69,2.43,3.71,.82,.092,WOOD)
			for j in 4:
				_box(x,.58+j*.85,-2.23,2.14,.76,.1,"794735")
				for k in 8:
					var h := .47+.22*absf(sin(k*7.+j))
					var u:float = x-.91+k*.26
					var y := .21+j*.85+h*.5
					_box(u,y,-2.03,.219,h,.4,["df6854","ffc759",GREEN,"6598b5",WHITE][(j+k)%5])
					_box(u,y+.11,-1.818,.19,.035,.022,WHITE)
		for i in [-1,1]:
			pad(i*.91,.33,-.93,1.92,.56,1.39,.27,trim)
			pad(i*.91,.96,-1.52,1.92,1.34,.37,.18,"ef906a")
		rod(Vector3(-3.32,0,-.86),Vector3(-3.32,2.58,-.86),.066,WOOD)
		pad(-3.32,.1,-.86,.85,.19,.72,.09,OAK)
		var shade := CylinderMesh.new()
		shade.bottom_radius = .61
		shade.top_radius = .36
		shade.height = .83
		surface(shade,Vector3(-3.32,2.56,-.86),"ffcd69")
		oval(-3.32,2.17,-.86,.68,.32,.68,WHITE)
		for j in 7: _box(3.32,.57,-1.6+j*.52,.087,1.18,.092,WOOD)
		pad(3.32,1.18,0,.18,.19,3.58,.075,OAK)
		_box(4.67,.038,0,2.49,.084,3.32,WOOD)
		for j in 6: _box(4.67,.082,1.41-j*.55,2.41,.045,.48,"bd7743")
	else:
		# Nine stair treads and a brick hearth.
		# Continue the stairwell above the cutaway and leave the landing unobstructed.
		_box(0,7.44,-3.59,14.,3.46,.2,wall)
		_box(6.84,7.19,0,.17,3.67,7.33,coat)
		pad(4.56,5.54,-3.4,3.27,3.18,.23,.11,WOOD)
		pad(4.56,5.49,-3.22,3.02,3.01,.18,.089,trim)
		_box(4.56,5.51,-3.111,.059,3.,.044,WOOD)
		for k in [-1,1]:
			oval(4.56+.24*k,5.37,-3.07,.18,.18,.15,GOLD)
			paw(4.56+.74*k,5.97,-3.09,1.02,WHITE)
		for j in 9:
			var h := .44*(j+1)
			_box(4.56,h*.5,1.48-j*.55,3.03,h,.53,OAK)
			pad(4.56,h,1.49-j*.55,3.16,.111,.61,.05,WHITE)
			for s in [-1,1]: _box(4.56+s*1.49,h+.53,1.49-j*.55,.1,1.04,.12,WOOD)
		for x in [3.07,6.05]: rod(Vector3(x,1.43,1.57),Vector3(x,5.02,-2.99),.095,WOOD)
		_box(-4.44,1.48,-2.4,2.89,2.92,1.66,"b95137")
		for j in 7:
			for i in 4: _box(-5.53+i*.73,j*.38+.23,-1.55,.69,.352,.105,"d5684a" if (i+j)%2 else "e88254")
		pad(-4.44,2.86,-2.26,3.36,.29,2.04,.089,WOOD)
		pad(-4.44,.97,-1.46,1.78,1.82,.22,.109,"533032")
		for i in 7:
			oval(-5.04+i*.2,.56,-1.266,.46,.74+.45*sin(i*2.1),.24,RED if i%2 else GOLD,.22*sin(i))
		window(-4.44,3.93,-3.37,1.53,1.17,false)
		pad(0,.5,-1.84,4.,.75,.9,.11,OAK)
		pad(0,.971,-1.84,4.23,.24,1.08,.085,WOOD)
		for i in 4:
			oval(-1.34+i*.39,1.23,-1.88,.37,.35,.37,RED if i%2 else GOLD)
		oval(1.1,1.42,-1.84,.83,.76,.72,trim)
		rod(Vector3(.9,1.32,-1.84),Vector3(.44,1.73,-1.84),.104,trim)
		pad(1.1,1.79,-1.84,.36,.126,.36,.052,WOOD)
	for x in [-4.74,4.74]:
		if x>0 and not loft: continue
		pad(x,.36,2.22,.86,.72,.86,.135,trim)
		for i in 6: oval(x+.3*sin(i),1.02,2.24+.21*cos(i),.34,1.03,.37,leaves,.67*sin(i))
