extends "res://scripts/morning/transit/kit.gd"
const Line = preload("res://scripts/transit.gd")
const DARK := "254c58"
var handles:Array[Node3D] = []
var lamps:Array[MeshInstance3D] = []
var destination:Label3D
var warm:StandardMaterial3D

func assemble(rail:bool,font:Font) -> void:
	lettering = font
	var seam := "228889" if rail else "c96634"
	var pillow := "54bebe" if rail else "ff9b51"
	var bar := "e9ad40" if rail else "39a092"
	var trim := "c6d9dc" if rail else "ffe6af"
	# Full-height glazing on either side of the rear bench.
	_box(0,-.086,1.,29,.15,6.24,"7d9494" if rail else "bb8765")
	for j in 18: _box(0,-.006,-1.96+j*.35,29,.02,.025,"92a6a4" if rail else "dbad86")
	_box(0,4.99,.48,29,.2,4.76,"fff1cf")
	_box(0,.78,-1.654,29,1.56,.39,trim)
	_box(0,4.52,-1.654,29,.94,.39,trim)
	for i in range(-2,3):
		var x:float = i*6.65
		for side in [-1.,1.]:
			pad(x+side*3.174,2.8,-1.625,.312,2.86,.43,.146,DARK)
			pad(x+side*3.296,2.81,-1.508,.247,2.9,.4,.11,trim)
			pad(x+side*2.774,1.12,-.13,.275,.23,1.56,.105,bar)
			rod(Vector3(x+side*2.78,.08,.578),Vector3(x+side*2.78,4.91,.578),.064,bar)
			for h in [1.31,4.53]:
				rod(Vector3(x+side*2.78,h-.066,.578),Vector3(x+side*2.78,h+.066,.578),.085,DARK)
			var p:float = x+side*1.214
			pad(p,1.364,-.816,2.39,1.481,.44,.202,seam)
			pad(p,1.428,-.711,2.264,1.32,.42,.202,pillow)
			pad(p,.622,.029,2.401,.31,1.618,.15,pillow)
			pad(p,.823,-.692,2.25,.169,.593,.084,seam)
			paw(p,1.634,-.484,.64,"fff1d3")
			pad(p,.27,-.087,1.85,.54,1.2,.12,DARK)
		pad(x,1.49,-1.51,6.16,.224,.45,.091,DARK)
		pad(x,4.05,-1.51,6.16,.207,.45,.091,DARK)
		pad(x,.44,.044,5.09,.211,1.67,.093,seam)
	rod(Vector3(-13.,4.64,-.02),Vector3(13.,4.64,-.02),.064,bar)
	for i in range(-6,7):
		if absi(i)<2: continue
		var hook := Node3D.new()
		add_child(hook)
		hook.position = Vector3(i*1.169,4.64,-.01)
		handles.append(hook)
		var strap := BoxMesh.new()
		strap.size = Vector3(.093,.456,.09)
		var belt := surface(strap,Vector3.ZERO,DARK)
		belt.reparent(hook,false)
		belt.position.y = -.218
		var loop := TorusMesh.new()
		loop.inner_radius = .182
		loop.outer_radius = .246
		var grip := surface(loop,Vector3.ZERO,bar if rail else "ffb134")
		grip.reparent(hook,false)
		grip.rotation.x = PI*.5
		grip.position.y = -.636
	pad(0,4.369,-1.383,3.82,.56,.225,.108,DARK)
	destination = label("",0,4.368,-1.24,.341,"fff29d")
	for i in 6:
		lamps.append(surface(SphereMesh.new(),Vector3(2.017+.182*i,4.36,-1.27),DARK))
		lamps[i].scale = Vector3.ONE*.124
	warm = StandardMaterial3D.new()
	warm.albedo_color = Color("ffce66")
	warm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for i in [-1.,1.]:
		pad(i*3.441,4.813,.72,6.46,.127,.34,.061,"fff8d5")
		pad(i*4.028,2.273,-1.42,1.42,4.42,.19,.08,trim)
		pad(i*4.028,2.886,-1.263,1.01,1.492,.126,.061,"268899" if rail else "ec8956")
		paw(i*4.028,3.026,-1.193,1.039,"fff1b8")
		label("松果里",i*4.028,2.48,-1.167,.249,"fff7da")
	_batch()

func swing(time:float,progress:float,index:int) -> void:
	var amp := sin(PI*progress)
	for i in handles.size(): handles[i].rotation.z = amp*.201*sin(time*3.3+.135*i)
	destination.text = ("到站   " if progress>=1. else "下一站   ")+Line.STOPS[index]
	for i in lamps.size(): lamps[i].material_override = warm if i==index else paint[DARK]
