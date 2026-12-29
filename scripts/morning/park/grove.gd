extends "res://scripts/morning/park/bank.gd"
const TOP := 5.34
const LENGTH := 4.34
var hinge := Node3D.new()
var seat := Node3D.new()

func _ground() -> void:
	_part(1,Vector3(0,-.021,.08),Vector3(10.9,.067,6.5),"edc98f")

func _furniture() -> void:
	for side in [-1.,1.]:
		for i in 6:
			_bloom(side*(5.55+i*2.64),-2.7+sin(i*3.7)*1.3,1.14+.23*cos(i*2.),i%3==0)
		for i in 17:
			var x:float = side*(3.9+fmod(i*4.57,6.5))
			_part(1,Vector3(x,.14,-3.8+i*.38),Vector3(1.6,.97+.42*sin(i*4.),1.46),"579b62" if i%2 else "71b661")
		for i in 63:
			var z := -3.+fmod(i*3.24,6.55)
			var x:float = side*(3.88+fmod(i*.89,3.9)-.23*z)
			var y := .26+.46*absf(sin(x*3.1+z))
			_box(x,y*.5,z,.035,y,.036,"589844")
			_part(1,Vector3(x,y,z),Vector3(.26,.25,.22),["ff9b72","fff6d7","ffc737","f990a2"][i%4])
		for i in 72:
			_part(1,Vector3(side*(.9+fmod(i*3.76,5.4)),.024,-2.7+fmod(i*2.88,6.4)),Vector3(.12,.012,.072),"ffcfc9" if i%3 else "fffcce",.17)
		# A-frames and enamel foot plates.
		for s in [-1.,1.]:
			var point := Vector3(side*3.25,TOP*.5,s*.86)
			batches[0].append([Transform3D(Basis(Vector3.RIGHT,-s*.316).scaled_local(Vector3(.27,5.69,.29)),point),Color("ac6644")])
			_box(side*3.25,.25,s*1.64,.37,.52,.5,"236661")
			_box(side*3.25,.5,s*1.59,.38,.09,.51,"f9c165")
		_box(side*3.25,1.74,0,.29,.25,2.41,"e39251")
		_box(side*3.25,TOP,0,.44,.48,.58,"247774")
		_part(1,Vector3(side*3.25,TOP,.29),Vector3.ONE*.19,"ffca63")
		_box(side*2.35,TOP,0,.2,.45,.52,"276b67")
	_box(0,TOP,0,7.34,.32,.39,"db8a45")
	# Alternating canvas scallops over the seat.
	for i in range(-8,9):
		var col:String = "ffac54" if i%2 else "fff0cd"
		_box(i*.44,TOP+.23,-.72,.444,.13,3.02,col)
		_part(1,Vector3(i*.44,TOP+.15,.72),Vector3(.455,.46,.21),col)
	_make_seat()

func _make_seat() -> void:
	add_child(hinge)
	hinge.position.y = TOP
	hinge.add_child(seat)
	seat.position.y = -LENGTH
	var timber := Parts.new()
	seat.add_child(timber)
	for side in [-1.,1.]:
		var x:float = side*2.35
		timber._box(x,LENGTH*.5,0,.082,LENGTH,.082,"c58b47")
		for y in [LENGTH-.26,.66]:
			timber._box(x,y,0,.15,.35,.15,"267672")
			timber._box(x,y+.11,0,.16,.06,.16,"ffc46b")
		timber._box(x,.18,0,.14,.63,.14,"287975")
		timber._box(x,.46,-.1,.22,.13,1.25,"ed9952")
		timber._box(x,.46,-.71,.14,1.24,.14,"297876")
		timber._part(1,Vector3(x,.23,.033),Vector3.ONE*.14,"ffe18b")
	for i in 4:
		timber._box(0,.04+i*.276,-.78,4.83,.237,.144,"df884a" if i%2 else "eda659")
	timber._box(0,-.188,-.14,5.01,.22,1.46,"c36d3a")
	timber._box(0,-.068,-.13,4.58,.135,1.36,"4ab4a6")
	timber._box(0,-.085,.551,4.59,.035,.025,"fef1c5")
	timber._batch()
