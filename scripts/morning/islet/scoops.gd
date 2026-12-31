extends "res://scripts/morning/transit/kit.gd"
const FLAVORS := ["fa8c9c","ffbc35","77dfbd"]
var flavors:Array[Node3D] = []
var treats:Array[Node3D] = []

func make() -> void:
	for i in 2:
		var handle := Node3D.new()
		add_child(handle)
		treats.append(handle)
		var cone := CylinderMesh.new()
		cone.top_radius = .205
		cone.bottom_radius = .03
		cone.height = .52
		var node := surface(cone,Vector3.ZERO,"db903f")
		node.reparent(handle,false)
		for j in 4:
			var ring := TorusMesh.new()
			ring.outer_radius = .221-j*.037
			ring.inner_radius = ring.outer_radius-.036
			surface(ring,Vector3(0,.249-j*.105,0),"ffcc7e").reparent(handle,false)
		for k in 3:
			var scoop := Node3D.new()
			handle.add_child(scoop)
			flavors.append(scoop)
			for j in 8:
				var puff := surface(SphereMesh.new(),Vector3(.196*cos(j*PI/4.),.321,.196*sin(j*PI/4.)),FLAVORS[k])
				puff.scale = Vector3.ONE*.142
				puff.reparent(scoop,false)
			var ball := surface(SphereMesh.new(),Vector3(0,.41,0),FLAVORS[k])
			ball.scale = Vector3.ONE*.51
			ball.reparent(scoop,false)
			for j in 12:
				var offset := Vector3(sin(j*2.7)*.218,.46+.09*cos(.64*j),cos(j*2.7)*.216)
				var chip := surface(BoxMesh.new(),offset,["fff0ce","904238","fff6eb"][j%3])
				chip.scale = Vector3(.074,.026,.036)
				chip.rotation.z = j*1.75
				chip.reparent(scoop,false)
			var cherry := surface(SphereMesh.new(),Vector3(.04,.68,.03),"d4283d")
			cherry.scale = Vector3.ONE*.142
			cherry.reparent(scoop,false)
			rod(Vector3(.04,.68,.03),Vector3(.092,.8,.03),.014,"518756").reparent(scoop,false)

func serve(i:int,kind:int,at:Vector3,tilt:float) -> void:
	for j in 3: flavors[3*i+j].visible = j==kind
	treats[i].position = at
	treats[i].rotation.z = tilt
