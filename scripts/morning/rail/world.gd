extends "res://scripts/morning/park/bank.gd"
const Station = preload("res://scripts/morning/rail/station.gd")
const Scenery = preload("res://scripts/morning/rail/scenery.gd")
const Coach = preload("res://scripts/morning/rail/coach.gd")
const Liner = preload("res://scripts/morning/rail/liner.gd")
var hall := Station.new()
var track := Station.new()
var train := Liner.new()
var coast := Scenery.new()
var city := Scenery.new()
var pier := Scenery.new()
var coach := Coach.new()
var bag := Coach.suitcase()
var font: Font
var departure: int
var sea: MeshInstance3D

func _landscape(river:MeshInstance3D) -> void:
	sea = river
	sea.position.y = -.97
	for node in [hall,track,train,coast,city,pier,coach,bag]: add_child(node)
	hall.hall(font,departure)
	track.platform(font)
	train.make(font)
	coast.sea()
	city.land()
	pier.quay(font)
	coach.make(font)

func set_scene(t,time:float) -> void:
	# A hotel checkpoint can load at night. The morning beach and homebound
	# train must not inherit the original late-train lighting.
	if evening and t.stay.booked and t.stay.mode in ["dawn","morning","out"]:
		evening = false
		for paint in [water,sky_paint]: paint.set_shader_parameter("dusk",0.)
		var env:Environment = get_child(0).env
		env.ambient_light_color = Color("f6ebea")
		env.ambient_light_energy = .27
		env.fog_light_color = Color("d2eafa")
		var rim:DirectionalLight3D = get_node("Rim")
		rim.light_color = Color("fff3e6")
		rim.light_energy = .08
		var key:DirectionalLight3D = get_node("Key")
		key.look_at_from_position(Vector3(-4.4,5.2,4.6),Vector3(0,1.2,0))
	water.set_shader_parameter("drift",time)
	sky_paint.set_shader_parameter("drift",time)
	hall.visible = t.phase in ["hall","review","gate","check"]
	coach.visible = t.seated()
	track.visible = t.phase in ["approach","ready","board","exit","return"]
	train.visible = track.visible
	pier.visible = t.phase=="shore"
	var p:float = t.progress()
	var d:float = 176.*p*p*(3.-2.*p)
	city.visible = not hall.visible and p<.59
	coast.visible = p>.41
	# Keep the water beyond the ballast and the saloon floor.
	sea.visible = coast.visible
	sea.position.z = -96. if track.visible else -92.
	if city.visible:
		city.position.x = -d
		city.position.z = -8. if track.visible else 0.
		city.rotor.rotation.z = time*1.86
	if coast.visible:
		coast.position.x = 70.-d*.49 if coach.visible else 0.
		coast.drift(time)
	if track.visible:
		var e:float = t.elapsed
		var exit_train:bool = t.phase=="exit"
		var opening := 1.
		var distance := 0.
		if t.phase=="approach":
			distance = 36.*pow(1.-minf(1.,e/3.51),2.)
			opening = smoothstep(3.61,4.55,e)
		elif t.phase=="board": opening = 1.-smoothstep(3.34,4.12,e)
		elif exit_train: opening = smoothstep(0.,.88,e)
		elif t.phase=="return":
			distance = -3.7*e*e
			opening = 0.
		train.move_car(distance,opening,exit_train)
		if t.phase=="return": train.signboard.text = "G208   松果"
		for sign_label in track.signs: sign_label.text = "晴海站" if p==1. else "松果站"
	if hall.visible: hall.gate(smoothstep(.0,.42,t.elapsed) if t.phase=="check" else 0.)
