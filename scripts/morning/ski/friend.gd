extends "res://scripts/morning/neighbors/resident.gd"
## Winter visitors use the market's fleece and the same pivot convention.
func outfit(id:int) -> void:
	species = id
	skin = ["fff5e4","ee7734","233b5e","f4faff"][id]
	shirt = ["e95770","2562a6","13aaa2","e0792f"][id]
	var trim:String = ["44b4b6","ffba2c","ffb325","3d6368"][id]
	add_child(body)
	body.add_child(work)
	body.add_child(face)
	face.position.y = 1.83
	oval(body,Vector3(0,.81,0),Vector3(1.14,1.22,.96),shirt)
	oval(body,Vector3(0,1.18,0),Vector3(1.25,.3,1.09),trim)
	oval(body,Vector3(.29,.96,.44),Vector3(.24,.62,.13),trim,.25)
	for j in 3: bead(body,Vector3(0,.59+j*.19,.475),.083,CREAM)
	oval(face,Vector3.ZERO,Vector3(1.85,1.46,1.54),skin)
	for sign in [-1.,1.]:
		var arm := pivot(body,Vector3(sign*.48,1.,0))
		arms.append(arm)
		oval(arm,Vector3(0,-.16,0),Vector3(.35,.71,.418),shirt)
		bead(arm,Vector3(0,-.44,.045),.35,trim)
		oval(body,Vector3(sign*.27,.18,.041),Vector3(.448,.35,.555),DARK if id!=2 else GOLD)
		var ear := pivot(face,Vector3(sign*.51,.477,0))
		match id:
			0:
				oval(ear,Vector3(0,.36,0),Vector3(.365,1.06,.334),skin,sign*-.18)
				oval(ear,Vector3(0,.417,.081),Vector3(.215,.7,.25),PINK,sign*-.18)
			1:
				for j in 6:
					var size := .56-j*.079
					bead(ear,Vector3(sign*.15,j*.088,0),size,skin if j<4 else DARK)
				oval(face,Vector3(sign*.384,-.219,.56),Vector3(.94,.53,.326),CREAM,.22*sign)
			2:
				oval(face,Vector3(sign*.26,-.111,.5),Vector3(.929,1.,.579),CREAM)
			3:
				bead(ear,Vector3.ZERO,.506,skin)
				bead(ear,Vector3(0,0,.09),.402,"efae88")
		var eye := pivot(face,Vector3(sign*.34,-.024,.745))
		eyes.append(eye)
		oval(eye,Vector3.ZERO,Vector3(.132,.168,.123),DARK)
		bead(eye,Vector3(-.014,.033,.052),.035,CREAM)
		oval(face,Vector3(sign*.513,-.183,.665),Vector3(.227,.12,.103),PINK)
		if id in [0,3]: bead(face,Vector3(sign*.865,0,0),.399,shirt)
	if id==2:
		oval(face,Vector3(0,-.186,.787),Vector3(.33,.177,.206),GOLD)
	else:
		oval(face,Vector3(0,-.183,.741),Vector3(.41,.29,.195),CREAM)
		oval(face,Vector3(0,-.146,.838),Vector3(.151,.096,.073),DARK if id else PINK)
		for sign in [-1.,1.]: bar(face,Vector3(0,-.21,.84),Vector3(sign*.08,-.24,.825),.024,DARK)
	if id in [1,3]:
		oval(face,Vector3(0,.435,0),Vector3(1.863,.263,1.43),trim)
		for sign in [-1.,1.]:
			oval(face,Vector3(sign*.298,.437,.601),Vector3(.713,.387,.2),CREAM)
			oval(face,Vector3(sign*.298,.44,.646),Vector3(.621,.312,.173),"285173")
			oval(face,Vector3(sign*.298-.09,.485,.73),Vector3(.211,.047,.03),"94e3fa",.34)
	else:
		oval(face,Vector3(0,.568,0),Vector3(1.42,.551,1.29),shirt)
		oval(face,Vector3(0,.436,0),Vector3(1.613,.18,1.354),trim)
		bead(face,Vector3(0,.858,0),.347,CREAM)

func wave_at(t:float,greet:bool) -> void:
	body.position.y = sin(t*3.)*.024
	face.rotation.z = .073*sin(t*2.)
	arms[0].rotation.z = -(.31 if not greet else 2.25+.31*sin(t*9.))
	arms[1].rotation.z = .31
	for eye in eyes: eye.scale.y = .08 if fmod(t,3.65)<.095 else 1.
