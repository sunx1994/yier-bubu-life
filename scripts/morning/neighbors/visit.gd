extends "res://scripts/morning/park/visit.gd"
const Book = preload("res://scripts/morning/neighbors/book.gd")
const Resident = preload("res://scripts/morning/neighbors/resident.gd")
const Square = preload("res://scripts/morning/neighbors/market.gd")
const Bar = preload("res://scripts/morning/neighbors/bar.gd")
const STOPS := ["neighbors_rabbit","neighbors_cat","neighbors_dog"]
const OVERVIEW := -1
const GROUP := 3
var town := Square.new()
var people:Array[Resident] = []
var book:Book
var pair := true
var selected := OVERVIEW
var asking := false
var journal := false
var elapsed := 0.
var exchange := 0.
var wave := 0.
var pan := 0.
var target_pan := 0.
var focus := Vector3.ZERO
var distance := 0.
var token:Node3D
var thanks := 0.
var notice := ""
var chime := Node3D.new()
var bunch := Node3D.new()

func build(l,together:bool) -> void:
	pair = together
	book = Book.new(l)
	setup(l,town,town)
	photo_kind = "neighbors"
	actors[1].visible = pair
	contacts[1].visible = pair
	for i in 3:
		var n := Resident.new()
		people.append(n)
		town.add_child(n)
		n.shadow = RideStage.contact(Vector2(1.65,.93))
		town.add_child(n.shadow)
		n.build(i,book.period)
	town.add_child(chime)
	town.add_child(bunch)
	people[0].bell(chime)
	people[0].bouquet(bunch)
	select(OVERVIEW)
	refresh(0.)

func key(code:Key) -> String:
	match code:
		KEY_1,KEY_2,KEY_3: return STOPS[code-KEY_1]
		KEY_4: return "neighbors_group"
		KEY_J: return "neighbors_book"
		KEY_H: return "neighbors_help"
		KEY_E,KEY_SPACE,KEY_ENTER: return "neighbors_yes" if asking else "neighbors_talk"
		KEY_F: return "neighbors_other"
	return ""

func say(text:String) -> void:
	notice = text
	speech = 2.55

func select(i:int) -> void:
	if token:
		token.free()
		token = null
	thanks = 0.
	if i>=0 and i<3 and book.has_gift(i):
		token = Node3D.new()
		town.add_child(token)
		people[i].token(token,book.entry(i).taste)
	selected = i
	asking = false
	journal = false
	target_pan = 0.
	elapsed = 0.
	exchange = 0.
	wave = 0.
	speech = 0.
	if i==GROUP: line = "麦吉：往中间靠一靠，喊「面包」！"
	elif i==OVERVIEW: line = "布布：那边的花车真漂亮，过去打个招呼吧。" if pair else "今天的松果集市真热闹，去认识一下街坊吧。"
	else: line = Book.NAMES[i]+"："+book.greeting(i)

func command(id:String) -> void:
	if id=="neighbors_book":
		journal = not journal
		return
	if id in STOPS: select(STOPS.find(id))
	elif id=="neighbors_view": select(OVERVIEW if selected!=OVERVIEW else 0)
	elif id=="neighbors_group" and book.step==4: select(GROUP)
	elif journal or exchange>0.: return
	elif selected==OVERVIEW and id=="neighbors_talk": select(Book.WHO[book.step] if book.step<4 else GROUP)
	elif selected>=0 and selected<3:
		var who:String = Book.NAMES[selected]+"："
		if id=="neighbors_talk" and token and book.has_gift(selected):
			line = who+"这份%s是特意给你留的。明天也要来呀！"%Book.GIFTS[selected][book.entry(selected).taste]
			thanks = 2.9
			book.save_visit(selected)
		elif id=="neighbors_talk" and not asking:
			asking = true
			line = who+Book.ASK[selected]
		elif asking and id in ["neighbors_yes","neighbors_other"]:
			var choice := int(id=="neighbors_other")
			book.save_visit(selected,choice)
			asking = false
			line = who+Book.ANSWER[selected][choice]
			wave = 1.25
		elif id=="neighbors_help" and not asking and book.can_help(selected):
			if token:
				token.free()
				token = null
			thanks = 0.
			line = who+book.help(selected)
			if book.step==1: wave = 1.15
			else: exchange = 1.32
		else: return
		speech = 0.

func controls(c) -> void:
	Bar.draw(c,self)

func _resident(i:int,dt:float) -> void:
	var n := people[i]
	var x:float = Square.SHOPS[i]
	# Unoccupied residents stop for a task at each end of their little route.
	var time := age*(.71+i*.085)+i*2.13+book.period*1.57
	var path := clampf(sin(time)*1.47,-1.,1.)
	var direction := signf(cos(time))
	var busy := absf(path)>.986
	var goal := Vector3(x+path*(1.13 if book.period!=1 else 1.72),0,-.534+.31*cos(time))
	if i==1: goal.x += .49
	var yaw := -path*.46 if busy else direction*1.02
	# At each stop the florist turns to the planter, the courier to the
	# letter slot, and the baker to the tray. Lunch faces the square.
	if busy and book.period!=1:
		yaw = path*1.71
		if i==1: yaw = 2.46 if path>0. else -.48
	var look := 0.
	var hello := 0.
	if selected==i:
		goal = Vector3(x+.32,0,1.26)
		yaw = -.512
		look = 1.
		hello = maxf(sin(PI*clampf((elapsed-.47)/1.17,0.,1.)),sin(PI*wave/1.25))
	elif selected==GROUP:
		goal = Vector3((i-1)*(4.24 if pair else 3.17)+(1. if i==1 and not pair else 0.),0,1.19)
		yaw = (1-i)*.172+pan*.56
		look = 1.
	n.animate(age,dt,goal,yaw,look,hello,selected==GROUP)
	if selected!=GROUP and selected!=i and busy:
		n.work.rotation.z = .36*sin(age*5.) if i==0 else .08*cos(age*6.)
		n.arms[0].rotation.x -= .43*sin(age*5.)+.21
	if selected==i and (exchange>0. or token):
		n.arms[0].rotation = Vector3(-1.26,0,-.76)

func _bear(i:int,dt:float) -> void:
	var a := actors[i]
	var b := a.bear
	var x := (2*i-1)*1.12 if pair else 0.
	var goal := Vector3(x,0,3.24)
	var yaw := -.091*x
	var chat := selected>=0 and selected<3
	if chat:
		goal = Vector3(Square.SHOPS[selected]-1.93-(1-i)*2.211*int(pair),0,1.836)
		yaw = .56 if i==int(pair) else .379
	elif selected==GROUP:
		goal = Vector3((2*i-1)*2.11 if pair else -1.14,0,1.565)
		yaw = pan*.59-x*.068
	# Pass in front of the stall owners when walking between shops.
	if chat:
		var transit := smoothstep(.25,2.,absf(goal.x-a.position.x))
		goal.z += 1.43*transit
	var vx := goal.x-a.position.x
	if dt==0.: a.position = goal
	var speed := clampf(goal.distance_to(a.position)*.91,0.,1.)
	a.position = a.position.move_toward(goal,dt*7.)
	if speed>.13: yaw = lerpf(yaw,signf(vx)*1.29,speed)
	a.rotation.y = lerp_angle(a.rotation.y,yaw,1.-exp(-dt*8.))
	for joint in ["ArmL","ArmR"]:
		b.rig.set_bone_pose_scale(b.rig.find_bone(joint),Vector3.ONE)
	a.set_walk_pose(age*13.+i*.43,speed)
	b.turn_joint("Head",(12.+sin(age*2.+i)*6.)*(1.-speed) if chat else rad_to_deg(pan)*.38)
	b.rotate_joint("Spine",Vector3(sin(age*2.8+i)*1.77,0,sin(age*3.+i)*1.71))
	if selected==GROUP:
		b.rotate_joint("ArmR" if i==0 else "ArmL",Vector3(-65.,0.,(i*2-1)*(61.+18.*sin(age*6.+i))))
	elif i==int(pair) and (book.step in [2,3] or exchange>0.):
		hands._reach(a,"ArmL","GripL",a.position+Vector3(.819,.996,.53),1.)
	elif i==0 and thanks>0.:
		hands._reach(a,"ArmL","GripL",a.position+Vector3(.719,.989,.59),1.)
	elif chat and (wave>0. or elapsed<1.6):
		var reach := sin(PI*clampf(wave/1.25 if wave>0. else (elapsed-.49)/1.11,0.,1.))
		b.rotate_joint("ArmL",Vector3(-71.*reach,0.,(46.+sin(age*13.)*22.)*reach))
	contacts[i].position = a.position+Vector3.UP*.011

func _gifts() -> void:
	var paw:Vector3 = actors[int(pair)].bear.anchor("GripL").origin+Vector3(.124,.036,.183)
	var hook := Vector3(Square.SHOPS[0]-.94,3.036,-1.765)
	var t := 1.-exchange/1.32
	var receiving := smoothstep(.02,.73,t)
	var giving := smoothstep(.52,1.,t)
	var bounce := Vector3.UP*.481
	var hand:Vector3 = people[clampi(selected,0,2)].work.global_position
	if token:
		var f := smoothstep(0.,.91,2.9-thanks) if thanks>0. else 0.
		var dest:Vector3 = actors[0].bear.anchor("GripL").origin+Vector3(.043,.062,.175)
		token.position = hand.lerp(dest,f)+Vector3.UP*.52*sin(f*PI)
		token.rotation.z = -.148+.061*sin(age*4.)
	chime.visible = book.step>=2
	chime.position = hook
	chime.rotation.z = .158*sin(age*4.)
	if book.step==2: chime.position = hand.lerp(paw,receiving)+bounce*sin(receiving*PI)
	elif book.step==3 and exchange>0.: chime.position = paw.lerp(hook,receiving)+bounce*sin(receiving*PI)
	bunch.visible = book.step>=3
	bunch.rotation.z = .263+.041*sin(age*3.)
	var vase := Vector3(Square.SHOPS[2]-1.52,1.825,-2.118)
	if book.step==3: bunch.position = hand.lerp(paw,giving)+bounce*sin(giving*PI)
	elif book.step==4: bunch.position = paw.lerp(vase,receiving)+bounce*sin(receiving*PI)

func refresh(dt:float) -> void:
	age += dt
	if thanks>0.:
		thanks = maxf(0.,thanks-dt)
		if thanks<=0. and token:
			token.free()
			token = null
	elapsed += dt
	exchange = maxf(0.,exchange-dt)
	wave = maxf(0.,wave-dt)
	speech -= dt
	flash = maxf(0.,flash-dt)
	town.breeze(age)
	for i in 3: _resident(i,dt)
	for i in (2 if pair else 1): _bear(i,dt)
	_gifts()
	var overview := selected==OVERVIEW
	var group := selected==GROUP
	var goal := Vector3(0,1.715,.19 if overview else 1.39)
	var radius := 15.88 if overview else (10.11 if pair else 8.89)
	if not overview and not group:
		goal.x = Square.SHOPS[selected]-(1.91 if pair else .876)
		radius = 7.44 if pair else 6.78
	var weight := 1. if dt==0. else 1.-exp(-dt*4.65)
	focus = focus.lerp(goal,weight)
	distance = lerpf(distance,radius+absf(goal.x-focus.x)*.82,weight)
	pan = lerpf(pan,target_pan,weight)
	camera.look_at_from_position(focus+Vector3(sin(pan)*distance,1.96+maxf(0.,distance-8.)*.58,cos(pan)*distance),focus)
