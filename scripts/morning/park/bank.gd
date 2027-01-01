extends "res://scripts/morning/ride/riverside.gd"
## The swing and lawn share scenery, light and the current city weather.
const Parts = preload("res://scripts/morning/ride/riverside.gd")
var petals := MultiMesh.new()
var weather := 0
var time_of_year := 0

func _landscape(river:MeshInstance3D) -> void:
	river.position.y = -.38
	_box(0,-.56,7,110,1.1,24,["95c976","85c868","e0ad5a","ecf6ff"][time_of_year])
	_box(0,-.4,-5.01,100,.72,.18,"c49a66")
	_ground()
	_horizon()
	_fence()
	_furniture()
	_weather()

func _horizon() -> void:
	# Distant bank and the little sailboats.
	for i in range(-9,10):
		var x := i*6.2
		_part(1,Vector3(x,-1,-40+sin(i*7.)*4),Vector3(19,10+6*cos(i*4.1),14),"81bfb1" if i%2 else "76ae9b")
		_tree(x,-31.,1.2+.42*sin(i*5.))
	for x in [-11.,4.6,16.]:
		var z:float = -17.-absf(x)*.49
		_part(1,Vector3(x,-.13,z),Vector3(2.75,.84,1.14),"d06549")
		_box(x,.18,z,2.5,.17,1.04,"fff1c2")
		_box(x,.97,z,.08,2.35,.08,"98573e")
		for i in 14:
			var w := 1.48-i*.1
			_box(x-w*.5-.06,.45+i*.12,z,w,.132,.06,"ffb649" if x>0 else "fff0d6")

func _fence() -> void:
	for i in range(-13,14):
		_box(i*1.68,.42,-4.64,.14,.99,.16,"fdf1ca")
		_part(1,Vector3(i*1.68,.95,-4.64),Vector3.ONE*.22,"feb151")
	_box(0,.75,-4.64,44,.12,.18,"fff3d6")
	_box(0,.36,-4.64,44,.1,.14,"e6c29b")

func _weather(offset:=Vector3.ZERO) -> void:
	petals.transform_format = MultiMesh.TRANSFORM_3D
	var particle := SphereMesh.new()
	particle.radial_segments = 8
	particle.rings = 4
	petals.mesh = particle
	petals.instance_count = [34,34,165,94][weather]
	var petal := MultiMeshInstance3D.new()
	petal.multimesh = petals
	petal.position = offset
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(["ffbbcf","ffed80","fd8338","ffffff"][time_of_year])
	if weather!=0:
		var key:DirectionalLight3D = get_node("Key")
		key.shadow_opacity = .28
		key.light_energy *= .87
		if weather>=2:
			mat.albedo_color = Color("fffafa") if weather==3 else Color("c6eaff9c")
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	petal.material_override = mat
	petal.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(petal)

func _ground() -> void:
	pass

func _furniture() -> void:
	pass

func _bloom(x:float,z:float,s:float,pink:bool) -> void:
	_box(x,2.*s,z,.41*s,4.*s,.46*s,"915736")
	for i in 9:
		var t := i*2.4
		var h := 5.43-.175*i
		var pos := Vector3(x+sin(t)*s*1.26,h*s,z+cos(t)*s)
		var col:String = (["ffbcc7","ff9da9","ec7c94"] if pink else ["bedf72","86c664","52a672"])[i/3]
		if time_of_year==1: col = ["a2d55c","72bd5f","429565"][i/3]
		if time_of_year==2: col = ["ffc844","ff9137","dd5022"][i/3]
		if time_of_year==3:
			col = "559182"
			_part(1,pos+Vector3.UP*.78*s,Vector3(2.97,1.64,2.58)*s,"f5fbff")
		_part(1,pos,Vector3(2.93,2.71,2.56)*s,col)
	for side in [-1.,1.]:
		_part(0,Vector3(x+side*.53*s,3.*s,z),Vector3(.26,2.,.28)*s,"9b6342",side*.62)

func breeze(t:float) -> void:
	water.set_shader_parameter("drift",t)
	sky_paint.set_shader_parameter("drift",t)
	for i in petals.instance_count:
		if weather>=2:
			# Keep the shower behind the awning so drops never cross a face.
			var rain := weather==2
			var pos := Vector3(fposmod(i*4.27+t*.35,14.)-7.,6.-fposmod(i*3.78+t*(7. if rain else .83),6.),-2.6-fmod(i*4.79,4.1))
			var size := Vector3(.017,.21,.017) if rain else Vector3.ONE*.074
			petals.set_instance_transform(i,Transform3D(Basis(Vector3.BACK,.07).scaled_local(size),pos))
			continue
		var x := fposmod(i*4.27+t*.43,13.)-6.5+.36*sin(2.*t+i)
		var y := 6.-fposmod(i*3.78+t*.68,6.)
		var z := -4.2+fmod(i*4.79,6.1)
		var spin := Basis.from_euler(Vector3(t*2.1+i,0.,t+i)).scaled_local(Vector3(.112,.035,.082))
		petals.set_instance_transform(i,Transform3D(spin,Vector3(x,y,z)))
