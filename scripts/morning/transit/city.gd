extends "res://scripts/morning/park/bank.gd"
## The platform and a moving panorama live in the same lit world as the two actors.
const Kit = preload("res://scripts/morning/transit/kit.gd")
const Train = preload("res://scripts/morning/transit/vehicle.gd")
const Cabin = preload("res://scripts/morning/transit/cabin.gd")
const Transit = preload("res://scripts/transit.gd")
var t
var platform := Kit.new()
var vehicle := Train.new()
var cabin := Cabin.new()
var blocks := Kit.new()
var tunnel := Kit.new()
var nameplates:Array[Label3D] = []
var font:Font

func _landscape(river:MeshInstance3D) -> void:
	river.position.y = -1.56
	for group in [platform,vehicle,cabin,blocks,tunnel]:
		add_child(group)
		group.lettering = font
	_station()
	_skyline()
	vehicle.assemble(t.rail,Transit.STOPS[t.target],font)
	cabin.assemble(t.rail,font)
	_weather(Vector3(0,0,-6))

func _station() -> void:
	var a := platform
	var accent := "138b89" if t.rail else "e18339"
	a._box(0,-.44,6,100,.8,12.12,"bd9874")
	for i in range(-25,26):
		for j in 8:
			a._box(i*1.59,-.07,.632+j*1.21,1.578,.14,1.196,["f5d8b1","ffdfbf","ffe3be"][(i+j+27)%3] if not t.rail else ["c7d7de","dde6e8","d8e2e2"][(i+j+27)%3])
	a._box(0,.017,.25,80,.034,.41,"ffb735")
	a._box(0,.012,.61,80,.024,.095,"fffbe0")
	for i in range(-80,81):
		a._box(i*.28,.05,.245,.12,.037,.31,"ffd870")
	for side in [-1.,1.]:
		for i in 2:
			a._box(side*2.3+.12*(2*i-1),.026,1.04,.13,.018,.29,"fff6cd")
		if t.rail:
			var x:float = side*6.43
			a._box(x,3.34,2.35,.72,6.7,.83,"bad1d6")
			a._box(x,1.45,2.35,.75,.25,.864,accent)
			a._box(x,.44,2.35,.75,.88,.88,"618594")
			a.pad(x,3.64,2.815,1.42,2.3,.2,.095,"16485c")
			nameplates.append(a.label(Transit.STOPS[t.origin],x,3.52,2.934,.314,"f2f5ec"))
			a.label("M",x,4.27,2.93,.52,"ffce57")
			a.label("1 号线",x,3.01,2.93,.25,"92f8ce")
	if t.rail:
		a._box(0,7.17,-3,84,.68,14,"64808a")
		for i in range(-11,12):
			a._box(i*2.2,6.73,-3,.17,.24,14,"345267")
			a._box(i*2.2+.96,6.707,-1.6,.31,.14,9.6,"fffee3")
		for i in range(-6,7):
			a._box(i*5.,3.2,-7.6,4.94,7.6,.23,"33617a")
			a._box(i*5.,1.6,-7.42,4.93,.28,.18,"73dfc6")
			a.pad(i*5.,3.1,-7.35,4.,1.27,.18,.08,"f2edda")
			nameplates.append(a.label(Transit.STOPS[t.origin],i*5.,3.1,-7.238,.55,"174358"))
		for j in [-4.33,-1.37]: a._box(0,-.74,j,100,.16,.22,"c0d0d5")
	else:
		a._box(0,-.835,-5,102,.12,10,"617287")
		for i in range(-6,8):
			a._box(i*3.,-.762,-6.1,1.81,.031,.161,"faf8da")
			a._tree(i*4.,-10.9,.96+sin(i*17.)*.26)
		var x := -8.82
		a.rod(Vector3(x,0,3.35),Vector3(x,4.4,3.35),.108,"215459")
		a.rod(Vector3(x,0,3.35),Vector3(x,.34,3.35),.39,"216265")
		a.rod(Vector3(x,4.26,3.22),Vector3(x,4.26,3.54),.851,"136263")
		a.rod(Vector3(x,4.26,3.54),Vector3(x,4.26,3.56),.739,"fff5d1")
		a.label("02",x,4.26,3.579,.81,"14605b")
		a.pad(x,2.588,3.53,2.57,1.21,.21,.091,"136263")
		nameplates.append(a.label(Transit.STOPS[t.origin],x,2.81,3.658,.441,"fff2cd"))
		a.label("松 果 巴 士",x,2.29,3.658,.222,"ffce67")
		for i in 2:
			a._box(6.75+i*4.8,2.32,3.,.16,4.55,.16,"275859")
		for i in 13:
			a.pad(6.2+i*.46,4.63,2.76,.462,.25,3.71,.102,"1e9a8a" if i%2 else "fff2ce")
		a.pad(9.,.72,2.68,5.61,.22,1.12,.104,"c5753b")
		for i in [-1.,1.]:
			a._box(9.+i*2.,.35,2.68,.21,.7,1.,"215459")
		for x0 in [-11.09,5.7,13.]:
			a.pad(x0,.372,3.47,2.23,.743,1.08,.108,"b97552")
			for i in 14:
				var p := Vector3(x0-.9+fmod(i*1.22,1.86),.87+.24*sin(i*13.),3.47+.23*cos(i*1.5))
				a._part(1,p,Vector3(.56,.63,.55),"52a66b")
				a._part(1,p+Vector3.UP*.276,Vector3.ONE*.267,"ff735e" if i%2 else "fff5aa")
	a._batch()

func _skyline() -> void:
	var a := blocks
	for i in range(-16,27):
		var x:float = i*5.6
		var h := 7.7+4.7*sin(i*5.75)+2.*cos(i*4.)
		var color:String = ["f7c795","ffdfaf","9bc8cc","ecac93","f9d6b9"][(i+20)%5]
		a._box(x,h*.5-1.3,-24,5.48,h,4.1,color)
		a._box(x,h-1.21,-24,5.64,.36,4.42,"fff1db")
		for k in 3:
			for j in int(h/1.89):
				a._box(x-1.62+k*1.62,h-2.6-j*1.87,-21.91,.916,1.17,.11,"6492a3" if not evening or (k+j)%2 else "ffe5a1")
		a._part(1,Vector3(x,2.,-34),Vector3(18.,14.+6.*cos(i*5.),11.),"80bac0")
		if i%4!=0: a._tree(x,-16,.97+.32*sin(i*2.7))
		a._box(x,-1.34,-18.,5.63,1.31,9.4,"70aa7b")
		for j in 4:
			a._box(x+1.4*j-2.,.14,-5,.086,1.64,.089,"427779")
		a._box(x,.965,-5,5.64,.131,.16,"fff1d6")
	a._batch()
	for i in range(-8,14):
		tunnel._box(i*4.,2.2,-5.67,4.01,8.4,.27,"2d465b")
		tunnel._box(i*4.,2.2,-5.48,.16,8.4,.16,"4b697b")
		tunnel._box(i*4.,2.87,-5.44,2.36,.128,.18,"fff2ba")
		tunnel._box(i*4.,1.4,-5.42,4.03,.14,.15,"6ddfd3")
	tunnel._batch()

func outside(arrived:bool,dx:float,open:float) -> void:
	cabin.visible = false
	platform.visible = true
	vehicle.visible = true
	vehicle.slide(dx,open)
	tunnel.visible = false
	blocks.position.x = -29. if arrived else 0.
	for tag in nameplates: tag.text = Transit.STOPS[t.target if arrived else t.origin]

func inside(progress:float,time:float) -> void:
	platform.visible = false
	vehicle.visible = false
	cabin.visible = true
	var slide := progress*progress*(3.-2.*progress)
	blocks.position.x = 12.-slide*86.
	tunnel.visible = t.rail and slide<.36
	tunnel.position.x = 5.-slide*118.
	cabin.swing(time,progress,t.next_stop())
