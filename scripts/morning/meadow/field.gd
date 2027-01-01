extends "res://scripts/morning/park/bank.gd"
## A clearing next to the swing, on the same bank.
var rotor := Node3D.new()

func _ground() -> void:
	_part(1,Vector3(0,-.088,0),Vector3(17,.2,9.6),["aad677","96c953","e7b862","e6f3ff"][time_of_year])
	for i in 96:
		var x := fmod(i*4.83,14.)-7.
		var z := fmod(i*3.43,8.)-4.
		if absf(x)<4. and absf(z)<1.: continue
		_part(1,Vector3(x,.013,z),Vector3(.16,.016,.084),["d8e98c" if i%2 else "88bc63","afe072","ffda77","fbffff"][time_of_year])

func _furniture() -> void:
	for side in [-1.,1.]:
		for i in 5:
			_bloom(side*(7.96+i*3.33),-2.4+sin(i*2.8),1.13+.2*cos(i*2.),i%3==0)
		for i in 12:
			var x:float = side*(6.42+fmod(i*3.51,4.))
			_part(1,Vector3(x,.11,-3.8+i*.58),Vector3(2.03,1.29,1.58),"559954" if i%2 else "74b652")
		for i in 104:
			var z := -3.78+fmod(i*4.94,7.48)
			var x:float = side*(5.72+fmod(i*1.67,2.8)-.12*z)
			if i<29:
				z = -3.8+fmod(i*2.3,1.5)
				x = side*fmod(i*2.725,6.3)
			if i%6==0:
				x = side*(1.34+fmod(i*.71,5.))
				z = 2.9+sin(i*4.)*.37
			var y := .16+.29*absf(sin(x*4.+z))+.28*smoothstep(5.8,6.7,absf(x))
			_box(x,y*.5,z,.032,y,.035,"5d9851")
			_part(1,Vector3(x+.085,y*.43,z),Vector3(.25,.062,.097),"75ab4d",-.48)
			var col:String = ["ff9776","fff7e7","ffcd49","fa798d","fffcdd"][i%5]
			var pos := Vector3(x,y,z)
			if i%3==0:
				for j in 5:
					var a := j*TAU/5.
					_part(1,pos+Vector3(cos(a),sin(a),0)*.088,Vector3(.14,.14,.07),col)
				_part(1,pos+Vector3.BACK*.044,Vector3.ONE*.11,"ffb226")
			else: _part(1,pos,Vector3(.18,.209,.176),col)
	# The lakeside signal mill responds to the same gusts as the kite.
	var x := -5.28
	_box(x,1.23,-3.64,1.24,2.46,1.12,"ffeecc")
	_box(x,.49,-3.061,.47,.98,.082,"407675")
	for i in 9:
		var w := 1.85-i*.19
		_box(x,2.5+i*.116,-3.64,w,.127,w,"e16d4d" if i%2 else "ef8357")
	add_child(rotor)
	rotor.position = Vector3(x,2.31,-2.73)
	var blades := Parts.new()
	rotor.add_child(blades)
	for i in 4:
		var a := PI*.5*i
		var v := Vector3(cos(a),sin(a),0.)
		blades._part(0,v*.83,Vector3(1.69,.079,.08),"825741",-a)
		blades._part(0,v*1.15,Vector3(1.08,.32,.11),"fff0c9",-a)
		blades._part(0,v*1.56,Vector3(.22,.34,.129),"239393",-a)
	blades._part(1,Vector3.BACK*.1,Vector3.ONE*.46,"ffb744")
	blades._batch()
	# A row of canvas flags behind the picnic spot.
	for end in [-3.7,5.7]:
		_box(end,1.26,-4.28,.067,2.52,.067,"996840")
		_part(1,Vector3(end,2.53,-4.28),Vector3.ONE*.15,"ffce59")
	for i in 20:
		var a := 2.39+.006*i*(i-20)
		var b := 2.39+.006*(i+1)*(i-19)
		var u := -3.465+i*.47
		_part(0,Vector3(u,(a+b)*.5,-4.28),Vector3(.49,.026,.026),"946446",atan2(a-b,.47))
		for j in 5:
			_box(u,a-.048-.064*j,-4.27,.336-j*.062,.07,.033,["ff9878","ffe898","65cfc3","fff4e7"][i%4])

func wind(t:float) -> float:
	return .65+.21*sin(t*1.24)+.115*sin(t*2.76+.57)
