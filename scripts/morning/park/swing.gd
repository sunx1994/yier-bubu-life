extends "res://scripts/morning/park/visit.gd"
const Grove = preload("res://scripts/morning/park/grove.gd")
const GRAVITY := 9.81 / Grove.LENGTH
const LIMIT := .47
var grove := Grove.new()
var angle := 0.
var velocity := 0.
var braking := false
var cooldown := 0.
var hold := false
var grip := 0.
var wide := true
var lens := 1.
var pan := -.26
var target_pan := -.26
var pushes := 0
var shadow := RideStage.contact(Vector2(6.,1.9))

func build(l) -> void:
	line = "布布    一二，坐这边！我给你留了位置。"
	setup(l,grove,grove.seat)
	grove.add_child(shadow)
	refresh(0.)

func command(id:String) -> void:
	match id:
		"swing_push":
			if cooldown>0.: return
			braking = false
			cooldown = .48
			# Pump in the current direction, capped by potential energy at the apex.
			var ceiling := sqrt(maxf(0.,2.*GRAVITY*(cos(angle)-cos(LIMIT))))
			var direction := signf(velocity) if absf(velocity)>.035 else (-1. if angle>0. else 1.)
			velocity = direction*minf(ceiling,absf(velocity)+.31)
			pushes += 1
			say(["一二    一、二、三，一起蹬！","布布    再高一点，就能看到小船啦！","一二    这次我们蹬得好齐呀。"][mini(2,pushes-1)])
		"swing_stop":
			braking = true
			say("布布    不着急，我们就这样坐一会儿。")
		"swing_hand":
			hold = not hold
			say("布布    你看，牵着手也能荡得一样高。" if hold else "一二    换我来蹬，你歇一会儿。")
		"swing_view": wide = not wide

func refresh(dt:float) -> void:
	age += dt
	speech = maxf(0.,speech-dt)
	flash = maxf(0.,flash-dt)
	cooldown = maxf(0.,cooldown-dt)
	grip = move_toward(grip,1. if hold else 0.,dt*1.65)
	var steps := maxi(1,ceili(dt*120.))
	var h := dt/steps
	for i in steps:
		velocity -= h*((7.9 if braking else GRAVITY)*sin(angle)+(5.22 if braking else .17)*velocity)
		angle += h*velocity
	if absf(angle)+absf(velocity)<.002:
		angle = 0.
		velocity = 0.
	grove.hinge.rotation.x = -angle
	shadow.position = Vector3(0,.032,grove.seat.global_position.z)
	grove.breeze(age)
	for i in 2: _pose(i)
	var blend := 1.-exp(-dt*4.)
	lens = lerpf(lens,1. if wide else 0.,blend)
	pan = lerpf(pan,target_pan,blend)
	var focus := Vector3(0,2.18+.53*lens,0)+grove.seat.global_position.z*Vector3.BACK*.74
	var radius := 6.95+3.22*lens
	camera.look_at_from_position(focus+Vector3(sin(pan)*radius,1.04+.57*lens,cos(pan)*radius),focus)

func _pose(i:int) -> void:
	var a := actors[i]
	var b := a.bear
	var side := -1. if i==0 else 1.
	var inner := "L" if i==0 else "R"
	var reach := smoothstep(0.,1.,grip)
	var beat := age*2.76+i*.48
	a.position = Vector3(side*(1.17-.115*reach),-.206,.088)
	b.rotate_joint("Spine",Vector3(1.+angle*32.+sin(beat),0,0))
	b.turn_joint("Head",-side*(10.+7.*sin(age*1.55)+reach*12.))
	var head := b.rig.find_bone("Head")
	b.rig.set_bone_pose_rotation(head,b.rig.get_bone_pose_rotation(head)*Quaternion(Vector3.RIGHT,angle*.36+.033*sin(beat)))
	for leg in ["L","R"]:
		var kick := 5.*sin(beat)*(1. if leg=="L" else -1.)+velocity*19.
		b.bend_leg(leg,92.+kick*.52,37.-kick)
		var joint:String = "Arm"+leg
		b.rig.set_bone_pose_scale(b.rig.find_bone(joint),Vector3.ONE)
		b.rotate_joint(joint,Vector3(-22.+angle*16.,0,0))
	if reach>0.:
		var target := grove.seat.to_global(Vector3(side*Duet.PAD,.72+.023*sin(age*3.),.36))
		hands._reach(a,"Arm"+inner,"Grip"+inner,target,reach)

func controls(c) -> void:
	c.draw_texture_rect(get_texture(),c.SCREEN,false)
	c.box(Rect2(26,20,252,53),26,Color("163e42f2"),c.CREAM,2,3)
	c.icon("heart",Vector2(58,46),.83)
	c.text_at("滨河公园  ·  双人秋千",Vector2(166,46),19,c.CREAM)
	if c.has_method("enter_swim"): c.cta(Rect2(352,22,190,46),"去游泳","swim_open","",true,18)
	c.cta(Rect2(560,22,162,46),"去划船","lake_open","L",true,18)
	c.cta(Rect2(737,22,187,46),"去玩风筝","meadow_open","T",true,18)
	c.cta(Rect2(939,22,137,46),"近景" if wide else "远景","swing_view","V",true,18)
	c.cta(Rect2(1090,22,162,46),"回街上","swing_back","K",true,18)
	c.paper(Rect2(25,604,980,89),28)
	c.flat.portrait(c,false,Vector2(74,649),28)
	c.flat.portrait(c,true,Vector2(123,649),28)
	var words := line if speech>0. else ("牵着手，一起吹风" if hold else "听，风吹过树梢了。")
	c.text_at(words,Vector2(171,633),19,c.INK,0,true)
	c.text_at("拖动换角度  ·  顺势再蹬一下，越荡越高",Vector2(171,664),16,c.TEAL,0)
	c.cta(Rect2(525,621,145,51),"松手" if hold else "牵手","swing_hand","H",not hold,18)
	c.cta(Rect2(682,621,145,51),"合影","swing_photo","C",true,18)
	c.cta(Rect2(839,621,148,51),"慢下来","swing_stop","S",true,18)
	c.cta(Rect2(1021,604,233,88),"再蹬一下" if pushes>0 and not braking else "一起荡","swing_push","E",false,23)
	if flash>0.: c.draw_rect(c.SCREEN,Color(1.,.98,.91,flash*2.2))
