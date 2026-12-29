extends "res://scripts/morning/park/parts.gd"
## Boat-local gear follows the seats. Lures, birds, feed and ripples stay in lake space.
var oars := []
var ducks := []
var necks := []
var rings := []
var crumbs := []
var rod := Node3D.new()
var bobber := Node3D.new()
var fish := Node3D.new()
var thread := MultiMesh.new()
var tip := Vector3.ZERO

func group(parent:Node3D,p:=Vector3.ZERO) -> Node3D:
	var n := Node3D.new()
	parent.add_child(n)
	n.position = p
	return n

func rail(parent:Node3D,a:Vector3,b:Vector3,d:float,color:String) -> void:
	var n := cylinder(parent,0,d,a.distance_to(b),color)
	n.position = (a+b)*.5
	n.quaternion = Quaternion(Vector3.UP,(b-a).normalized())

func hoop(parent:Node3D,p:Vector3,r:float,tube:float,color:String) -> MeshInstance3D:
	var mesh := TorusMesh.new()
	mesh.rings = 40
	mesh.ring_segments = 10
	mesh.inner_radius = r-tube
	mesh.outer_radius = r+tube
	return piece(parent,mesh,p,Vector3.ONE,color)

func rim(a:float,layer:Vector3) -> Vector3:
	return Vector3(sin(a)*layer.x,layer.y+.105*pow(absf(sin(a)),4),cos(a)*layer.z)

func hull(boat:Node3D) -> void:
	# Build one continuous rounded shell, over the gunwale and down to the inner floor.
	var bands := [Vector3(1.99,-.39,1.04),Vector3(2.47,.09,1.52),Vector3(2.59,.26,1.61),
		Vector3(2.62,.32,1.64),Vector3(2.73,.64,1.75),Vector3(2.78,.73,1.8),Vector3(2.79,.84,1.81),
		Vector3(2.72,.91,1.74),Vector3(2.57,.91,1.59),Vector3(2.52,.84,1.54),Vector3(2.23,.19,1.25),Vector3(0,.19,0)]
	var paint := ["146879","15998e","ffc866","26b7aa","14616c","ffdda5","fff0c2","ffedbe","d58b4b","ae633f","d5905a"]
	for j in paint.size():
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 64:
			var a := i*TAU/64.
			var b := (i+1)*TAU/64.
			for point in [rim(a,bands[j]),rim(a,bands[j+1]),rim(b,bands[j]),rim(b,bands[j]),rim(a,bands[j+1]),rim(b,bands[j+1])]:
				st.add_vertex(point)
		st.generate_normals()
		piece(boat,st.commit(),Vector3.ZERO,Vector3.ONE,paint[j])
	for z in [-.49,-.09,.31]:
		piece(boat,BoxMesh.new(),Vector3(0,.65,z),Vector3(4.99,.17,.38),"eead68")
	for s in [-1.,1.]:
		var oar := group(boat)
		oars.append(oar)
		rail(oar,Vector3(0,-.18,0),Vector3(0,2.92,0),.102,"b76737")
		rail(oar,Vector3(0,-.17,0),Vector3(0,.25,0),.133,"6b4233")
		round_part(oar,Vector3.UP*2.61,Vector3(.158,1.43,.45),"f3a557")
		round_part(oar,Vector3.UP*2.97,Vector3(.128,.66,.402),"ef7143")
		for j in 2:
			var x:float = s*(1.46+j*.61)
			var z := 1.79*sqrt(1.-x*x/7.77)
			var fender := group(boat,Vector3(x,.52,z+.065))
			fender.rotation.y = s*(.4+.25*j)
			rail(fender,Vector3(0,.12,0),Vector3(0,.406,-.105),.055,"834832")
			round_part(fender,Vector3.ZERO,Vector3(.245,.62,.23),"fff2d8")
			cylinder(fender,.09,.248,.086,"fd7648")
	# Lifebuoy and four white fabric bindings.
	var ring := group(boat,Vector3(0,.56,1.79))
	ring.rotation.x = 1.32
	hoop(ring,Vector3.ZERO,.334,.111,"ff5e3d")
	for i in 4:
		var knot := group(ring)
		knot.rotation.y = i*PI*.5+PI*.25
		var binding := cylinder(knot,0,.239,.186,"fff7db")
		binding.position.z = .333
		binding.rotation.z = PI*.5

func tackle() -> void:
	add_child(rod)
	add_child(bobber)
	add_child(fish)
	rail(rod,Vector3.DOWN*.24,Vector3.UP*.32,.132,"84472b")
	rail(rod,Vector3.UP*.32,Vector3.UP*2.65,.064,"f8b449")
	for h in [.3,1.4,2.58]: cylinder(rod,h,.091,.135,"196770")
	round_part(rod,Vector3(0,.28,.099),Vector3(.25,.26,.18),"286979")
	round_part(bobber,Vector3.ZERO,Vector3(.24,.32,.24),"fff5dd")
	cylinder(bobber,.077,.215,.126,"fc3f28")
	cylinder(bobber,.21,.048,.2,"623836")
	round_part(bobber,Vector3.UP*.336,Vector3.ONE*.114,"ff542c")
	strand(thread,14,"fff7d9")
	round_part(fish,Vector3.ZERO,Vector3(.465,.49,.86),"ff8d32")
	round_part(fish,Vector3(0,-.079,.046),Vector3(.426,.389,.728),"ffdd9e")
	for s in [-1.,1.]:
		round_part(fish,Vector3(s*.16,.063,.238),Vector3.ONE*.097,"4b3035")
		round_part(fish,Vector3(s*.229,-.027,-.019),Vector3(.136,.092,.26),"eb6032").rotation.y = -s*.6
		round_part(fish,Vector3(0,s*.092,-.45),Vector3(.116,.198,.392),"ff6530").rotation.x = .57*s

func cast_line(grip:Vector3,direction:Vector3,end:Vector3,sag:float) -> void:
	rod.position = grip
	rod.quaternion = Quaternion(Vector3.UP,direction.normalized())
	tip = rod.to_global(Vector3.UP*2.65)
	var prev := tip
	for i in thread.instance_count:
		var t := float(i+1)/thread.instance_count
		var point := tip.lerp(end,t)-Vector3.UP*sag*sin(PI*t)
		segment(thread,i,prev,point,.015,.015)
		prev = point

func flock() -> void:
	for i in 3:
		var d := group(self)
		ducks.append(d)
		var color := "fff5d8" if i==0 else "ffcc47"
		d.scale = Vector3.ONE*(1.09 if i==0 else .84)
		round_part(d,Vector3(0,.204,-.045),Vector3(.786,.641,1.04),color)
		round_part(d,Vector3(0,.32,-.452),Vector3(.413,.246,.45),color).rotation.x = .54
		var head := group(d,Vector3(0,.346,.19))
		necks.append(head)
		round_part(head,Vector3.UP*.308,Vector3(.808,.764,.776),color)
		round_part(head,Vector3(0,.22,.409),Vector3(.39,.147,.305),"fc8025")
		for s in [-1.,1.]:
			round_part(head,Vector3(s*.179,.356,.336),Vector3.ONE*.088,"392324")
			round_part(head,Vector3(s*.226,.253,.291),Vector3(.116,.071,.083),"ff9d72")
			round_part(d,Vector3(s*.346,.236,-.073),Vector3(.218,.351,.61),"ffe88c" if i else "f8deb0").rotation.x = .25
		if i==0:
			for j in 5:
				var a := j*TAU*.2
				round_part(head,Vector3(-.24+sin(a)*.089,.609+cos(a)*.089,.2),Vector3.ONE*.129,"f9787b")
			round_part(head,Vector3(-.24,.61,.25),Vector3.ONE*.139,"ffbd34")
		else:
			round_part(head,Vector3(0,.693,-.044),Vector3(.114,.202,.128),color).rotation.x = -.55
		for j in 3:
			crumbs.append(round_part(self,Vector3.ZERO,Vector3(.126,.106,.125),"b2ed64"))
	# Three duck wakes, two blade splashes and the float.
	for i in 6:
		var n := hoop(self,Vector3.ZERO,.49,.019,"b6f4e9")
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		rings.append(n)

func ripple(index:int,at:Vector3,radius:float) -> void:
	var n:Node3D = rings[index]
	n.visible = radius>.01
	n.position = Vector3(at.x,.016,at.z)
	n.scale = Vector3(maxf(radius,.01),.48,maxf(radius*.84,.01))
