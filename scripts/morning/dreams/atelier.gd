extends "res://scripts/morning/park/visit.gd"
const Kit = preload("res://scripts/morning/villa/model.gd")
const Light = preload("res://scripts/morning/villa/visit.gd").Garden
const S = preload("res://scripts/morning/dreams/studio.gd")
const MILK := "fff3d7"
const OAK := "bc794f"
const TEAL := "348a82"
const RED := "dd5345"
const SUN := "ffb532"
const PAINT := ["ec7969","338DA2","544f8a"]
var desk := Kit.new()
var rack := Kit.new()
var page:Kit
var pencil := Kit.new()
var sparkles := []
var stamp := ""
var half_height := 0.
var s:S
var font:Font

func build(c,event) -> void:
	s = event
	font = c.face
	var room := Light.new()
	setup(c.life,room,room)
	camera.fov = 31.
	for k in [desk,rack,pencil]: add_child(k)
	desk.lettering = font
	rack.lettering = font
	room_set(c.life.minutes>=990)
	desk._batch()
	rack._batch()
	refresh(0.)

func room_set(late:bool) -> void:
	desk.pad(0,2,-3.55,17,10,.35,.1,"ffe3ba")
	desk.pad(0,-.08,0,18,.16,12,.04,OAK)
	for i in 20: desk.pad(i*.69-6.5,1,-3.28,.67,2.02,.12,.024,"91c3aa")
	desk.pad(0,2,-3.17,15,.13,.21,.04,TEAL)
	desk.pad(0,2.91,-3.1,5.87,3.96,.31,.09,OAK)
	desk.pad(0,2.9,-2.93,5.62,3.67,.15,.06,"515887" if late else "85cde2")
	for j in 9:
		desk.oval(-2.5+j*.62,1.42+sin(j*2.)*.24,-2.83,.89,1.89,.15,"68aa7d" if j%2 else "a2c672")
		for i in 2: desk.oval(-2.13+3.41*i+.18*sin(j),3.61+cos(j)*.12,-2.8,.89,.36,.05,MILK)
	for i in 3: desk.pad((i-1)*1.38,2.9,-2.71,.1,3.8,.12,.03,MILK)
	desk.pad(0,3.37,-2.72,5.7,.1,.15,.03,MILK)
	desk.pad(0,1.19,-2.64,6.2,.18,.84,.06,OAK)
	for sign in [-1,1]:
		for i in 5:
			desk.pad(sign*(2.51+i*.216),3,-2.55,.265,4.28,.28,.11,"e99862" if i%2 else "ffba7d")
		for j in 3:
			var h := 1.25+j*1.16
			desk.pad(4.35*sign,h,-2.22,2.41,.14,.85,.06,OAK)
			for i in 8:
				var height := .52+.22*sin(i*4+j)
				desk.pad(sign*(3.6+i*.219),h+.07+.5*height,-2.19,.193,height,.59,.029,[TEAL,SUN,RED,MILK,"66a7bb"][(j+i)%5])
				desk.pad(sign*(3.6+i*.219),h+.18,-1.885,.19,.045,.018,.005,MILK)
		for i in 2:
			var u:float = sign*(2.63+i*.87)
			desk.rod(Vector3(u,3.93,-.84),Vector3(u,6,-.84),.021,OAK)
			desk.oval(u,3.8,-.84,.47,.35,.47,TEAL if i else RED)
			desk.oval(u,3.69,-.84,.31,.23,.31,"fff2a7")
	desk.pad(0,.664,1.25,8.48,.22,1.85,.093,"e99f64")
	for i in 6: desk.pad(0,.781,.531+i*.299,8.44,.054,.292,.024,"f4bb81" if i%2 else "f5bd86")
	desk.pad(0,.84,1.25,4.7,.052,1.42,.03,"73b3a1")
	for i in 5:
		desk.pad(2.81,.87+i*.117,1.22,.98,.115,.79,.04,[RED,MILK,SUN,MILK,TEAL][i]).rotation.y = .09*sin(i)
	desk.rod(Vector3(-2.82,.8,1.26),Vector3(-2.82,1.32,1.26),.251,TEAL)
	desk.paw(-2.82,1.035,1.51,.41,MILK)
	for i in 7:
		var x := (i-3)*.096
		desk.rod(Vector3(-2.82+x*.43,1.28,1.25),Vector3(-2.82+x,1.79+sin(i)*.116,1.25),.044,[SUN,RED,MILK,"78ba71"][i%4])
	for side in [-1,1]:
		for i in 4:
			desk.pad(side*(1.67+i*.126),.883+i*.014,1.64,.104,.071,.33,.032,[RED,SUN,TEAL,MILK][i])
		rack.pad(side*2.41,2.19,.39,.132,2.84,.144,.04,OAK)
		for i in 3:
			rack.pad(side*(1.78+i*.125),.918+i*.079,1.26,.83,.082,.61,.026,PAINT[i])
	rack.pad(0,3.31,.39,5.22,.22,.24,.06,OAK)
	for i in 17:
		rack.pad((i-8)*.31,3.38,.64,.314,.141,1.,.04,RED if i%2 else MILK).rotation.x = .18
		rack.oval((i-8)*.31,3.25,1.1,.315,.331,.138,RED if i%2 else MILK)
	rack.pad(0,3.33,1.23,2.14,.51,.15,.083,TEAL)
	rack.label("双 熊 印 社",0,3.33,1.316,.29,MILK)
	pencil.rod(Vector3.ZERO,Vector3(0,.83,0),.063,SUN)
	pencil.rod(Vector3(0,.79,0),Vector3(0,.93,0),.068,RED)
	pencil.rod(Vector3(0,-.116,0),Vector3.ZERO,.039,OAK)
	for i in 19:
		sparkles.append(desk.pad(0,0,0,.07,.13,.04,.016,[RED,TEAL,MILK,SUN][i%4]))

func redraw_print() -> void:
	if page: page.free()
	page = Kit.new()
	add_child(page)
	page.lettering = font
	var k := s.theme
	var job := s.role()
	var stall := rack.visible
	var w:float = 1.58 if stall and not s.premium else [1.52,1.34,1.87][job]
	var h:float = 1.03 if stall and not s.premium else [1.17,1.48,1.19][job]
	half_height = (h+.083)*.5
	var hue:String = PAINT[k]
	page.pad(0,0,0,w+.081,h+.083,.116,.051,hue)
	page.pad(0,0,.064,w,h,.048,.02,MILK)
	page.pad(0,.106,.1,w-.14,h-.34,.036,.014,["ffcf94","89dcea","474780"][k])
	if k==0:
		for i in 5: page.bloom((i-2)*.174,.17+sin(i*2.)*.088,.145,.53+cos(i)*.1,RED if i%2 else MILK)
	elif k==1:
		page.oval(.25,.296,.14,.22,.22,.038,SUN)
		for i in 6: page.oval((i-2.5)*.173,-.096+.033*sin(i*3.),.15,.238,.144,.04,TEAL)
		page.pad(-.08,.026,.19,.43,.106,.042,.036,RED)
		page.pad(-.08,.201,.18,.029,.31,.032,.01,OAK)
		for i in 10: page.pad(-.043+i*.009,.32-i*.024,.18,.042+i*.017,.026,.031,.008,MILK)
	else:
		page.oval(.156,.211,.145,.398,.398,.06,SUN)
		page.oval(.226,.271,.191,.337,.337,.045,"474780")
		for i in 6: page.oval(-.43+i*.159,.183+.18*sin(i*1.8),.147,.053,.053,.031,MILK)
	if (job==2 and not stall) or (stall and s.premium):
		for side in [-1,1]:
			page.pad(side*(w*.5-.092),0,.118,.045,h-.1,.028,.009,hue)
		page.pad(0,0,.114,.018,h-.05,.018,.008,"e0c7a3")
	if job==0 and not stall:
		for i in 8: page.oval((i-3.5)*.142,h*.5-.039,.112,.053,.107,.042,OAK)
	page.label(S.THEME[k] if stall else S.COPY[s.copy],0,-h*.5+.152,.137,.186,hue)
	page._batch()

func refresh(dt:float) -> void:
	age += dt
	var result:bool = s.mode=="result"
	var stall:bool = s.mode in ["shop","ledger"] or (result and s.last in ["shop","found"])
	rack.visible = stall
	var pattern := str([s.theme,s.copy,s.role(),stall,s.premium])
	if stamp!=pattern:
		stamp = pattern
		redraw_print()
	var making:bool = s.mode in ["order","practice"]
	var hold:float = smoothstep(0.,.58,s.age) if result else 0.
	page.rotation.x = lerpf(-.99,-.16,maxf(hold,.57*int(stall)))
	page.rotation.y = .066*sin(age*2.)
	# Keep the bottom edge of the rotating cover just above the cutting mat.
	var scale_factor := .89-.07*hold
	page.scale = Vector3.ONE*scale_factor
	var edge := scale_factor*(half_height*cos(page.rotation.x)+.058*absf(sin(page.rotation.x)))
	page.position = Vector3(0,.875+edge+.056*hold,1.36)
	for i in 2:
		var a := actors[i]
		var side := i*2-1
		var active:bool = i==s.who
		a.scale = Vector3.ONE*.77
		a.position = Vector3(side*1.263,.269+.035*sin(age*2.4+i),.193)
		a.rotation.y = -side*(.42 if making else .18)
		a.set_pose("hello" if result and s.age<1.23 else "rest")
		a.bear.rotate_joint("Head",Vector3(13. if making else 3.*sin(age*2.),0.,side*(5.+3.*sin(age*2.+i))))
		for arm in ["L","R"]: a.bear.rig.set_bone_pose_scale(a.bear.rig.find_bone("Arm"+arm),Vector3.ONE)
		if result or stall or (making and active):
			var arm := "L" if i==0 else "R"
			var to := Vector3(side*(.72+.087*sin(age*7.)),1.23+.18*hold+.06*cos(age*6.),.815)
			hands._reach(a,"Arm"+arm,"Grip"+arm,to,.99)
			if active:
				pencil.position = a.bear.anchor("Grip"+arm).origin+Vector3(-side*.112,-.148,.11)
				pencil.rotation = Vector3(-.44,0.,-side*.55)
		else: a.bear.turn_joint("Head",side*6.*sin(age*2.))
		contacts[i].position = a.position
	pencil.visible = making
	for i in sparkles.size():
		var node = sparkles[i]
		var u:float = (s.age-.027*i)*.6
		node.visible = result and u>0. and u<1.
		if node.visible:
			node.position = Vector3(2.32*sin(i*6.91)*u,1.41+7.2*u-8.*u*u,1.73+.36*cos(i))
			node.rotation = Vector3(i+u*8.,u*5.,i+u*11.)
	var zoom := 0. if stall else (.71 if making or result else .24)
	var eye := Vector3(.27*sin(age*.48),3.99,10.08-zoom)
	camera.look_at_from_position(eye if not dt else camera.position.lerp(eye,1.-exp(-5.*dt)),Vector3(0,1.48 if stall else 1.158,.46))
