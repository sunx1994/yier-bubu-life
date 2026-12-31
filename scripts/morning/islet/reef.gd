extends "res://scripts/morning/transit/kit.gd"
## A clear-bottom launch above a shallow reef. The route owns daylight and time.
var boat := Node3D.new()
var lagoon := ShaderMaterial.new()
var animals:Array[Node3D] = []
var fins:Array[Node3D] = []
var schools:Array[Node3D] = []
var pearl := SphereMesh.new()

func make(face:Font) -> void:
	lettering = face
	pearl.radial_segments = 20
	pearl.rings = 12
	add_child(boat)
	_launch()
	_seabed()
	_swimmers()
	drift(0.)
	discover(-1,0.)
	_batch()

func _joint(host:Node3D,p:=Vector3.ZERO) -> Node3D:
	var n := Node3D.new()
	host.add_child(n)
	n.position = p
	return n

func _oval(host:Node3D,x:float,y:float,z:float,w:float,h:float,d:float,tint:String,yaw:=0.) -> void:
	var n := surface(pearl,Vector3(x,y,z),tint)
	n.reparent(host,false)
	n.scale = Vector3(w,h,d)
	n.rotation.y = yaw

# A continuous rounded gunwale, with the keel returning to the inner edge.
func _rim(i:int,layer:Vector2) -> Vector3:
	var corner := floori(i/9.)
	var a := corner*PI*.5+(i%9)*PI/16.
	var x := 1.32 if corner%4 in [0,3] else -1.32
	var z := -1.03 if corner%4 in [0,1] else 3.73
	return Vector3(x+cos(a)*layer.x,layer.y,z-sin(a)*layer.x)

func _launch() -> void:
	var layers := [Vector2(.75,-.45),Vector2(1.04,-.1),Vector2(1.075,.01),Vector2(1.12,.05),
		Vector2(1.14,.35),Vector2(1.18,.39),Vector2(1.18,.51),Vector2(1.11,.58),
		Vector2(.86,.58),Vector2(.79,.51),Vector2(.73,.13),Vector2(.71,.08),Vector2(.71,-.45)]
	var stripes := ["125979","ffb64f","fff8df","1bbab7","185069","f4974b","ffda86",
		"fff2d0","ffdb96","25aaa7","ffcd68","145069"]
	var shell := SurfaceTool.new()
	shell.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in stripes.size():
		shell.set_color(Color(stripes[j]))
		for i in 36:
			var a := _rim(i,layers[j])
			var b := _rim(i+1,layers[j])
			var c := _rim(i,layers[j+1])
			var d := _rim(i+1,layers[j+1])
			for p in [a,c,b,b,c,d]: shell.add_vertex(p)
	shell.generate_normals()
	var hull := MeshInstance3D.new()
	hull.mesh = shell.commit()
	var enamel := StandardMaterial3D.new()
	enamel.vertex_color_use_as_albedo = true
	hull.material_override = enamel
	boat.add_child(hull)
	var deck := pad(0,-.116,-.22,4.16,.35,3.07,.13,"b66641")
	deck.reparent(boat,false)
	for i in 9:
		pad(0,.07,1.11-.34*i,4.22 if i<8 else 3.76,.085,.331,.035,"f6bf75" if i%2 else "eba766").reparent(boat,false)
	pad(0,.11,1.29,4.23,.22,.17,.06,"ffda89").reparent(boat,false)
	var glass := pad(0,.025,2.845,4.18,.044,3.17,.018,"a9fafc")
	glass.reparent(boat,false)
	glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	paint["a9fafc"].transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	paint["a9fafc"].albedo_color = Color("a9fafc20")
	# Twin seats, contrast piping, brass cleats and striped life rings.
	for side in [-1.,1.]:
		var x:float = side*1.168
		pad(x,.36,0,1.58,.56,1.28,.18,"157189").reparent(boat,false)
		pad(x,.58,0,1.81,.19,1.49,.09,"fff0d6").reparent(boat,false)
		pad(x,.65,0,1.78,.26,1.46,.12,"ff815a").reparent(boat,false)
		pad(x,1.16,-.94,1.75,1.5,.42,.205,"fff3dc").reparent(boat,false)
		pad(x,1.16,-.798,1.62,1.36,.32,.156,"ff815a").reparent(boat,false)
		for z in [1.58,3.33]:
			rod(Vector3(side*2.30,.58,z),Vector3(side*2.30,.74,z),.07,"235678").reparent(boat,false)
			pad(side*2.30,.75,z,.134,.109,.38,.045,"ffae42").reparent(boat,false)
		var ring := TorusMesh.new()
		ring.inner_radius = .26
		ring.outer_radius = .5
		ring.rings = 36
		ring.ring_segments = 10
		var buoy := _joint(boat,Vector3(side*2.47,.56,-.26))
		buoy.rotation.z = -side*.87
		surface(ring,Vector3.ZERO,"fd583a").reparent(buoy,false)
		for j in 4:
			var a := j*PI*.5+.785
			var knot := _joint(buoy)
			knot.rotation.y = a
			rod(Vector3(-.09,0,.377),Vector3(.09,0,.377),.13,"fff5dd").reparent(knot,false)
	# Two little reflected streaks at each corner of the pane.
	for side in [-1.,1.]:
		for i in 2:
			var streak := pad(side*(1.65-.16*i),.051,2.84+side*.98,.051,.01,.52-.19*i,.005,"bbfaf3")
			streak.rotation.y = -.56
			streak.reparent(boat,false)

func _seabed() -> void:
	var shader := Shader.new()
	shader.code = """
shader_type spatial;
render_mode unshaded;
uniform float clock;
varying vec2 p;
void vertex() { p=VERTEX.xz; }
void fragment() {
	float t=clock*.51;
	vec2 q=2.1*p+.32*sin(p.yx*3.1+t)+.19*cos(p*4.2-t);
	vec3 w=sin(vec3(q.x+t,q.y-t*.6,q.x+q.y+t*.2));
	float ridge=abs(w.x+w.y+w.z*.73);
	float gleam=.12/(1.+ridge*ridge*62.)+.05/(1.+ridge*ridge*3.);
	float d=length(p-vec2(.0,2.9));
	float shallow=.46+.19*sin(p.x*.82+sin(p.y))+.2*cos(p.y*.72+.4*p.x);
	vec3 c=mix(vec3(.034,.45,.72),vec3(.15,.84,.84),shallow);
	c=mix(c,vec3(.024,.35,.63),.78*smoothstep(6.,32.,d));
	c+=vec3(.74,1.,1.)*gleam*(1.-smoothstep(8.,29.,d));
	vec2 keel=max(abs(p-vec2(.65,.04))-vec2(1.5,1.67),vec2(0.));
	c*=.78+.22*smoothstep(.18,1.64,length(keel));
	ALBEDO=c;
}
"""
	lagoon.shader = shader
	var sand := PlaneMesh.new()
	sand.size = Vector2(190,190)
	var floor_mesh := MeshInstance3D.new()
	floor_mesh.mesh = sand
	floor_mesh.material_override = lagoon
	floor_mesh.position.y = -5.
	floor_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(floor_mesh)
	for i in 16:
		var a := i*TAU/16.
		var r := 5.8+1.4*sin(i*4.7)
		var p := Vector3(cos(a)*r,-5.,1.55+sin(a)*(r+.65))
		_garden(p,.74+.23*cos(i*5.5),i)
	for i in 17:
		var p := Vector3(sin(i*2.4)*9.4,-4.94,cos(i*2.4)*7.+1.5)
		for j in 5:
			var rot := Basis(Vector3.UP,i+j*TAU/5.)
			var size := Vector3(.46,.143,.174)
			batches[1].append([Transform3D(rot.scaled_local(size),p+rot.x*.19),Color("ff9059" if i%2 else "ffe286")])

func _garden(p:Vector3,s:float,i:int) -> void:
	var coral:String = ["ff697f","ffc050","bc8bff","f58fb7"][i%4]
	_part(1,p,Vector3(3.86,.12,2.53)*s,"208fa9")
	_part(1,p,Vector3(2.73,1.26,1.88)*s,"4db2b2")
	for j in 7:
		var a := 2.4*j+i
		var v := Vector3(cos(a),0,sin(a))
		_part(1,p+v*1.32*s,Vector3(.71,.43,.58)*s,"79dacc" if j%2 else "3197ac")
		# Flat sea lettuce leaves around a crown of forked coral.
		var leaf := Basis(Quaternion(Vector3.UP,(v+Vector3.UP*.9).normalized()))
		var center := p+(v*.98+Vector3.UP*.45)*s
		batches[1].append([Transform3D(leaf.scaled_local(Vector3(.43,1.64,.24)*s),center),Color("83dc91" if j%2 else "35cbac")])
		var h := .67+.32*sin(j*4.1)
		var base := p+(v*.44+Vector3.UP*.43)*s
		var end := base+(v*.34+Vector3.UP*h)*s
		_sprig(base,end,.24*s,coral)
		_sprig(base.lerp(end,.48),end+Vector3(-v.z,.05,v.x)*.37*s,.188*s,coral)
		_part(1,end,Vector3.ONE*.218*s,"ffe0a5")
	for j in 3:
		var tip := p+Vector3(-.94+.37*j,.3+.15*j,.64)*s
		_part(1,tip,Vector3(.42,.84,.4)*s,"fda674" if i%2 else "a089ec")
		_part(1,tip+Vector3.UP*.39*s,Vector3(.22,.085,.22)*s,"a45873" if i%2 else "664caa")

func _sprig(a:Vector3,b:Vector3,r:float,col:String) -> void:
	var basis3 := Basis(Quaternion(Vector3.UP,(b-a).normalized()))
	batches[1].append([Transform3D(basis3.scaled_local(Vector3(r,a.distance_to(b)+r,r)),a.lerp(b,.5)),Color(col)])

func _swimmers() -> void:
	for i in 3:
		var school := _joint(self)
		schools.append(school)
		for j in 4:
			var x := sin(4.*j)*.76
			var z := j*.38
			_oval(school,x,0,z,.56,.19,.24,"ffe072" if i%2 else "89edff")
			_oval(school,x-.29,0,z,.16,.12,.28,"ff9252" if i%2 else "4bb8ff")
			_oval(school,x+.13,.083,z,.059,.05,.063,"165575")
	var clown := _joint(self)
	var turtle := _joint(self)
	var ray := _joint(self)
	ray.scale = Vector3(1.,1.,.89)
	animals.assign([clown,turtle,ray])
	_oval(clown,.18,0,0,1.73,.82,.92,"ff7825")
	# Nested bands follow the orange body's curvature.
	for x in [-.43,.32]:
		var k := sqrt(1.-pow((x-.18)/.865,2.))
		_oval(clown,x,0,0,.49,.91*k,1.03*k,"413550")
		_oval(clown,x,0,0,.34,.94*k,1.06*k,"fffbe1")
	var tail := _joint(clown,Vector3(-.56,0,0))
	fins.append(tail)
	_oval(tail,-.27,0,0,.54,.23,.78,"473448")
	_oval(tail,-.25,.018,0,.48,.248,.68,"ff8025")
	_oval(turtle,-.19,0,0,1.83,.69,1.46,"ffe5a3")
	_oval(turtle,-.19,.079,0,1.74,.73,1.37,"227b69")
	_oval(turtle,.87,.02,0,.86,.7,.78,"6fd886")
	_oval(turtle,-.19,.42,0,.71,.126,.57,"91cc57")
	for j in 6:
		var a := j*TAU/6.
		_oval(turtle,-.19+.53*cos(a),.324,.41*sin(a),.398,.116,.335,"67b85a", -a)
	_oval(ray,0,0,0,1.87,.442,1.09,"304977")
	_oval(ray,-1.04,0,0,1.34,.088,.084,"263766")
	_oval(ray,-.08,.214,0,.86,.048,.17,"678fc3")
	for side in [-1.,1.]:
		_oval(clown,-.02,-.09,side*.51,.49,.132,.35,"ffae35",side*.65)
		_oval(turtle,-.83,-.06,side*.59,.61,.185,.34,"5cbd84",side*.72)
		var flipper := _joint(turtle,Vector3(.25,0,side*.49))
		fins.append(flipper)
		_oval(flipper,-.07,0,side*.36,.49,.168,1.01,"63d786",-side*.32)
		_oval(ray,.84,.023,side*.33,.57,.18,.18,"6086bf",side*.245)
		var wing := _joint(ray,Vector3(0,0,side*.33))
		fins.append(wing)
		_oval(wing,-.075,0,side*.29,1.19,.25,.98,"38598d",side*.42)
		_oval(wing,-.313,0,side*.71,.59,.17,.94,"38598d",-side*.54)
		for j in 3:
			_oval(wing,.16-.18*j,.114-j*.012,side*(.31+j*.16),.092,.066,.115,"96e2ef")
		_eye(clown,.716,.211,side*.252)
		_eye(turtle,1.005,.257,side*.211)
		_eye(ray,.582,.138,side*.272)

func _eye(body:Node3D,x:float,y:float,z:float) -> void:
	_oval(body,x,y,z,.163,.142,.165,"1d2640")
	_oval(body,x+.026,y+.061,z-.014,.054,.041,.055,"fff9e7")

func drift(age:float) -> void:
	lagoon.set_shader_parameter("clock",age)
	for i in schools.size():
		var a := age*(.195+.024*i)+i*2.17
		schools[i].position = Vector3(sin(a)*(5.+i),-2.4+.18*cos(2.*a),1.5+cos(a)*5.)
		schools[i].rotation.y = a+.106*sin(age*5.+i)

func discover(kind:int,u:float) -> void:
	for i in animals.size(): animals[i].visible = kind==i
	if kind<0 or kind>=animals.size(): return
	var t := u*2.-1.
	var hero := animals[kind]
	hero.position = Vector3(2.15*t+5.3*t*t*t,-1.75+.12*sin(t*7.),2.96+.11*sin(t*5.))
	hero.rotation.y = -.107*cos(5.*t)
	fins[0].rotation.y = .55*sin(t*21.)
	for i in 2:
		var sign_f := 1. if i==0 else -1.
		fins[1+2*i].rotation.x = sign_f*.47*sin(t*9.)
		fins[1+2*i].rotation.y = sign_f*.32*cos(t*9.)
		fins[2+2*i].rotation.x = sign_f*.47*sin(t*6.)
