extends "res://scripts/morning/transit/kit.gd"
## Pinecone Air. The origin is on the runway, with the nose pointing down −X.
const MILK := "fff9ec"
const SEA := "00888b"
const DEEP := "116474"
const AQUA := "43c9c1"
const GOLD := "ffb83d"
const CORAL := "f66942"
const INK := "153349"
const ALLOY := "b2cbd1"
const CY := 2.35
const R := 1.53
const ENGINE := Vector3(0,1.035,3.94)
# Station, centre height, vertical radius and transverse radius.
const BODY := [
	Vector4(-10,1.945,0,0),Vector4(-9.967,1.947,.186,.213),
	Vector4(-9.87,1.95,.366,.431),Vector4(-9.73,1.96,.48,.601),
	Vector4(-9.52,1.98,.577,.774),Vector4(-9.27,2.01,.665,.951),
	Vector4(-9.04,2.04,.738,1.081),Vector4(-8.81,2.072,.852,1.19),
	Vector4(-8.57,2.126,1.025,1.287),Vector4(-8.32,2.195,1.193,1.371),
	Vector4(-8.04,2.26,1.336,1.439),Vector4(-7.75,2.308,1.434,1.488),
	Vector4(-7.43,2.338,1.492,1.516),Vector4(-7.07,CY,1.52,1.527),
	Vector4(-6.72,CY,R,R),Vector4(-6.58,CY,R,R),Vector4(-5.42,CY,R,R),
	Vector4(5.55,CY,R,R),Vector4(6.01,2.36,1.511,1.501),
	Vector4(6.53,2.39,1.441,1.417),Vector4(7.06,2.447,1.319,1.264),
	Vector4(7.6,2.535,1.13,1.075),Vector4(8.14,2.647,.912,.845),
	Vector4(8.75,2.767,.662,.59),Vector4(9.31,2.853,.41,.356),
	Vector4(9.74,2.907,.213,.188),Vector4(9.93,2.92,.123,.118),
	Vector4(10,2.92,0,0)]
var _sheet := SurfaceTool.new()
var _plug:MeshInstance3D
var _sill:MeshInstance3D
var _rotors:Array[MeshInstance3D] = []
var _legs:Array[Node3D] = []

func make(face:Font) -> void:
	lettering = face
	_sheet.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in [-1.,1.]:
		_body(s)
		_windscreen(s)
		_cabin(s)
		_wings(s)
		_nacelle(s)
	_fin()
	_part(1,Vector3(-1.01,3.902,0),Vector3(.23,.123,.18),CORAL)
	_part(1,Vector3(2.68,3.882,0),Vector3(.85,.147,.336),MILK)
	_finish(self,"Airframe")
	# A removable plug shares the shell's exact cross section and paint lines.
	_body(1.,true)
	_door_details(-6.,1.)
	_plug = _finish(self,"CabinDoor")
	_sill = pad(-6.,1.514,1.04,1.16,.072,1.08,.033,GOLD)
	_fans()
	_gear(0.)
	_gear(-1.)
	_gear(1.)
	_batch()
	door(false)
	fly(0.,1.)

func door(open:bool) -> void:
	_plug.visible = not open
	_sill.visible = open

func fly(age:float,gear:float) -> void:
	for fan in _rotors:
		fan.rotation.x = fposmod(age*31.,TAU)
	var fold := (1.-clampf(gear,0.,1.))*PI*.5
	_legs[0].rotation.z = fold
	_legs[1].rotation.x = -fold
	_legs[2].rotation.x = fold
	for leg in _legs:
		leg.visible = gear>.01

# Bake the painted surfaces once. Only the moving parts need separate meshes.
func _finish(host:Node3D,title:String) -> MeshInstance3D:
	_sheet.index()
	var part := MeshInstance3D.new()
	part.name = title
	part.mesh = _sheet.commit()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = .38
	mat.metallic_specular = .44
	part.material_override = mat
	host.add_child(part)
	_sheet.clear()
	_sheet.begin(Mesh.PRIMITIVE_TRIANGLES)
	return part

func _vertex(p:Vector3,n:Vector3) -> void:
	_sheet.set_normal(n)
	_sheet.add_vertex(p)

# Explicit normals keep highlights continuous across paint boundaries. Use the
# intended outward direction to recover clockwise winding after mirroring.
func _quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,col:String,
		na:Vector3,nb:=Vector3.ZERO,nc:=Vector3.ZERO,nd:=Vector3.ZERO) -> void:
	var face := (d-b).cross(c-a).normalized()
	if face == Vector3.ZERO: return
	var flip := face.dot(na)<0.
	if nb == Vector3.ZERO:
		na = -face if flip else face
		nb = na
		nc = na
		nd = na
	_sheet.set_color(Color(col))
	_vertex(a,na)
	if flip:
		_vertex(d,nd)
		_vertex(c,nc)
		_vertex(c,nc)
		_vertex(b,nb)
	else:
		_vertex(b,nb)
		_vertex(c,nc)
		_vertex(c,nc)
		_vertex(d,nd)
	_vertex(a,na)

func _skin(row:Vector4,a:float,s:float) -> Vector3:
	return Vector3(row.x,row.y+row.z*sin(a),s*row.w*cos(a))

func _body(s:float,plug:=false) -> void:
	# The rectangular cut in the near side opens into a recessed vestibule.
	var low := asin((1.55-CY)/R)
	var high := asin((3.32-CY)/R)
	var bands := [-PI*.5,low,asin((1.598-CY)/R),asin((1.70-CY)/R),
			asin((1.774-CY)/R),high,PI*.5]
	var shades := [SEA,AQUA,GOLD,CORAL,MILK,MILK]
	var prev := PackedVector3Array()
	var normals := PackedVector3Array()
	for i in BODY.size():
		var row:Vector4 = BODY[i]
		if plug and i not in [15,16]: continue
		var slope:Vector4 = BODY[mini(i+1,BODY.size()-1)]-BODY[maxi(i-1,0)]
		var lift := .957*smoothstep(5.55,9.36,row.x)
		var ring := PackedVector3Array()
		var ns := PackedVector3Array()
		for j in 6:
			var count:int = [13,1,1,1,15,11][j]
			for k in count+1:
				if k==0 and j>0: continue
				var a := lerpf(bands[j],bands[j+1],float(k)/count)
				a += lift*cos(a)
				ring.append(_skin(row,a,s))
				var n := Vector3(0,row.w*sin(a),s*row.z*cos(a))
				n.x = -(n.y*(slope.y+slope.z*sin(a))+n.z*s*slope.w*cos(a))/slope.x
				ns.append(n.normalized() if row.z>0. else Vector3.RIGHT*signf(row.x))
				if prev.is_empty() or k==0: continue
				var hatch := i==16 and s>0. and j>=1 and j<=4
				if hatch != plug: continue
				var t := ring.size()-1
				_quad(prev[t-1],prev[t],ring[t],ring[t-1],shades[j],
						normals[t-1],normals[t],ns[t],ns[t-1])
		prev = ring
		normals = ns

# Project the six windscreen panels onto the nose loft, from the centre
# mullion round to the side windows. A pale upper band reflects the sky.
func _canopy(u:float,v:float,s:float) -> Vector3:
	var x := lerpf(-9.23+2.105*u*u,-8.515+1.542*u*u,v)
	var a := PI*.5-u*lerpf(1.428,1.004,v)
	for i in range(1,15):
		var right:Vector4 = BODY[i]
		if x<=right.x:
			var left:Vector4 = BODY[i-1]
			var row := left.lerp(right,inverse_lerp(left.x,right.x,x))
			row.z += .018
			row.w += .018
			return _skin(row,a,s)
	return Vector3.ZERO

func _windscreen(s:float) -> void:
	var cuts := [0.,.018,.11,.19,.256,.32,.41,.49,.565,.585,.601,.677,.752,.82,.84,.93,.985,1.]
	var heights := [0.,.075,.26,.53,.72,.92,1.]
	for i in cuts.size()-1:
		for j in heights.size()-1:
			var col := INK
			if j in [1,2,3,4] and i not in [0,8,9,13,16]:
				col = ["","24445c","2f536c","39647a","517e90"][j]
				if i==3 or i==11: col = "658da0" if j==4 else "476c83"
			elif i in [0,9,13]: col = ALLOY
			var u:float = cuts[i]
			var v:float = heights[j]
			var end:float = cuts[i+1]
			var top:float = heights[j+1]
			_quad(_canopy(u,v,s),_canopy(u,top,s),_canopy(end,top,s),_canopy(end,v,s),
					col,Vector3(-1,.5,s))

# Rounded outlines lie on the actual cylinder. Subdivide the long vertical
# sides as well so even the door gasket sits flush at an oblique angle.
func _outline(x:float,y:float,w:float,h:float,r:float,lift:float,s:float) -> PackedVector3Array:
	var path := PackedVector3Array()
	var steps := 10 if h>.9 else 1
	for i in 4:
		var sx := 1. if i==0 or i==3 else -1.
		var sy := 1. if i<2 else -1.
		var dx := sx*(w*.5-r)
		var dy := sy*(h*.5-r)
		for j in 6:
			var a := (i+j*.2)*PI*.5
			var v := y+dy+r*sin(a)
			path.append(_wall(x+dx+r*cos(a),v,lift,s))
		if i==1 or i==3:
			for j in range(1,steps):
				path.append(_wall(x+dx+sx*r,y+lerpf(dy,-dy,float(j)/steps),lift,s))
	return path

func _wall(x:float,y:float,lift:float,s:float) -> Vector3:
	return Vector3(x,y,s*(sqrt(R*R-(y-CY)*(y-CY))+lift))

func _border(a:PackedVector3Array,b:PackedVector3Array,col:String,s:float) -> void:
	for i in a.size():
		_quad(a[i-1],a[i],b[i],b[i-1],col,Vector3.BACK*s)

func _window(x:float,s:float,scale:=1.) -> void:
	var y := 2.455
	var rim := _outline(x,y,.429*scale,.568*scale,.189*scale,.008,s)
	var seal := _outline(x,y,.375*scale,.509*scale,.169*scale,.035,s)
	var glass := _outline(x,y,.312*scale,.444*scale,.139*scale,.021,s)
	_border(rim,seal,ALLOY,s)
	_border(seal,glass,INK,s)
	# Pair the contours from the crown to the bottom, including both flats.
	for i in 11:
		var j := (i+6)%24
		var k := (5-i+24)%24
		var col := "557e95" if i<4 else ("385f77" if i<6 else "25465f")
		_quad(glass[j],glass[j+1],glass[k-1],glass[k],col,Vector3.BACK*s)
	_part(1,_wall(x-.063*scale,y+.139*scale,.028,s),Vector3(.081,.046,.015)*scale,"acd9de",-.43)

func _frame(x:float,s:float,opening:bool) -> void:
	var y := 2.435
	var outer := _outline(x,y,1.326,1.936,.251,.009,s)
	var rim := _outline(x,y,1.228,1.838,.207,.032,s)
	var inner := _outline(x,y,1.16,1.77,.177,.018,s)
	_border(outer,rim,ALLOY,s)
	_border(rim,inner,"486075",s)
	if not opening:
		_door_details(x,s)
		return
	var back := inner.duplicate()
	for i in back.size(): back[i].z = .55
	for i in inner.size():
		var n := Vector3(x,y,0.)-Vector3(inner[i].x,inner[i].y,0.)
		var col := "617986" if n.x>0. else "40596b"
		_quad(inner[i-1],inner[i],back[i],back[i-1],col,n)
	_box(x,y,.48,1.25,1.87,.14,INK)
	_box(x,3.185,.561,.51,.061,.029,"ffda8c")
	_box(x-.46,2.38,.57,.056,1.42,.045,"365264")

func _door_details(x:float,s:float) -> void:
	# Door porthole and recessed operating handle.
	var center := _wall(x,2.657,.014,s)
	var bezel := _outline(x,2.657,.321,.361,.144,.016,s)
	var pane := _outline(x,2.657,.249,.283,.117,.025,s)
	_border(bezel,pane,INK,s)
	for i in pane.size():
		_quad(pane[i-1],pane[i],center,center,"426478",Vector3.BACK*s)
	var a := _wall(x-.179,2.118,.023,s)
	var b := _wall(x+.179,2.118,.023,s)
	_quad(a,b,b+Vector3.UP*.082,a+Vector3.UP*.082,INK,Vector3.BACK*s)
	a += Vector3(0,.021,.012*s)
	b += Vector3(-.044,.021,.012*s)
	_quad(a,b,b+Vector3.UP*.04,a+Vector3.UP*.04,GOLD,Vector3.BACK*s)

func _cabin(s:float) -> void:
	_frame(-6.,s,s>0.)
	_frame(4.84,s,false)
	for i in 15:
		_window(-4.934+i*.62,s)
	# Label baselines are tangent to the curved shoulder of the aircraft.
	for i in 2:
		var x := -3.17 if i==0 else -.39
		var tag := label("松 果 航 空" if i==0 else "PINECONE AIR",x,3.106,1.356*s,
				.46 if i==0 else .277,DEEP,0. if s>0. else PI)
		tag.rotate_object_local(Vector3.RIGHT,-.51)
	_mark(Vector3(-4.943,3.031,1.373*s),.78,s,CORAL,.461,R)

func _mark(p:Vector3,size:float,s:float,col:String,tilt:=0.,radius:=0.) -> void:
	# Each toe sits at its own tangent on the curved fuselage or engine.
	for i in range(-1,3):
		var x := (i-1)*.233*size if i>=0 else 0.
		var rise := (.317-.07*absi(i-1))*size if i>=0 else 0.
		var a := tilt+rise/radius if radius>0. else 0.
		var y := radius*(sin(a)-sin(tilt)) if radius>0. else rise
		var z := s*radius*(cos(a)-cos(tilt))
		var dims := Vector3(.183,.211,.081) if i>=0 else Vector3(.507,.335,.097)
		var rot := Basis(Vector3.RIGHT,-s*a)
		if i>=0: rot *= Basis(Vector3.FORWARD,(i-1)*.29)
		batches[1].append([Transform3D(rot.scaled_local(dims*size),p+Vector3(x,y,z)),Color(col)])

# Each station specifies leading edge, trailing edge, height and half-span.
# The same airfoil is turned upright for the rudder and engine pylons.
func _foil(rows:Array,s:float,kind:String) -> void:
	var upright := kind in ["fin","pylon"]
	var u := [0.,.013,.045,.11,.126,.28,.54,.729,.742,.946,1.]
	var shape := [0.,.44,.77,.936,.95,1.,.86,.55,.51,.189,.044]
	var prev := PackedVector3Array()
	for face in [-1.,1.]:
		prev.clear()
		for i in rows.size():
			var row:Vector4 = rows[i]
			var chord := row.y-row.x
			var ring := PackedVector3Array()
			var axis := Vector3.BACK*s if upright else Vector3.UP
			if kind=="wing" and row.w>9.25:
				axis = Vector3(0,.31,-.95*s)
			for j in u.size():
				var thickness:float = shape[j]*chord*.053
				if upright: thickness = minf(.132,shape[j]*.16)
				var pt := Vector3(row.x+chord*u[j],row.z,s*row.w)
				ring.append(pt+axis*thickness*face)
				if j==0 or i==0: continue
				var col := MILK if face>0. else "c5d9dd"
				if j<=3: col = ALLOY
				if j==4 or j==8: col = "83a6b3"
				if j>8: col = "d8e6e5"
				if kind=="pylon": col = ALLOY if j<4 else MILK
				if kind=="fin" or (kind=="wing" and i>=5) or (kind=="tail" and i>=3):
					col = DEEP if j>=8 else SEA
					if j==1: col = AQUA
					if i==rows.size()-2: col = GOLD
					if i==rows.size()-1: col = CORAL
				_quad(prev[j-1],prev[j],ring[j],ring[j-1],col,axis*face)
			prev = ring
			if face>0.:
				# Close the trailing edge and tip.
				var center := Vector3(row.y,row.z,s*row.w)
				var underside := center*2.-ring[-1]
				if i>0:
					var start:Vector4 = rows[i-1]
					var start_center := Vector3(start.y,start.z,s*start.w)
					var last_axis := Vector3.UP if kind=="wing" and start.w<=9.25 else axis
					var delta:Vector3 = last_axis*(.00704 if upright else (start.y-start.x)*.053*.044)
					_quad(start_center+delta,ring[-1],underside,start_center-delta,ALLOY,Vector3.RIGHT)
				if i==rows.size()-1:
					for j in range(1,ring.size()):
						var m := Vector3(ring[j-1].x,row.z,s*row.w)
						var n := Vector3(ring[j].x,row.z,s*row.w)
						_quad(ring[j-1],ring[j],n*2.-ring[j],m*2.-ring[j-1],
								CORAL if kind!="pylon" else MILK,Vector3.UP if upright or kind=="wing" else Vector3.BACK*s)

func _wings(s:float) -> void:
	_foil([Vector4(-2.29,3.05,1.694,.81),Vector4(-1.965,2.974,1.721,1.56),
			Vector4(-.906,2.85,1.916,3.94),Vector4(.472,3.11,2.142,6.6),
			Vector4(1.781,3.34,2.381,8.98),Vector4(1.927,3.38,2.468,9.214),
			Vector4(2.105,3.4,2.676,9.41),Vector4(2.714,3.482,3.491,9.8),
			Vector4(2.824,3.487,3.63,9.854),Vector4(2.98,3.49,3.782,9.912)],s,"wing")
	_foil([Vector4(6.705,9.21,2.921,.33),Vector4(7.06,9.25,2.94,1.19),
			Vector4(8.172,9.526,3.198,3.48),Vector4(8.317,9.549,3.239,3.792),
			Vector4(8.369,9.548,3.25,3.905),Vector4(8.455,9.545,3.27,4.025)],s,"tail")
	_foil([Vector4(-1.748,.414,1.552,ENGINE.z),Vector4(-1.266,.604,1.833,ENGINE.z),
			Vector4(-.578,.914,1.988,ENGINE.z)],s,"pylon")
	# Flap-track fairings, a wing-root fillet and the red/green position lights.
	_part(1,Vector3(.45,1.597,1.17*s),Vector3(5.2,.767,.847),"c4dada")
	for i in 3:
		_part(1,Vector3(2.539+.16*i,1.62+.208*i,(2.93+i*2.055)*s),
				Vector3(1.571-.175*i,.194,.154),ALLOY)
	_part(1,Vector3(1.927,2.496,9.25*s),Vector3(.277,.116,.159),"ff453c" if s>0. else "29d597")
	_part(1,Vector3(-1.917,1.766,1.812*s),Vector3(.154,.14,.286),"ffdf93")

func _fin() -> void:
	_foil([Vector4(4.812,8.929,3.111,0),Vector4(6.182,8.99,3.763,0),
			Vector4(6.859,9.132,4.19,0),Vector4(8.411,9.556,6.049,0),
			Vector4(8.525,9.582,6.202,0),Vector4(8.714,9.589,6.343,0)],1.,"fin")
	for s in [-1.,1.]:
		_mark(Vector3(8.181,4.633,.134*s),1.584,s,MILK)
	_part(1,Vector3(9.562,6.298,0),Vector3(.16,.121,.18),"fff3c6")

# Revolve the cross section around X for nacelles and around Z for wheels.
# The profile runs continuously round the inlet lip into the bypass duct.
func _turned(origin:Vector3,profile:Array,shades:Array,wheel_side:=0.) -> void:
	var wheel := wheel_side!=0.
	var count := 28 if wheel else 48
	var axis := Vector3.BACK*wheel_side if wheel else Vector3.RIGHT
	var prev := PackedVector3Array()
	var ns := PackedVector3Array()
	for i in profile.size():
		var pt:Vector2 = profile[i]
		var slope:Vector2 = profile[mini(i+1,profile.size()-1)]-profile[maxi(i-1,0)]
		slope = slope.normalized()
		var ring := PackedVector3Array()
		var normals := PackedVector3Array()
		for j in count:
			var a := TAU*j/count
			var radial := Vector3(cos(a),sin(a),0.) if wheel else Vector3(0.,sin(a),cos(a))
			ring.append(origin+pt.x*axis+pt.y*radial)
			normals.append(slope.x*radial-slope.y*axis)
		if i:
			for j in count:
				_quad(prev[j-1],prev[j],ring[j],ring[j-1],shades[i-1],
						ns[j-1],ns[j],normals[j],normals[j-1])
		prev = ring
		ns = normals

func _nacelle(s:float) -> void:
	var p := Vector3(0,ENGINE.y,ENGINE.z*s)
	_turned(p,[Vector2(-1.966,0),Vector2(-1.966,.619),Vector2(-2.32,.648),
			Vector2(-2.397,.687),Vector2(-2.397,.741),Vector2(-2.333,.782),
			Vector2(-2.204,.805),Vector2(-2.152,.809),Vector2(-2.067,.815),
			Vector2(-1.419,.824),Vector2(-.508,.772),Vector2(-.392,.743),
			Vector2(-.377,.713),Vector2(-.548,.612),Vector2(-.587,.511),
			Vector2(-.32,.501),Vector2(.095,.408),Vector2(.125,.387),
			Vector2(.017,.297),Vector2(.36,.207),Vector2(.62,0)],
			["101f32",INK,"657d8b",ALLOY,MILK,ALLOY,CORAL,GOLD,SEA,SEA,DEEP,ALLOY,
			"426076",INK,"426076","627783",ALLOY,INK,"3d5263",INK])
	_mark(p+Vector3(-1.34,-.097,.816*s),1.149,s,MILK,-.118,.823)

func _blade_point(t:float,k:float,a:float) -> Vector3:
	var angle := a+.354*t*t+.235*k
	var radius := lerpf(.137,.639,t)
	return Vector3(-2.199+.079*k+.061*t,radius*sin(angle),radius*cos(angle))

func _fans() -> void:
	# Swept vanes share a single rotor mesh between the engines.
	for i in 17:
		var a := TAU*i/17.
		for j in 4:
			var t := j*.25
			_quad(_blade_point(t,0,a),_blade_point(t+.25,0,a),
					_blade_point(t+.25,1,a),_blade_point(t,1,a),
					"74909c" if j==3 else "486075",Vector3.LEFT)
	_turned(Vector3.ZERO,[Vector2(-2.36,0.),Vector2(-2.342,.071),
			Vector2(-2.298,.126),Vector2(-2.221,.173),Vector2(-2.041,.182),Vector2(-2.034,0.)],
			[GOLD,ALLOY,"617684",INK,INK])
	var fan := _finish(self,"FanL")
	fan.position = ENGINE
	_rotors.append(fan)
	var twin := MeshInstance3D.new()
	twin.name = "FanR"
	twin.mesh = fan.mesh
	twin.material_override = fan.material_override
	twin.position = Vector3(0,ENGINE.y,-ENGINE.z)
	add_child(twin)
	_rotors.append(twin)

func _strut(a:Vector3,b:Vector3,r:float,col:String) -> void:
	var axis := (b-a).normalized()
	var prev := axis.cross(Vector3.RIGHT).normalized()
	var step := Basis(axis,TAU/12.)
	for i in 12:
		var n := step*prev
		_quad(a+prev*r,b+prev*r,b+n*r,a+n*r,col,prev,prev,n,n)
		_quad(a+prev*r,a+n*r,a,a,col,-axis)
		_quad(b+prev*r,b+n*r,b,b,col,axis)
		prev = n

func _gear(s:float) -> void:
	var leg := Node3D.new()
	add_child(leg)
	_legs.append(leg)
	var main := s!=0.
	leg.position = Vector3(1.226,1.712,1.859*s) if main else Vector3(-7.174,1.083,0)
	var radius := .345 if main else .258
	var axle := Vector3(0,radius-leg.position.y,0)
	for side in [-1.,1.]:
		var center:Vector3 = axle+Vector3.BACK*radius*.577*side
		var tyre := [Vector2(-.38,0),Vector2(-.38,.513),Vector2(-.314,.581),
				Vector2(-.342,.807),Vector2(-.259,.955),Vector2(-.122,1.),
				Vector2(.122,1.),Vector2(.259,.955),Vector2(.342,.807),
				Vector2(.314,.581),Vector2(.38,.513),Vector2(.38,.381),
				Vector2(.316,.342),Vector2(.316,.213),Vector2(.399,.177),Vector2(.399,0.)]
		for i in tyre.size(): tyre[i] *= radius
		_turned(center,tyre,[ALLOY,"647787",INK,"273949","233142","1c2b39","233142",
				"273949",INK,"647787",ALLOY,"526779","3a5469",ALLOY,MILK],side)
	# Shock strut, bright piston, trailing brace and axle rotate with the bogie.
	var brace := Vector3(.574 if main else .38,-.102,0)
	var joint := axle*.594
	_strut(Vector3.ZERO,joint,.108,ALLOY)
	_strut(joint,axle,.075,"637e91")
	_strut(brace,joint,.047,ALLOY)
	_strut(axle+Vector3.FORWARD*radius,axle+Vector3.BACK*radius,.09,"536777")
	_finish(leg,"Gear")
