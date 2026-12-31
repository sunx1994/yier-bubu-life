extends "res://scripts/morning/transit/kit.gd"
const Trip = preload("res://scripts/morning/motor/trip.gd")
const GOLD := "ffbe36"
func make(font:Font) -> void:
	lettering = font
	var gravel := SurfaceTool.new()
	gravel.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(-16,97):
		for v in [0,1,2,1,3,2]:
			var p := Trip.point(i+(v>>1),-6.4 if v%2==0 else 6.4)
			gravel.set_normal(Vector3.UP)
			gravel.add_vertex(p)
		for side in [-1.,1.]:
			var yaw := Trip.bearing(i)
			var basis := Basis(Vector3.UP,yaw)
			for stripe in [0.,5.86]:
				if stripe==0 and (i%6>2 or side<0): continue
				batches[0].append([Transform3D(basis.scaled_local(Vector3(.13,.018,1.36)),Trip.point(i,side*stripe)+Vector3.UP*.012),Color("ffe0a4")])
			if i%4!=0: continue
			var edge := Trip.point(i,side*6.46)
			_box(edge.x,.54,edge.z,.19,1.08,.19,"805444")
			_part(1,edge+Vector3.UP*1.15,Vector3.ONE*.46,"ffe385")
			if side>0:
				var x := Trip.bend(i)-10.-sin(i)
				_box(x,1.22,i,.52,2.44,.52,"986754")
				for n in 3: _part(1,Vector3(x,2.6+n*1.1,i),Vector3(3.87-n,3.27,3.87-n),["24665c","46814c","80b452"][n])
			for j in 6:
				var q := Trip.point(i+.57*j,side*(7.4+sin(i+j)*.49))
				_part(1,q,Vector3(1.4,1.25,1.38),"70a45a")
				_part(1,q+Vector3.UP*.52,Vector3.ONE*.51,"f7b34c" if j%2 else "ff957e")
	var strip := surface(gravel.commit(),Vector3.ZERO,"887979")
	strip.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED
	_box(0,-.32,42.,130.,.49,129.,"97bb67")
	_box(31.,-.071,42.,42.,.024,129.,"69babc")
	for side in [-1.,1.]:
		_box(Trip.point(82,Trip.BAY).x+side*2.26,.03,82,.17,.03,7.58,GOLD)
		_box(Trip.point(82,Trip.BAY).x,.03,82+side*3.71,4.62,.03,.17,GOLD)
		_box(Trip.bend(91.)+side*6.,3.,91.,.47,6.,.47,"734732")
	pad(Trip.bend(91.),6.,91.,12.6,1.68,.4,.16,"286259")
	label("星 松 营 地",Trip.bend(91.),6.,90.73,.98,"ffebbb",PI)
	_batch()
