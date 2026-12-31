extends "res://scripts/morning/gifts/stall.gd"
var samples:Array[Node3D] = []

func setup(face:Font) -> void:
	make(face)
	for i in 3:
		var display := gift(i)
		samples.append(display)
		add_child(display)

func advance(s,dt:float) -> void:
	var counter = s.t.counter
	counter.age += dt
	var a:float = counter.age
	var sending:bool = counter.mode=="post"
	var mail := smoothstep(0.,1.85,a) if sending else 0.
	var send := sin(mail*PI) if sending else 0.
	var held := Vector3.ZERO
	for i in 2:
		var actor = s.actors[i]
		var side := i*2.-1.
		var p := Vector3(side*1.21,0.,.6)
		var arm := "L" if i==0 else "R"
		s._foot(i,p,-side*.26+send*.47,0.,0.)
		var reach := Vector3(side*.31,1.19+.055*sin(s.age*2.),1.14)
		s.hands._reach(actor,"Arm"+arm,"Grip"+arm,reach,0. if sending else 1.)
		held += actor.bear.anchor("Grip"+arm).origin*.5
		if i==1:
			s.hands._reach(actor,"ArmL","GripL",Vector3(2.15,1.72,1.16),send)
	for i in 3:
		var sample := samples[i]
		sample.visible = i==counter.kind and not sending
		if sample.visible:
			sample.position = held+Vector3(0.,.26,.18)
			sample.rotation = Vector3(.04,.17+.37*sin(s.age*1.71),.065*sin(s.age*3.2))
			sample.scale = Vector3.ONE*(1.+.13*sin(PI*smoothstep(0.,.62,a)))
	post(mail,counter.view)
	var pan := 1.-smoothstep(0.,2.25,s.t.elapsed)
	s._look(Vector3(1.2+pan*.8,3.8+pan*.39,10.6+pan-1.15*send),Vector3(1.1*send,2.,0.))
