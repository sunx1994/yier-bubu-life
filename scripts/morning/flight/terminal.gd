extends "res://scripts/morning/transit/kit.gd"
## One continuous departures hall. The apron beyond the glass belongs to the world.
const Kit = preload("res://scripts/morning/transit/kit.gd")
const INK := "153c50"
const TEAL := "107875"
const AQUA := "46c7b2"
const IVORY := "fff3d9"
const HONEY := "ffbd52"
const CORAL := "ee674c"
const STEEL := "89a8ac"
const GLASS_Z := -7.5
const BELT_STEP := .225
var passes:Array[Node3D] = []
var ribs := Kit.new()
var sweep:Array[MeshInstance3D] = []
var gate_light := StandardMaterial3D.new()
var belt_light := StandardMaterial3D.new()
var verdict:Label3D

func make(face:Font) -> void:
	lettering = face
	_concourse()
	_check_in()
	_departures()
	_direction(5.58,3.18,"安 检","SECURITY")
	_direction(20.12,4.14,"A3   登机口","GATE")
	_portal()
	_conveyor()
	_cart(5.7,1.05)
	for p in [Vector2(-8.65,-2.15),Vector2(9.84,-4.85),Vector2(23.28,-2.6),Vector2(29.4,-2.6)]:
		_seats(p.x,p.y)
	_plant(-5.29,-.26,1.)
	_plant(7.58,-2.96,1.2)
	_plant(9.21,.03,1.14)
	_plant(20.34,-.41,1.29)
	_plant(26.33,-2.54,.87)
	_queue(-4.27,.86,4.04)
	_queue(10.81,.38,3.74)
	_batch()
	tag(0.)
	inspect(0.)

func _concourse() -> void:
	# Limestone pavers, terrazzo border and brass inlay.
	_box(10,-.19,2.5,60,.34,20,"c0af98")
	for i in range(-10,20):
		for j in 10:
			_box(i*2+1,-.052,j*2-6.5,1.985,.104,1.985,"f9e9d2" if (i+j)%2 else "f5e2c9")
	for x in [-4.66,4.66,11.16,18.66]:
		_box(x,.003,4.1,.13,.006,13.2,"529c97")
		_box(x+.15,.003,4.1,.043,.006,13.2,"d4964f")
	for x in [0.,14.]:
		_box(x,.004,3.49,5.35,.008,.08,"d99645")
		for i in range(-12,13): _box(x+i*.215,.005,3.32,.115,.01,.14,"e4ab59")
	# A single clear pane, with frost dots and recessed aluminium mullions.
	var pane := BoxMesh.new()
	pane.size = Vector3(60,8,.026)
	var glass := surface(pane,Vector3(10,4,GLASS_Z),"87dae21c")
	glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	paint["87dae21c"].transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint["87dae21c"].shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for y in [.38,4.98,7.6]:
		_box(10,y,GLASS_Z,60,.105,.24,"77969a")
	_box(10,.174,GLASS_Z,60,.35,.42,IVORY)
	for i in range(-9,12):
		var x := 7.+3.*i
		_box(x,3.88,GLASS_Z,.166,7.76,.36,"648291")
		_box(x,3.88,GLASS_Z+.206,.11,7.76,.066,IVORY)
		for j in 7: _box(x+.32+j*.39,1.23,GLASS_Z+.04,.23,.082,.032,IVORY)
	# Laminated timber vaults. The front skylight stays open above the actors.
	for x in [-29.,-11.,7.,25.]:
		for i in range(12 if x< -11. else 0,20 if x>7. else 24):
			var a := PI*(i+.5)/24.
			var y := 5.86+1.82*sin(a)
			var tilt := -atan(.318*cos(a))
			var mid := Vector3(x+.375+i*.75,y,-3.31)
			_part(0,mid,Vector3(.82,.22,8.42),"ba673b",tilt)
			_box(mid.x,y-.236,-3.31,.32,.36,8.43,"edb36b" if i%2 else "ffcf8d")
			for z in [-6.79,-2.31,.81]:
				_part(0,Vector3(mid.x,y-.32,z),Vector3(.83,.37,.31),IVORY,tilt)
				_part(0,Vector3(mid.x,y-.49,z),Vector3(.838,.091,.339),HONEY,tilt)
	for x in [-11.,7.,25.]:
		var root := Vector3(x,0,-4.35)
		rod(root,root+Vector3.UP*5.68,.42,IVORY)
		rod(root,root+Vector3.UP*.79,.52,TEAL)
		rod(root+Vector3.UP*.77,root+Vector3.UP*.86,.548,HONEY)
		for side in [-1.,1.]:
			_part(0,root+Vector3(.87*side,5.11,0),Vector3(.32,2.45,.62),IVORY,.827*side)
		rod(root+Vector3.UP*4.29,root+Vector3.UP*4.48,.46,HONEY)

func _hang(x:float,y:float,z:float,w:float) -> void:
	for side in [-1.,1.]:
		_box(x+side*w*.392,(y+7.53)*.5,z,.056,7.53-y,.056,INK)

func _check_in() -> void:
	_hang(-.16,5.47,-1.6,7.5)
	pad(-.16,4.65,-1.6,7.5,1.84,.37,.18,INK)
	pad(-.16,4.65,-1.459,7.37,1.714,.163,.08,TEAL)
	label("松 果 国 际 机 场",.69,4.845,-1.351,.674,IVORY)
	label("P I N E C O N E    I N T L    A I R P O R T",.69,4.209,-1.35,.205,"ffdb84")
	# Winged cone and brass rivets in relief.
	for x in [-3.65,3.33]:
		for y in [3.968,5.332]: _part(1,Vector3(x,y,-1.37),Vector3.ONE*.069,HONEY)
	_emblem(-2.93,4.65,-1.345,1.)
	pad(0,.674,-.5,8.7,1.34,1.18,.16,TEAL)
	for i in range(-23,24):
		_box(i*.18,.694,.092,.113,.96,.062,"319a8e")
	pad(0,.134,-.5,8.73,.17,1.21,.079,INK)
	pad(0,1.215,-.5,8.84,.164,1.29,.078,HONEY)
	pad(0,1.336,-.5,8.96,.128,1.39,.063,IVORY)
	for side in [-1.,1.]:
		pad(3.57*side,.699,.157,1.32,.653,.147,.072,INK)
		label("01" if side<0. else "02",3.57*side,.705,.244,.447,HONEY)
	# Check-in display, keypad and passport reader.
	_box(-3.53,1.656,-.62,.22,.51,.191,INK)
	pad(-3.53,2.183,-.61,1.76,.981,.161,.079,INK)
	_box(-3.53,2.183,-.52,1.62,.841,.027,"23596a")
	label("值 机",-3.53,2.315,-.489,.37,IVORY)
	label("CHECK-IN",-3.53,1.974,-.489,.162,HONEY)
	pad(-3.58,1.45,-.128,.93,.1,.479,.047,INK)
	for i in 6:
		for j in 3: _box(-3.9+i*.128,1.506,-.257+j*.126,.101,.024,.093,IVORY)
	pad(-2.88,1.51,-.126,.336,.22,.412,.052,STEEL)
	_box(-2.88,1.623,-.125,.22,.019,.236,INK)
	_box(-2.88,1.638,-.053,.189,.018,.045,AQUA)
	_printer()

func _emblem(x:float,y:float,z:float,s:float) -> void:
	var p := Vector3(x,y,z)
	rod(p,p+Vector3.BACK*.041,.68*s,CORAL)
	for side in [-1.,1.]:
		for j in 3:
			var mid := p+Vector3(side*(.404-.055*j),.108-.132*j,.076)*s
			_part(1,mid,Vector3(.429-.052*j,.122,.084)*s,IVORY,-.38*side)
	for j in 4:
		var n:int = [2,3,2,1][j]
		for i in n:
			var mid := p+Vector3((i-(n-1)*.5)*.167,.204-.169*j,.15)*s
			_part(1,mid,Vector3(.169,.216,.098)*s,HONEY if j%2 else "ffdd80")
	for side in [-1.,1.]:
		_part(1,p+Vector3(.087*side,.391,.11)*s,Vector3(.119,.252,.105)*s,IVORY,.917*side)

func _printer() -> void:
	pad(3.389,1.672,-.391,1.621,.542,.813,.123,INK)
	pad(3.389,1.825,-.42,1.662,.274,.812,.111,"d6e9db")
	pad(3.389,1.961,-.316,1.456,.051,.197,.024,INK)
	_box(3.389,1.602,.031,1.33,.074,.048,AQUA)
	for i in 2:
		var ticket := Kit.new()
		ticket.lettering = lettering
		add_child(ticket)
		passes.append(ticket)
		ticket.pad(0,.343,0,1.31,.686,.056,.026,"fff9de")
		ticket._box(0,.602,.034,1.306,.148,.018,TEAL if i==0 else CORAL)
		ticket.label("SG 608",-.182,.344,.045,.206,INK)
		for j in 8:
			ticket._box(.36+.033*j,.289,.04,.013+.008*(j%3),.366,.018,INK)
		ticket._batch()

func tag(progress:float) -> void:
	for i in passes.size():
		var p := smoothstep(.26*i,.74+.26*i,progress)
		var ticket:Node3D = passes[i]
		ticket.visible = p>.001
		ticket.scale.y = maxf(.001,p)
		ticket.position = Vector3(3.39,1.968+.31*p*(1-i),-.362+i*.088)
		ticket.rotation.z = (.23-.38*i)*p*p

func _departures() -> void:
	var x := -7.85
	_hang(x,5.74,-1.75,6.82)
	pad(x,4.25,-1.75,6.82,3.18,.326,.149,"102f40")
	pad(x,5.348,-1.617,6.574,.757,.115,.054,HONEY)
	# Departure pictogram: tilted fuselage, wing, tail and runway.
	_part(1,Vector3(x-2.668,5.345,-1.53),Vector3(.81,.136,.081),INK,-.37)
	_part(0,Vector3(x-2.753,5.449,-1.521),Vector3(.129,.397,.067),INK,-.72)
	_part(0,Vector3(x-2.994,5.317,-1.521),Vector3(.097,.273,.067),INK,-.4)
	_box(x-2.664,5.096,-1.529,.91,.054,.045,INK)
	label("出 发    DEPARTURES",x+.409,5.347,-1.53,.443,INK)
	var flights := [["SG 608","松果  →  云朵岛","A3"],["SG 215","晴海市","A6"],["SG 732","星河湾","B2"]]
	var widths := [1.89,3.398,1.101]
	var offsets := [-2.295,.399,2.696]
	for row in flights.size():
		var y := 4.559-row*.693
		for col in 3:
			var cx:float = x+offsets[col]
			_box(cx,y,-1.565,widths[col],.615,.069,"125f65" if row==0 else "234655")
			_box(cx,y,-1.526,widths[col],.029,.014,"0e303f")
			var tint := "ffda76" if row==0 else "b3d2cc"
			label(flights[row][col],cx,y,-1.493,.386 if row==0 else .337,tint)
			for side in [-1.,1.]:
				_box(cx+side*(widths[col]*.5-.055),y,-1.51,.056,.111,.027,STEEL)

func _direction(x:float,w:float,words:String,en:String) -> void:
	_hang(x,5.18,-1.81,w)
	pad(x,4.62,-1.81,w,1.328,.245,.119,INK)
	label(words,x-.517,4.779,-1.654,.475,IVORY)
	label(en,x-.517,4.285,-1.654,.205,"9fe6d8")
	var arrow := x+w*.5-.71
	_box(arrow,4.62,-1.672,.817,.126,.082,HONEY)
	for side in [-1.,1.]:
		_part(0,Vector3(arrow+.201,4.62+side*.165,-1.672),Vector3(.565,.123,.082),HONEY,.785*side)

func _portal() -> void:
	# Keep the walk-through aperture 3.24 wide and 3.92 high.
	gate_light.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for side in [-1.,1.]:
		var x:float = 14.+side*1.81
		pad(x,2.11,0,.38,4.22,1.03,.152,IVORY)
		pad(x,.316,0,.492,.631,1.18,.115,TEAL)
		pad(x,2.29,.487,.25,2.997,.121,.059,INK)
		for j in 11:
			_box(x,1.+j*.258,.551,.136,.139,.038,"437185")
		var light := pad(x,2.,.569,.22,.189,.069,.033,AQUA)
		light.material_override = gate_light
		sweep.append(light)
		pad(x,4.327,.542,.24,.557,.077,.038,AQUA).material_override = gate_light
	pad(14,4.49,0,4.137,1.14,1.081,.189,TEAL)
	pad(14,4.49,.501,3.238,.924,.154,.074,INK)
	label("安 全 检 查",14,4.643,.597,.431,IVORY)
	label("SECURITY",14,4.232,.597,.19,"a3ecdb")
	for z in [-.79,.79]:
		_box(14,.007,z,3.31,.014,.083,TEAL)
	# Painted chevrons point down the lane.
	for j in 2:
		for side in [-1.,1.]:
			var tip := Vector3(14,0.009,1.29+j*.523)
			var node := Transform3D(Basis(Vector3.UP,-side*.576).scaled_local(Vector3(.8,.017,.148)),tip+Vector3(.301*side,0,.2))
			batches[0].append([node,Color(TEAL)])

func _conveyor() -> void:
	belt_light.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	add_child(ribs)
	pad(17,.422,0,1.922,.824,6.92,.161,TEAL)
	pad(17,.8,0,1.743,.124,6.86,.061,INK)
	for j in 30:
		ribs._box(0,.87,.114+(j-14.5)*BELT_STEP,1.611,.02,.052,"54707a")
	ribs.position.x = 17.
	ribs._batch()
	for side in [-1.,1.]:
		var x:float = 17.+side*.905
		pad(x,.805,0,.153,.253,6.94,.076,IVORY)
		pad(x,1.753,0,.196,1.912,1.741,.091,STEEL)
		_box(x,1.797,.865,.173,1.81,.114,INK)
		for j in 6:
			_box(x,1.119+j*.264,.934,.164,.078,.041,HONEY if j%2 else INK)
	pad(17,2.982,0,2.031,.711,1.851,.189,IVORY)
	pad(17,3.002,.874,1.677,.49,.164,.077,INK)
	verdict = label("",17,3.006,.975,.286,IVORY)
	for j in 10:
		_box(16.281+j*.16,2.596,.721,.147,.202,.063,"304c5b")
	pad(17,.515,3.448,1.554,.361,.127,.062,INK)
	pad(17,.513,3.52,1.265,.115,.048,.023,AQUA).material_override = belt_light
	# Side monitor, including a suitcase silhouette in the scanner image.
	_box(18.482,.812,-.03,.67,1.624,1.021,TEAL)
	_box(18.618,1.701,.01,.188,.764,.232,INK)
	pad(18.787,2.177,.027,1.437,.993,.178,.088,INK)
	_box(18.787,2.177,.128,1.308,.85,.054,"1c596e")
	for i in 8: _box(18.234+i*.158,2.177,.161,.012,.839,.018,"407e8f")
	for j in 5: _box(18.787,1.842+j*.163,.159,1.3,.012,.018,"407e8f")
	_box(18.787,2.358,.176,.315,.185,.039,IVORY)
	_box(18.787,2.358,.197,.189,.081,.02,"1c596e")
	pad(18.787,2.116,.189,.749,.457,.075,.034,AQUA).material_override = belt_light
	for side in [-1.,1.]: _box(18.787+side*.212,2.116,.229,.049,.462,.019,INK)

func inspect(progress:float) -> void:
	var p := clampf(progress,0.,1.)
	ribs.position.z = -fposmod(5.4*p,BELT_STEP)
	var scan := p>.05 and p<.9
	var done := p>=.9
	gate_light.albedo_color = Color("52ff99" if done else ("50ebff" if scan else HONEY))
	belt_light.albedo_color = Color("52ff99" if p>=.73 else ("50ebff" if p>.28 else HONEY))
	verdict.modulate = belt_light.albedo_color
	verdict.text = "已通过" if p>=.73 else ("扫描中" if p>.28 else "行 李")
	for light in sweep:
		light.position.y = 2.29+1.284*cos(smoothstep(.05,.9,p)*TAU*2.)

func _seats(x:float,z:float) -> void:
	_box(x,.569,z,4.24,.184,.288,INK)
	for side in [-1.,1.]:
		_box(x+1.41*side,.311,z,.148,.622,.26,STEEL)
		_box(x+1.41*side,.056,z,.282,.112,1.151,INK)
	for i in range(-1,2):
		var cx := x+i*1.41
		var tint := "e77c51" if i==0 else "269b9c"
		pad(cx,.726,z,1.34,.212,1.19,.104,tint)
		pad(cx,1.234,z-.521,1.34,1.247,.251,.117,tint).rotation.x = -.172
	for i in 4:
		var cx := x+(i-1.5)*1.41
		_box(cx,.832,z-.252,.087,.646,.118,STEEL)
		_box(cx,1.138,z-.056,.123,.109,.735,INK)

func _plant(x:float,z:float,s:float) -> void:
	var p := Vector3(x,0,z)
	rod(p,p+Vector3.UP*(.819*s),.528*s,IVORY)
	rod(p+Vector3.UP*(.667*s),p+Vector3.UP*(.818*s),.552*s,HONEY)
	_part(1,p+Vector3.UP*(.798*s),Vector3(.993,.181,.993)*s,"834f39")
	for i in range(-4,5):
		var a := i*.307
		var h := (1.979-.143*absi(i)+.126*cos(i*3.))*s
		var v := Vector3(sin(a),cos(a),0)
		var mid := p+Vector3(0,.793,.249*sin(i*2.144))*s+v*(h*.437)
		_part(1,mid,Vector3(.384*s,h,.174*s),["288568","60b671","93c958"][(i+6)%3],a)
		_part(1,mid+Vector3.BACK*.086*s,Vector3(.029*s,h*.804,.021*s),"c5dc78",a)

func _queue(x:float,z1:float,z2:float) -> void:
	for z in [z1,z2]:
		var p := Vector3(x,0,z)
		_part(1,p+Vector3.UP*.069,Vector3(.641,.151,.641),INK)
		rod(p,p+Vector3.UP*1.23,.058,HONEY)
		_part(1,p+Vector3.UP*1.264,Vector3.ONE*.226,INK)
	_box(x,1.134,(z1+z2)*.5,.058,.144,z2-z1,TEAL)

func _cart(x:float,z:float) -> void:
	pad(x,.315,z,1.409,.126,1.41,.061,STEEL)
	for side in [-1.,1.]:
		var dx:float = x+side*.618
		for j in [-1.,1.]:
			_part(1,Vector3(dx,.163,z+j*.536),Vector3(.174,.326,.326),INK)
		_box(dx,.972,z-.628,.076,1.424,.076,STEEL)
		_box(dx,.619,z,.07,.072,1.318,STEEL)
		_box(dx,.491,z+.616,.07,.276,.07,STEEL)
	_box(x,1.687,z-.628,1.45,.131,.158,TEAL)
	# Suitcase, webbing, handle and a paper luggage tag.
	pad(x,.863,z,1.14,.978,.739,.136,CORAL)
	for side in [-1.,1.]:
		_box(x+side*.331,.86,z+.371,.082,.939,.044,IVORY)
		_box(x+side*.178,1.401,z,.058,.178,.068,INK)
	_box(x,1.477,z,.399,.068,.068,INK)
	_part(0,Vector3(x+.227,1.099,z+.41),Vector3(.187,.281,.035),HONEY,.28)
	paw(x-.11,.861,z+.39,.635,IVORY)
