extends "res://scripts/morning/ride/riverside.gd"
## Extend the existing office-side bank south of the bridge. All fixed
## props, planks, balusters and planting go into the same two draw batches.
const Pair = preload("res://scripts/morning/stroll/pair.gd")

func _decor() -> void:
	super._decor()
	_box(-13.,-.2,28.,13.6,.76,29.,"865949")
	for i in 53:
		var z := 13.7+i*.55
		_box(-13.,.208,z,13.6,.084,.542,["e1ae82","e8b88d","edc298","e5b287"][i%4])
		_box(-13.,.248,z,13.42,.012,.08,"f3d2a4" if i%2 else "d9a06c")
	for side in [-19.4,-6.55]:
		for i in 12:
			var z := 14.+i*2.5
			_box(side,-.18,z,.25,3.,.25,"376266")
			_box(side,1.36,z,.32,.17,.32,"e49351")
			if i%2==0:
				_box(side,1.52,z,.21,.28,.21,"fff0b0")
				_box(side,1.69,z,.33,.08,.33,"345358")
		for h in [.66,1.22]:
			_box(side,h,28.,.14,.105,28.,"ffc98e" if h>1. else "538381")
	for z in [14.5,21.,28.2,33.]:
		_garland(z)
	for z in [16.,22.,26.,30.,35.]:
		_blossom(-19.5 if z>30. else -18.5,z)
		_bed(-17.9,z+1.4)
	for z in [17.,24.,30.,37.]:
		_bed(-7.,z)
	_bench()
	# Low boats on the near side of the same bridge.
	for pos in [Vector2(1.,18.),Vector2(9.,28.),Vector2(-1.,35.)]:
		var x:float = pos.x
		var z:float = pos.y
		_part(1,Vector3(x,-1.78,z),Vector3(3.9,.86,1.65),"bf6048")
		_part(1,Vector3(x,-1.55,z),Vector3(3.76,.44,1.6),"fff4cc")
		_box(x,.21,z,.075,3.2,.075,"8f6350")
		for j in 15:
			var w := 1.38-.088*j
			_box(x+w*.5+.09,-1.18+.188*j,z,w,.19,.045,"ffdb99" if x>0 else "fff1d4")
	for i in 78:
		_part(1,Vector3(-15.+sin(i*7.3)*5.,.255,15.+fmod(17.13*i,23.)),Vector3(.113,.017,.066),"ffddd5",.01)

func _garland(z:float) -> void:
	for x in [-18.6,-6.55]:
		_box(x,3.,z,.135,5.9,.135,"2d5255")
		_part(1,Vector3(x,5.94,z),Vector3.ONE*.25,"fdd381")
	for i in 24:
		var a := 4.96+.0063*(i-12)*(i-12)
		var b := 4.96+.0063*(i-11)*(i-11)
		var x := -18.6+i*.502
		_part(0,Vector3(x+.251,(a+b)*.5,z),Vector3(.55,.033,.033),"65454b",atan2(a-b,.502))
		if i%2==1:
			_box(x,a-.094,z,.066,.188,.066,"885444")
			_part(1,Vector3(x,a-.228,z),Vector3(.183,.224,.183),"fff6ae" if i%4==1 else "ffb578")
			_part(1,Vector3(x,a-.268,z),Vector3(.09,.07,.09),"ffe7a8")

func _blossom(x:float,z:float) -> void:
	_box(x,2.15,z,.42,4.17,.43,"754f42")
	for i in 7:
		var t := TAU*i/7.
		_part(0,Vector3(x+.54*cos(t),3.34,z+.46*sin(t)),Vector3(.23,2.4,.22),"835344",.76*cos(t))
		_part(1,Vector3(x+1.47*cos(t),4.66+sin(t*3.)*.55,z+1.6*sin(t)),Vector3(2.52,2.18,2.41),["df7281","ffafb0","f18f94"][i%3])
	_part(1,Vector3(x,5.27,z),Vector3(3.54,2.52,3.73),"ffc5b4")

func _bed(x:float,z:float) -> void:
	_box(x,.48,z,.79,.46,2.38,"bd7050")
	_box(x,.705,z,.88,.103,2.46,"f8bd8b")
	for i in 9:
		var pos := Vector3(x+sin(i*13.4)*.21,.819,z-1.+i*.25)
		_part(1,pos,Vector3(.5,.53,.56),"448467" if i%2 else "76a363")
		_part(1,pos+Vector3.UP*(.248+.065*cos(i*2.)),Vector3.ONE*.245,["f98c73","ffe0ae","ffd0ce"][i%3])
		_part(1,pos+Vector3(.12,.18,-.08),Vector3.ONE*.16,["ffd7a0","f4a0a4","fff4dc"][i%3])

func _bench() -> void:
	var x := Pair.SEAT.x
	var z := Pair.SEAT.z-.28
	for side in [-1,1]:
		for d in [-.36,.36]:
			_box(x+side*2.46,.55,z+d,.155,.65,.16,"19565b")
		_box(x+side*2.46,1.126,z-.53,.155,1.57,.17,"19565b")
		_box(x+side*2.49,1.067,z,.126,.52,.126,"19565b")
		_box(x+side*2.49,1.323,z,.21,.105,1.23,"f2a458")
	for i in 5:
		_box(x,.808,z-.48+.24*i,5.2,.103,.216,"db8a4f" if i%2 else "e5985c")
	_box(x,.842,z,4.86,.022,.88,"f0c08a")
	for side in [-1,1]:
		_box(x+side*1.55,.868,z+.16,.68,.05,.38,"f6d7b0")
	for i in 4:
		_box(x,1.061+.217*i,z-.64,5.2,.19,.132,"c27342" if i%2 else "d78855")
		for side in [-1,1]:
			_part(1,Vector3(x+side*2.36,1.061+.217*i,z-.561),Vector3.ONE*.066,"ffcb80")
